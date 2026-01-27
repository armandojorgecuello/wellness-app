import 'dart:math' as math;

class StatisticsUtils {
  /// Calculates the mean (average) of a list of values
  static double mean(List<double> values) {
    if (values.isEmpty) return 0;
    return values.reduce((a, b) => a + b) / values.length;
  }

  /// Calculates the standard deviation of a list of values
  static double standardDeviation(List<double> values) {
    if (values.length < 2) return 0;
    final avg = mean(values);
    final squaredDiffs = values.map((v) => math.pow(v - avg, 2));
    return math.sqrt(squaredDiffs.reduce((a, b) => a + b) / (values.length - 1));
  }

  /// Calculates the covariance between two variables
  static double covariance(List<double> x, List<double> y) {
    if (x.length != y.length || x.length < 2) return 0;
    final meanX = mean(x);
    final meanY = mean(y);
    double sum = 0;
    for (int i = 0; i < x.length; i++) {
      sum += (x[i] - meanX) * (y[i] - meanY);
    }
    return sum / (x.length - 1);
  }

  /// Calculates the Pearson correlation coefficient between two variables
  /// Returns a value between -1 and 1
  static double pearsonCorrelation(List<double> x, List<double> y) {
    if (x.length != y.length || x.length < 2) return 0;

    final stdX = standardDeviation(x);
    final stdY = standardDeviation(y);

    if (stdX == 0 || stdY == 0) return 0;

    return covariance(x, y) / (stdX * stdY);
  }

  /// Determines the strength of a correlation based on its coefficient
  static CorrelationStrength getCorrelationStrength(double coefficient) {
    final absCoeff = coefficient.abs();
    if (absCoeff >= 0.7) return CorrelationStrength.strong;
    if (absCoeff >= 0.4) return CorrelationStrength.moderate;
    return CorrelationStrength.weak;
  }

  /// Determines the direction of a correlation
  static CorrelationDirection getCorrelationDirection(double coefficient) {
    if (coefficient > 0.1) return CorrelationDirection.positive;
    if (coefficient < -0.1) return CorrelationDirection.negative;
    return CorrelationDirection.none;
  }

  /// Normalizes values to range 0-1
  static List<double> normalize(List<double> values) {
    if (values.isEmpty) return [];
    final minVal = values.reduce(math.min);
    final maxVal = values.reduce(math.max);
    if (maxVal == minVal) return values.map((_) => 0.5).toList();
    return values.map((v) => (v - minVal) / (maxVal - minVal)).toList();
  }

  /// Calculates simple linear regression coefficients (slope and intercept)
  static ({double slope, double intercept}) linearRegression(
    List<double> x,
    List<double> y,
  ) {
    if (x.length != y.length || x.length < 2) {
      return (slope: 0, intercept: 0);
    }

    final meanX = mean(x);
    final meanY = mean(y);

    double numerator = 0;
    double denominator = 0;

    for (int i = 0; i < x.length; i++) {
      numerator += (x[i] - meanX) * (y[i] - meanY);
      denominator += math.pow(x[i] - meanX, 2);
    }

    if (denominator == 0) return (slope: 0, intercept: meanY);

    final slope = numerator / denominator;
    final intercept = meanY - slope * meanX;

    return (slope: slope, intercept: intercept);
  }

  /// Calculates trend line points for visualization
  static List<({double x, double y})> getTrendLinePoints(
    List<double> xValues,
    List<double> yValues,
  ) {
    if (xValues.isEmpty) return [];

    final regression = linearRegression(xValues, yValues);
    final minX = xValues.reduce(math.min);
    final maxX = xValues.reduce(math.max);

    return [
      (x: minX, y: regression.slope * minX + regression.intercept),
      (x: maxX, y: regression.slope * maxX + regression.intercept),
    ];
  }
}

enum CorrelationStrength {
  weak,
  moderate,
  strong;

  String get label {
    switch (this) {
      case CorrelationStrength.weak:
        return 'Débil';
      case CorrelationStrength.moderate:
        return 'Moderada';
      case CorrelationStrength.strong:
        return 'Fuerte';
    }
  }

  String get labelEn {
    switch (this) {
      case CorrelationStrength.weak:
        return 'Weak';
      case CorrelationStrength.moderate:
        return 'Moderate';
      case CorrelationStrength.strong:
        return 'Strong';
    }
  }
}

enum CorrelationDirection {
  positive,
  negative,
  none;

  String get label {
    switch (this) {
      case CorrelationDirection.positive:
        return 'Positiva';
      case CorrelationDirection.negative:
        return 'Negativa';
      case CorrelationDirection.none:
        return 'Sin correlación';
    }
  }

  String get labelEn {
    switch (this) {
      case CorrelationDirection.positive:
        return 'Positive';
      case CorrelationDirection.negative:
        return 'Negative';
      case CorrelationDirection.none:
        return 'No correlation';
    }
  }
}
