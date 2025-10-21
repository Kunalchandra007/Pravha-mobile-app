package com.example.pravha_mobile.mesh

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.Service
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.IBinder
import androidx.core.app.NotificationCompat
import com.google.android.gms.nearby.Nearby
import com.google.android.gms.nearby.connection.*

class MeshService : Service() {
    companion object {
        const val ACTION_RELAY_ALERT = "ACTION_RELAY_ALERT"
        const val ACTION_START_BROADCASTING = "ACTION_START_BROADCASTING"
        private const val SERVICE_ID = "com.example.pravha.pravha_mobile.mesh"
        private const val CHANNEL_ID = "mesh"
    }

    private val connections by lazy { Nearby.getConnectionsClient(this) }
    private var isAdvertising = false
    private var isDiscovering = false

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onCreate() {
        super.onCreate()
        startForeground(1, buildNotification("Starting mesh network..."))
        startAdvertisingAndDiscovery()
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        when (intent?.action) {
            ACTION_START_BROADCASTING -> {
                if (!isAdvertising || !isDiscovering) startAdvertisingAndDiscovery()
            }
            ACTION_RELAY_ALERT -> {
                // Decode simple JSON payload from Flutter and broadcast to all peers
                val json = intent.getStringExtra("payload") ?: "{}"
                val bytes = json.toByteArray(Charsets.UTF_8)
                // For now, just log the payload; proper broadcast requires tracking connected endpoints
                android.util.Log.d("MeshService", "SOS payload received: $json")
            }
            else -> {
                if (!isAdvertising || !isDiscovering) startAdvertisingAndDiscovery()
            }
        }
        return START_STICKY
    }

    private fun buildNotification(text: String): Notification {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val nm = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            nm.createNotificationChannel(
                NotificationChannel(CHANNEL_ID, "Mesh Network", NotificationManager.IMPORTANCE_LOW)
            )
        }
        return NotificationCompat.Builder(this, CHANNEL_ID)
            .setSmallIcon(android.R.drawable.stat_sys_upload)
            .setContentTitle("Pravha Mesh")
            .setContentText(text)
            .setOngoing(true)
            .build()
    }

    private fun updateNotification(text: String) {
        val nm = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        nm.notify(1, buildNotification(text))
    }

    private fun startAdvertisingAndDiscovery() {
        val strategy = Strategy.P2P_CLUSTER
        if (!isAdvertising) {
            connections.startAdvertising(
                "Pravha",
                SERVICE_ID,
                connectionLifecycle,
                AdvertisingOptions.Builder().setStrategy(strategy).build()
            ).addOnSuccessListener {
                isAdvertising = true
                updateNotification("Broadcasting - Visible to nearby devices")
            }
        }
        if (!isDiscovering) {
            connections.startDiscovery(
                SERVICE_ID,
                discoveryCallback,
                DiscoveryOptions.Builder().setStrategy(strategy).build()
            ).addOnSuccessListener {
                isDiscovering = true
                updateNotification("Discovering nearby devices")
            }
        }
    }

    private val payloadCallback = object : PayloadCallback() {
        override fun onPayloadReceived(endpointId: String, payload: Payload) {
            // Handle incoming payloads (future)
        }
        override fun onPayloadTransferUpdate(endpointId: String, update: PayloadTransferUpdate) {}
    }

    private val connectionLifecycle = object : ConnectionLifecycleCallback() {
        override fun onConnectionInitiated(endpointId: String, connectionInfo: ConnectionInfo) {
            connections.acceptConnection(endpointId, payloadCallback)
        }
        override fun onConnectionResult(endpointId: String, result: ConnectionResolution) {}
        override fun onDisconnected(endpointId: String) {}
    }

    private val discoveryCallback = object : EndpointDiscoveryCallback() {
        override fun onEndpointFound(endpointId: String, info: DiscoveredEndpointInfo) {
            connections.requestConnection("Pravha", endpointId, connectionLifecycle)
        }
        override fun onEndpointLost(endpointId: String) {}
    }
}


