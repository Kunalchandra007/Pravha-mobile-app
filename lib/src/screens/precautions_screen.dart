import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class PrecautionsScreen extends StatefulWidget {
  const PrecautionsScreen({super.key});

  @override
  State<PrecautionsScreen> createState() => _PrecautionsScreenState();
}

class _PrecautionsScreenState extends State<PrecautionsScreen> {
  // Emergency kit checklist from web app
  final List<Map<String, dynamic>> _emergencyKit = [
    {'id': 'water', 'label': 'Drinking water (3-day supply)', 'checked': false},
    {'id': 'food', 'label': 'Non-perishable food (3-day supply)', 'checked': false},
    {'id': 'meds', 'label': 'Prescription medicines', 'checked': false},
    {'id': 'firstaid', 'label': 'First-aid kit', 'checked': false},
    {'id': 'torch', 'label': 'Flashlight + batteries', 'checked': false},
    {'id': 'radio', 'label': 'Battery/hand-crank radio', 'checked': false},
    {'id': 'docs', 'label': 'Important documents (waterproof)', 'checked': false},
    {'id': 'cash', 'label': 'Cash and essentials', 'checked': false},
    {'id': 'clothes', 'label': 'Warm clothes & blankets', 'checked': false},
    {'id': 'hygiene', 'label': 'Hygiene items & sanitizer', 'checked': false},
  ];

  void _toggleKitItem(String id) {
    setState(() {
      final item = _emergencyKit.firstWhere((item) => item['id'] == id);
      item['checked'] = !item['checked'];
    });
  }

  double get _kitProgress {
    final checkedCount = _emergencyKit.where((item) => item['checked']).length;
    return checkedCount / _emergencyKit.length;
  }

  Future<void> _openWeatherUpdates() async {
    final Uri weatherUri = Uri.parse('https://mausam.imd.gov.in/');
    if (await canLaunchUrl(weatherUri)) {
      await launchUrl(weatherUri, mode: LaunchMode.externalApplication);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cannot open weather updates')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🛡️ Flood Safety Guide'),
        backgroundColor: Colors.orange[700],
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Safety Guidelines
            _buildGuidelineCard(
              '🌟 General Safety Guidelines',
              Colors.blue,
              [
                'Stay informed using official channels and Pravha alerts',
                'Never walk or drive through flood waters',
                'Turn off electricity at main breaker if instructed',
                'Move valuables and hazardous materials to higher ground',
                'Keep emergency kit ready and accessible',
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Guidelines Grid
            Row(
              children: [
                Expanded(
                  child: _buildGuidelineCard(
                    '⚠️ Before Flood',
                    Colors.orange,
                    [
                      'Prepare emergency kit',
                      'Create evacuation plan',
                      'Store drinking water',
                      'Secure outdoor items',
                      'Identify nearest shelters',
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildGuidelineCard(
                    '🚨 During Flood',
                    Colors.red,
                    [
                      'Evacuate if instructed',
                      'Avoid flood water contact',
                      'Use battery radio',
                      'Stay on higher ground',
                      'Follow official guidance',
                    ],
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 8),
            
            _buildGuidelineCard(
              '✅ After Flood',
              Colors.green,
              [
                'Return only when safe',
                'Document damage',
                'Disinfect water sources',
                'Clean safely',
                'Check for hazards',
              ],
            ),
            
            const SizedBox(height: 24),
            
            // Emergency Kit Checklist
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '📦 Emergency Kit Checklist',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Check off items as you prepare your emergency kit:',
                    style: TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 16),
                  
                  // Progress bar
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Progress: ${(_kitProgress * 100).toInt()}%',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            '${_emergencyKit.where((item) => item['checked']).length} of ${_emergencyKit.length} items ready',
                            style: const TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      LinearProgressIndicator(
                        value: _kitProgress,
                        backgroundColor: Colors.grey[300],
                        valueColor: AlwaysStoppedAnimation<Color>(
                          _kitProgress == 1.0 ? Colors.green : Colors.blue,
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Checklist items
                  ..._emergencyKit.map((item) => _buildChecklistItem(item)),
                ],
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Emergency Contacts
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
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
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 2.5,
                    children: [
                      _buildContactCard('🚨', 'National Emergency', '112'),
                      _buildContactCard('🏥', 'Medical Emergency', '108'),
                      _buildContactCard('🚒', 'Fire Department', '101'),
                      _buildContactCard('👮', 'Police', '100'),
                    ],
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Quick Actions
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.blue[200]!),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '🎯 Quick Actions',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => Navigator.pushNamed(context, '/shelters'),
                          icon: const Icon(Icons.home, size: 18),
                          label: const Text('Find Shelters'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => Navigator.pushNamed(context, '/alerts'),
                          icon: const Icon(Icons.warning, size: 18),
                          label: const Text('Check Alerts'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 8),
                  
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _openWeatherUpdates,
                      icon: const Icon(Icons.cloud, size: 18),
                      label: const Text('Weather Updates'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGuidelineCard(String title, Color color, List<String> items) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 8),
          ...items.map((item) => Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('• ', style: TextStyle(color: color)),
                Expanded(
                  child: Text(
                    item,
                    style: TextStyle(color: color),
                  ),
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildChecklistItem(Map<String, dynamic> item) {
    return CheckboxListTile(
      title: Text(
        item['label'],
        style: TextStyle(
          decoration: item['checked'] ? TextDecoration.lineThrough : null,
          color: item['checked'] ? Colors.grey : null,
        ),
      ),
      value: item['checked'],
      onChanged: (bool? value) => _toggleKitItem(item['id']),
      controlAffinity: ListTileControlAffinity.leading,
      contentPadding: EdgeInsets.zero,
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