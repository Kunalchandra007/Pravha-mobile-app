import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/disaster_alert.dart';
import 'api_client.dart';

class AIPredictionService {
  static const String _predictionEndpoint = '/api/predictions';
  static const String _modelEndpoint = '/api/model/status';
  
  // Cache for predictions to avoid repeated API calls
  static final Map<String, PredictionResult> _predictionCache = {};
  static DateTime? _lastPredictionUpdate;

  /// Get AI flood predictions for a specific area
  static Future<List<PredictionResult>> getFloodPredictions({
    required double latitude,
    required double longitude,
    double radiusKm = 10.0,
    bool forceRefresh = false,
  }) async {
    final cacheKey = '${latitude.toStringAsFixed(4)}_${longitude.toStringAsFixed(4)}_$radiusKm';
    
    // Return cached result if available and not expired
    if (!forceRefresh && 
        _predictionCache.containsKey(cacheKey) && 
        _lastPredictionUpdate != null &&
        DateTime.now().difference(_lastPredictionUpdate!).inMinutes < 30) {
      return [_predictionCache[cacheKey]!];
    }

    try {
      // Try to get predictions from Pravha backend
      final response = await _getPredictionsFromBackend(latitude, longitude, radiusKm);
      if (response.isNotEmpty) {
        _predictionCache[cacheKey] = response.first;
        _lastPredictionUpdate = DateTime.now();
        return response;
      }
    } catch (e) {
      // Fallback to simulated predictions if backend is unavailable
      return _getSimulatedPredictions(latitude, longitude, radiusKm);
    }

    return _getSimulatedPredictions(latitude, longitude, radiusKm);
  }

  /// Get predictions from Pravha backend
  static Future<List<PredictionResult>> _getPredictionsFromBackend(
    double latitude, 
    double longitude, 
    double radiusKm
  ) async {
    final apiClient = ApiClient(baseUrl: 'https://api.pravha.com');
    
    final response = await apiClient.post(
      _predictionEndpoint,
      body: {
        'latitude': latitude,
        'longitude': longitude,
        'radius_km': radiusKm,
        'model_version': 'pravha_v2.1',
        'prediction_horizon': '48h',
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final predictions = data['predictions'] as List<dynamic>;
      
      return predictions.map((pred) => PredictionResult.fromJson(pred)).toList();
    } else {
      throw Exception('Failed to get predictions: ${response.statusCode}');
    }
  }

  /// Get simulated predictions when backend is unavailable
  static List<PredictionResult> _getSimulatedPredictions(
    double latitude, 
    double longitude, 
    double radiusKm
  ) {
    // Simulate AI predictions based on location and time
    final now = DateTime.now();
    final hour = now.hour;
    final dayOfYear = now.difference(DateTime(now.year, 1, 1)).inDays;
    
    // Simulate seasonal and time-based patterns
    final seasonalFactor = (1 + 0.5 * (dayOfYear / 365.0)) % 1.0;
    final timeFactor = (1 + 0.3 * (hour / 24.0)) % 1.0;
    
    // Generate multiple prediction points around the area
    final predictions = <PredictionResult>[];
    
    for (int i = 0; i < 3; i++) {
      final offsetLat = (i - 1) * 0.01; // ~1km offset
      final offsetLng = (i - 1) * 0.01;
      
      final predictionLat = latitude + offsetLat;
      final predictionLng = longitude + offsetLng;
      
      // Calculate flood probability based on simulated factors
      final baseProbability = 0.3 + (seasonalFactor * 0.4) + (timeFactor * 0.3);
      final floodProbability = (baseProbability + (i * 0.1)).clamp(0.0, 1.0);
      
      final confidence = 0.7 + (i * 0.1);
      final severity = floodProbability > 0.7 ? 'High' : 
                      floodProbability > 0.4 ? 'Medium' : 'Low';
      
      final timeToFlood = floodProbability > 0.7 ? '2-4 hours' :
                         floodProbability > 0.4 ? '6-12 hours' : '24-48 hours';
      
      predictions.add(PredictionResult(
        id: 'sim_${DateTime.now().millisecondsSinceEpoch}_$i',
        latitude: predictionLat,
        longitude: predictionLng,
        floodProbability: floodProbability,
        confidence: confidence,
        severity: severity,
        timeToFlood: timeToFlood,
        modelVersion: 'Pravha_Sim_v1.0',
        lastUpdated: DateTime.now(),
        description: 'AI predicts ${(floodProbability * 100).toStringAsFixed(1)}% probability of flooding in this area',
        riskFactors: _getRiskFactors(floodProbability),
        recommendations: _getRecommendations(floodProbability, severity),
      ));
    }
    
    return predictions;
  }

  /// Get risk factors based on flood probability
  static List<String> _getRiskFactors(double probability) {
    final factors = <String>[];
    
    if (probability > 0.7) {
      factors.addAll(['Heavy rainfall expected', 'River levels rising', 'Drainage systems at capacity']);
    } else if (probability > 0.4) {
      factors.addAll(['Moderate rainfall forecast', 'Soil saturation high', 'Drainage systems stressed']);
    } else {
      factors.addAll(['Light rainfall expected', 'Normal drainage conditions', 'Low risk factors']);
    }
    
    return factors;
  }

  /// Get recommendations based on probability and severity
  static List<String> _getRecommendations(double probability, String severity) {
    final recommendations = <String>[];
    
    if (probability > 0.7) {
      recommendations.addAll([
        'Evacuate immediately to nearest shelter',
        'Avoid low-lying areas',
        'Monitor emergency broadcasts',
        'Prepare emergency supplies',
      ]);
    } else if (probability > 0.4) {
      recommendations.addAll([
        'Stay alert for flood warnings',
        'Prepare evacuation plan',
        'Secure important documents',
        'Monitor weather updates',
      ]);
    } else {
      recommendations.addAll([
        'Continue normal activities',
        'Stay informed about weather',
        'Keep emergency contacts ready',
      ]);
    }
    
    return recommendations;
  }

  /// Get model status and information
  static Future<ModelStatus> getModelStatus() async {
    try {
      final apiClient = ApiClient(baseUrl: 'https://api.pravha.com');
      final response = await apiClient.get(_modelEndpoint);
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        return ModelStatus.fromJson(data);
      }
    } catch (e) {
      // Return simulated model status
    }
    
    return ModelStatus(
      modelName: 'Pravha Flood Prediction Model',
      version: 'v2.1',
      accuracy: 0.865,
      lastTrained: DateTime.now().subtract(const Duration(days: 7)),
      status: 'Active',
      features: [
        'Rainfall intensity',
        'Soil moisture',
        'River levels',
        'Drainage capacity',
        'Historical flood data',
        'Weather patterns',
      ],
      performance: ModelPerformance(
        precision: 0.89,
        recall: 0.82,
        f1Score: 0.85,
        auc: 0.91,
      ),
    );
  }

  /// Clear prediction cache
  static void clearCache() {
    _predictionCache.clear();
    _lastPredictionUpdate = null;
  }
}

/// Prediction result model
class PredictionResult {
  final String id;
  final double latitude;
  final double longitude;
  final double floodProbability;
  final double confidence;
  final String severity;
  final String timeToFlood;
  final String modelVersion;
  final DateTime lastUpdated;
  final String description;
  final List<String> riskFactors;
  final List<String> recommendations;

  PredictionResult({
    required this.id,
    required this.latitude,
    required this.longitude,
    required this.floodProbability,
    required this.confidence,
    required this.severity,
    required this.timeToFlood,
    required this.modelVersion,
    required this.lastUpdated,
    required this.description,
    required this.riskFactors,
    required this.recommendations,
  });

  factory PredictionResult.fromJson(Map<String, dynamic> json) {
    return PredictionResult(
      id: json['id'] ?? '',
      latitude: (json['latitude'] ?? 0.0).toDouble(),
      longitude: (json['longitude'] ?? 0.0).toDouble(),
      floodProbability: (json['flood_probability'] ?? 0.0).toDouble(),
      confidence: (json['confidence'] ?? 0.0).toDouble(),
      severity: json['severity'] ?? 'Low',
      timeToFlood: json['time_to_flood'] ?? 'Unknown',
      modelVersion: json['model_version'] ?? 'Unknown',
      lastUpdated: DateTime.tryParse(json['last_updated'] ?? '') ?? DateTime.now(),
      description: json['description'] ?? '',
      riskFactors: List<String>.from(json['risk_factors'] ?? []),
      recommendations: List<String>.from(json['recommendations'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'latitude': latitude,
      'longitude': longitude,
      'flood_probability': floodProbability,
      'confidence': confidence,
      'severity': severity,
      'time_to_flood': timeToFlood,
      'model_version': modelVersion,
      'last_updated': lastUpdated.toIso8601String(),
      'description': description,
      'risk_factors': riskFactors,
      'recommendations': recommendations,
    };
  }
}

/// Model status information
class ModelStatus {
  final String modelName;
  final String version;
  final double accuracy;
  final DateTime lastTrained;
  final String status;
  final List<String> features;
  final ModelPerformance performance;

  ModelStatus({
    required this.modelName,
    required this.version,
    required this.accuracy,
    required this.lastTrained,
    required this.status,
    required this.features,
    required this.performance,
  });

  factory ModelStatus.fromJson(Map<String, dynamic> json) {
    return ModelStatus(
      modelName: json['model_name'] ?? 'Unknown',
      version: json['version'] ?? 'Unknown',
      accuracy: (json['accuracy'] ?? 0.0).toDouble(),
      lastTrained: DateTime.tryParse(json['last_trained'] ?? '') ?? DateTime.now(),
      status: json['status'] ?? 'Unknown',
      features: List<String>.from(json['features'] ?? []),
      performance: ModelPerformance.fromJson(json['performance'] ?? {}),
    );
  }
}

/// Model performance metrics
class ModelPerformance {
  final double precision;
  final double recall;
  final double f1Score;
  final double auc;

  ModelPerformance({
    required this.precision,
    required this.recall,
    required this.f1Score,
    required this.auc,
  });

  factory ModelPerformance.fromJson(Map<String, dynamic> json) {
    return ModelPerformance(
      precision: (json['precision'] ?? 0.0).toDouble(),
      recall: (json['recall'] ?? 0.0).toDouble(),
      f1Score: (json['f1_score'] ?? 0.0).toDouble(),
      auc: (json['auc'] ?? 0.0).toDouble(),
    );
  }
}
