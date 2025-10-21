import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class SheltersScreen extends StatefulWidget {
  const SheltersScreen({super.key});

  @override
  State<SheltersScreen> createState() => _SheltersScreenState();
}

class _SheltersScreenState extends State<SheltersScreen> {
  String _sortBy = 'distance';
  
  // Hardcoded shelters from web app
  final List<Map<String, dynamic>> _shelters = [
    {
      'id': '1',
      'name': 'Central Community Center',
      'address': '123 Main Street, New Delhi',
      'location': [28.6139, 77.2090],
      'capacity': 200,
      'current_occupancy': 45,
      'contact': 'Rajesh Kumar',
      'phone': '+91-9876543210',
      'facilities': ['Food', 'Water', 'Medical', 'Family-Friendly'],
      'status': 'available',
      'distance': 2.5
    },
    {
      'id': '2',
      'name': 'Government School Shelter',
      'address': '456 School Road, New Delhi',
      'location': [28.6289, 77.2065],
      'capacity': 150,
      'current_occupancy': 30,
      'contact': 'Priya Sharma',
      'phone': '+91-9876543211',
      'facilities': ['Food', 'Water', 'Family-Friendly'],
      'status': 'available',
      'distance': 3.2
    },
    {
      'id': '3',
      'name': 'Sports Complex Emergency Center',
      'address': '789 Sports Avenue, New Delhi',
      'location': [28.6019, 77.2295],
      'capacity': 300,
      'current_occupancy': 120,
      'contact': 'Amit Singh',
      'phone': '+91-9876543212',
      'facilities': ['Food', 'Water', 'Medical', 'Pet-Friendly'],
      'status': 'available',
      'distance': 4.1
    },
    {
      'id': '4',
      'name': 'Community Hall Shelter',
      'address': '321 Community Lane, New Delhi',
      'location': [28.5955, 77.2183],
      'capacity': 100,
      'current_occupancy': 85,
      'contact': 'Sunita Devi',
      'phone': '+91-9876543213',
      'facilities': ['Food', 'Water'],
      'status': 'nearly_full',
      'distance': 5.0
    },
    {
      'id': '5',
      'name': 'Temple Emergency Shelter',
      'address': '654 Temple Street, New Delhi',
      'location': [28.6169, 77.2295],
      'capacity': 80,
      'current_occupancy': 80,
      'contact': 'Pandit Sharma',
      'phone': '+91-9876543214',
      'facilities': ['Food', 'Water', 'Family-Friendly'],
      'status': 'full',
      'distance': 1.8
    }
  ];

  List<Map<String, dynamic>> get _sortedShelters {
    final shelters = List<Map<String, dynamic>>.from(_shelters);
    
    if (_sortBy == 'distance') {
      shelters.sort((a, b) => (a['distance'] as double).compareTo(b['distance'] as double));
    } else if (_sortBy == 'occupancy') {
      shelters.sort((a, b) {
        final occupancyA = ((a['current_occupancy'] as int) / (a['capacity'] as int)) * 100;
        final occupancyB = ((b['current_occupancy'] as int) / (b['capacity'] as int)) * 100;
        return occupancyA.compareTo(occupancyB);
      });
    }
    
    return shelters;
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'available': return Colors.green;
      case 'nearly_full': return Colors.orange;
      case 'full': return Colors.red;
      default: return Colors.grey;
    }
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'available': return 'Available';
      case 'nearly_full': return 'Nearly Full';
      case 'full': return 'Full';
      default: return 'Unknown';
    }
  }

  Future<void> _callShelter(String phone) async {
    final Uri phoneUri = Uri(scheme: 'tel', path: phone);
    if (await canLaunchUrl(phoneUri)) {
      await launchUrl(phoneUri);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Cannot call $phone')),
      );
    }
  }

  Future<void> _getDirections(List<double> location) async {
    final Uri mapsUri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=${location[0]},${location[1]}'
    );
    if (await canLaunchUrl(mapsUri)) {
      await launchUrl(mapsUri, mode: LaunchMode.externalApplication);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cannot open maps')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🏥 Emergency Shelters'),
        backgroundColor: Colors.green[700],
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Header with sort options
          Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Find nearby emergency shelters and evacuation centers',
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Text('Sort by: '),
                    const SizedBox(width: 8),
                    DropdownButton<String>(
                      value: _sortBy,
                      onChanged: (String? newValue) {
                        if (newValue != null) {
                          setState(() {
                            _sortBy = newValue;
                          });
                        }
                      },
                      items: const [
                        DropdownMenuItem(value: 'distance', child: Text('Distance')),
                        DropdownMenuItem(value: 'occupancy', child: Text('Occupancy')),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          // Shelters list
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _sortedShelters.length,
              itemBuilder: (context, index) {
                final shelter = _sortedShelters[index];
                return _buildShelterCard(shelter);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShelterCard(Map<String, dynamic> shelter) {
    final occupancyPercentage = ((shelter['current_occupancy'] as int) / (shelter['capacity'] as int)) * 100;
    
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        shelter['name'],
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '📍 ${shelter['address']}',
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getStatusColor(shelter['status']),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _getStatusText(shelter['status']),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 12),
            
            // Info grid
            Row(
              children: [
                Expanded(
                  child: _buildInfoItem(
                    '🚶',
                    '${shelter['distance']}km away',
                  ),
                ),
                Expanded(
                  child: _buildInfoItem(
                    '👥',
                    '${shelter['current_occupancy']}/${shelter['capacity']} (${occupancyPercentage.toStringAsFixed(0)}%)',
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 8),
            
            Row(
              children: [
                Expanded(
                  child: _buildInfoItem(
                    '📞',
                    shelter['phone'],
                  ),
                ),
                Expanded(
                  child: _buildInfoItem(
                    '👤',
                    'Contact: ${shelter['contact']}',
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 12),
            
            // Facilities
            const Text(
              'Facilities:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: (shelter['facilities'] as List<String>).map((facility) {
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.blue[100],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    facility,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.blue[800],
                    ),
                  ),
                );
              }).toList(),
            ),
            
            const SizedBox(height: 16),
            
            // Action buttons
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _getDirections(List<double>.from(shelter['location'])),
                    icon: const Icon(Icons.directions, size: 18),
                    label: const Text('Directions'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _callShelter(shelter['phone']),
                    icon: const Icon(Icons.phone, size: 18),
                    label: const Text('Call'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem(String icon, String text) {
    return Row(
      children: [
        Text(icon, style: const TextStyle(fontSize: 16)),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontSize: 14),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}