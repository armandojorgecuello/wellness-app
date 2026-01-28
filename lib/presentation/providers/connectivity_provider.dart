import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../data/local/services/sync_service.dart';

part 'connectivity_provider.g.dart';

/// Estado de conectividad de la aplicación.
enum ConnectivityStatus {
  online,
  offline,
  syncing,
}

/// Estado del modo offline.
class OfflineState {
  final ConnectivityStatus status;
  final int pendingSyncCount;
  final String? lastSyncError;
  final DateTime? lastSyncTime;

  const OfflineState({
    this.status = ConnectivityStatus.online,
    this.pendingSyncCount = 0,
    this.lastSyncError,
    this.lastSyncTime,
  });

  bool get isOnline => status == ConnectivityStatus.online;
  bool get isOffline => status == ConnectivityStatus.offline;
  bool get isSyncing => status == ConnectivityStatus.syncing;
  bool get hasPendingSync => pendingSyncCount > 0;

  OfflineState copyWith({
    ConnectivityStatus? status,
    int? pendingSyncCount,
    String? lastSyncError,
    DateTime? lastSyncTime,
  }) {
    return OfflineState(
      status: status ?? this.status,
      pendingSyncCount: pendingSyncCount ?? this.pendingSyncCount,
      lastSyncError: lastSyncError,
      lastSyncTime: lastSyncTime ?? this.lastSyncTime,
    );
  }
}

/// Provider para monitorear la conectividad de la aplicación.
@Riverpod(keepAlive: true)
class ConnectivityNotifier extends _$ConnectivityNotifier {
  final Connectivity _connectivity = Connectivity();
  StreamSubscription<List<ConnectivityResult>>? _subscription;

  @override
  OfflineState build() {
    ref.onDispose(() {
      _subscription?.cancel();
    });
    _startMonitoring();
    return const OfflineState();
  }

  void _startMonitoring() {
    _checkInitialStatus();
    _subscription = _connectivity.onConnectivityChanged.listen((results) {
      final isConnected = !results.contains(ConnectivityResult.none);
      state = state.copyWith(
        status: isConnected ? ConnectivityStatus.online : ConnectivityStatus.offline,
      );

      // Si volvemos a estar online, intentar sincronizar
      if (isConnected && state.hasPendingSync) {
        syncNow();
      }
    });
  }

  Future<void> _checkInitialStatus() async {
    final results = await _connectivity.checkConnectivity();
    final isConnected = !results.contains(ConnectivityResult.none);
    state = state.copyWith(
      status: isConnected ? ConnectivityStatus.online : ConnectivityStatus.offline,
    );
  }

  /// Actualiza el conteo de elementos pendientes de sincronización.
  void updatePendingCount(int count) {
    state = state.copyWith(pendingSyncCount: count);
  }

  /// Fuerza una sincronización manual.
  Future<void> syncNow() async {
    if (state.isOffline || state.isSyncing) return;

    state = state.copyWith(status: ConnectivityStatus.syncing);

    try {
      final syncService = SyncService.instance;
      final result = await syncService.syncAll();

      state = state.copyWith(
        status: ConnectivityStatus.online,
        pendingSyncCount: result.syncedCount > 0 ? 0 : state.pendingSyncCount,
        lastSyncError: result.hasErrors ? result.errors.first : null,
        lastSyncTime: DateTime.now(),
      );
    } catch (e) {
      state = state.copyWith(
        status: ConnectivityStatus.online,
        lastSyncError: e.toString(),
      );
    }
  }
}

/// Provider simple para verificar si hay conexión.
@riverpod
bool isOnline(Ref ref) {
  final state = ref.watch(connectivityNotifierProvider);
  return state.isOnline;
}

/// Provider para obtener el conteo de elementos pendientes.
@riverpod
int pendingSyncCount(Ref ref) {
  final state = ref.watch(connectivityNotifierProvider);
  return state.pendingSyncCount;
}
