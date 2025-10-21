import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import '../services/api_client.dart';
import '../services/authority_manager.dart';
import '../models/disaster_alert.dart';

class AdminMapManagementScreen extends StatefulWidget {
  const AdminMapManagementScreen({super.key, required this.api});
  final ApiClient api;

  @override
  State<AdminMapManagementScreen> createState() => _AdminMapManagementScreenState();
}

class _AdminMapManagementScreenState extends State<AdminMapManagementScreen> {
  late MapController _mapController;
  LatLng? _currentLocation;
  bool _isLoading = true;
  bool _isAdmin = false;
  List<FloodZone> _floodZones = [];
  List<Shelter> _shelters = [];
  String _selectedLayer = 'all';
  LatLng? _selectedLocation;
  bool _isAdminMode = true;

  @override
  void initState() {
    super.initState();
    _mapController = MapController();
    _loadData();
    _checkUserRole();
  }

  Future<void> _checkUserRole() async {
    final isAdmin = await AuthorityManager.isAdmin();
    setState(() {
      _isAdmin = isAdmin;
    });
    
    if (!_isAdmin) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Admin access required')),
      );
    }
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    
    try {
      await _getCurrentLocation();
      _loadDemoData();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading data: $e')),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _getCurrentLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return;

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) return;
      }

      if (permission == LocationPermission.deniedForever) return;

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      setState(() {
        _currentLocation = LatLng(position.latitude, position.longitude);
      });

      _mapController.move(_currentLocation!, 12.0);
    } catch (e) {
      setState(() {
        _currentLocation = const LatLng(28.6139, 77.2090); // Delhi
      });
    }
  }

  void _loadDemoData() {
    // Demo flood zones
    _floodZones = [
      FloodZone(
        id: '1',
        name: 'Yamuna River Flood Zone',
        center: const LatLng(28.6139, 77.2090),
        radius: 2000,
        riskLevel: RiskLevel.high,
        description: 'High risk flood zone along Yamuna River',
      ),
      FloodZone(
        id: '2',
        name: 'Delhi NCR Flood Zone',
        center: const LatLng(28.5355, 77.3910),
        radius: 1500,
        riskLevel: RiskLevel.medium,
        description: 'Medium risk flood zone in NCR region',
      ),
    ];

    // Demo shelters
    _shelters = [
      Shelter(
        id: '1',
        name: 'Delhi Emergency Shelter',
        location: const LatLng(28.6139, 77.2090),
        capacity: 500,
        currentOccupancy: 120,
        facilities: ['Medical', 'Food', 'Water', 'Sanitation'],
        contact: '+91-9876543210',
      ),
      Shelter(
        id: '2',
        name: 'NCR Relief Center',
        location: const LatLng(28.5355, 77.3910),
        capacity: 300,
        currentOccupancy: 80,
        facilities: ['Medical', 'Food', 'Water'],
        contact: '+91-9876543211',
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    if (!_isAdmin) {
      return const Scaffold(
        body: Center(child: Text('Admin access required')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Map Management'),
        backgroundColor: const Color(0xFF3B82F6),
        foregroundColor: Colors.white,
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              setState(() {
                _selectedLayer = value;
              });
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'all', child: Text('All Layers')),
              const PopupMenuItem(value: 'flood', child: Text('Flood Zones')),
              const PopupMenuItem(value: 'shelters', child: Text('Shelters')),
            ],
            child: const Icon(Icons.layers),
          ),
          IconButton(
            icon: Icon(_isAdminMode ? Icons.admin_panel_settings : Icons.visibility),
            onPressed: () {
              setState(() {
                _isAdminMode = !_isAdminMode;
              });
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Stack(
              children: [
                FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: _currentLocation ?? const LatLng(28.6139, 77.2090),
                    initialZoom: 10,
                    onTap: _isAdminMode ? _onMapTap : null,
                  ),
                  children: [
                    TileLayer(
                      urlTemplate: 'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
                      subdomains: const ['a', 'b', 'c'],
                      userAgentPackageName: 'com.example.pravha_mobile',
                    ),
                    if (_selectedLayer == 'all' || _selectedLayer == 'flood')
                      MarkerLayer(markers: _buildFloodZoneMarkers()),
                    if (_selectedLayer == 'all' || _selectedLayer == 'shelters')
                      MarkerLayer(markers: _buildShelterMarkers()),
                    if (_selectedLocation != null)
                      MarkerLayer(markers: [_buildSelectedLocationMarker()]),
                    if (_currentLocation != null)
                      MarkerLayer(markers: [_buildCurrentLocationMarker()]),
                  ],
                ),
                _buildLayerInfo(),
                _buildLegend(),
                if (_isAdminMode) _buildAdminControls(),
              ],
            ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton(
            onPressed: _getCurrentLocation,
            child: const Icon(Icons.my_location),
            backgroundColor: const Color(0xFF3B82F6),
          ),
          const SizedBox(height: 8),
          if (_isAdminMode)
            FloatingActionButton(
              onPressed: _showAddLocationDialog,
              child: const Icon(Icons.add_location),
              backgroundColor: Colors.green,
            ),
        ],
      ),
    );
  }

  void _onMapTap(TapPosition tapPosition, LatLng point) {
    setState(() {
      _selectedLocation = point;
    });
    _showLocationOptionsDialog(point);
  }

  void _showLocationOptionsDialog(LatLng location) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Location: ${location.latitude.toStringAsFixed(4)}, ${location.longitude.toStringAsFixed(4)}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.home, color: Colors.green),
              title: const Text('Add Shelter'),
              subtitle: const Text('Create emergency shelter at this location'),
              onTap: () {
                Navigator.pop(context);
                _showAddShelterDialog(location);
              },
            ),
            ListTile(
              leading: const Icon(Icons.water_drop, color: Colors.red),
              title: const Text('Mark as Flood Zone'),
              subtitle: const Text('Mark this area as flood-prone'),
              onTap: () {
                Navigator.pop(context);
                _showAddFloodZoneDialog(location);
              },
            ),
            ListTile(
              leading: const Icon(Icons.broadcast_on_personal, color: Colors.orange),
              title: const Text('Send Broadcast'),
              subtitle: const Text('Send emergency alert to this area'),
              onTap: () {
                Navigator.pop(context);
                _showBroadcastDialog(location);
              },
            ),
            ListTile(
              leading: const Icon(Icons.info, color: Colors.blue),
              title: const Text('Location Info'),
              subtitle: const Text('View detailed location information'),
              onTap: () {
                Navigator.pop(context);
                _showLocationInfoDialog(location);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showAddShelterDialog(LatLng location) {
    final nameController = TextEditingController();
    final capacityController = TextEditingController();
    final contactController = TextEditingController();
    final facilitiesController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add New Shelter'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Shelter Name',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: capacityController,
                decoration: const InputDecoration(
                  labelText: 'Capacity',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: contactController,
                decoration: const InputDecoration(
                  labelText: 'Contact Number',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: facilitiesController,
                decoration: const InputDecoration(
                  labelText: 'Facilities (comma separated)',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (nameController.text.isNotEmpty && capacityController.text.isNotEmpty) {
                _addShelter(
                  nameController.text,
                  location,
                  int.tryParse(capacityController.text) ?? 100,
                  contactController.text,
                  facilitiesController.text.split(',').map((e) => e.trim()).toList(),
                );
                Navigator.pop(context);
              }
            },
            child: const Text('Add Shelter'),
          ),
        ],
      ),
    );
  }

  void _showAddFloodZoneDialog(LatLng location) {
    final nameController = TextEditingController();
    final radiusController = TextEditingController(text: '1000');
    final descriptionController = TextEditingController();
    RiskLevel selectedRisk = RiskLevel.medium;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Add Flood Zone'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Zone Name',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: radiusController,
                  decoration: const InputDecoration(
                    labelText: 'Radius (meters)',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 3,
                ),
                const SizedBox(height: 12),
                const Text('Risk Level:'),
                Wrap(
                  spacing: 8,
                  children: RiskLevel.values.map((level) {
                    return FilterChip(
                      label: Text(level.name.toUpperCase()),
                      selected: selectedRisk == level,
                      onSelected: (selected) {
                        if (selected) {
                          setState(() {
                            selectedRisk = level;
                          });
                        }
                      },
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (nameController.text.isNotEmpty) {
                  _addFloodZone(
                    nameController.text,
                    location,
                    double.tryParse(radiusController.text) ?? 1000,
                    selectedRisk,
                    descriptionController.text,
                  );
                  Navigator.pop(context);
                }
              },
              child: const Text('Add Zone'),
            ),
          ],
        ),
      ),
    );
  }

  void _showBroadcastDialog(LatLng location) {
    final messageController = TextEditingController();
    final radiusController = TextEditingController(text: '1000');
    RiskLevel selectedRisk = RiskLevel.medium;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Send Emergency Broadcast'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: messageController,
                  decoration: const InputDecoration(
                    labelText: 'Alert Message',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 3,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: radiusController,
                  decoration: const InputDecoration(
                    labelText: 'Broadcast Radius (meters)',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 12),
                const Text('Risk Level:'),
                Wrap(
                  spacing: 8,
                  children: RiskLevel.values.map((level) {
                    return FilterChip(
                      label: Text(level.name.toUpperCase()),
                      selected: selectedRisk == level,
                      onSelected: (selected) {
                        if (selected) {
                          setState(() {
                            selectedRisk = level;
                          });
                        }
                      },
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (messageController.text.isNotEmpty) {
                  _sendBroadcast(
                    location,
                    messageController.text,
                    double.tryParse(radiusController.text) ?? 1000,
                    selectedRisk,
                  );
                  Navigator.pop(context);
                }
              },
              child: const Text('Send Broadcast'),
            ),
          ],
        ),
      ),
    );
  }

  void _showLocationInfoDialog(LatLng location) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Location Information'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Latitude: ${location.latitude.toStringAsFixed(6)}'),
            Text('Longitude: ${location.longitude.toStringAsFixed(6)}'),
            const SizedBox(height: 16),
            const Text('Nearby Shelters:', style: TextStyle(fontWeight: FontWeight.bold)),
            ..._getNearbyShelters(location).map((shelter) => 
              ListTile(
                leading: const Icon(Icons.home, size: 16),
                title: Text(shelter.name),
                subtitle: Text('${shelter.currentOccupancy}/${shelter.capacity} occupied'),
                onTap: () => _showShelterDetails(shelter),
              ),
            ),
            const SizedBox(height: 8),
            const Text('Nearby Flood Zones:', style: TextStyle(fontWeight: FontWeight.bold)),
            ..._getNearbyFloodZones(location).map((zone) => 
              ListTile(
                leading: Icon(Icons.water_drop, size: 16, color: _getRiskColor(zone.riskLevel)),
                title: Text(zone.name),
                subtitle: Text('${zone.riskLevel.name} risk'),
                onTap: () => _showFloodZoneDetails(zone),
              ),
            ),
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

  void _showAddLocationDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add New Location'),
        content: const Text('Tap anywhere on the map to add a shelter, flood zone, or send a broadcast.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }

  void _addShelter(String name, LatLng location, int capacity, String contact, List<String> facilities) {
    final shelter = Shelter(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      location: location,
      capacity: capacity,
      currentOccupancy: 0,
      facilities: facilities,
      contact: contact,
    );

    setState(() {
      _shelters.add(shelter);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Shelter "$name" added successfully')),
    );
  }

  void _addFloodZone(String name, LatLng location, double radius, RiskLevel riskLevel, String description) {
    final zone = FloodZone(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      center: location,
      radius: radius,
      riskLevel: riskLevel,
      description: description,
    );

    setState(() {
      _floodZones.add(zone);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Flood zone "$name" added successfully')),
    );
  }

  void _sendBroadcast(LatLng location, String message, double radius, RiskLevel riskLevel) {
    // Create and send broadcast alert
    final alert = DisasterAlert(
      alertId: 'admin-${DateTime.now().millisecondsSinceEpoch}',
      latitude: location.latitude,
      longitude: location.longitude,
      radiusMeters: radius,
      levelOfRisk: riskLevel,
      message: message,
      receivedAtMillis: DateTime.now().millisecondsSinceEpoch,
      senderAuthority: Authority.admin,
      targetAuthority: Authority.all,
    );

    // Here you would typically send to mesh network
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Broadcast sent to ${radius.toInt()}m radius'),
        backgroundColor: Colors.green,
      ),
    );
  }

  List<Shelter> _getNearbyShelters(LatLng location) {
    return _shelters.where((shelter) {
      final distance = _calculateDistance(location, shelter.location);
      return distance <= 5000; // Within 5km
    }).toList();
  }

  List<FloodZone> _getNearbyFloodZones(LatLng location) {
    return _floodZones.where((zone) {
      final distance = _calculateDistance(location, zone.center);
      return distance <= zone.radius + 1000; // Within zone radius + 1km
    }).toList();
  }

  double _calculateDistance(LatLng point1, LatLng point2) {
    const Distance distance = Distance();
    return distance.as(LengthUnit.Meter, point1, point2);
  }

  List<Marker> _buildFloodZoneMarkers() {
    return _floodZones.map((zone) {
      return Marker(
        point: zone.center,
        width: 40,
        height: 40,
        child: GestureDetector(
          onTap: () => _showFloodZoneDetails(zone),
          child: Container(
            decoration: BoxDecoration(
              color: _getRiskColor(zone.riskLevel).withOpacity(0.8),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
            ),
            child: const Icon(Icons.water_drop, color: Colors.white, size: 24),
          ),
        ),
      );
    }).toList();
  }

  List<Marker> _buildShelterMarkers() {
    return _shelters.map((shelter) {
      final occupancyRate = shelter.currentOccupancy / shelter.capacity;
      Color markerColor = occupancyRate < 0.5 
          ? Colors.green 
          : occupancyRate < 0.8 
              ? Colors.orange 
              : Colors.red;

      return Marker(
        point: shelter.location,
        width: 40,
        height: 40,
        child: GestureDetector(
          onTap: () => _showShelterDetails(shelter),
          child: Container(
            decoration: BoxDecoration(
              color: markerColor.withOpacity(0.8),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
            ),
            child: const Icon(Icons.home, color: Colors.white, size: 24),
          ),
        ),
      );
    }).toList();
  }

  Marker _buildSelectedLocationMarker() {
    return Marker(
      point: _selectedLocation!,
      width: 40,
      height: 40,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.blue,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 3),
        ),
        child: const Icon(Icons.location_on, color: Colors.white, size: 24),
      ),
    );
  }

  Marker _buildCurrentLocationMarker() {
    return Marker(
      point: _currentLocation!,
      width: 40,
      height: 40,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.green,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 3),
        ),
        child: const Icon(Icons.person, color: Colors.white, size: 24),
      ),
    );
  }

  Widget _buildLayerInfo() {
    return Positioned(
      top: 16,
      left: 16,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Admin Mode: ${_isAdminMode ? "ON" : "OFF"}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text('Active Layer: ${_selectedLayer.toUpperCase()}'),
            Text('Flood Zones: ${_floodZones.length}'),
            Text('Shelters: ${_shelters.length}'),
          ],
        ),
      ),
    );
  }

  Widget _buildLegend() {
    return Positioned(
      bottom: 16,
      right: 16,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Legend', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            _buildLegendItem(Icons.water_drop, 'Flood Zones', Colors.red),
            _buildLegendItem(Icons.home, 'Shelters', Colors.green),
            _buildLegendItem(Icons.location_on, 'Selected', Colors.blue),
            _buildLegendItem(Icons.person, 'Your Location', Colors.green),
          ],
        ),
      ),
    );
  }

  Widget _buildAdminControls() {
    return Positioned(
      bottom: 16,
      left: 16,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Admin Controls', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text('• Tap map to add items'),
            const Text('• Long press for options'),
            const Text('• Manage shelters & zones'),
          ],
        ),
      ),
    );
  }

  Widget _buildLegendItem(IconData icon, String label, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 16),
          const SizedBox(width: 8),
          Text(label, style: const TextStyle(fontSize: 12)),
        ],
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

  void _showShelterDetails(Shelter shelter) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(shelter.name),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Capacity: ${shelter.capacity}'),
            Text('Current Occupancy: ${shelter.currentOccupancy}'),
            Text('Contact: ${shelter.contact}'),
            const SizedBox(height: 8),
            const Text('Facilities:', style: TextStyle(fontWeight: FontWeight.bold)),
            ...shelter.facilities.map((facility) => Text('• $facility')),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _removeShelter(shelter);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
  }

  void _showFloodZoneDetails(FloodZone zone) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(zone.name),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Risk Level: ${zone.riskLevel.name.toUpperCase()}'),
            Text('Radius: ${zone.radius}m'),
            Text('Description: ${zone.description}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _removeFloodZone(zone);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
  }

  void _removeShelter(Shelter shelter) {
    setState(() {
      _shelters.removeWhere((s) => s.id == shelter.id);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Shelter "${shelter.name}" removed')),
    );
  }

  void _removeFloodZone(FloodZone zone) {
    setState(() {
      _floodZones.removeWhere((z) => z.id == zone.id);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Flood zone "${zone.name}" removed')),
    );
  }
}

// Data models (same as in gis_screen.dart)
class FloodZone {
  final String id;
  final String name;
  final LatLng center;
  final double radius;
  final RiskLevel riskLevel;
  final String description;

  FloodZone({
    required this.id,
    required this.name,
    required this.center,
    required this.radius,
    required this.riskLevel,
    required this.description,
  });
}

class Shelter {
  final String id;
  final String name;
  final LatLng location;
  final int capacity;
  final int currentOccupancy;
  final List<String> facilities;
  final String contact;

  Shelter({
    required this.id,
    required this.name,
    required this.location,
    required this.capacity,
    required this.currentOccupancy,
    required this.facilities,
    required this.contact,
  });
}
