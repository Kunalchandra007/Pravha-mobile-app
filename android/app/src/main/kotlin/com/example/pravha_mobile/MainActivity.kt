package com.example.pravha_mobile

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import android.content.Intent
import android.os.Build
import androidx.annotation.NonNull

class MainActivity: FlutterActivity() {
    private val CHANNEL = "pravha/mesh"

    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            if (call.method == "broadcastSos") {
                try {
                    val args = call.arguments as? Map<*, *>
                    val payloadJson = if (args != null) org.json.JSONObject(args).toString() else "{}"
                    val alertIntent = Intent(this, com.example.pravha_mobile.mesh.MeshService::class.java).apply {
                        action = "ACTION_RELAY_ALERT"
                        putExtra("payload", payloadJson)
                    }
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                        startForegroundService(alertIntent)
                    } else {
                        startService(alertIntent)
                    }
                    result.success(true)
                } catch (e: Exception) {
                    result.error("LAUNCH_ERROR", e.message, null)
                }
            } else if (call.method == "startMesh") {
                try {
                    val intent = Intent(this, com.example.pravha_mobile.mesh.MeshService::class.java).apply { action = "ACTION_START_BROADCASTING" }
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                        startForegroundService(intent)
                    } else {
                        startService(intent)
                    }
                    result.success(true)
                } catch (e: Exception) {
                    result.error("START_ERROR", e.message, null)
                }
            } else {
                result.notImplemented()
            }
        }
    }
}
