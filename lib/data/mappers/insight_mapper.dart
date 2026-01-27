import '../../domain/entities/insight_entity.dart';
import '../../models/insight.dart';

class InsightMapper {
  static InsightEntity toEntity(Insight model) {
    return InsightEntity(
      id: model.id,
      timestamp: model.timestamp,
      correlations: model.correlations
          .map((c) => CorrelationEntity(
                type: c.type,
                description: c.description,
                strength: c.strength,
                impact: c.impact,
                dataSupport: c.dataSupport,
                coefficient: c.coefficient,
                metricX: c.metricX,
                metricY: c.metricY,
              ))
          .toList(),
      patterns: model.patterns,
      recommendations: model.recommendations
          .map((r) => RecommendationEntity(
                area: r.area,
                action: r.action,
                reason: r.reason,
                priority: r.priority,
              ))
          .toList(),
      mainInsight: model.mainInsight,
    );
  }
  
  static Insight toModel(InsightEntity entity) {
    return Insight(
      id: entity.id,
      timestamp: entity.timestamp,
      correlations: entity.correlations
          .map((c) => Correlation(
                type: c.type,
                description: c.description,
                strength: c.strength,
                impact: c.impact,
                dataSupport: c.dataSupport,
                coefficient: c.coefficient,
                metricX: c.metricX,
                metricY: c.metricY,
              ))
          .toList(),
      patterns: entity.patterns,
      recommendations: entity.recommendations
          .map((r) => Recommendation(
                area: r.area,
                action: r.action,
                reason: r.reason,
                priority: r.priority,
              ))
          .toList(),
      mainInsight: entity.mainInsight,
    );
  }
}
