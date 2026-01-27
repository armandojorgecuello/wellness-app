import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../services/cache_service.dart';
import '../../services/connectivity_service.dart';

part 'cache_provider.g.dart';

@riverpod
CacheService cacheService(Ref ref) {
  return CacheService();
}

@riverpod
ConnectivityService connectivityService(Ref ref) {
  return ConnectivityService();
}

@riverpod
class ConnectivityNotifier extends _$ConnectivityNotifier {
  @override
  Future<bool> build() async {
    final connectivityService = ref.watch(connectivityServiceProvider);
    return connectivityService.checkConnectivity();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    final connectivityService = ref.read(connectivityServiceProvider);
    final isOnline = await connectivityService.checkConnectivity();
    state = AsyncData(isOnline);
  }
}
