class DisasterAlert {
  final String alertId;
  final double latitude;
  final double longitude;
  final double radiusMeters;
  final RiskLevel levelOfRisk;
  final String? message;
  final int receivedAtMillis;
  final Authority senderAuthority;
  final Authority targetAuthority;

  DisasterAlert({
    required this.alertId,
    required this.latitude,
    required this.longitude,
    required this.radiusMeters,
    required this.levelOfRisk,
    this.message,
    required this.receivedAtMillis,
    this.senderAuthority = Authority.user,
    this.targetAuthority = Authority.all,
  });

  Map<String, dynamic> toJson() {
    return {
      'alertId': alertId,
      'latitude': latitude,
      'longitude': longitude,
      'radiusMeters': radiusMeters,
      'levelOfRisk': levelOfRisk.name,
      'message': message,
      'receivedAtMillis': receivedAtMillis,
      'senderAuthority': senderAuthority.name,
      'targetAuthority': targetAuthority.name,
    };
  }

  factory DisasterAlert.fromJson(Map<String, dynamic> json) {
    return DisasterAlert(
      alertId: json['alertId'] ?? '',
      latitude: (json['latitude'] ?? 0.0).toDouble(),
      longitude: (json['longitude'] ?? 0.0).toDouble(),
      radiusMeters: (json['radiusMeters'] ?? 0.0).toDouble(),
      levelOfRisk: RiskLevel.values.firstWhere(
        (e) => e.name == json['levelOfRisk'],
        orElse: () => RiskLevel.low,
      ),
      message: json['message'],
      receivedAtMillis: json['receivedAtMillis'] ?? DateTime.now().millisecondsSinceEpoch,
      senderAuthority: Authority.values.firstWhere(
        (e) => e.name == json['senderAuthority'],
        orElse: () => Authority.user,
      ),
      targetAuthority: Authority.values.firstWhere(
        (e) => e.name == json['targetAuthority'],
        orElse: () => Authority.all,
      ),
    );
  }

  DisasterAlert copyWith({
    String? alertId,
    double? latitude,
    double? longitude,
    double? radiusMeters,
    RiskLevel? levelOfRisk,
    String? message,
    int? receivedAtMillis,
    Authority? senderAuthority,
    Authority? targetAuthority,
  }) {
    return DisasterAlert(
      alertId: alertId ?? this.alertId,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      radiusMeters: radiusMeters ?? this.radiusMeters,
      levelOfRisk: levelOfRisk ?? this.levelOfRisk,
      message: message ?? this.message,
      receivedAtMillis: receivedAtMillis ?? this.receivedAtMillis,
      senderAuthority: senderAuthority ?? this.senderAuthority,
      targetAuthority: targetAuthority ?? this.targetAuthority,
    );
  }
}

enum RiskLevel { low, medium, high, critical }

enum Authority { user, admin, all }

class RiskColor {
  static const Map<RiskLevel, int> _colors = {
    RiskLevel.low: 0xFF4CAF50,      // Green
    RiskLevel.medium: 0xFFFF9800,   // Orange
    RiskLevel.high: 0xFFFF5722,    // Red-Orange
    RiskLevel.critical: 0xFFF44336, // Red
  };

  static const Map<RiskLevel, int> _strokeColors = {
    RiskLevel.low: 0xFF2E7D32,     // Dark Green
    RiskLevel.medium: 0xFFE65100,  // Dark Orange
    RiskLevel.high: 0xFFD84315,    // Dark Red-Orange
    RiskLevel.critical: 0xFFC62828, // Dark Red
  };

  static int getColor(RiskLevel level) => _colors[level] ?? 0xFF4CAF50;
  static int getStrokeColor(RiskLevel level) => _strokeColors[level] ?? 0xFF2E7D32;
}
