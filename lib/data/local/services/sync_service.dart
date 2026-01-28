import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../../../services/firestore_service.dart';
import 'local_database_service.dart';

/// Estado de sincronización.
enum SyncStatus {
  idle,
  syncing,
  completed,
  failed,
}

/// Resultado de sincronización.
class SyncResult {
  final int syncedCount;
  final int failedCount;
  final List<String> errors;

  SyncResult({
    this.syncedCount = 0,
    this.failedCount = 0,
    this.errors = const [],
  });

  bool get hasErrors => failedCount > 0;
  bool get isSuccess => failedCount == 0 && syncedCount > 0;
}

/// Servicio de sincronización entre base de datos local e Internet (Firestore).
/// Implementa sincronización automática cuando se recupera la conexión.
class SyncService {
  static SyncService? _instance;

  final LocalDatabaseService _localDb;
  final FirestoreService _firestoreService;
  final Connectivity _connectivity;

  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;

  final _statusController = StreamController<SyncStatus>.broadcast();
  final _pendingCountController = StreamController<int>.broadcast();

  SyncStatus _currentStatus = SyncStatus.idle;
  bool _isOnline = true;

  SyncService._({
    required LocalDatabaseService localDb,
    required FirestoreService firestoreService,
    Connectivity? connectivity,
  })  : _localDb = localDb,
        _firestoreService = firestoreService,
        _connectivity = connectivity ?? Connectivity();

  static SyncService get instance {
    if (_instance == null) {
      throw StateError('SyncService no inicializado. Llama initialize() primero.');
    }
    return _instance!;
  }

  static Future<SyncService> initialize({
    required LocalDatabaseService localDb,
    required FirestoreService firestoreService,
  }) async {
    _instance ??= SyncService._(
      localDb: localDb,
      firestoreService: firestoreService,
    );
    await _instance!._startConnectivityMonitoring();
    return _instance!;
  }

  /// Stream del estado de sincronización.
  Stream<SyncStatus> get statusStream => _statusController.stream;

  /// Stream del conteo de elementos pendientes.
  Stream<int> get pendingCountStream => _pendingCountController.stream;

  /// Estado actual de sincronización.
  SyncStatus get currentStatus => _currentStatus;

  /// Si hay conexión a internet.
  bool get isOnline => _isOnline;

  /// Inicia el monitoreo de conectividad.
  Future<void> _startConnectivityMonitoring() async {
    // Verificar estado inicial
    final results = await _connectivity.checkConnectivity();
    _isOnline = !results.contains(ConnectivityResult.none);

    // Escuchar cambios de conectividad
    _connectivitySubscription = _connectivity.onConnectivityChanged.listen((results) {
      final wasOnline = _isOnline;
      _isOnline = !results.contains(ConnectivityResult.none);

      // Si recuperamos conexión, sincronizar automáticamente
      if (!wasOnline && _isOnline) {
        syncAll();
      }
    });

    // Actualizar conteo inicial
    _updatePendingCount();
  }

  /// Actualiza el conteo de elementos pendientes.
  Future<void> _updatePendingCount() async {
    final count = await _localDb.getPendingSyncCount();
    _pendingCountController.add(count);
  }

  /// Sincroniza todos los datos pendientes con Firestore.
  Future<SyncResult> syncAll() async {
    if (!_isOnline) {
      return SyncResult(errors: ['Sin conexión a internet']);
    }

    if (_currentStatus == SyncStatus.syncing) {
      return SyncResult(errors: ['Sincronización en progreso']);
    }

    _currentStatus = SyncStatus.syncing;
    _statusController.add(_currentStatus);

    int syncedCount = 0;
    int failedCount = 0;
    final errors = <String>[];

    try {
      // Sincronizar emociones
      final emotionResult = await _syncEmotionEntries();
      syncedCount += emotionResult.syncedCount;
      failedCount += emotionResult.failedCount;
      errors.addAll(emotionResult.errors);

      // Sincronizar salud
      final healthResult = await _syncHealthEntries();
      syncedCount += healthResult.syncedCount;
      failedCount += healthResult.failedCount;
      errors.addAll(healthResult.errors);

      // Sincronizar estrés
      final stressResult = await _syncStressEntries();
      syncedCount += stressResult.syncedCount;
      failedCount += stressResult.failedCount;
      errors.addAll(stressResult.errors);

      // Sincronizar finanzas
      final financeResult = await _syncFinanceEntries();
      syncedCount += financeResult.syncedCount;
      failedCount += financeResult.failedCount;
      errors.addAll(financeResult.errors);

      _currentStatus = failedCount > 0 ? SyncStatus.failed : SyncStatus.completed;
    } catch (e) {
      _currentStatus = SyncStatus.failed;
      errors.add('Error general de sincronización: $e');
    }

    _statusController.add(_currentStatus);
    await _updatePendingCount();

    // Volver a idle después de un momento
    Future.delayed(const Duration(seconds: 3), () {
      if (_currentStatus != SyncStatus.syncing) {
        _currentStatus = SyncStatus.idle;
        _statusController.add(_currentStatus);
      }
    });

    return SyncResult(
      syncedCount: syncedCount,
      failedCount: failedCount,
      errors: errors,
    );
  }

  Future<SyncResult> _syncEmotionEntries() async {
    int synced = 0;
    int failed = 0;
    final errors = <String>[];

    try {
      final pending = await _localDb.getPendingEmotionEntries();

      for (final entry in pending) {
        try {
          if (entry.pendingOperation == 'create') {
            await _firestoreService.saveEmotionEntry(
              entry.userId,
              entry.toDomain(),
            );
            // Obtener el ID generado y marcar como sincronizado
            await _localDb.markEmotionEntrySynced(entry.id, entry.firestoreId ?? '');
            synced++;
          }
        } catch (e) {
          failed++;
          errors.add('Error sincronizando emoción: $e');
        }
      }
    } catch (e) {
      errors.add('Error obteniendo emociones pendientes: $e');
    }

    return SyncResult(syncedCount: synced, failedCount: failed, errors: errors);
  }

  Future<SyncResult> _syncHealthEntries() async {
    int synced = 0;
    int failed = 0;
    final errors = <String>[];

    try {
      final pending = await _localDb.getPendingHealthEntries();

      for (final entry in pending) {
        try {
          if (entry.pendingOperation == 'create') {
            await _firestoreService.saveHealthEntry(
              entry.userId,
              entry.toDomain(),
            );
            await _localDb.markHealthEntrySynced(entry.id, entry.firestoreId ?? '');
            synced++;
          }
        } catch (e) {
          failed++;
          errors.add('Error sincronizando salud: $e');
        }
      }
    } catch (e) {
      errors.add('Error obteniendo salud pendiente: $e');
    }

    return SyncResult(syncedCount: synced, failedCount: failed, errors: errors);
  }

  Future<SyncResult> _syncStressEntries() async {
    int synced = 0;
    int failed = 0;
    final errors = <String>[];

    try {
      final pending = await _localDb.getPendingStressEntries();

      for (final entry in pending) {
        try {
          if (entry.pendingOperation == 'create') {
            await _firestoreService.saveStressEntry(
              entry.userId,
              entry.toDomain(),
            );
            await _localDb.markStressEntrySynced(entry.id, entry.firestoreId ?? '');
            synced++;
          }
        } catch (e) {
          failed++;
          errors.add('Error sincronizando estrés: $e');
        }
      }
    } catch (e) {
      errors.add('Error obteniendo estrés pendiente: $e');
    }

    return SyncResult(syncedCount: synced, failedCount: failed, errors: errors);
  }

  Future<SyncResult> _syncFinanceEntries() async {
    int synced = 0;
    int failed = 0;
    final errors = <String>[];

    try {
      final pending = await _localDb.getPendingFinanceEntries();

      for (final entry in pending) {
        try {
          if (entry.pendingOperation == 'create') {
            await _firestoreService.saveFinanceEntry(
              entry.userId,
              entry.toDomain(),
            );
            await _localDb.markFinanceEntrySynced(entry.id, entry.firestoreId ?? '');
            synced++;
          }
        } catch (e) {
          failed++;
          errors.add('Error sincronizando finanzas: $e');
        }
      }
    } catch (e) {
      errors.add('Error obteniendo finanzas pendientes: $e');
    }

    return SyncResult(syncedCount: synced, failedCount: failed, errors: errors);
  }

  /// Descarga datos de Firestore a la base de datos local.
  Future<void> downloadFromFirestore(String userId, {int days = 30}) async {
    if (!_isOnline) return;

    try {
      // Descargar emociones
      final emotions = await _firestoreService.getEmotionEntriesOnce(userId, days: days);
      for (final emotion in emotions) {
        await _localDb.saveEmotionEntry(emotion, userId);
      }

      // Descargar salud
      final health = await _firestoreService.getHealthEntriesOnce(userId, days: days);
      for (final h in health) {
        await _localDb.saveHealthEntry(h, userId);
      }

      // Descargar estrés
      final stress = await _firestoreService.getStressEntriesOnce(userId, days: days);
      for (final s in stress) {
        await _localDb.saveStressEntry(s, userId);
      }

      // Descargar finanzas
      final finance = await _firestoreService.getFinanceEntriesOnce(userId, days: days);
      for (final f in finance) {
        await _localDb.saveFinanceEntry(f, userId);
      }
    } catch (e) {
      // Log error pero no fallar
      _logDebug('Error descargando datos de Firestore: $e');
    }
  }

  /// Libera recursos.
  void dispose() {
    _connectivitySubscription?.cancel();
    _statusController.close();
    _pendingCountController.close();
  }
}

// Función auxiliar para debugging
void _logDebug(String message) {
  assert(() {
    // ignore: avoid_print
    print('[SyncService] $message');
    return true;
  }());
}
