import 'package:cloud_firestore/cloud_firestore.dart';

enum AlertType {
  lowMood,
  highStress,
  poorSleep,
  financialWorry,
  decliningHealth,
  patternDetected,
}

enum AlertSeverity {
  low,
  medium,
  high,
  critical,
}

class Alert {
  final String? id;
  final String userId;
  final AlertType type;
  final AlertSeverity severity;
  final String title;
  final String message;
  final String recommendation;
  final DateTime detectedAt;
  final DateTime? acknowledgedAt;
  final bool isActive;
  final Map<String, dynamic>? metadata; // Datos adicionales del patrón detectado

  Alert({
    this.id,
    required this.userId,
    required this.type,
    required this.severity,
    required this.title,
    required this.message,
    required this.recommendation,
    required this.detectedAt,
    this.acknowledgedAt,
    this.isActive = true,
    this.metadata,
  });

  factory Alert.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Alert(
      id: doc.id,
      userId: data['user_id'] ?? '',
      type: _parseAlertType(data['type'] ?? ''),
      severity: _parseSeverity(data['severity'] ?? 'medium'),
      title: data['title'] ?? '',
      message: data['message'] ?? '',
      recommendation: data['recommendation'] ?? '',
      detectedAt: (data['detected_at'] as Timestamp?)?.toDate() ?? DateTime.now(),
      acknowledgedAt: (data['acknowledged_at'] as Timestamp?)?.toDate(),
      isActive: data['is_active'] ?? true,
      metadata: data['metadata'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'user_id': userId,
      'type': _alertTypeToString(type),
      'severity': _severityToString(severity),
      'title': title,
      'message': message,
      'recommendation': recommendation,
      'detected_at': Timestamp.fromDate(detectedAt),
      'acknowledged_at': acknowledgedAt != null ? Timestamp.fromDate(acknowledgedAt!) : null,
      'is_active': isActive,
      'metadata': metadata,
    };
  }

  Alert copyWith({
    String? id,
    String? userId,
    AlertType? type,
    AlertSeverity? severity,
    String? title,
    String? message,
    String? recommendation,
    DateTime? detectedAt,
    DateTime? acknowledgedAt,
    bool? isActive,
    Map<String, dynamic>? metadata,
  }) {
    return Alert(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      type: type ?? this.type,
      severity: severity ?? this.severity,
      title: title ?? this.title,
      message: message ?? this.message,
      recommendation: recommendation ?? this.recommendation,
      detectedAt: detectedAt ?? this.detectedAt,
      acknowledgedAt: acknowledgedAt ?? this.acknowledgedAt,
      isActive: isActive ?? this.isActive,
      metadata: metadata ?? this.metadata,
    );
  }

  static AlertType _parseAlertType(String type) {
    switch (type) {
      case 'low_mood':
        return AlertType.lowMood;
      case 'high_stress':
        return AlertType.highStress;
      case 'poor_sleep':
        return AlertType.poorSleep;
      case 'financial_worry':
        return AlertType.financialWorry;
      case 'declining_health':
        return AlertType.decliningHealth;
      case 'pattern_detected':
        return AlertType.patternDetected;
      default:
        return AlertType.patternDetected;
    }
  }

  static String _alertTypeToString(AlertType type) {
    switch (type) {
      case AlertType.lowMood:
        return 'low_mood';
      case AlertType.highStress:
        return 'high_stress';
      case AlertType.poorSleep:
        return 'poor_sleep';
      case AlertType.financialWorry:
        return 'financial_worry';
      case AlertType.decliningHealth:
        return 'declining_health';
      case AlertType.patternDetected:
        return 'pattern_detected';
    }
  }

  static AlertSeverity _parseSeverity(String severity) {
    switch (severity) {
      case 'low':
        return AlertSeverity.low;
      case 'medium':
        return AlertSeverity.medium;
      case 'high':
        return AlertSeverity.high;
      case 'critical':
        return AlertSeverity.critical;
      default:
        return AlertSeverity.medium;
    }
  }

  static String _severityToString(AlertSeverity severity) {
    switch (severity) {
      case AlertSeverity.low:
        return 'low';
      case AlertSeverity.medium:
        return 'medium';
      case AlertSeverity.high:
        return 'high';
      case AlertSeverity.critical:
        return 'critical';
    }
  }
}
