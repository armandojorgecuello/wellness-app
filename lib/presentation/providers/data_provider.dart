import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/emotion_entry_entity.dart';
import '../../domain/entities/health_entry_entity.dart';
import '../../domain/entities/finance_entry_entity.dart';
import '../../domain/entities/stress_entry_entity.dart';
import '../../domain/entities/insight_entity.dart';
import '../../models/emergency_contact.dart';
import 'repositories_provider.dart';
import 'gamification_provider.dart';
import 'smart_reminders_provider.dart';
import '../../services/risk_detection_service.dart';

part 'data_provider.g.dart';

@riverpod
Stream<List<EmotionEntryEntity>> emotionEntries(
  Ref ref,
  String userId,
) {
  final repository = ref.watch(dataRepositoryProvider);
  return repository.getEmotionEntriesStream(userId);
}

@riverpod
Stream<List<HealthEntryEntity>> healthEntries(
  Ref ref,
  String userId,
) {
  final repository = ref.watch(dataRepositoryProvider);
  return repository.getHealthEntriesStream(userId);
}

@riverpod
Stream<List<FinanceEntryEntity>> financeEntries(
  Ref ref,
  String userId,
) {
  final repository = ref.watch(dataRepositoryProvider);
  return repository.getFinanceEntriesStream(userId);
}

@riverpod
Stream<List<StressEntryEntity>> stressEntries(
  Ref ref,
  String userId,
) {
  final repository = ref.watch(dataRepositoryProvider);
  return repository.getStressEntriesStream(userId);
}

@riverpod
Stream<List<InsightEntity>> insights(
  Ref ref,
  String userId,
) {
  final repository = ref.watch(dataRepositoryProvider);
  return repository.getInsightsStream(userId);
}

@riverpod
class DataNotifier extends _$DataNotifier {
  @override
  DataState build() {
    return const DataState();
  }
  
  Future<bool> saveCheckIn({
    required String userId,
    required EmotionEntryEntity emotionEntry,
    required HealthEntryEntity healthEntry,
    required FinanceEntryEntity financeEntry,
    required StressEntryEntity stressEntry,
  }) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    
    try {
      final repository = ref.read(dataRepositoryProvider);
      await Future.wait([
        repository.saveEmotionEntry(userId, emotionEntry),
        repository.saveHealthEntry(userId, healthEntry),
        repository.saveFinanceEntry(userId, financeEntry),
        repository.saveStressEntry(userId, stressEntry),
      ]);
      
      // Otorgar puntos de gamificación por completar el check-in
      try {
        final gamificationNotifier = ref.read(gamificationNotifierProvider.notifier);
        await gamificationNotifier.awardCheckInPoints(userId);
      } catch (e) {
        // No fallar el check-in si la gamificación falla
        // Solo logueamos el error silenciosamente
        print('Error otorgando puntos de gamificación: $e');
      }
      
      // Analizar y programar recordatorios inteligentes contextuales
      try {
        final smartRemindersNotifier = ref.read(smartRemindersNotifierProvider.notifier);
        await smartRemindersNotifier.analyzeAndScheduleContextualReminders();
      } catch (e) {
        // No fallar el check-in si los recordatorios fallan
        // Solo logueamos el error silenciosamente
        print('Error analizando recordatorios inteligentes: $e');
      }
      
      // Detectar factores de riesgo y enviar alerta si es necesario
      try {
        final riskDetectionService = RiskDetectionService();
        await riskDetectionService.analyzeAndAlertIfNeeded(
          userId: userId,
          emotionEntry: emotionEntry,
          stressEntry: stressEntry,
        );
      } catch (e) {
        // No fallar el check-in si la detección de riesgo falla
        // Solo logueamos el error silenciosamente
        print('Error en detección de riesgo: $e');
      }
      
      state = state.copyWith(isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Error guardando check-in: $e',
      );
      return false;
    }
  }
  
  Future<void> generateInsights(String userId) async {
    state = state.copyWith(isLoading: true);
    
    try {
      final dataRepository = ref.read(dataRepositoryProvider);
      final aiRepository = ref.read(aiRepositoryProvider);
      
      final userData = await dataRepository.getAllUserData(userId, days: 30);
      final analysis = await aiRepository.analyzeCorrelations(userData);
      
      if (!analysis.containsKey('error')) {
        await dataRepository.saveInsight(userId, analysis);
      }
      
      state = state.copyWith(isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Error generando insights: $e',
      );
    }
  }
  
  Future<List<String>> getDailyRecommendations(String userId) async {
    try {
      final dataRepository = ref.read(dataRepositoryProvider);
      final aiRepository = ref.read(aiRepositoryProvider);
      
      final userData = await dataRepository.getAllUserData(userId, days: 7);
      return await aiRepository.getDailyRecommendations(userData);
    } catch (e) {
      return [];
    }
  }
  
  Future<bool> hasCheckInToday(String userId) async {
    final repository = ref.read(dataRepositoryProvider);
    return await repository.hasCheckInToday(userId);
  }

  Future<Map<String, dynamic>> getUserDataForAnalysis(String userId) async {
    final repository = ref.read(dataRepositoryProvider);
    return await repository.getAllUserData(userId, days: 30);
  }

  Future<List<EmergencyContact>> getEmergencyContacts(String userId) async {
    final repository = ref.read(dataRepositoryProvider);
    final contactsData = await repository.getEmergencyContacts(userId);
    return contactsData.map((data) => EmergencyContact(
      id: data['id'],
      name: data['name'] ?? '',
      phoneNumber: data['phoneNumber'] ?? '',
      relationship: data['relationship'],
      isPrimary: data['isPrimary'] ?? false,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    )).toList();
  }

  Future<void> addEmergencyContact(String userId, EmergencyContact contact) async {
    final repository = ref.read(dataRepositoryProvider);
    await repository.addEmergencyContact(userId, contact.toMap());
  }

  Future<void> updateEmergencyContact(
    String userId,
    String contactId,
    EmergencyContact contact,
  ) async {
    final repository = ref.read(dataRepositoryProvider);
    await repository.updateEmergencyContact(userId, contactId, contact.toMap());
  }

  Future<void> deleteEmergencyContact(String userId, String contactId) async {
    final repository = ref.read(dataRepositoryProvider);
    await repository.deleteEmergencyContact(userId, contactId);
  }
}

class DataState {
  final bool isLoading;
  final String? errorMessage;
  
  const DataState({
    this.isLoading = false,
    this.errorMessage,
  });
  
  DataState copyWith({
    bool? isLoading,
    String? errorMessage,
  }) {
    return DataState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}
