import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../data/repositories/data_repository_impl.dart';
import '../../data/repositories/ai_repository_impl.dart';
import '../../data/repositories/goals_repository_impl.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/repositories/data_repository.dart';
import '../../domain/repositories/ai_repository.dart';
import '../../domain/repositories/goals_repository.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../services/cloud_functions_service.dart';
import '../../services/cache_service.dart';
import '../../services/connectivity_service.dart';
import '../../services/goals_service.dart';

part 'repositories_provider.g.dart';

@riverpod
AuthRepository authRepository(Ref ref) {
  return AuthRepositoryImpl(AuthService());
}

@riverpod
DataRepository dataRepository(Ref ref) {
  return DataRepositoryImpl(
    FirestoreService(),
    CacheService(),
    ConnectivityService(),
  );
}

@riverpod
AiRepository aiRepository(Ref ref) {
  // Usar Cloud Functions en lugar de Gemini directo
  // Esto permite caché compartido y optimización de costos
  return AiRepositoryImpl(CloudFunctionsService());
}

@riverpod
GoalsRepository goalsRepository(Ref ref) {
  return GoalsRepositoryImpl(FirestoreService());
}

@riverpod
GoalsService goalsService(Ref ref) {
  return GoalsService(ref.watch(goalsRepositoryProvider));
}
