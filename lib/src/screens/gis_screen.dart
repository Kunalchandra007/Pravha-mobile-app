import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import '../services/api_client.dart';
import '../services/authority_manager.dart';
import '../models/disaster_alert.dart';

class GisScreen extends StatefulWidget {
  const GisScreen({super.key, required this.api});
  final ApiClient api;

  @override
  State<GisScreen> createState() => _GisScreenState();
}

class _GisScreenState extends State<GisScreen> {
  late MapController _mapController;
  LatLng? _currentLocation;
  bool _isLoading = true;
  bool _isAdmin = false;
  List<FloodZone> _floodZones = [];
  List<Shelter> _shelters = [];
  List<PredictionPoint> _predictions = [];
  String _selectedLayer = 'all';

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
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    
    try {
      // Get current location
      await _getCurrentLocation();
      
      // Load demo data
      _loadDemoData();
      
      // Load AI predictions if admin
      if (_isAdmin) {
        await _loadAIPredictions();
      }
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
      // Use default location if GPS fails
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
      FloodZone(
        id: '3',
        name: 'Gurgaon Flood Zone',
        center: const LatLng(28.4595, 77.0266),
        radius: 1000,
        riskLevel: RiskLevel.low,
        description: 'Low risk flood zone in Gurgaon',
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
      Shelter(
        id: '3',
        name: 'Gurgaon Safe Zone',
        location: const LatLng(28.4595, 77.0266),
        capacity: 200,
        currentOccupancy: 45,
        facilities: ['Food', 'Water', 'Sanitation'],
        contact: '+91-9876543212',
      ),
      Shelter(
        id: '4',
        name: 'Faridabad Emergency Center',
        location: const LatLng(28.4089, 77.3178),
        capacity: 400,
        currentOccupancy: 200,
        facilities: ['Medical', 'Food', 'Water', 'Sanitation', 'Power'],
        contact: '+91-9876543213',
      ),
    ];
  }

  Future<void> _loadAIPredictions() async {
    // Simulate AI prediction data from Pravha backend
    _predictions = [
      PredictionPoint(
        id: '1',
        location: const LatLng(28.6139, 77.2090),
        floodProbability: 0.85,
        confidence: 0.92,
        timeToFlood: '2-4 hours',
        severity: 'High',
        description: 'AI predicts high probability of flooding in this area',
      ),
      PredictionPoint(
        id: '2',
        location: const LatLng(28.5355, 77.3910),
        floodProbability: 0.65,
        confidence: 0.78,
        timeToFlood: '6-8 hours',
        severity: 'Medium',
        description: 'AI predicts medium probability of flooding',
      ),
      PredictionPoint(
        id: '3',
        location: const LatLng(28.4595, 77.0266),
        floodProbability: 0.25,
        confidence: 0.85,
        timeToFlood: '12-24 hours',
        severity: 'Low',
        description: 'AI predicts low probability of flooding',
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('GIS Mapping'),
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
              if (_isAdmin) const PopupMenuItem(value: 'predictions', child: Text('AI Predictions')),
            ],
            child: const Icon(Icons.layers),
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
                    onTap: (tapPosition, point) => _onMapTap(point),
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
                    if (_isAdmin && (_selectedLayer == 'all' || _selectedLayer == 'predictions'))
                      MarkerLayer(markers: _buildPredictionMarkers()),
                    if (_currentLocation != null)
                      MarkerLayer(markers: [_buildCurrentLocationMarker()]),
                  ],
                ),
                _buildLayerInfo(),
                _buildLegend(),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _getCurrentLocation,
        child: const Icon(Icons.my_location),
        backgroundColor: const Color(0xFF3B82F6),
      ),
    );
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

  List<Marker> _buildPredictionMarkers() {
    return _predictions.map((prediction) {
      Color markerColor = prediction.floodProbability > 0.7 
          ? Colors.red 
          : prediction.floodProbability > 0.4 
              ? Colors.orange 
              : Colors.yellow;

      return Marker(
        point: prediction.location,
        width: 40,
        height: 40,
        child: GestureDetector(
          onTap: () => _showPredictionDetails(prediction),
          child: Container(
            decoration: BoxDecoration(
              color: markerColor.withOpacity(0.8),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
            ),
            child: const Icon(Icons.psychology, color: Colors.white, size: 24),
          ),
        ),
      );
    }).toList();
  }

  Marker _buildCurrentLocationMarker() {
    return Marker(
      point: _currentLocation!,
      width: 40,
      height: 40,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.blue,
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
              'Active Layer: ${_selectedLayer.toUpperCase()}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text('Flood Zones: ${_floodZones.length}'),
            Text('Shelters: ${_shelters.length}'),
            if (_isAdmin) Text('AI Predictions: ${_predictions.length}'),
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
            if (_isAdmin) _buildLegendItem(Icons.psychology, 'AI Predictions', Colors.orange),
            _buildLegendItem(Icons.person, 'Your Location', Colors.blue),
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

  void _onMapTap(LatLng point) {
    // Handle map tap events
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
        ],
      ),
    );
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
              // Navigate to shelter or call contact
            },
            child: const Text('Contact'),
          ),
        ],
      ),
    );
  }

  void _showPredictionDetails(PredictionPoint prediction) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('AI Flood Prediction'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Flood Probability: ${(prediction.floodProbability * 100).toStringAsFixed(1)}%'),
            Text('Confidence: ${(prediction.confidence * 100).toStringAsFixed(1)}%'),
            Text('Time to Flood: ${prediction.timeToFlood}'),
            Text('Severity: ${prediction.severity}'),
            const SizedBox(height: 8),
            Text(prediction.description),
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
}

// Data models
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

class PredictionPoint {
  final String id;
  final LatLng location;
  final double floodProbability;
  final double confidence;
  final String timeToFlood;
  final String severity;
  final String description;

  PredictionPoint({
    required this.id,
    required this.location,
    required this.floodProbability,
    required this.confidence,
    required this.timeToFlood,
    required this.severity,
    required this.description,
  });
}