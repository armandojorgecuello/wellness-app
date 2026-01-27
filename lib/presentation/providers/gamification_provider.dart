import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../services/gamification_service.dart';
import '../../models/user_gamification.dart';
import '../../models/virtual_reward.dart';

part 'gamification_provider.g.dart';

@riverpod
GamificationService gamificationService(Ref ref) {
  return GamificationService();
}

@riverpod
Stream<UserGamification> userGamification(
  Ref ref,
  String userId,
) {
  final service = ref.watch(gamificationServiceProvider);
  return service.getUserGamificationStream(userId);
}

@riverpod
class GamificationNotifier extends _$GamificationNotifier {
  @override
  GamificationState build() {
    return const GamificationState();
  }
  
  /// Obtiene el perfil de gamificación del usuario
  Future<UserGamification?> getUserGamification(String userId) async {
    state = state.copyWith(isLoading: true);
    
    try {
      final service = ref.read(gamificationServiceProvider);
      final gamification = await service.getUserGamification(userId);
      state = state.copyWith(
        isLoading: false,
        gamification: gamification,
      );
      return gamification;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Error obteniendo gamificación: $e',
      );
      return null;
    }
  }
  
  /// Otorga puntos por completar un check-in
  Future<GamificationResult?> awardCheckInPoints(String userId) async {
    state = state.copyWith(isLoading: true, lastResult: null);
    
    try {
      final service = ref.read(gamificationServiceProvider);
      final result = await service.awardCheckInPoints(userId);
      
      // Actualizar el estado con la nueva gamificación
      final updatedGamification = await service.getUserGamification(userId);
      
      state = state.copyWith(
        isLoading: false,
        gamification: updatedGamification,
        lastResult: result,
      );
      
      return result;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Error otorgando puntos: $e',
      );
      return null;
    }
  }
  
  /// Obtiene las recompensas desbloqueadas del usuario
  Future<List<VirtualReward>> getUnlockedRewards(String userId) async {
    try {
      final service = ref.read(gamificationServiceProvider);
      return await service.getUnlockedRewards(userId);
    } catch (e) {
      state = state.copyWith(
        errorMessage: 'Error obteniendo recompensas: $e',
      );
      return [];
    }
  }
  
  /// Inicializa las recompensas predeterminadas
  Future<void> initializeDefaultRewards() async {
    try {
      final service = ref.read(gamificationServiceProvider);
      await service.initializeDefaultRewards();
    } catch (e) {
      state = state.copyWith(
        errorMessage: 'Error inicializando recompensas: $e',
      );
    }
  }
  
  /// Limpia el último resultado
  void clearLastResult() {
    state = state.copyWith(lastResult: null);
  }
}

class GamificationState {
  final bool isLoading;
  final String? errorMessage;
  final UserGamification? gamification;
  final GamificationResult? lastResult;
  
  const GamificationState({
    this.isLoading = false,
    this.errorMessage,
    this.gamification,
    this.lastResult,
  });
  
  GamificationState copyWith({
    bool? isLoading,
    String? errorMessage,
    UserGamification? gamification,
    GamificationResult? lastResult,
  }) {
    return GamificationState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage ?? this.errorMessage,
      gamification: gamification ?? this.gamification,
      lastResult: lastResult ?? this.lastResult,
    );
  }
}
