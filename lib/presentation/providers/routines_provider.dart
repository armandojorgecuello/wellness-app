import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../models/routine.dart';
import '../../models/routine_completion.dart';
import '../../services/routines_service.dart';
import '../../services/firestore_service.dart';
import '../../services/cloud_functions_service.dart';
import 'auth_provider.dart';

part 'routines_provider.g.dart';

@riverpod
CloudFunctionsService cloudFunctionsService(Ref ref) {
  return CloudFunctionsService();
}

@riverpod
RoutinesService routinesService(Ref ref) {
  final firestoreService = FirestoreService();
  final cloudFunctions = ref.watch(cloudFunctionsServiceProvider);
  return RoutinesService(firestoreService, cloudFunctions: cloudFunctions);
}

@riverpod
class RoutinesNotifier extends _$RoutinesNotifier {
  @override
  Future<List<Routine>> build() async {
    final service = ref.watch(routinesServiceProvider);
    // Intentar obtener rutinas de Gemini primero, con fallback a hardcodeadas
    return await service.getRoutines(useGemini: true);
  }

  Future<void> refresh({bool useGemini = true}) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final service = ref.watch(routinesServiceProvider);
      return await service.getRoutines(useGemini: useGemini);
    });
  }

  List<Routine> getRoutinesByType(RoutineType type) {
    return state.valueOrNull?.where((r) => r.type == type).toList() ?? [];
  }

  Routine? getRoutineById(String id) {
    final routines = state.valueOrNull;
    if (routines == null) return null;
    
    try {
      return routines.firstWhere((r) => r.id == id);
    } catch (e) {
      try {
        return routines.firstWhere((r) => r.title == id);
      } catch (e) {
        return null;
      }
    }
  }

  // Generar rutina personalizada con Gemini
  Future<Routine?> generateCustomRoutine({
    required RoutineType type,
    int? durationMinutes,
    int? difficulty,
    Map<String, dynamic>? userData,
  }) async {
    final service = ref.watch(routinesServiceProvider);
    return await service.generateCustomRoutine(
      type: type,
      durationMinutes: durationMinutes,
      difficulty: difficulty,
      userData: userData,
    );
  }
}

@riverpod
class RoutineCompletionsNotifier extends _$RoutineCompletionsNotifier {
  @override
  Stream<List<RoutineCompletion>> build() {
    final service = ref.watch(routinesServiceProvider);
    final authState = ref.watch(authNotifierProvider);
    final userId = authState.value?.user?.uid;

    if (userId == null) {
      return Stream.value([]);
    }

    return service.getRoutineCompletionsStream(userId, days: 30);
  }

  Future<bool> completeRoutine(String routineId, String routineTitle, int durationSeconds, {Map<String, dynamic>? metadata}) async {
    try {
      final service = ref.watch(routinesServiceProvider);
      final authState = ref.read(authNotifierProvider);
      final userId = authState.value?.user?.uid;

      if (userId == null) return false;

      final completion = RoutineCompletion(
        userId: userId,
        routineId: routineId,
        routineTitle: routineTitle,
        completedAt: DateTime.now(),
        durationSeconds: durationSeconds,
        completed: true,
        metadata: metadata,
      );

      await service.saveRoutineCompletion(userId, completion);
      return true;
    } catch (e) {
      return false;
    }
  }
}

@riverpod
Future<List<String>> favoriteRoutineIds(Ref ref) async {
  final service = ref.watch(routinesServiceProvider);
  final authState = ref.watch(authNotifierProvider);
  final userId = authState.value?.user?.uid;

  if (userId == null) return [];

  return await service.getFavoriteRoutineIds(userId);
}
