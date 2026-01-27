import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../models/alert.dart';
import '../../models/emotion_entry.dart';
import '../../models/health_entry.dart';
import '../../models/finance_entry.dart';
import '../../models/stress_entry.dart';
import '../../services/firestore_service.dart';
import '../../services/predictive_analysis_service.dart';

part 'alerts_provider.g.dart';

@riverpod
Stream<List<Alert>> alerts(Ref ref, String userId) {
  final firestoreService = FirestoreService();
  return firestoreService.getAlertsStream(userId, activeOnly: true);
}

@riverpod
class AlertsNotifier extends _$AlertsNotifier {
  @override
  AlertsState build() {
    return const AlertsState();
  }

  Future<void> analyzeAndGenerateAlerts(String userId) async {
    state = state.copyWith(isAnalyzing: true, errorMessage: null);

    try {
      final firestoreService = FirestoreService();
      final analysisService = PredictiveAnalysisService();

      // Obtener datos usando streams y convertir a listas
      final emotionsFuture = firestoreService
          .getEmotionEntriesStream(userId, days: 30)
          .first;
      final healthFuture = firestoreService
          .getHealthEntriesStream(userId, days: 30)
          .first;
      final financesFuture = firestoreService
          .getFinanceEntriesStream(userId, days: 30)
          .first;
      final stressFuture = firestoreService
          .getStressEntriesStream(userId, days: 30)
          .first;

      final results = await Future.wait([
        emotionsFuture,
        healthFuture,
        financesFuture,
        stressFuture,
      ]);

      final emotions = results[0] as List<EmotionEntry>;
      final health = results[1] as List<HealthEntry>;
      final finances = results[2] as List<FinanceEntry>;
      final stress = results[3] as List<StressEntry>;

      // Analizar y generar alertas
      final newAlerts = await analysisService.analyzeAndGenerateAlerts(
        userId: userId,
        emotions: emotions,
        health: health,
        finances: finances,
        stress: stress,
      );

      // Guardar solo alertas nuevas (evitar duplicados)
      if (newAlerts.isNotEmpty) {
        // Verificar alertas existentes para evitar duplicados
        final existingAlerts = await firestoreService
            .getAlertsStream(userId, activeOnly: true, limit: 100)
            .first;

        final alertsToSave = <Alert>[];
        for (final newAlert in newAlerts) {
          // Verificar si ya existe una alerta similar activa
          final exists = existingAlerts.any((existing) =>
              existing.type == newAlert.type &&
              existing.isActive &&
              existing.detectedAt
                  .isAfter(DateTime.now().subtract(const Duration(days: 1))));

          if (!exists) {
            alertsToSave.add(newAlert);
          }
        }

        if (alertsToSave.isNotEmpty) {
          await firestoreService.saveAlerts(userId, alertsToSave);
        }
      }

      state = state.copyWith(
        isAnalyzing: false,
        lastAnalysisDate: DateTime.now(),
      );
    } catch (e) {
      state = state.copyWith(
        isAnalyzing: false,
        errorMessage: 'Error analizando datos: $e',
      );
    }
  }

  Future<void> acknowledgeAlert(String userId, String alertId) async {
    try {
      final firestoreService = FirestoreService();
      await firestoreService.acknowledgeAlert(userId, alertId);
    } catch (e) {
      state = state.copyWith(
        errorMessage: 'Error reconociendo alerta: $e',
      );
    }
  }

  Future<void> deleteAlert(String userId, String alertId) async {
    try {
      final firestoreService = FirestoreService();
      await firestoreService.deleteAlert(userId, alertId);
    } catch (e) {
      state = state.copyWith(
        errorMessage: 'Error eliminando alerta: $e',
      );
    }
  }
}

class AlertsState {
  final bool isAnalyzing;
  final String? errorMessage;
  final DateTime? lastAnalysisDate;

  const AlertsState({
    this.isAnalyzing = false,
    this.errorMessage,
    this.lastAnalysisDate,
  });

  AlertsState copyWith({
    bool? isAnalyzing,
    String? errorMessage,
    DateTime? lastAnalysisDate,
  }) {
    return AlertsState(
      isAnalyzing: isAnalyzing ?? this.isAnalyzing,
      errorMessage: errorMessage ?? this.errorMessage,
      lastAnalysisDate: lastAnalysisDate ?? this.lastAnalysisDate,
    );
  }
}
