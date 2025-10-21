import 'package:flutter/material.dart';

class AlertScreen extends StatefulWidget {
  const AlertScreen({super.key});

  @override
  State<AlertScreen> createState() => _AlertScreenState();
}

class _AlertScreenState extends State<AlertScreen> {
  bool _isLoading = false;
  
  // Hardcoded alerts from web app
  final List<Map<String, dynamic>> _alerts = [
    {
      'id': 1,
      'timestamp': DateTime.now().subtract(const Duration(hours: 2)).toIso8601String(),
      'risk_level': 'HIGH',
      'probability': 0.85,
      'location': 'New Delhi Area',
      'title': 'Flood Warning',
      'message': 'Heavy rainfall expected in the next 6 hours. Water levels rising in Yamuna River.',
      'priority': 'HIGH',
      'color': '#dc2626',
    },
    {
      'id': 2,
      'timestamp': DateTime.now().subtract(const Duration(hours: 5)).toIso8601String(),
      'risk_level': 'MODERATE',
      'probability': 0.65,
      'location': 'East Delhi',
      'title': 'Flood Alert',
      'message': 'Moderate flood risk due to continuous rainfall. Stay alert and avoid low-lying areas.',
      'priority': 'MODERATE',
      'color': '#d97706',
    },
    {
      'id': 3,
      'timestamp': DateTime.now().subtract(const Duration(hours: 8)).toIso8601String(),
      'risk_level': 'LOW',
      'probability': 0.35,
      'location': 'South Delhi',
      'title': 'Weather Advisory',
      'message': 'Light to moderate rainfall expected. Keep emergency supplies ready.',
      'priority': 'LOW',
      'color': '#059669',
    },
  ];

  Color _getRiskColor(String riskLevel) {
    switch (riskLevel) {
      case 'HIGH': return Colors.red;
      case 'MODERATE': return Colors.orange;
      case 'LOW': return Colors.green;
      default: return Colors.grey;
    }
  }

  String _getRiskIcon(String riskLevel) {
    switch (riskLevel) {
      case 'HIGH': return '🚨';
      case 'MODERATE': return '⚠️';
      case 'LOW': return '✅';
      default: return 'ℹ️';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🚨 Active Alerts'),
        backgroundColor: Colors.red[700],
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() {
                _isLoading = true;
              });
              // Simulate loading
              Future.delayed(const Duration(seconds: 1), () {
                if (mounted) {
                  setState(() {
                    _isLoading = false;
                  });
                }
              });
            },
          ),
        ],
      ),
        body: Column(
        children: [
          // Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            child: const Text(
              'Current flood alerts and warnings in your area',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          ),
          
          // Alerts list
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _alerts.isEmpty
                    ? _buildNoAlertsMessage()
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: _alerts.length,
                        itemBuilder: (context, index) {
                          final alert = _alerts[index];
                          return _buildAlertCard(alert, index);
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoAlertsMessage() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            '✅',
            style: TextStyle(fontSize: 64),
          ),
          const SizedBox(height: 16),
          const Text(
            'No Active Alerts',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'There are currently no flood alerts in your area.',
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

  Widget _buildAlertCard(Map<String, dynamic> alert, int index) {
    final riskColor = _getRiskColor(alert['risk_level']);
    final riskIcon = _getRiskIcon(alert['risk_level']);
    final timestamp = DateTime.parse(alert['timestamp']);
    
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: riskColor.withOpacity(0.3), width: 2),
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
                        color: riskColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(riskIcon, style: const TextStyle(fontSize: 16)),
                          const SizedBox(width: 4),
                          Text(
                            '${alert['risk_level']} RISK',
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
                      '${timestamp.day}/${timestamp.month}/${timestamp.year} ${timestamp.hour}:${timestamp.minute.toString().padLeft(2, '0')}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 12),
                
                // Title
                Text(
                  alert['title'] ?? 'Flood Alert',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                
                const SizedBox(height: 8),
                
                // Location
                Row(
                  children: [
                    const Icon(Icons.location_on, size: 16, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(
                      '📍 ${alert['location']}',
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
                
                const SizedBox(height: 8),
                
                // Risk probability
                Row(
                  children: [
                    const Icon(Icons.analytics, size: 16, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(
                      'Risk Probability: ${((alert['probability'] ?? 0.5) * 100).toStringAsFixed(1)}%',
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
                
                if (alert['message'] != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      alert['message'],
                      style: const TextStyle(fontSize: 14),
                    ),
                  ),
                ],
                
                const SizedBox(height: 16),
                
                // Action buttons
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          // Show more details
                          _showAlertDetails(alert);
                        },
                        icon: const Icon(Icons.info_outline, size: 18),
                        label: const Text('Details'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: riskColor,
                          side: BorderSide(color: riskColor),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          // Share alert
                          _shareAlert(alert);
                        },
                        icon: const Icon(Icons.share, size: 18),
                        label: const Text('Share'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: riskColor,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showAlertDetails(Map<String, dynamic> alert) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(alert['title'] ?? 'Alert Details'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Location: ${alert['location']}'),
            const SizedBox(height: 8),
            Text('Risk Level: ${alert['risk_level']}'),
            const SizedBox(height: 8),
            Text('Probability: ${((alert['probability'] ?? 0.5) * 100).toStringAsFixed(1)}%'),
            const SizedBox(height: 8),
            Text('Time: ${DateTime.parse(alert['timestamp']).toString().substring(0, 19)}'),
            if (alert['message'] != null) ...[
              const SizedBox(height: 8),
              const Text('Message:', style: TextStyle(fontWeight: FontWeight.bold)),
              Text(alert['message']),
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

  void _shareAlert(Map<String, dynamic> alert) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Sharing alert: ${alert['title']}'),
        action: SnackBarAction(
          label: 'OK',
          onPressed: () {},
        ),
      ),
    );
  }
}