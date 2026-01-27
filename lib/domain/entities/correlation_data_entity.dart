import '../../utils/statistics_utils.dart';

/// Represents a calculated correlation between two wellness metrics
class CorrelationDataEntity {
  final String metricX;
  final String metricY;
  final String labelX;
  final String labelY;
  final double coefficient;
  final CorrelationStrength strength;
  final CorrelationDirection direction;
  final List<CorrelationDataPoint> dataPoints;
  final int sampleSize;
  final DateTime calculatedAt;

  const CorrelationDataEntity({
    required this.metricX,
    required this.metricY,
    required this.labelX,
    required this.labelY,
    required this.coefficient,
    required this.strength,
    required this.direction,
    required this.dataPoints,
    required this.sampleSize,
    required this.calculatedAt,
  });

  /// Returns a description of the correlation in Spanish
  String get descriptionEs {
    if (direction == CorrelationDirection.none) {
      return 'No se encontró correlación significativa entre $labelX y $labelY.';
    }

    final directionText =
        direction == CorrelationDirection.positive ? 'aumenta' : 'disminuye';
    final strengthText = strength.label.toLowerCase();

    return 'Existe una correlación $strengthText: cuando $labelX aumenta, $labelY tiende a $directionText.';
  }

  /// Returns a description of the correlation in English
  String get descriptionEn {
    if (direction == CorrelationDirection.none) {
      return 'No significant correlation found between $labelX and $labelY.';
    }

    final directionText =
        direction == CorrelationDirection.positive ? 'increase' : 'decrease';
    final strengthText = strength.labelEn.toLowerCase();

    return 'There is a $strengthText correlation: when $labelX increases, $labelY tends to $directionText.';
  }

  /// Returns true if the correlation is statistically meaningful
  bool get isSignificant => coefficient.abs() >= 0.3 && sampleSize >= 7;
}

/// Represents a single data point for correlation visualization
class CorrelationDataPoint {
  final DateTime date;
  final double valueX;
  final double valueY;

  const CorrelationDataPoint({
    required this.date,
    required this.valueX,
    required this.valueY,
  });
}

/// Represents the complete correlation analysis state
class CorrelationAnalysisState {
  final bool isLoading;
  final List<CorrelationDataEntity> correlations;
  final List<List<double>> correlationMatrix;
  final List<String> matrixLabels;
  final String? errorMessage;
  final DateTime? lastCalculated;
  final int periodDays;

  const CorrelationAnalysisState({
    this.isLoading = false,
    this.correlations = const [],
    this.correlationMatrix = const [],
    this.matrixLabels = const [],
    this.errorMessage,
    this.lastCalculated,
    this.periodDays = 30,
  });

  CorrelationAnalysisState copyWith({
    bool? isLoading,
    List<CorrelationDataEntity>? correlations,
    List<List<double>>? correlationMatrix,
    List<String>? matrixLabels,
    String? errorMessage,
    DateTime? lastCalculated,
    int? periodDays,
  }) {
    return CorrelationAnalysisState(
      isLoading: isLoading ?? this.isLoading,
      correlations: correlations ?? this.correlations,
      correlationMatrix: correlationMatrix ?? this.correlationMatrix,
      matrixLabels: matrixLabels ?? this.matrixLabels,
      errorMessage: errorMessage,
      lastCalculated: lastCalculated ?? this.lastCalculated,
      periodDays: periodDays ?? this.periodDays,
    );
  }

  /// Returns only correlations that are statistically significant
  List<CorrelationDataEntity> get significantCorrelations =>
      correlations.where((c) => c.isSignificant).toList()
        ..sort((a, b) => b.coefficient.abs().compareTo(a.coefficient.abs()));

  /// Returns the strongest correlation
  CorrelationDataEntity? get strongestCorrelation =>
      significantCorrelations.isNotEmpty ? significantCorrelations.first : null;
}

/// Metric definitions for correlation analysis
class CorrelationMetric {
  final String id;
  final String labelEs;
  final String labelEn;
  final String area;

  const CorrelationMetric({
    required this.id,
    required this.labelEs,
    required this.labelEn,
    required this.area,
  });

  static const List<CorrelationMetric> availableMetrics = [
    CorrelationMetric(
      id: 'moodLevel',
      labelEs: 'Ánimo',
      labelEn: 'Mood',
      area: 'emotion',
    ),
    CorrelationMetric(
      id: 'sleepHours',
      labelEs: 'Sueño',
      labelEn: 'Sleep',
      area: 'health',
    ),
    CorrelationMetric(
      id: 'exerciseMinutes',
      labelEs: 'Ejercicio',
      labelEn: 'Exercise',
      area: 'health',
    ),
    CorrelationMetric(
      id: 'stressLevel',
      labelEs: 'Estrés',
      labelEn: 'Stress',
      area: 'stress',
    ),
    CorrelationMetric(
      id: 'totalSpent',
      labelEs: 'Gastos',
      labelEn: 'Spending',
      area: 'finance',
    ),
  ];

  static CorrelationMetric? getById(String id) {
    try {
      return availableMetrics.firstWhere((m) => m.id == id);
    } catch (_) {
      return null;
    }
  }
}
