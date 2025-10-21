import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/disaster_alert.dart';
import 'authority_manager.dart';

class MeshService {
  static const String _processedAlertsKey = 'processed_alerts';
  static const String _meshLogsKey = 'mesh_logs';
  
  // Simulated mesh network functionality
  static final StreamController<DisasterAlert> _alertController = 
      StreamController<DisasterAlert>.broadcast();
  
  static final List<String> _connectedDevices = [];
  static final List<String> _discoveredDevices = [];
  static bool _isAdvertising = false;
  static bool _isDiscovering = false;
  
  // Device identifier
  static String get deviceName {
    try {
      return 'Pravha_${Platform.operatingSystem}_${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}';
    } catch (e) {
      return 'Pravha_Mobile_${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}';
    }
  }

  // Stream for listening to incoming alerts
  static Stream<DisasterAlert> get alertStream => _alertController.stream;

  // Get current mesh status
  static String get meshStatus {
    if (_connectedDevices.isNotEmpty) {
      return 'Connected: ${_connectedDevices.length} device(s)';
    } else if (_discoveredDevices.isNotEmpty) {
      return 'Nearby: ${_discoveredDevices.length} device(s)';
    } else if (_isAdvertising) {
      return 'Broadcasting - Visible to nearby devices';
    } else {
      return 'Starting mesh network...';
    }
  }

  // Get connected devices count
  static int get connectedDevicesCount => _connectedDevices.length;

  // Initialize mesh network with authority-based functionality (like DisasterMesh)
  static Future<void> initialize() async {
    try {
      // Check if already initialized
      if (_isAdvertising && _isDiscovering) {
        await _logActivity('Mesh network already initialized');
        return;
      }
      
      // Get current authority to determine mesh network capabilities
      final authority = await AuthorityManager.getAuthority();
      await _logActivity('Initializing mesh network with ${authority.name} authority');
      
      await _startAdvertising();
      await _startDiscovery();
      
      // Initialize based on authority (like DisasterMesh)
      if (authority == Authority.admin) {
        await _initializeAdminMeshCapabilities();
      } else {
        await _initializeUserMeshCapabilities();
      }
      
      await _logActivity('Mesh network initialized as: $deviceName with ${authority.name} authority');
    } catch (e) {
      await _logActivity('Failed to initialize mesh: $e');
      // Don't rethrow to prevent app crashes
      if (kDebugMode) {
        print('MeshService initialization error: $e');
      }
    }
  }

  // Initialize admin mesh capabilities (like DisasterMesh)
  static Future<void> _initializeAdminMeshCapabilities() async {
    await _logActivity('Admin mesh capabilities initialized - Can manage network, broadcast alerts, receive SOS');
    // Admin can do everything in mesh network
  }

  // Initialize user mesh capabilities (like DisasterMesh)
  static Future<void> _initializeUserMeshCapabilities() async {
    await _logActivity('User mesh capabilities initialized - Can send SOS and receive alerts');
    // Users can send SOS and receive alerts
  }

  // Start advertising (simulate device visibility)
  static Future<void> _startAdvertising() async {
    _isAdvertising = true;
    await _logActivity('Started advertising as: $deviceName');
    
    // Simulate device discovery after a delay
    Timer(const Duration(seconds: 2), () {
      _simulateDeviceDiscovery();
    });
  }

  // Start discovery (simulate finding other devices)
  static Future<void> _startDiscovery() async {
    _isDiscovering = true;
    await _logActivity('Started discovery mode');
  }

  // Simulate discovering other devices
  static void _simulateDeviceDiscovery() {
    // Simulate finding 1-3 nearby devices
    final deviceCount = 1 + (DateTime.now().millisecondsSinceEpoch % 3);
    for (int i = 0; i < deviceCount; i++) {
      final deviceId = 'Device_${i + 1}_${DateTime.now().millisecondsSinceEpoch}';
      _discoveredDevices.add(deviceId);
      _connectedDevices.add(deviceId);
      _logActivity('Discovered and connected to: $deviceId');
    }
  }

  // Send alert to mesh network
  static Future<void> sendAlert(DisasterAlert alert) async {
    try {
      // Check if alert should be processed based on authority
      if (!await _shouldProcessAlert(alert)) {
        await _logActivity('Alert ${alert.alertId} filtered by authority rules');
        return;
      }

      // Send to all connected devices
      for (final deviceId in _connectedDevices) {
        await _sendToDevice(deviceId, alert);
      }

      await _logActivity('Relayed alert ${alert.alertId} to ${_connectedDevices.length} devices');
      
      // Simulate receiving the alert back (for testing)
      Timer(const Duration(milliseconds: 500), () {
        _alertController.add(alert);
      });
      
    } catch (e) {
      await _logActivity('Failed to send alert: $e');
      rethrow;
    }
  }

  // Check if alert should be processed based on authority
  static Future<bool> _shouldProcessAlert(DisasterAlert alert) async {
    final currentAuthority = await AuthorityManager.getAuthority();
    
    switch (alert.targetAuthority) {
      case Authority.all:
        return true; // Everyone should see this
      case Authority.admin:
        return currentAuthority == Authority.admin; // Only admins
      case Authority.user:
        return currentAuthority == Authority.user; // Only users (for SOS)
    }
  }

  // Send alert to specific device
  static Future<void> _sendToDevice(String deviceId, DisasterAlert alert) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 100));
    await _logActivity('Sent alert ${alert.alertId} to $deviceId');
  }

  // Process incoming alert
  static Future<void> processIncomingAlert(DisasterAlert alert) async {
    try {
      // Check if already processed
      if (await _hasProcessedAlert(alert.alertId)) {
        await _logActivity('Alert ${alert.alertId} already processed, skipping');
        return;
      }

      // Mark as processed
      await _markAlertProcessed(alert.alertId);
      
      // Check authority filtering
      if (!await _shouldProcessAlert(alert)) {
        await _logActivity('Alert ${alert.alertId} filtered by authority rules');
        return;
      }

      await _logActivity('Processed alert ${alert.alertId} (${alert.levelOfRisk.name}) from ${alert.senderAuthority.name}');
      
      // Add to alert stream
      _alertController.add(alert);
      
    } catch (e) {
      await _logActivity('Failed to process alert: $e');
    }
  }

  // Check if alert has been processed
  static Future<bool> _hasProcessedAlert(String alertId) async {
    final prefs = await SharedPreferences.getInstance();
    final processedAlerts = prefs.getStringList(_processedAlertsKey) ?? [];
    return processedAlerts.contains(alertId);
  }

  // Mark alert as processed
  static Future<void> _markAlertProcessed(String alertId) async {
    final prefs = await SharedPreferences.getInstance();
    final processedAlerts = prefs.getStringList(_processedAlertsKey) ?? [];
    processedAlerts.add(alertId);
    
    // Keep only last 100 processed alerts to prevent storage bloat
    if (processedAlerts.length > 100) {
      processedAlerts.removeRange(0, processedAlerts.length - 100);
    }
    
    await prefs.setStringList(_processedAlertsKey, processedAlerts);
  }

  // Log mesh activity
  static Future<void> _logActivity(String message) async {
    final timestamp = DateTime.now().toIso8601String();
    final logEntry = '[$timestamp] $message';
    
    final prefs = await SharedPreferences.getInstance();
    final logs = prefs.getStringList(_meshLogsKey) ?? [];
    logs.add(logEntry);
    
    // Keep only last 200 log entries
    if (logs.length > 200) {
      logs.removeRange(0, logs.length - 200);
    }
    
    await prefs.setStringList(_meshLogsKey, logs);
    
    if (kDebugMode) {
      print('MeshService: $message');
    }
  }

  // Get mesh activity logs
  static Future<List<String>> getMeshLogs({int limit = 50}) async {
    final prefs = await SharedPreferences.getInstance();
    final logs = prefs.getStringList(_meshLogsKey) ?? [];
    
    // Return last N entries
    final startIndex = logs.length > limit ? logs.length - limit : 0;
    return logs.sublist(startIndex);
  }

  // Get mesh statistics
  static Future<Map<String, dynamic>> getMeshStatistics() async {
    final logs = await getMeshLogs(limit: 100);
    final alertCount = logs.where((log) => log.contains('alert')).length;
    final connectionCount = logs.where((log) => log.contains('Connected:')).length;
    
    return {
      'connectedDevices': _connectedDevices.length,
      'discoveredDevices': _discoveredDevices.length,
      'isAdvertising': _isAdvertising,
      'isDiscovering': _isDiscovering,
      'totalAlerts': alertCount,
      'totalConnections': connectionCount,
      'deviceName': deviceName,
      'status': meshStatus,
    };
  }

  // Clear mesh logs
  static Future<void> clearLogs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_meshLogsKey);
    await _logActivity('Mesh logs cleared');
  }

  // Reset mesh network
  static Future<void> reset() async {
    _connectedDevices.clear();
    _discoveredDevices.clear();
    _isAdvertising = false;
    _isDiscovering = false;
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_processedAlertsKey);
    await prefs.remove(_meshLogsKey);
    
    await _logActivity('Mesh network reset');
  }

  // Dispose resources
  static void dispose() {
    _alertController.close();
  }
}
