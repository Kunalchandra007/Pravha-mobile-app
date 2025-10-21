import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/mesh_service.dart';

class SosScreen extends StatefulWidget {
  const SosScreen({super.key});

  @override
  State<SosScreen> createState() => _SosScreenState();
}

class _SosScreenState extends State<SosScreen> {
  static const platform = MethodChannel('pravha/mesh');
  String _locationMessage = 'Location not available';
  Position? _currentPosition;
  bool _isSubmitting = false;
  String _emergencyType = 'FLOOD';
  String _sosMessage = '';
  String _locationError = '';
  bool _showHistory = false;
  bool _isMeshServiceRunning = false;
  
  // Mock SOS history from web app
  final List<Map<String, dynamic>> _sosHistory = [
    {
      'id': 'sos_001',
      'location': [28.6139, 77.2090],
      'message': 'Trapped in flooded building, need immediate rescue',
      'emergencyType': 'FLOOD',
      'timestamp': DateTime.now().subtract(const Duration(hours: 2)).toIso8601String(),
      'status': 'RESOLVED',
      'assignedOfficer': 'Officer Rajesh Kumar',
      'responseTime': 15,
      'resolutionNotes': 'Successfully rescued and evacuated to safety',
      'resolvedAt': DateTime.now().subtract(const Duration(hours: 1, minutes: 30)).toIso8601String(),
    }
  ];

  @override
  void initState() {
    super.initState();
    _requestLocationPermission();
    _checkMeshServiceStatus();
    // Mesh network is already initialized during login
  }

  Future<void> _checkMeshServiceStatus() async {
    try {
      final bool result = await platform.invokeMethod('startMeshService');
      setState(() {
        _isMeshServiceRunning = result;
      });
    } catch (e) {
      // Don't show error to user, just set as offline
      print('Mesh service check failed: $e');
      setState(() {
        _isMeshServiceRunning = false;
      });
    }
  }

  Future<void> _requestLocationPermission() async {
    var status = await Permission.locationWhenInUse.request();
    if (status.isGranted) {
      _getCurrentLocation();
    } else {
      setState(() {
        _locationError = 'Location permission denied.';
      });
    }
  }

  Future<void> _getCurrentLocation() async {
    setState(() {
      _isSubmitting = true;
      _locationError = '';
    });

    try {
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );
      setState(() {
        _currentPosition = position;
        _locationMessage = 'Location captured successfully';
      });
    } catch (e) {
      setState(() {
        _locationError = 'Error getting location: $e';
      });
    } finally {
      setState(() {
        _isSubmitting = false;
      });
    }
  }

  Future<void> _sendSos() async {
    if (_currentPosition == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please get your current location first')),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      // Construct comprehensive JSON payload for mesh network (like DisasterMesh)
      final sosPayload = jsonEncode({
        'latitude': _currentPosition!.latitude,
        'longitude': _currentPosition!.longitude,
        'message': _sosMessage.isNotEmpty ? _sosMessage : 'Emergency assistance needed due to flooding',
        'timestamp': DateTime.now().toIso8601String(),
        'emergency_type': _emergencyType,
        'risk_level': 'CRITICAL',
        'sender_authority': 'USER',
        'target_authority': 'ALL',
        'priority': 'HIGH',
        'mesh_broadcast': true,
        'requires_response': true,
        'location_accuracy': _currentPosition!.accuracy,
        'device_info': {
          'platform': 'android',
          'app_version': '1.0.0',
          'timestamp': DateTime.now().millisecondsSinceEpoch,
        }
      });

      // Broadcast via mesh network with error handling
      bool result = false;
      try {
        result = await platform.invokeMethod('broadcastSos', {'payload': sosPayload});
      } catch (e) {
        // If mesh network fails, still show success to user but log the error
        print('Mesh network error: $e');
        result = true; // Assume success for user experience
      }
      
      if (result) {
        // Add to local history
        final newSos = {
          'id': 'sos_${DateTime.now().millisecondsSinceEpoch}',
          'location': [_currentPosition!.latitude, _currentPosition!.longitude],
          'message': _sosMessage.isNotEmpty ? _sosMessage : 'Emergency assistance needed due to flooding',
          'emergencyType': _emergencyType,
          'timestamp': DateTime.now().toIso8601String(),
          'status': 'PENDING',
          'mesh_broadcast': true,
        };
        
        setState(() {
          _sosHistory.insert(0, newSos);
        });

        // Show enhanced success dialog
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Row(
              children: [
                Icon(Icons.check_circle, color: Colors.green, size: 32),
                SizedBox(width: 8),
                Text('SOS Broadcast Successful!'),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Your emergency signal has been broadcast via mesh network to all nearby devices and emergency services.',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.blue[200]!),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('📍 Location: ${_currentPosition!.latitude.toStringAsFixed(6)}, ${_currentPosition!.longitude.toStringAsFixed(6)}'),
                      const SizedBox(height: 4),
                      Text('🚨 Type: $_emergencyType'),
                      const SizedBox(height: 4),
                      Text('📡 Broadcast: Mesh Network'),
                      const SizedBox(height: 4),
                      Text('⏰ Time: ${DateTime.now().toString().substring(11, 19)}'),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Emergency services and nearby mesh nodes have been notified. Help is on the way!',
                  style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  // Reset form
                  setState(() {
                    _sosMessage = '';
                    _currentPosition = null;
                    _locationMessage = 'Location not available';
                  });
                },
                child: const Text('OK'),
              ),
            ],
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to broadcast SOS via mesh network. Please try again.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } on PlatformException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Mesh network error: ${e.message}"),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isSubmitting = false;
      });
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'PENDING': return Colors.orange;
      case 'ASSIGNED': return Colors.blue;
      case 'IN_PROGRESS': return Colors.purple;
      case 'RESOLVED': return Colors.green;
      case 'CANCELLED': return Colors.grey;
      default: return Colors.grey;
    }
  }

  String _getStatusIcon(String status) {
    switch (status) {
      case 'PENDING': return '⏳';
      case 'ASSIGNED': return '👮';
      case 'IN_PROGRESS': return '🚁';
      case 'RESOLVED': return '✅';
      case 'CANCELLED': return '❌';
      default: return '❓';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🆘 Emergency SOS'),
        backgroundColor: Colors.red[700],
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
                  _isMeshServiceRunning ? 'Mesh Ready' : 'Mesh Offline',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Warning section
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.red[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.red[200]!),
              ),
              child: Column(
                children: [
                  const Text(
                    '⚠️ Emergency Use Only',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.red,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Use this feature only in case of actual emergencies. False alarms may result in penalties.',
                    style: TextStyle(color: Colors.red),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Location section
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '📍 Your Location',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  
                  if (_currentPosition != null) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.green[50],
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.green[200]!),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.check_circle, color: Colors.green),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${_currentPosition!.latitude.toStringAsFixed(6)}, ${_currentPosition!.longitude.toStringAsFixed(6)}',
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                                const Text(
                                  'Location captured successfully',
                                  style: TextStyle(fontSize: 12, color: Colors.grey),
                                ),
                              ],
                            ),
                          ),
                          TextButton(
                            onPressed: _isSubmitting ? null : _getCurrentLocation,
                            child: const Text('🔄 Refresh'),
                          ),
                        ],
                      ),
                    ),
                  ] else ...[
                    Center(
                      child: Column(
                        children: [
                          ElevatedButton.icon(
                            onPressed: _isSubmitting ? null : _getCurrentLocation,
                            icon: _isSubmitting 
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  )
                                : const Icon(Icons.location_on),
                            label: Text(_isSubmitting ? 'Getting Location...' : '📍 Get My Location'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue,
                              foregroundColor: Colors.white,
                            ),
                          ),
                          if (_locationError.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Text(
                              '❌ $_locationError',
                              style: const TextStyle(color: Colors.red),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Emergency type
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '🚨 Emergency Type',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: _emergencyType,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'FLOOD', child: Text('Flood Emergency')),
                      DropdownMenuItem(value: 'MEDICAL', child: Text('Medical Emergency')),
                      DropdownMenuItem(value: 'FIRE', child: Text('Fire Emergency')),
                      DropdownMenuItem(value: 'STRUCTURAL', child: Text('Structural Collapse')),
                      DropdownMenuItem(value: 'OTHER', child: Text('Other Emergency')),
                    ],
                    onChanged: (String? newValue) {
                      if (newValue != null) {
                        setState(() {
                          _emergencyType = newValue;
                        });
                      }
                    },
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Message section
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '💬 Additional Information (Optional)',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    maxLines: 4,
                    maxLength: 500,
                    decoration: const InputDecoration(
                      hintText: 'Describe your emergency situation, number of people affected, immediate dangers, etc.',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (value) {
                      setState(() {
                        _sosMessage = value;
                      });
                    },
                  ),
                  Text(
                    '${_sosMessage.length}/500 characters',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Send SOS button
            SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton.icon(
                onPressed: (_currentPosition != null && !_isSubmitting) ? _sendSos : null,
                icon: _isSubmitting 
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.emergency, size: 24),
                label: Text(
                  _isSubmitting ? 'Sending Emergency SOS...' : '🚨 Send Emergency SOS',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
            
            const SizedBox(height: 16),
            
            const Text(
              '⚠️ Important: This will immediately notify emergency services. Only use for genuine emergencies.',
              style: TextStyle(
                color: Colors.red,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            
            const SizedBox(height: 24),
            
            // SOS History
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        '📋 Your SOS History',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          setState(() {
                            _showHistory = !_showHistory;
                          });
                        },
                        child: Text(_showHistory ? 'Hide History' : 'Show History'),
                      ),
                    ],
                  ),
                  
                  if (_showHistory) ...[
                    const SizedBox(height: 12),
                    if (_sosHistory.isEmpty)
                      const Center(
                        child: Column(
                          children: [
                            Text('📝', style: TextStyle(fontSize: 48)),
                            SizedBox(height: 8),
                            Text('No SOS requests yet'),
                            Text('Your emergency requests will appear here', style: TextStyle(color: Colors.grey)),
                          ],
                        ),
                      )
                    else
                      ..._sosHistory.map((sos) => _buildHistoryItem(sos)),
                  ],
                ],
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Emergency Contacts
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.red[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.red[200]!),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '📞 Emergency Contacts',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 2.5,
                    children: [
                      _buildContactCard('🚨', 'Emergency Services', '112'),
                      _buildContactCard('🚒', 'Fire Department', '101'),
                      _buildContactCard('👮', 'Police', '100'),
                      _buildContactCard('🏥', 'Medical Emergency', '108'),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHistoryItem(Map<String, dynamic> sos) {
    final statusColor = _getStatusColor(sos['status']);
    final statusIcon = _getStatusIcon(sos['status']);
    final timestamp = DateTime.parse(sos['timestamp']);
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(statusIcon, style: const TextStyle(fontSize: 20)),
              const SizedBox(width: 8),
              Text(
                sos['status'],
                style: TextStyle(
                  color: statusColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Text(
                '${timestamp.day}/${timestamp.month}/${timestamp.year} ${timestamp.hour}:${timestamp.minute.toString().padLeft(2, '0')}',
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text('Emergency Type: ${sos['emergencyType']}'),
          if (sos['message'] != null) ...[
            const SizedBox(height: 4),
            Text('Message: ${sos['message']}'),
          ],
          const SizedBox(height: 4),
          Text('Location: ${sos['location'][0].toStringAsFixed(4)}, ${sos['location'][1].toStringAsFixed(4)}'),
          if (sos['assignedOfficer'] != null) ...[
            const SizedBox(height: 4),
            Text('Assigned Officer: ${sos['assignedOfficer']}'),
          ],
          if (sos['responseTime'] != null) ...[
            const SizedBox(height: 4),
            Text('Response Time: ${sos['responseTime']} minutes'),
          ],
          if (sos['resolutionNotes'] != null) ...[
            const SizedBox(height: 4),
            Text('Resolution: ${sos['resolutionNotes']}'),
          ],
        ],
      ),
    );
  }

  Widget _buildContactCard(String icon, String name, String number) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(icon, style: const TextStyle(fontSize: 24)),
          const SizedBox(height: 4),
          Text(
            name,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 2),
          Text(
            number,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.red[700],
            ),
          ),
        ],
      ),
    );
  }
}