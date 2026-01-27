class CorrelationEntity {
  final String type;
  final String description;
  final String strength;
  final String impact;
  final String dataSupport;
  final double? coefficient;
  final String? metricX;
  final String? metricY;

  const CorrelationEntity({
    required this.type,
    required this.description,
    required this.strength,
    required this.impact,
    required this.dataSupport,
    this.coefficient,
    this.metricX,
    this.metricY,
  });
}

class RecommendationEntity {
  final String area;
  final String action;
  final String reason;
  final String priority;
  
  const RecommendationEntity({
    required this.area,
    required this.action,
    required this.reason,
    required this.priority,
  });
}

class InsightEntity {
  final String? id;
  final DateTime timestamp;
  final List<CorrelationEntity> correlations;
  final List<String> patterns;
  final List<RecommendationEntity> recommendations;
  final String mainInsight;
  
  const InsightEntity({
    this.id,
    required this.timestamp,
    required this.correlations,
    required this.patterns,
    required this.recommendations,
    required this.mainInsight,
  });
}
