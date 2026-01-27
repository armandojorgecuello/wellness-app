import 'package:cloud_firestore/cloud_firestore.dart';

class Correlation {
  final String type;
  final String description;
  final String strength;
  final String impact;
  final String dataSupport;
  final double? coefficient;
  final String? metricX;
  final String? metricY;

  Correlation({
    required this.type,
    required this.description,
    required this.strength,
    required this.impact,
    required this.dataSupport,
    this.coefficient,
    this.metricX,
    this.metricY,
  });

  factory Correlation.fromMap(Map<String, dynamic> map) {
    return Correlation(
      type: map['tipo'] ?? '',
      description: map['descripcion'] ?? '',
      strength: map['fuerza'] ?? 'media',
      impact: map['impacto'] ?? '',
      dataSupport: map['datos_soporte'] ?? '',
      coefficient: (map['coeficiente'] as num?)?.toDouble(),
      metricX: map['metrica_x'] as String?,
      metricY: map['metrica_y'] as String?,
    );
  }
}

class Recommendation {
  final String area;
  final String action;
  final String reason;
  final String priority;
  
  Recommendation({
    required this.area,
    required this.action,
    required this.reason,
    required this.priority,
  });
  
  factory Recommendation.fromMap(Map<String, dynamic> map) {
    return Recommendation(
      area: map['area'] ?? '',
      action: map['accion'] ?? '',
      reason: map['razon'] ?? '',
      priority: map['prioridad'] ?? 'media',
    );
  }
}

class Insight {
  final String? id;
  final DateTime timestamp;
  final List<Correlation> correlations;
  final List<String> patterns;
  final List<Recommendation> recommendations;
  final String mainInsight;
  
  Insight({
    this.id,
    required this.timestamp,
    required this.correlations,
    required this.patterns,
    required this.recommendations,
    required this.mainInsight,
  });
  
  factory Insight.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    Map insightData = data['data'] ?? {};
    
    return Insight(
      id: doc.id,
      timestamp: (data['timestamp'] as Timestamp).toDate(),
      correlations: (insightData['correlaciones_principales'] as List<dynamic>?)
          ?.map((c) => Correlation.fromMap(c as Map<String, dynamic>))
          .toList() ?? [],
      patterns: List<String>.from(insightData['patrones_identificados'] ?? []),
      recommendations: (insightData['recomendaciones'] as List<dynamic>?)
          ?.map((r) => Recommendation.fromMap(r as Map<String, dynamic>))
          .toList() ?? [],
      mainInsight: insightData['insight_principal'] ?? '',
    );
  }
}
