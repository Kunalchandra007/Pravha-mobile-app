import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../models/disaster_alert.dart';
import '../services/mesh_service.dart';
import '../services/authority_manager.dart';

class AlertBroadcastScreen extends StatefulWidget {
  const AlertBroadcastScreen({super.key});

  @override
  State<AlertBroadcastScreen> createState() => _AlertBroadcastScreenState();
}

class _AlertBroadcastScreenState extends State<AlertBroadcastScreen> {
  final _formKey = GlobalKey<FormState>();
  final _latitudeController = TextEditingController();
  final _longitudeController = TextEditingController();
  final _radiusController = TextEditingController();
  final _messageController = TextEditingController();
  
  RiskLevel _selectedRiskLevel = RiskLevel.medium;
  Authority _targetAuthority = Authority.all;
  bool _isLoading = false;
  bool _isGettingLocation = false;

  @override
  void initState() {
    super.initState();
    _radiusController.text = '1000'; // Default 1km radius
  }

  @override
  void dispose() {
    _latitudeController.dispose();
    _longitudeController.dispose();
    _radiusController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _getCurrentLocation() async {
    setState(() => _isGettingLocation = true);
    
    try {
      // Check if location services are enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _showError('Location services are disabled. Please enable location services.');
        return;
      }

      // Check permissions
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          _showError('Location permissions are denied.');
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        _showError('Location permissions are permanently denied.');
        return;
      }

      // Get current position
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      setState(() {
        _latitudeController.text = position.latitude.toStringAsFixed(6);
        _longitudeController.text = position.longitude.toStringAsFixed(6);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Location updated successfully')),
      );
    } catch (e) {
      _showError('Failed to get location: $e');
    } finally {
      setState(() => _isGettingLocation = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  Future<void> _sendAlert() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final alert = DisasterAlert(
        alertId: 'admin-${DateTime.now().millisecondsSinceEpoch}',
        latitude: double.parse(_latitudeController.text),
        longitude: double.parse(_longitudeController.text),
        radiusMeters: double.parse(_radiusController.text),
        levelOfRisk: _selectedRiskLevel,
        message: _messageController.text.isNotEmpty ? _messageController.text : null,
        receivedAtMillis: DateTime.now().millisecondsSinceEpoch,
        senderAuthority: Authority.admin,
        targetAuthority: _targetAuthority,
      );

      await MeshService.sendAlert(alert);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Alert broadcasted successfully'),
            backgroundColor: Colors.green,
          ),
        );
        
        // Clear form
        _latitudeController.clear();
        _longitudeController.clear();
        _radiusController.text = '1000';
        _messageController.clear();
        setState(() {
          _selectedRiskLevel = RiskLevel.medium;
          _targetAuthority = Authority.all;
        });
      }
    } catch (e) {
      if (mounted) {
        _showError('Failed to send alert: $e');
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Broadcast Alert'),
        backgroundColor: const Color(0xFF3B82F6),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildLocationSection(),
              const SizedBox(height: 24),
              _buildAlertDetailsSection(),
              const SizedBox(height: 24),
              _buildTargetSection(),
              const SizedBox(height: 32),
              _buildSendButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLocationSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.location_on, color: Color(0xFF3B82F6)),
                const SizedBox(width: 8),
                Text(
                  'Alert Location',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _latitudeController,
                    decoration: const InputDecoration(
                      labelText: 'Latitude',
                      hintText: 'e.g., 37.7749',
                      prefixIcon: Icon(Icons.my_location),
                    ),
                    keyboardType: TextInputType.numberWithOptions(decimal: true),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Latitude is required';
                      }
                      final lat = double.tryParse(value);
                      if (lat == null || lat < -90 || lat > 90) {
                        return 'Invalid latitude (-90 to 90)';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextFormField(
                    controller: _longitudeController,
                    decoration: const InputDecoration(
                      labelText: 'Longitude',
                      hintText: 'e.g., -122.4194',
                      prefixIcon: Icon(Icons.my_location),
                    ),
                    keyboardType: TextInputType.numberWithOptions(decimal: true),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Longitude is required';
                      }
                      final lng = double.tryParse(value);
                      if (lng == null || lng < -180 || lng > 180) {
                        return 'Invalid longitude (-180 to 180)';
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _isGettingLocation ? null : _getCurrentLocation,
                icon: _isGettingLocation 
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.gps_fixed),
                label: Text(_isGettingLocation ? 'Getting Location...' : 'Use Current Location'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF3B82F6),
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAlertDetailsSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.warning, color: Color(0xFF3B82F6)),
                const SizedBox(width: 8),
                Text(
                  'Alert Details',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _radiusController,
              decoration: const InputDecoration(
                labelText: 'Radius (meters)',
                hintText: 'e.g., 1000',
                prefixIcon: Icon(Icons.radio_button_unchecked),
                suffixText: 'm',
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Radius is required';
                }
                final radius = double.tryParse(value);
                if (radius == null || radius <= 0 || radius > 50000) {
                  return 'Radius must be between 1 and 50,000 meters';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            Text(
              'Risk Level',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: RiskLevel.values.map((level) {
                final isSelected = _selectedRiskLevel == level;
                final color = _getRiskColor(level);
                
                return FilterChip(
                  label: Text(level.name.toUpperCase()),
                  selected: isSelected,
                  onSelected: (selected) {
                    if (selected) {
                      setState(() => _selectedRiskLevel = level);
                    }
                  },
                  selectedColor: color.withOpacity(0.3),
                  checkmarkColor: color,
                  side: BorderSide(color: color),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _messageController,
              decoration: const InputDecoration(
                labelText: 'Alert Message (Optional)',
                hintText: 'Describe the emergency situation...',
                prefixIcon: Icon(Icons.message),
              ),
              maxLines: 3,
              maxLength: 500,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTargetSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.people, color: Color(0xFF3B82F6)),
                const SizedBox(width: 8),
                Text(
                  'Target Audience',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Who should receive this alert?',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: Authority.values.map((authority) {
                final isSelected = _targetAuthority == authority;
                
                return FilterChip(
                  label: Text(_getAuthorityDisplayName(authority)),
                  selected: isSelected,
                  onSelected: (selected) {
                    if (selected) {
                      setState(() => _targetAuthority = authority);
                    }
                  },
                  selectedColor: const Color(0xFF3B82F6).withOpacity(0.3),
                  checkmarkColor: const Color(0xFF3B82F6),
                  side: const BorderSide(color: Color(0xFF3B82F6)),
                );
              }).toList(),
            ),
            const SizedBox(height: 8),
            Text(
              _getAuthorityDescription(_targetAuthority),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSendButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: _isLoading ? null : _sendAlert,
        icon: _isLoading 
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.send),
        label: Text(_isLoading ? 'Broadcasting...' : 'Broadcast Alert'),
        style: ElevatedButton.styleFrom(
          backgroundColor: _getRiskColor(_selectedRiskLevel),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Color _getRiskColor(RiskLevel level) {
    switch (level) {
      case RiskLevel.low:
        return Colors.green;
      case RiskLevel.medium:
        return Colors.orange;
      case RiskLevel.high:
        return Colors.red;
      case RiskLevel.critical:
        return Colors.red.shade900;
    }
  }

  String _getAuthorityDisplayName(Authority authority) {
    switch (authority) {
      case Authority.admin:
        return 'Emergency Responders';
      case Authority.user:
        return 'General Public';
      case Authority.all:
        return 'Everyone';
    }
  }

  String _getAuthorityDescription(Authority authority) {
    switch (authority) {
      case Authority.admin:
        return 'Only emergency response teams and administrators';
      case Authority.user:
        return 'Only regular citizens and users';
      case Authority.all:
        return 'All users including emergency responders and citizens';
    }
  }
}
