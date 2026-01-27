import 'dart:async';
import '../../domain/repositories/data_repository.dart';
import '../../domain/entities/emotion_entry_entity.dart';
import '../../domain/entities/health_entry_entity.dart';
import '../../domain/entities/finance_entry_entity.dart';
import '../../domain/entities/stress_entry_entity.dart';
import '../../domain/entities/insight_entity.dart';
import '../../services/firestore_service.dart';
import '../../services/cache_service.dart';
import '../../services/connectivity_service.dart';
import '../mappers/emotion_entry_mapper.dart';
import '../mappers/health_entry_mapper.dart';
import '../mappers/finance_entry_mapper.dart';
import '../mappers/stress_entry_mapper.dart';
import '../mappers/insight_mapper.dart';

class DataRepositoryImpl implements DataRepository {
  final FirestoreService _firestoreService;
  final CacheService _cacheService;
  final ConnectivityService _connectivityService;

  DataRepositoryImpl(
    this._firestoreService,
    this._cacheService,
    this._connectivityService,
  );

  @override
  Future<void> saveEmotionEntry(String userId, EmotionEntryEntity entry) async {
    final model = EmotionEntryMapper.toModel(entry);
    final isOnline = await _connectivityService.checkConnectivity();

    if (isOnline) {
      await _firestoreService.saveEmotionEntry(userId, model);
    } else {
      await _cacheService.addPendingCheckIn(userId, {
        'type': 'emotion',
        'date': entry.date.toIso8601String(),
        'moodLevel': entry.moodLevel,
        'emotions': entry.emotions,
        'notes': entry.notes,
      });
    }
  }

  @override
  Stream<List<EmotionEntryEntity>> getEmotionEntriesStream(String userId, {int days = 30}) {
    return _firestoreService
        .getEmotionEntriesStream(userId, days: days)
        .map((models) {
          final entities = models.map((m) => EmotionEntryMapper.toEntity(m)).toList();
          _cacheEmotions(userId, entities);
          return entities;
        });
  }

  /// Método genérico para cachear entradas
  Future<void> _cacheEntries<T>(
    String userId,
    List<T> entities,
    Map<String, dynamic> Function(T) toMap,
    Future<void> Function(String, List<Map<String, dynamic>>) cacheMethod,
  ) async {
    final data = entities.map((e) => toMap(e)).toList();
    await cacheMethod(userId, data);
  }

  Future<void> _cacheEmotions(String userId, List<EmotionEntryEntity> entities) async {
    await _cacheEntries<EmotionEntryEntity>(
      userId,
      entities,
      (e) => {
        'date': e.date.toIso8601String(),
        'moodLevel': e.moodLevel,
        'emotions': e.emotions,
        'notes': e.notes,
      },
      _cacheService.cacheEmotions,
    );
  }

  Future<List<EmotionEntryEntity>> getCachedEmotions(String userId) async {
    final cached = await _cacheService.getCachedEmotions(userId);
    return cached.map((map) => EmotionEntryEntity(
      date: DateTime.parse(map['date']),
      moodLevel: (map['moodLevel'] as num).toDouble(),
      emotions: List<String>.from(map['emotions'] ?? []),
      notes: map['notes'] ?? '',
    )).toList();
  }

  @override
  Future<void> saveHealthEntry(String userId, HealthEntryEntity entry) async {
    final model = HealthEntryMapper.toModel(entry);
    final isOnline = await _connectivityService.checkConnectivity();

    if (isOnline) {
      await _firestoreService.saveHealthEntry(userId, model);
    } else {
      await _cacheService.addPendingCheckIn(userId, {
        'type': 'health',
        'date': entry.date.toIso8601String(),
        'sleepHours': entry.sleepHours,
        'exerciseMinutes': entry.exerciseMinutes,
        'meals': entry.meals,
      });
    }
  }

  @override
  Stream<List<HealthEntryEntity>> getHealthEntriesStream(String userId, {int days = 30}) {
    return _firestoreService
        .getHealthEntriesStream(userId, days: days)
        .map((models) {
          final entities = models.map((m) => HealthEntryMapper.toEntity(m)).toList();
          _cacheHealth(userId, entities);
          return entities;
        });
  }

  Future<void> _cacheHealth(String userId, List<HealthEntryEntity> entities) async {
    await _cacheEntries<HealthEntryEntity>(
      userId,
      entities,
      (e) => {
        'date': e.date.toIso8601String(),
        'sleepHours': e.sleepHours,
        'exerciseMinutes': e.exerciseMinutes,
        'meals': e.meals,
      },
      _cacheService.cacheHealth,
    );
  }

  Future<List<HealthEntryEntity>> getCachedHealth(String userId) async {
    final cached = await _cacheService.getCachedHealth(userId);
    return cached.map((map) => HealthEntryEntity(
      date: DateTime.parse(map['date']),
      sleepHours: (map['sleepHours'] as num).toDouble(),
      exerciseMinutes: map['exerciseMinutes'] ?? 0,
      meals: List<String>.from(map['meals'] ?? []),
    )).toList();
  }

  @override
  Future<void> saveFinanceEntry(String userId, FinanceEntryEntity entry) async {
    final model = FinanceEntryMapper.toModel(entry);
    final isOnline = await _connectivityService.checkConnectivity();

    if (isOnline) {
      await _firestoreService.saveFinanceEntry(userId, model);
    } else {
      await _cacheService.addPendingCheckIn(userId, {
        'type': 'finance',
        'date': entry.date.toIso8601String(),
        'transactions': entry.transactions.map((t) => {
          'amount': t.amount,
          'category': t.category,
          'emotion': t.emotion,
        }).toList(),
        'hadWorry': entry.hadWorry,
      });
    }
  }

  @override
  Stream<List<FinanceEntryEntity>> getFinanceEntriesStream(String userId, {int days = 30}) {
    return _firestoreService
        .getFinanceEntriesStream(userId, days: days)
        .map((models) {
          final entities = models.map((m) => FinanceEntryMapper.toEntity(m)).toList();
          _cacheFinances(userId, entities);
          return entities;
        });
  }

  Future<void> _cacheFinances(String userId, List<FinanceEntryEntity> entities) async {
    await _cacheEntries<FinanceEntryEntity>(
      userId,
      entities,
      (e) => {
        'date': e.date.toIso8601String(),
        'transactions': e.transactions.map((t) => {
          'amount': t.amount,
          'category': t.category,
          'emotion': t.emotion,
        }).toList(),
        'hadWorry': e.hadWorry,
      },
      _cacheService.cacheFinances,
    );
  }

  Future<List<FinanceEntryEntity>> getCachedFinances(String userId) async {
    final cached = await _cacheService.getCachedFinances(userId);
    return cached.map((map) => FinanceEntryEntity(
      date: DateTime.parse(map['date']),
      transactions: (map['transactions'] as List?)?.map((t) => TransactionEntity(
        amount: (t['amount'] as num).toDouble(),
        category: t['category'] ?? '',
        emotion: t['emotion'],
      )).toList() ?? [],
      hadWorry: map['hadWorry'] ?? false,
    )).toList();
  }

  @override
  Future<void> saveStressEntry(String userId, StressEntryEntity entry) async {
    final model = StressEntryMapper.toModel(entry);
    final isOnline = await _connectivityService.checkConnectivity();

    if (isOnline) {
      await _firestoreService.saveStressEntry(userId, model);
    } else {
      await _cacheService.addPendingCheckIn(userId, {
        'type': 'stress',
        'date': entry.date.toIso8601String(),
        'level': entry.level,
        'triggers': entry.triggers,
      });
    }
  }

  @override
  Stream<List<StressEntryEntity>> getStressEntriesStream(String userId, {int days = 30}) {
    return _firestoreService
        .getStressEntriesStream(userId, days: days)
        .map((models) {
          final entities = models.map((m) => StressEntryMapper.toEntity(m)).toList();
          _cacheStress(userId, entities);
          return entities;
        });
  }

  Future<void> _cacheStress(String userId, List<StressEntryEntity> entities) async {
    await _cacheEntries<StressEntryEntity>(
      userId,
      entities,
      (e) => {
        'date': e.date.toIso8601String(),
        'level': e.level,
        'triggers': e.triggers,
      },
      _cacheService.cacheStress,
    );
  }

  Future<List<StressEntryEntity>> getCachedStress(String userId) async {
    final cached = await _cacheService.getCachedStress(userId);
    return cached.map((map) => StressEntryEntity(
      date: DateTime.parse(map['date']),
      level: (map['level'] as num).toDouble(),
      triggers: List<String>.from(map['triggers'] ?? []),
    )).toList();
  }

  @override
  Future<void> saveInsight(String userId, Map<String, dynamic> insightData) async {
    await _firestoreService.saveInsight(userId, insightData);
  }

  @override
  Stream<List<InsightEntity>> getInsightsStream(String userId, {int limit = 10}) {
    return _firestoreService
        .getInsightsStream(userId, limit: limit)
        .map((models) => models.map((m) => InsightMapper.toEntity(m)).toList());
  }

  @override
  Future<bool> hasCheckInToday(String userId) async {
    final isOnline = await _connectivityService.checkConnectivity();
    if (isOnline) {
      return await _firestoreService.hasCheckInToday(userId);
    }
    final cached = await _cacheService.getCachedEmotions(userId);
    final today = DateTime.now().toIso8601String().split('T')[0];
    return cached.any((e) => e['date']?.toString().startsWith(today) ?? false);
  }

  @override
  Future<Map<String, dynamic>> getAllUserData(String userId, {int days = 30}) async {
    final isOnline = await _connectivityService.checkConnectivity();
    if (isOnline) {
      return await _firestoreService.getAllUserData(userId, days: days);
    }
    return {
      'emotions': await _cacheService.getCachedEmotions(userId),
      'health': await _cacheService.getCachedHealth(userId),
      'finances': await _cacheService.getCachedFinances(userId),
      'stress': await _cacheService.getCachedStress(userId),
    };
  }

  Future<void> syncPendingCheckIns(String userId) async {
    final isOnline = await _connectivityService.checkConnectivity();
    if (!isOnline) return;

    final pending = await _cacheService.getPendingCheckIns(userId);
    if (pending.isEmpty) return;

    for (final checkIn in pending) {
      try {
        final type = checkIn['type'] as String;

        switch (type) {
          case 'emotion':
            await saveEmotionEntry(userId, EmotionEntryEntity(
              date: DateTime.parse(checkIn['date']),
              moodLevel: (checkIn['moodLevel'] as num).toDouble(),
              emotions: List<String>.from(checkIn['emotions'] ?? []),
              notes: checkIn['notes'] ?? '',
            ));
            break;
          case 'health':
            await saveHealthEntry(userId, HealthEntryEntity(
              date: DateTime.parse(checkIn['date']),
              sleepHours: (checkIn['sleepHours'] as num).toDouble(),
              exerciseMinutes: checkIn['exerciseMinutes'] ?? 0,
              meals: List<String>.from(checkIn['meals'] ?? []),
            ));
            break;
          case 'finance':
            await saveFinanceEntry(userId, FinanceEntryEntity(
              date: DateTime.parse(checkIn['date']),
              transactions: (checkIn['transactions'] as List?)?.map((t) => TransactionEntity(
                amount: (t['amount'] as num).toDouble(),
                category: t['category'] ?? '',
                emotion: t['emotion'],
              )).toList() ?? [],
              hadWorry: checkIn['hadWorry'] ?? false,
            ));
            break;
          case 'stress':
            await saveStressEntry(userId, StressEntryEntity(
              date: DateTime.parse(checkIn['date']),
              level: (checkIn['level'] as num).toDouble(),
              triggers: List<String>.from(checkIn['triggers'] ?? []),
            ));
            break;
        }
      } catch (e) {
        continue;
      }
    }

    await _cacheService.clearPendingCheckIns(userId);
    await _cacheService.updateLastSync(userId);
  }

  Future<bool> hasPendingSync(String userId) async {
    final pending = await _cacheService.getPendingCheckIns(userId);
    return pending.isNotEmpty;
  }

  Future<DateTime?> getLastSyncDate(String userId) async {
    return await _cacheService.getLastSync(userId);
  }

  @override
  Future<Map<String, dynamic>> exportAllUserData(String userId) async {
    return await _firestoreService.exportAllUserData(userId);
  }

  @override
  Future<void> deleteAllUserData(String userId) async {
    await _firestoreService.deleteAllUserData(userId);
    await _cacheService.clearUserCache(userId);
  }

  @override
  Future<List<Map<String, dynamic>>> getEmergencyContacts(String userId) async {
    return await _firestoreService.getEmergencyContacts(userId);
  }

  @override
  Future<void> addEmergencyContact(String userId, Map<String, dynamic> contact) async {
    await _firestoreService.addEmergencyContact(userId, contact);
  }

  @override
  Future<void> updateEmergencyContact(
    String userId,
    String contactId,
    Map<String, dynamic> contact,
  ) async {
    await _firestoreService.updateEmergencyContact(userId, contactId, contact);
  }

  @override
  Future<void> deleteEmergencyContact(String userId, String contactId) async {
    await _firestoreService.deleteEmergencyContact(userId, contactId);
  }
}
