import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/mesh_service.dart';

class AdminSosScreen extends StatefulWidget {
  const AdminSosScreen({super.key});

  @override
  State<AdminSosScreen> createState() => _AdminSosScreenState();
}

class _AdminSosScreenState extends State<AdminSosScreen> {
  static const platform = MethodChannel('pravha/mesh');
  bool _isMeshServiceRunning = false;
  List<Map<String, dynamic>> _receivedSosRequests = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _startMeshService();
    _loadMockSosRequests();
    // Mesh network is already initialized during login
  }

  Future<void> _startMeshService() async {
    try {
      final bool result = await platform.invokeMethod('startMeshService');
      setState(() {
        _isMeshServiceRunning = result;
      });
      if (result) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Mesh service started - Ready to receive SOS requests'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } on PlatformException catch (e) {
      // Don't show error to user, just set as offline
      print('Mesh service start failed: ${e.message}');
      setState(() {
        _isMeshServiceRunning = false;
      });
    }
  }

  void _loadMockSosRequests() {
    // Mock SOS requests that would be received via mesh network
    setState(() {
      _receivedSosRequests = [
        {
          'id': 'sos_mesh_001',
          'timestamp': DateTime.now().subtract(const Duration(minutes: 5)).toIso8601String(),
          'location': [28.6139, 77.2090],
          'message': 'Trapped in flooded building, need immediate rescue',
          'emergency_type': 'FLOOD',
          'status': 'PENDING',
          'sender_id': 'user_123',
          'mesh_node': 'Node_Alpha_001',
          'signal_strength': 85,
          'priority': 'CRITICAL',
        },
        {
          'id': 'sos_mesh_002',
          'timestamp': DateTime.now().subtract(const Duration(minutes: 12)).toIso8601String(),
          'location': [28.6289, 77.2065],
          'message': 'Family stuck in car during flood, water rising',
          'emergency_type': 'FLOOD',
          'status': 'IN_PROGRESS',
          'sender_id': 'user_456',
          'mesh_node': 'Node_Beta_002',
          'signal_strength': 72,
          'priority': 'HIGH',
          'assigned_officer': 'Officer Rajesh Kumar',
        },
        {
          'id': 'sos_mesh_003',
          'timestamp': DateTime.now().subtract(const Duration(minutes: 25)).toIso8601String(),
          'location': [28.6019, 77.2295],
          'message': 'Elderly person needs medical assistance',
          'emergency_type': 'MEDICAL',
          'status': 'RESOLVED',
          'sender_id': 'user_789',
          'mesh_node': 'Node_Gamma_003',
          'signal_strength': 68,
          'priority': 'HIGH',
          'assigned_officer': 'Medical Team Alpha',
          'resolution_notes': 'Patient evacuated and taken to hospital',
          'resolved_at': DateTime.now().subtract(const Duration(minutes: 10)).toIso8601String(),
        },
      ];
    });
  }

  Future<void> _updateSosStatus(String sosId, String newStatus, {String? assignedOfficer}) async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Update the SOS request status
      setState(() {
        final index = _receivedSosRequests.indexWhere((sos) => sos['id'] == sosId);
        if (index != -1) {
          _receivedSosRequests[index]['status'] = newStatus;
          if (assignedOfficer != null) {
            _receivedSosRequests[index]['assigned_officer'] = assignedOfficer;
          }
          if (newStatus == 'RESOLVED') {
            _receivedSosRequests[index]['resolved_at'] = DateTime.now().toIso8601String();
          }
        }
      });

      // Broadcast status update via mesh network
      await _broadcastStatusUpdate(sosId, newStatus, assignedOfficer);

      // Simulate API call
      await Future.delayed(const Duration(seconds: 1));

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('SOS request ${newStatus.toLowerCase()} successfully'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to update SOS request: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _broadcastStatusUpdate(String sosId, String newStatus, String? assignedOfficer) async {
    try {
      final statusPayload = jsonEncode({
        'sos_id': sosId,
        'status': newStatus,
        'assigned_officer': assignedOfficer,
        'timestamp': DateTime.now().toIso8601String(),
        'sender_authority': 'ADMIN',
        'target_authority': 'ALL',
        'priority': 'HIGH',
        'mesh_broadcast': true,
        'update_type': 'STATUS_UPDATE',
      });

      await platform.invokeMethod('broadcastAlert', {'payload': statusPayload});
    } catch (e) {
      print('Failed to broadcast status update: $e');
      // Don't show error to user, just log it
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'PENDING': return Colors.orange;
      case 'IN_PROGRESS': return Colors.blue;
      case 'RESOLVED': return Colors.green;
      default: return Colors.grey;
    }
  }

  String _getStatusIcon(String status) {
    switch (status) {
      case 'PENDING': return '⏳';
      case 'IN_PROGRESS': return '🚁';
      case 'RESOLVED': return '✅';
      default: return '❓';
    }
  }

  Color _getPriorityColor(String priority) {
    switch (priority) {
      case 'CRITICAL': return Colors.red;
      case 'HIGH': return Colors.orange;
      case 'MEDIUM': return Colors.yellow;
      case 'LOW': return Colors.green;
      default: return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🆘 SOS & Mesh Management'),
        backgroundColor: Colors.purple[700],
        foregroundColor: Colors.white,
        actions: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            margin: const EdgeInsets.only(right: 16),
            decoration: BoxDecoration(
              color: _isMeshServiceRunning ? Colors.green : Colors.red,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  _isMeshServiceRunning ? Icons.wifi : Icons.wifi_off,
                  size: 16,
                  color: Colors.white,
                ),
                const SizedBox(width: 4),
                Text(
                  _isMeshServiceRunning ? 'Mesh Active' : 'Mesh Offline',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.campaign),
            onPressed: _showBroadcastDialog,
            tooltip: 'Broadcast Alert',
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadMockSosRequests,
          ),
        ],
      ),
      body: Column(
        children: [
          // Mesh Status Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.purple[600]!, Colors.purple[800]!],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'SOS & Mesh Network Management',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Manage SOS requests and broadcast alerts via mesh network',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white.withOpacity(0.8),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _buildStatusCard('Active Requests', _receivedSosRequests.where((s) => s['status'] == 'PENDING').length.toString(), Colors.orange),
                    const SizedBox(width: 12),
                    _buildStatusCard('In Progress', _receivedSosRequests.where((s) => s['status'] == 'IN_PROGRESS').length.toString(), Colors.blue),
                    const SizedBox(width: 12),
                    _buildStatusCard('Resolved', _receivedSosRequests.where((s) => s['status'] == 'RESOLVED').length.toString(), Colors.green),
                  ],
                ),
              ],
            ),
          ),

          // SOS Requests List
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _receivedSosRequests.isEmpty
                    ? _buildNoSosMessage()
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _receivedSosRequests.length,
                        itemBuilder: (context, index) {
                          final sos = _receivedSosRequests[index];
                          return _buildSosCard(sos);
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusCard(String label, String count, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.2),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Text(
              count,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoSosMessage() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.emergency,
            size: 64,
            color: Colors.grey,
          ),
          const SizedBox(height: 16),
          const Text(
            'No SOS Requests',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Mesh network is active and ready to receive emergency requests',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildSosCard(Map<String, dynamic> sos) {
    final statusColor = _getStatusColor(sos['status']);
    final statusIcon = _getStatusIcon(sos['status']);
    final priorityColor = _getPriorityColor(sos['priority']);
    final timestamp = DateTime.parse(sos['timestamp']);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: priorityColor.withOpacity(0.3), width: 2),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: priorityColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        sos['priority'],
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: statusColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(statusIcon, style: const TextStyle(fontSize: 16)),
                          const SizedBox(width: 4),
                          Text(
                            sos['status'],
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${timestamp.day}/${timestamp.month} ${timestamp.hour}:${timestamp.minute.toString().padLeft(2, '0')}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // SOS ID and Mesh Info
                Row(
                  children: [
                    Text(
                      'SOS #${sos['id']}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.blue[100],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Mesh: ${sos['mesh_node']}',
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.blue[800],
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 8),

                // Location
                Row(
                  children: [
                    const Icon(Icons.location_on, size: 16, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(
                      '${sos['location'][0].toStringAsFixed(4)}, ${sos['location'][1].toStringAsFixed(4)}',
                      style: const TextStyle(color: Colors.grey),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.green[100],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Signal: ${sos['signal_strength']}%',
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.green[800],
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 8),

                // Emergency Type
                Row(
                  children: [
                    const Icon(Icons.emergency, size: 16, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(
                      'Type: ${sos['emergency_type']}',
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ],
                ),

                if (sos['message'] != null) ...[
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      sos['message'],
                      style: const TextStyle(fontSize: 14),
                    ),
                  ),
                ],

                if (sos['assigned_officer'] != null) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.person, size: 16, color: Colors.blue),
                      const SizedBox(width: 4),
                      Text(
                        'Assigned: ${sos['assigned_officer']}',
                        style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ],

                if (sos['resolution_notes'] != null) ...[
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.green[50],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.green[200]!),
                    ),
                    child: Text(
                      'Resolution: ${sos['resolution_notes']}',
                      style: TextStyle(color: Colors.green[800]),
                    ),
                  ),
                ],

                const SizedBox(height: 16),

                // Action Buttons
                if (sos['status'] == 'PENDING') ...[
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _updateSosStatus(sos['id'], 'IN_PROGRESS', assignedOfficer: 'Current Officer'),
                          icon: const Icon(Icons.play_arrow, size: 18),
                          label: const Text('Respond'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _updateSosStatus(sos['id'], 'IN_PROGRESS', assignedOfficer: 'Emergency Team Alpha'),
                          icon: const Icon(Icons.local_hospital, size: 18),
                          label: const Text('Dispatch'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ] else if (sos['status'] == 'IN_PROGRESS') ...[
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _updateSosStatus(sos['id'], 'RESOLVED'),
                          icon: const Icon(Icons.check, size: 18),
                          label: const Text('Mark Resolved'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _openLocationInMaps(sos['location']),
                          icon: const Icon(Icons.map, size: 18),
                          label: const Text('View Location'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.blue,
                            side: const BorderSide(color: Colors.blue),
                          ),
                        ),
                      ),
                    ],
                  ),
                ] else ...[
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _openLocationInMaps(sos['location']),
                          icon: const Icon(Icons.map, size: 18),
                          label: const Text('View Location'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.blue,
                            side: const BorderSide(color: Colors.blue),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _showSosDetails(sos),
                          icon: const Icon(Icons.info, size: 18),
                          label: const Text('Details'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.grey,
                            side: const BorderSide(color: Colors.grey),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openLocationInMaps(List<double> location) async {
    final Uri mapsUri = Uri.parse(
      'https://www.google.com/maps?q=${location[0]},${location[1]}&z=15'
    );
    if (await canLaunchUrl(mapsUri)) {
      await launchUrl(mapsUri, mode: LaunchMode.externalApplication);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cannot open maps')),
      );
    }
  }

  void _showSosDetails(Map<String, dynamic> sos) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('SOS #${sos['id']}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Status: ${sos['status']}'),
            const SizedBox(height: 8),
            Text('Priority: ${sos['priority']}'),
            const SizedBox(height: 8),
            Text('Emergency Type: ${sos['emergency_type']}'),
            const SizedBox(height: 8),
            Text('Location: ${sos['location'][0].toStringAsFixed(6)}, ${sos['location'][1].toStringAsFixed(6)}'),
            const SizedBox(height: 8),
            Text('Mesh Node: ${sos['mesh_node']}'),
            const SizedBox(height: 8),
            Text('Signal Strength: ${sos['signal_strength']}%'),
            const SizedBox(height: 8),
            Text('Time: ${DateTime.parse(sos['timestamp']).toString().substring(0, 19)}'),
            if (sos['message'] != null) ...[
              const SizedBox(height: 8),
              const Text('Message:', style: TextStyle(fontWeight: FontWeight.bold)),
              Text(sos['message']),
            ],
            if (sos['assigned_officer'] != null) ...[
              const SizedBox(height: 8),
              Text('Assigned Officer: ${sos['assigned_officer']}'),
            ],
            if (sos['resolution_notes'] != null) ...[
              const SizedBox(height: 8),
              const Text('Resolution:', style: TextStyle(fontWeight: FontWeight.bold)),
              Text(sos['resolution_notes']),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showBroadcastDialog() {
    final TextEditingController messageController = TextEditingController();
    String selectedPriority = 'HIGH';
    String selectedType = 'FLOOD';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('📡 Broadcast Emergency Alert'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Send an emergency alert to all devices in the mesh network'),
            const SizedBox(height: 16),
            TextField(
              controller: messageController,
              decoration: const InputDecoration(
                labelText: 'Alert Message',
                hintText: 'Enter emergency alert message...',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: selectedPriority,
                    decoration: const InputDecoration(
                      labelText: 'Priority',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'CRITICAL', child: Text('CRITICAL')),
                      DropdownMenuItem(value: 'HIGH', child: Text('HIGH')),
                      DropdownMenuItem(value: 'MEDIUM', child: Text('MEDIUM')),
                    ],
                    onChanged: (value) => selectedPriority = value!,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: selectedType,
                    decoration: const InputDecoration(
                      labelText: 'Type',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'FLOOD', child: Text('FLOOD')),
                      DropdownMenuItem(value: 'EVACUATION', child: Text('EVACUATION')),
                      DropdownMenuItem(value: 'GENERAL', child: Text('GENERAL')),
                    ],
                    onChanged: (value) => selectedType = value!,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _broadcastEmergencyAlert(
                messageController.text,
                selectedPriority,
                selectedType,
              );
            },
            child: const Text('Broadcast'),
          ),
        ],
      ),
    );
  }

  Future<void> _broadcastEmergencyAlert(String message, String priority, String type) async {
    if (message.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter an alert message')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final alertPayload = jsonEncode({
        'message': message,
        'priority': priority,
        'type': type,
        'timestamp': DateTime.now().toIso8601String(),
        'sender_authority': 'ADMIN',
        'target_authority': 'ALL',
        'mesh_broadcast': true,
        'alert_type': 'EMERGENCY_BROADCAST',
      });

      await platform.invokeMethod('broadcastAlert', {'payload': alertPayload});

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Emergency alert broadcasted successfully'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to broadcast alert: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }
}
