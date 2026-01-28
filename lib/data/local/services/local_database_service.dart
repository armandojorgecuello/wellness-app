import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import '../models/local_emotion_entry.dart';
import '../models/local_health_entry.dart';
import '../models/local_stress_entry.dart';
import '../models/local_finance_entry.dart';
import '../../../models/emotion_entry.dart';
import '../../../models/health_entry.dart';
import '../../../models/stress_entry.dart';
import '../../../models/finance_entry.dart';

/// Servicio singleton para manejar la base de datos local Isar.
/// Implementa el patrón offline-first: guarda localmente primero,
/// luego sincroniza con Firestore cuando hay conexión.
class LocalDatabaseService {
  static LocalDatabaseService? _instance;
  static Isar? _isar;

  LocalDatabaseService._();

  static LocalDatabaseService get instance {
    _instance ??= LocalDatabaseService._();
    return _instance!;
  }

  /// Inicializa la base de datos Isar.
  Future<void> initialize() async {
    if (_isar != null) return;

    final dir = await getApplicationDocumentsDirectory();
    _isar = await Isar.open(
      [
        LocalEmotionEntrySchema,
        LocalHealthEntrySchema,
        LocalStressEntrySchema,
        LocalFinanceEntrySchema,
      ],
      directory: dir.path,
      name: 'wellness_offline',
    );
  }

  Isar get db {
    if (_isar == null) {
      throw StateError('LocalDatabaseService no inicializado. Llama initialize() primero.');
    }
    return _isar!;
  }

  // ============== EMOTION ENTRIES ==============

  /// Guarda una entrada emocional localmente.
  Future<int> saveEmotionEntry(EmotionEntry entry, String userId) async {
    final local = LocalEmotionEntry.fromDomain(entry, userId);
    return db.writeTxn(() => db.localEmotionEntrys.put(local));
  }

  /// Obtiene las entradas emocionales de los últimos N días.
  Future<List<EmotionEntry>> getEmotionEntries(String userId, {int days = 30}) async {
    final startDate = DateTime.now().subtract(Duration(days: days));
    final entries = await db.localEmotionEntrys
        .filter()
        .userIdEqualTo(userId)
        .dateGreaterThan(startDate)
        .sortByDateDesc()
        .findAll();
    return entries.map((e) => e.toDomain()).toList();
  }

  /// Stream de entradas emocionales.
  Stream<List<EmotionEntry>> watchEmotionEntries(String userId, {int days = 30}) {
    final startDate = DateTime.now().subtract(Duration(days: days));
    return db.localEmotionEntrys
        .filter()
        .userIdEqualTo(userId)
        .dateGreaterThan(startDate)
        .sortByDateDesc()
        .watch(fireImmediately: true)
        .map((entries) => entries.map((e) => e.toDomain()).toList());
  }

  /// Obtiene entradas emocionales pendientes de sincronización.
  Future<List<LocalEmotionEntry>> getPendingEmotionEntries() async {
    return db.localEmotionEntrys
        .filter()
        .needsSyncEqualTo(true)
        .findAll();
  }

  /// Marca una entrada emocional como sincronizada.
  Future<void> markEmotionEntrySynced(int localId, String firestoreId) async {
    await db.writeTxn(() async {
      final entry = await db.localEmotionEntrys.get(localId);
      if (entry != null) {
        entry.markAsSynced(firestoreId);
        await db.localEmotionEntrys.put(entry);
      }
    });
  }

  // ============== HEALTH ENTRIES ==============

  Future<int> saveHealthEntry(HealthEntry entry, String userId) async {
    final local = LocalHealthEntry.fromDomain(entry, userId);
    return db.writeTxn(() => db.localHealthEntrys.put(local));
  }

  Future<List<HealthEntry>> getHealthEntries(String userId, {int days = 30}) async {
    final startDate = DateTime.now().subtract(Duration(days: days));
    final entries = await db.localHealthEntrys
        .filter()
        .userIdEqualTo(userId)
        .dateGreaterThan(startDate)
        .sortByDateDesc()
        .findAll();
    return entries.map((e) => e.toDomain()).toList();
  }

  Stream<List<HealthEntry>> watchHealthEntries(String userId, {int days = 30}) {
    final startDate = DateTime.now().subtract(Duration(days: days));
    return db.localHealthEntrys
        .filter()
        .userIdEqualTo(userId)
        .dateGreaterThan(startDate)
        .sortByDateDesc()
        .watch(fireImmediately: true)
        .map((entries) => entries.map((e) => e.toDomain()).toList());
  }

  Future<List<LocalHealthEntry>> getPendingHealthEntries() async {
    return db.localHealthEntrys
        .filter()
        .needsSyncEqualTo(true)
        .findAll();
  }

  Future<void> markHealthEntrySynced(int localId, String firestoreId) async {
    await db.writeTxn(() async {
      final entry = await db.localHealthEntrys.get(localId);
      if (entry != null) {
        entry.markAsSynced(firestoreId);
        await db.localHealthEntrys.put(entry);
      }
    });
  }

  // ============== STRESS ENTRIES ==============

  Future<int> saveStressEntry(StressEntry entry, String userId) async {
    final local = LocalStressEntry.fromDomain(entry, userId);
    return db.writeTxn(() => db.localStressEntrys.put(local));
  }

  Future<List<StressEntry>> getStressEntries(String userId, {int days = 30}) async {
    final startDate = DateTime.now().subtract(Duration(days: days));
    final entries = await db.localStressEntrys
        .filter()
        .userIdEqualTo(userId)
        .dateGreaterThan(startDate)
        .sortByDateDesc()
        .findAll();
    return entries.map((e) => e.toDomain()).toList();
  }

  Stream<List<StressEntry>> watchStressEntries(String userId, {int days = 30}) {
    final startDate = DateTime.now().subtract(Duration(days: days));
    return db.localStressEntrys
        .filter()
        .userIdEqualTo(userId)
        .dateGreaterThan(startDate)
        .sortByDateDesc()
        .watch(fireImmediately: true)
        .map((entries) => entries.map((e) => e.toDomain()).toList());
  }

  Future<List<LocalStressEntry>> getPendingStressEntries() async {
    return db.localStressEntrys
        .filter()
        .needsSyncEqualTo(true)
        .findAll();
  }

  Future<void> markStressEntrySynced(int localId, String firestoreId) async {
    await db.writeTxn(() async {
      final entry = await db.localStressEntrys.get(localId);
      if (entry != null) {
        entry.markAsSynced(firestoreId);
        await db.localStressEntrys.put(entry);
      }
    });
  }

  // ============== FINANCE ENTRIES ==============

  Future<int> saveFinanceEntry(FinanceEntry entry, String userId) async {
    final local = LocalFinanceEntry.fromDomain(entry, userId);
    return db.writeTxn(() => db.localFinanceEntrys.put(local));
  }

  Future<List<FinanceEntry>> getFinanceEntries(String userId, {int days = 30}) async {
    final startDate = DateTime.now().subtract(Duration(days: days));
    final entries = await db.localFinanceEntrys
        .filter()
        .userIdEqualTo(userId)
        .dateGreaterThan(startDate)
        .sortByDateDesc()
        .findAll();
    return entries.map((e) => e.toDomain()).toList();
  }

  Stream<List<FinanceEntry>> watchFinanceEntries(String userId, {int days = 30}) {
    final startDate = DateTime.now().subtract(Duration(days: days));
    return db.localFinanceEntrys
        .filter()
        .userIdEqualTo(userId)
        .dateGreaterThan(startDate)
        .sortByDateDesc()
        .watch(fireImmediately: true)
        .map((entries) => entries.map((e) => e.toDomain()).toList());
  }

  Future<List<LocalFinanceEntry>> getPendingFinanceEntries() async {
    return db.localFinanceEntrys
        .filter()
        .needsSyncEqualTo(true)
        .findAll();
  }

  Future<void> markFinanceEntrySynced(int localId, String firestoreId) async {
    await db.writeTxn(() async {
      final entry = await db.localFinanceEntrys.get(localId);
      if (entry != null) {
        entry.markAsSynced(firestoreId);
        await db.localFinanceEntrys.put(entry);
      }
    });
  }

  // ============== UTILIDADES ==============

  /// Cuenta total de entradas pendientes de sincronización.
  Future<int> getPendingSyncCount() async {
    final emotions = await getPendingEmotionEntries();
    final health = await getPendingHealthEntries();
    final stress = await getPendingStressEntries();
    final finance = await getPendingFinanceEntries();
    return emotions.length + health.length + stress.length + finance.length;
  }

  /// Limpia todos los datos locales (para logout).
  Future<void> clearAllData() async {
    await db.writeTxn(() async {
      await db.localEmotionEntrys.clear();
      await db.localHealthEntrys.clear();
      await db.localStressEntrys.clear();
      await db.localFinanceEntrys.clear();
    });
  }

  /// Cierra la base de datos.
  Future<void> close() async {
    await _isar?.close();
    _isar = null;
  }
}
