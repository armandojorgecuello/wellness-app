import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/correlation_data_entity.dart';
import '../../domain/entities/emotion_entry_entity.dart';
import '../../domain/entities/health_entry_entity.dart';
import '../../domain/entities/stress_entry_entity.dart';
import '../../domain/entities/finance_entry_entity.dart';
import '../../utils/statistics_utils.dart';
import 'repositories_provider.dart';

part 'correlation_provider.g.dart';

@riverpod
class CorrelationNotifier extends _$CorrelationNotifier {
  @override
  CorrelationAnalysisState build() {
    return const CorrelationAnalysisState();
  }

  Future<void> calculateCorrelations(String userId, {int days = 30}) async {
    state = state.copyWith(isLoading: true, errorMessage: null, periodDays: days);

    try {
      final repository = ref.read(dataRepositoryProvider);
      final userData = await repository.getAllUserData(userId, days: days);

      final alignedData = _alignDataByDate(userData);

      if (alignedData.isEmpty) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: 'No hay suficientes datos para calcular correlaciones',
        );
        return;
      }

      final correlations = _calculateAllCorrelations(alignedData);
      final matrix = _buildCorrelationMatrix(correlations);

      state = state.copyWith(
        isLoading: false,
        correlations: correlations,
        correlationMatrix: matrix,
        matrixLabels: ['Ánimo', 'Sueño', 'Ejercicio', 'Estrés', 'Gastos'],
        lastCalculated: DateTime.now(),
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Error calculando correlaciones: $e',
      );
    }
  }

  Map<DateTime, Map<String, double>> _alignDataByDate(
      Map<String, dynamic> userData) {
    final alignedData = <DateTime, Map<String, double>>{};

    // Process emotion entries
    final emotions = userData['emotions'] as List<dynamic>? ?? [];
    for (final entry in emotions) {
      if (entry is EmotionEntryEntity) {
        final dateKey = DateTime(entry.date.year, entry.date.month, entry.date.day);
        alignedData.putIfAbsent(dateKey, () => {});
        alignedData[dateKey]!['moodLevel'] = entry.moodLevel;
      } else if (entry is Map) {
        DateTime? date;
        if (entry['date'] is Timestamp) {
          date = (entry['date'] as Timestamp).toDate();
        } else if (entry['date'] is DateTime) {
          date = entry['date'] as DateTime;
        }
        if (date != null) {
          final dateKey = DateTime(date.year, date.month, date.day);
          alignedData.putIfAbsent(dateKey, () => {});
          alignedData[dateKey]!['moodLevel'] =
              (entry['moodLevel'] as num?)?.toDouble() ?? 0;
        }
      }
    }

    // Process health entries
    final health = userData['health'] as List<dynamic>? ?? [];
    for (final entry in health) {
      if (entry is HealthEntryEntity) {
        final dateKey = DateTime(entry.date.year, entry.date.month, entry.date.day);
        alignedData.putIfAbsent(dateKey, () => {});
        alignedData[dateKey]!['sleepHours'] = entry.sleepHours;
        alignedData[dateKey]!['exerciseMinutes'] = entry.exerciseMinutes.toDouble();
      } else if (entry is Map) {
        DateTime? date;
        if (entry['date'] is Timestamp) {
          date = (entry['date'] as Timestamp).toDate();
        } else if (entry['date'] is DateTime) {
          date = entry['date'] as DateTime;
        }
        if (date != null) {
          final dateKey = DateTime(date.year, date.month, date.day);
          alignedData.putIfAbsent(dateKey, () => {});
          alignedData[dateKey]!['sleepHours'] =
              (entry['sleepHours'] as num?)?.toDouble() ?? 0;
          alignedData[dateKey]!['exerciseMinutes'] =
              (entry['exerciseMinutes'] as num?)?.toDouble() ?? 0;
        }
      }
    }

    // Process stress entries
    final stress = userData['stress'] as List<dynamic>? ?? [];
    for (final entry in stress) {
      if (entry is StressEntryEntity) {
        final dateKey = DateTime(entry.date.year, entry.date.month, entry.date.day);
        alignedData.putIfAbsent(dateKey, () => {});
        alignedData[dateKey]!['stressLevel'] = entry.level;
      } else if (entry is Map) {
        DateTime? date;
        if (entry['date'] is Timestamp) {
          date = (entry['date'] as Timestamp).toDate();
        } else if (entry['date'] is DateTime) {
          date = entry['date'] as DateTime;
        }
        if (date != null) {
          final dateKey = DateTime(date.year, date.month, date.day);
          alignedData.putIfAbsent(dateKey, () => {});
          alignedData[dateKey]!['stressLevel'] =
              (entry['level'] as num?)?.toDouble() ?? 0;
        }
      }
    }

    // Process finance entries
    final finances = userData['finances'] as List<dynamic>? ?? [];
    for (final entry in finances) {
      if (entry is FinanceEntryEntity) {
        final dateKey = DateTime(entry.date.year, entry.date.month, entry.date.day);
        alignedData.putIfAbsent(dateKey, () => {});
        alignedData[dateKey]!['totalSpent'] = entry.totalSpent;
      } else if (entry is Map) {
        DateTime? date;
        if (entry['date'] is Timestamp) {
          date = (entry['date'] as Timestamp).toDate();
        } else if (entry['date'] is DateTime) {
          date = entry['date'] as DateTime;
        }
        if (date != null) {
          final dateKey = DateTime(date.year, date.month, date.day);
          alignedData.putIfAbsent(dateKey, () => {});
          alignedData[dateKey]!['totalSpent'] =
              (entry['totalSpent'] as num?)?.toDouble() ?? 0;
        }
      }
    }

    return alignedData;
  }

  List<CorrelationDataEntity> _calculateAllCorrelations(
      Map<DateTime, Map<String, double>> alignedData) {
    const metrics = CorrelationMetric.availableMetrics;
    final correlations = <CorrelationDataEntity>[];

    for (int i = 0; i < metrics.length; i++) {
      for (int j = i + 1; j < metrics.length; j++) {
        final metricX = metrics[i];
        final metricY = metrics[j];

        final correlation = _calculateCorrelation(
          alignedData,
          metricX,
          metricY,
        );

        if (correlation != null) {
          correlations.add(correlation);
        }
      }
    }

    return correlations;
  }

  CorrelationDataEntity? _calculateCorrelation(
    Map<DateTime, Map<String, double>> alignedData,
    CorrelationMetric metricX,
    CorrelationMetric metricY,
  ) {
    final dataPoints = <CorrelationDataPoint>[];
    final xValues = <double>[];
    final yValues = <double>[];

    for (final entry in alignedData.entries) {
      final x = entry.value[metricX.id];
      final y = entry.value[metricY.id];

      if (x != null && y != null) {
        dataPoints.add(CorrelationDataPoint(
          date: entry.key,
          valueX: x,
          valueY: y,
        ));
        xValues.add(x);
        yValues.add(y);
      }
    }

    if (dataPoints.length < 3) return null;

    final coefficient = StatisticsUtils.pearsonCorrelation(xValues, yValues);
    final strength = StatisticsUtils.getCorrelationStrength(coefficient);
    final direction = StatisticsUtils.getCorrelationDirection(coefficient);

    return CorrelationDataEntity(
      metricX: metricX.id,
      metricY: metricY.id,
      labelX: metricX.labelEs,
      labelY: metricY.labelEs,
      coefficient: coefficient,
      strength: strength,
      direction: direction,
      dataPoints: dataPoints..sort((a, b) => a.date.compareTo(b.date)),
      sampleSize: dataPoints.length,
      calculatedAt: DateTime.now(),
    );
  }

  List<List<double>> _buildCorrelationMatrix(
      List<CorrelationDataEntity> correlations) {
    const metrics = CorrelationMetric.availableMetrics;
    final size = metrics.length;
    final matrix = List.generate(size, (_) => List.filled(size, 0.0));

    // Diagonal is always 1 (perfect correlation with itself)
    for (int i = 0; i < size; i++) {
      matrix[i][i] = 1.0;
    }

    for (final correlation in correlations) {
      final indexX = metrics.indexWhere((m) => m.id == correlation.metricX);
      final indexY = metrics.indexWhere((m) => m.id == correlation.metricY);

      if (indexX >= 0 && indexY >= 0) {
        matrix[indexX][indexY] = correlation.coefficient;
        matrix[indexY][indexX] = correlation.coefficient;
      }
    }

    return matrix;
  }

  CorrelationDataEntity? getCorrelation(String metricX, String metricY) {
    return state.correlations.cast<CorrelationDataEntity?>().firstWhere(
          (c) =>
              (c!.metricX == metricX && c.metricY == metricY) ||
              (c.metricX == metricY && c.metricY == metricX),
          orElse: () => null,
        );
  }
}
