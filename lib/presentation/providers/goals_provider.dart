import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/entities/goal_entity.dart';
import '../../domain/entities/habit_entity.dart';
import '../../domain/entities/badge_entity.dart';
import 'repositories_provider.dart';
import 'auth_provider.dart';

part 'goals_provider.g.dart';

@riverpod
class GoalsNotifier extends _$GoalsNotifier {
  @override
  Future<List<GoalEntity>> build() async {
    final repository = ref.watch(goalsRepositoryProvider);
    final authState = ref.watch(authNotifierProvider);
    final userId = authState.value?.user?.uid;
    
    if (userId == null) return [];
    
    return await repository.getGoals(userId, status: GoalStatus.active);
  }
  
  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final repository = ref.watch(goalsRepositoryProvider);
      final authState = ref.read(authNotifierProvider);
      final userId = authState.value?.user?.uid;
      
      if (userId == null) return [];
      
      return await repository.getGoals(userId, status: GoalStatus.active);
    });
  }
  
  Future<bool> createGoal(GoalEntity goal) async {
    try {
      final repository = ref.watch(goalsRepositoryProvider);
      await repository.createGoal(goal);
      await refresh();
      return true;
    } catch (e) {
      return false;
    }
  }
  
  Future<bool> updateGoal(GoalEntity goal) async {
    try {
      final repository = ref.watch(goalsRepositoryProvider);
      await repository.updateGoal(goal);
      await refresh();
      return true;
    } catch (e) {
      return false;
    }
  }
  
  Future<bool> deleteGoal(String goalId) async {
    try {
      final repository = ref.watch(goalsRepositoryProvider);
      final authState = ref.read(authNotifierProvider);
      final userId = authState.value?.user?.uid;
      
      if (userId == null) return false;
      
      await repository.deleteGoal(userId, goalId);
      await refresh();
      return true;
    } catch (e) {
      return false;
    }
  }
  
  Future<bool> completeGoal(String goalId) async {
    try {
      final service = ref.watch(goalsServiceProvider);
      final authState = ref.read(authNotifierProvider);
      final userId = authState.value?.user?.uid;
      
      if (userId == null) return false;
      
      await service.completeGoal(userId, goalId);
      await refresh();
      return true;
    } catch (e) {
      return false;
    }
  }
}

@riverpod
class HabitsNotifier extends _$HabitsNotifier {
  @override
  Future<List<HabitEntity>> build() async {
    final repository = ref.watch(goalsRepositoryProvider);
    final authState = ref.watch(authNotifierProvider);
    final userId = authState.value?.user?.uid;
    
    if (userId == null) return [];
    
    return await repository.getHabits(userId, isActive: true);
  }
  
  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final repository = ref.watch(goalsRepositoryProvider);
      final authState = ref.read(authNotifierProvider);
      final userId = authState.value?.user?.uid;
      
      if (userId == null) return [];
      
      return await repository.getHabits(userId, isActive: true);
    });
  }
  
  Future<bool> createHabit(HabitEntity habit) async {
    try {
      final repository = ref.watch(goalsRepositoryProvider);
      await repository.createHabit(habit);
      await refresh();
      return true;
    } catch (e) {
      return false;
    }
  }
  
  Future<bool> updateHabit(HabitEntity habit) async {
    try {
      final repository = ref.watch(goalsRepositoryProvider);
      await repository.updateHabit(habit);
      await refresh();
      return true;
    } catch (e) {
      return false;
    }
  }
  
  Future<bool> deleteHabit(String habitId) async {
    try {
      final repository = ref.watch(goalsRepositoryProvider);
      final authState = ref.read(authNotifierProvider);
      final userId = authState.value?.user?.uid;
      
      if (userId == null) return false;
      
      await repository.deleteHabit(userId, habitId);
      await refresh();
      return true;
    } catch (e) {
      return false;
    }
  }
  
  Future<bool> completeHabit(String habitId) async {
    try {
      final service = ref.watch(goalsServiceProvider);
      final authState = ref.read(authNotifierProvider);
      final userId = authState.value?.user?.uid;
      
      if (userId == null) return false;
      
      await service.completeHabit(userId, habitId);
      await refresh();
      return true;
    } catch (e) {
      return false;
    }
  }
}

@riverpod
Future<List<BadgeEntity>> badges(Ref ref) async {
  final repository = ref.watch(goalsRepositoryProvider);
  final authState = ref.watch(authNotifierProvider);
  final userId = authState.value?.user?.uid;
  
  if (userId == null) return [];
  
  return await repository.getBadges(userId);
}
