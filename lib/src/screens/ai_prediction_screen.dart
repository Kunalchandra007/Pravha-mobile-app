import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../services/ai_prediction_service.dart';
import '../services/authority_manager.dart';

class AIPredictionScreen extends StatefulWidget {
  const AIPredictionScreen({super.key});

  @override
  State<AIPredictionScreen> createState() => _AIPredictionScreenState();
}

class _AIPredictionScreenState extends State<AIPredictionScreen> {
  List<PredictionResult> _predictions = [];
  ModelStatus? _modelStatus;
  bool _isLoading = false;
  bool _isAdmin = false;
  double _currentLat = 28.6139; // Default to Delhi
  double _currentLng = 77.2090;
  double _searchRadius = 10.0;

  @override
  void initState() {
    super.initState();
    _checkUserRole();
    _loadModelStatus();
    _loadPredictions();
  }

  Future<void> _checkUserRole() async {
    final isAdmin = await AuthorityManager.isAdmin();
    setState(() {
      _isAdmin = isAdmin;
    });
  }

  Future<void> _loadModelStatus() async {
    try {
      final status = await AIPredictionService.getModelStatus();
      setState(() {
        _modelStatus = status;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load model status: $e')),
        );
      }
    }
  }

  Future<void> _loadPredictions() async {
    setState(() => _isLoading = true);
    
    try {
      // Get current location first
      await _getCurrentLocation();
      
      final predictions = await AIPredictionService.getFloodPredictions(
        latitude: _currentLat,
        longitude: _currentLng,
        radiusKm: _searchRadius,
      );
      
      setState(() {
        _predictions = predictions;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load predictions: $e')),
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
        _currentLat = position.latitude;
        _currentLng = position.longitude;
      });
    } catch (e) {
      // Keep default coordinates
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Flood Predictions'),
        backgroundColor: const Color(0xFF3B82F6),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadPredictions,
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: _showSettings,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildModelStatusCard(),
                  const SizedBox(height: 16),
                  _buildSearchControls(),
                  const SizedBox(height: 16),
                  _buildPredictionsList(),
                ],
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _loadPredictions,
        icon: const Icon(Icons.psychology),
        label: const Text('Refresh Predictions'),
        backgroundColor: const Color(0xFF3B82F6),
      ),
    );
  }

  Widget _buildModelStatusCard() {
    if (_modelStatus == null) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text('Loading model status...'),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.psychology, color: Color(0xFF3B82F6)),
                const SizedBox(width: 8),
                Text(
                  'AI Model Status',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text('Model: ${_modelStatus!.modelName}'),
            Text('Version: ${_modelStatus!.version}'),
            Text('Accuracy: ${(_modelStatus!.accuracy * 100).toStringAsFixed(1)}%'),
            Text('Status: ${_modelStatus!.status}'),
            Text('Last Trained: ${_formatDate(_modelStatus!.lastTrained)}'),
            const SizedBox(height: 8),
            Text(
              'Performance Metrics',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildMetricItem('Precision', _modelStatus!.performance.precision),
                _buildMetricItem('Recall', _modelStatus!.performance.recall),
                _buildMetricItem('F1 Score', _modelStatus!.performance.f1Score),
                _buildMetricItem('AUC', _modelStatus!.performance.auc),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricItem(String label, double value) {
    return Column(
      children: [
        Text(
          (value * 100).toStringAsFixed(1),
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF3B82F6),
          ),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 12),
        ),
      ],
    );
  }

  Widget _buildSearchControls() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Search Parameters',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    initialValue: _currentLat.toStringAsFixed(4),
                    decoration: const InputDecoration(
                      labelText: 'Latitude',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    onChanged: (value) {
                      _currentLat = double.tryParse(value) ?? _currentLat;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    initialValue: _currentLng.toStringAsFixed(4),
                    decoration: const InputDecoration(
                      labelText: 'Longitude',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    onChanged: (value) {
                      _currentLng = double.tryParse(value) ?? _currentLng;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text('Search Radius: ${_searchRadius.toStringAsFixed(1)} km'),
                ),
                Expanded(
                  child: Slider(
                    value: _searchRadius,
                    min: 1.0,
                    max: 50.0,
                    divisions: 49,
                    onChanged: (value) {
                      setState(() {
                        _searchRadius = value;
                      });
                    },
                  ),
                ),
              ],
            ),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _loadPredictions,
                icon: const Icon(Icons.search),
                label: const Text('Search Predictions'),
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

  Widget _buildPredictionsList() {
    if (_predictions.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text('No predictions available for this area.'),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Flood Predictions (${_predictions.length} found)',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 12),
        ..._predictions.map((prediction) => _buildPredictionCard(prediction)),
      ],
    );
  }

  Widget _buildPredictionCard(PredictionResult prediction) {
    final probability = prediction.floodProbability;
    final confidence = prediction.confidence;
    final severity = prediction.severity;
    
    Color cardColor = Colors.green;
    if (probability > 0.7) {
      cardColor = Colors.red;
    } else if (probability > 0.4) {
      cardColor = Colors.orange;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${(probability * 100).toStringAsFixed(1)}%',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.blue,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    severity,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  'Confidence: ${(confidence * 100).toStringAsFixed(1)}%',
                  style: const TextStyle(fontSize: 12),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Location: ${prediction.latitude.toStringAsFixed(4)}, ${prediction.longitude.toStringAsFixed(4)}',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            Text(
              'Time to Flood: ${prediction.timeToFlood}',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 8),
            Text(prediction.description),
            const SizedBox(height: 8),
            ExpansionTile(
              title: const Text('Risk Factors'),
              children: prediction.riskFactors.map((factor) => 
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: Row(
                    children: [
                      const Icon(Icons.warning, size: 16, color: Colors.orange),
                      const SizedBox(width: 8),
                      Expanded(child: Text(factor)),
                    ],
                  ),
                ),
              ).toList(),
            ),
            ExpansionTile(
              title: const Text('Recommendations'),
              children: prediction.recommendations.map((recommendation) => 
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: Row(
                    children: [
                      const Icon(Icons.lightbulb, size: 16, color: Colors.blue),
                      const SizedBox(width: 8),
                      Expanded(child: Text(recommendation)),
                    ],
                  ),
                ),
              ).toList(),
            ),
            const SizedBox(height: 8),
            Text(
              'Model: ${prediction.modelVersion} | Updated: ${_formatDate(prediction.lastUpdated)}',
              style: const TextStyle(fontSize: 10, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  void _showSettings() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('AI Prediction Settings'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('Clear Cache'),
              subtitle: const Text('Clear prediction cache'),
              onTap: () {
                AIPredictionService.clearCache();
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Cache cleared')),
                );
              },
            ),
            ListTile(
              title: const Text('Model Information'),
              subtitle: const Text('View detailed model info'),
              onTap: () {
                Navigator.pop(context);
                _showModelInfo();
              },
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

  void _showModelInfo() {
    if (_modelStatus == null) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(_modelStatus!.modelName),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Version: ${_modelStatus!.version}'),
              Text('Accuracy: ${(_modelStatus!.accuracy * 100).toStringAsFixed(1)}%'),
              Text('Status: ${_modelStatus!.status}'),
              Text('Last Trained: ${_formatDate(_modelStatus!.lastTrained)}'),
              const SizedBox(height: 16),
              const Text('Features:', style: TextStyle(fontWeight: FontWeight.bold)),
              ..._modelStatus!.features.map((feature) => Text('• $feature')),
              const SizedBox(height: 16),
              const Text('Performance:', style: TextStyle(fontWeight: FontWeight.bold)),
              Text('Precision: ${(_modelStatus!.performance.precision * 100).toStringAsFixed(1)}%'),
              Text('Recall: ${(_modelStatus!.performance.recall * 100).toStringAsFixed(1)}%'),
              Text('F1 Score: ${(_modelStatus!.performance.f1Score * 100).toStringAsFixed(1)}%'),
              Text('AUC: ${(_modelStatus!.performance.auc * 100).toStringAsFixed(1)}%'),
            ],
          ),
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

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }
}
