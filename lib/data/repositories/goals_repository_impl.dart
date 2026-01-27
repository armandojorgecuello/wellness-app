import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/repositories/goals_repository.dart';
import '../../domain/entities/goal_entity.dart';
import '../../domain/entities/habit_entity.dart';
import '../../domain/entities/badge_entity.dart';
import '../../services/firestore_service.dart';
import '../mappers/goal_mapper.dart';
import '../mappers/habit_mapper.dart';
import '../mappers/badge_mapper.dart';

class GoalsRepositoryImpl implements GoalsRepository {
  final FirestoreService _firestoreService;
  
  GoalsRepositoryImpl(this._firestoreService);
  
  // Goals
  @override
  Future<List<GoalEntity>> getGoals(String userId, {GoalStatus? status}) async {
    final statusString = status != null ? _goalStatusToString(status) : null;
    final models = await _firestoreService.getGoals(userId, status: statusString);
    return models.map((m) => GoalMapper.toEntity(m)).toList();
  }
  
  @override
  Future<GoalEntity?> getGoal(String userId, String goalId) async {
    final model = await _firestoreService.getGoal(userId, goalId);
    return model != null ? GoalMapper.toEntity(model) : null;
  }
  
  @override
  Future<String> createGoal(GoalEntity goal) async {
    final model = GoalMapper.toModel(goal);
    return await _firestoreService.createGoal(goal.userId, model);
  }
  
  @override
  Future<void> updateGoal(GoalEntity goal) async {
    final model = GoalMapper.toModel(goal);
    final updates = model.toMap();
    updates.remove('user_id'); // No actualizar user_id
    updates.remove('created_at'); // No actualizar created_at
    await _firestoreService.updateGoal(goal.userId, goal.id!, updates);
  }
  
  @override
  Future<void> deleteGoal(String userId, String goalId) async {
    await _firestoreService.deleteGoal(userId, goalId);
  }
  
  @override
  Future<void> completeGoal(String userId, String goalId, DateTime completedDate) async {
    final goal = await getGoal(userId, goalId);
    if (goal == null) return;
    
    final updates = {
      'last_completed_date': Timestamp.fromDate(completedDate),
      'completed_at': Timestamp.fromDate(completedDate),
      'status': 'completed',
    };
    await _firestoreService.updateGoal(userId, goalId, updates);
  }
  
  // Habits
  @override
  Future<List<HabitEntity>> getHabits(String userId, {bool? isActive}) async {
    final models = await _firestoreService.getHabits(userId, isActive: isActive);
    return models.map((m) => HabitMapper.toEntity(m)).toList();
  }
  
  @override
  Future<HabitEntity?> getHabit(String userId, String habitId) async {
    final model = await _firestoreService.getHabit(userId, habitId);
    return model != null ? HabitMapper.toEntity(model) : null;
  }
  
  @override
  Future<String> createHabit(HabitEntity habit) async {
    final model = HabitMapper.toModel(habit);
    return await _firestoreService.createHabit(habit.userId, model);
  }
  
  @override
  Future<void> updateHabit(HabitEntity habit) async {
    final model = HabitMapper.toModel(habit);
    final updates = model.toMap();
    updates.remove('user_id');
    updates.remove('created_at');
    await _firestoreService.updateHabit(habit.userId, habit.id!, updates);
  }
  
  @override
  Future<void> deleteHabit(String userId, String habitId) async {
    await _firestoreService.deleteHabit(userId, habitId);
  }
  
  @override
  Future<void> completeHabit(String userId, String habitId, DateTime completedDate) async {
    final habit = await getHabit(userId, habitId);
    if (habit == null) return;
    
    final updatedDates = List<DateTime>.from(habit.completedDates);
    if (!updatedDates.any((d) => _isSameDay(d, completedDate))) {
      updatedDates.add(completedDate);
    }
    
    final updates = {
      'last_completed_date': Timestamp.fromDate(completedDate),
      'completed_dates': updatedDates.map((d) => Timestamp.fromDate(d)).toList(),
    };
    await _firestoreService.updateHabit(userId, habitId, updates);
  }
  
  @override
  Future<void> skipHabit(String userId, String habitId, DateTime skippedDate) async {
    // Por ahora, skip no hace nada especial, pero se puede implementar lógica adicional
    // como resetear la racha si se salta demasiadas veces
  }
  
  // Badges
  @override
  Future<List<BadgeEntity>> getBadges(String userId) async {
    final models = await _firestoreService.getBadges(userId);
    return models.map((m) => BadgeMapper.toEntity(m)).toList();
  }
  
  @override
  Future<BadgeEntity?> getBadge(String userId, String badgeId) async {
    final model = await _firestoreService.getBadge(userId, badgeId);
    return model != null ? BadgeMapper.toEntity(model) : null;
  }
  
  @override
  Future<String> createBadge(BadgeEntity badge) async {
    final model = BadgeMapper.toModel(badge);
    return await _firestoreService.createBadge(badge.userId, model);
  }
  
  // Streaks
  @override
  Future<void> updateStreak(String userId, String goalOrHabitId, bool isGoal, int newStreak) async {
    // Primero obtener el streak actual para comparar
    int currentLongest = 0;
    if (isGoal) {
      final goal = await getGoal(userId, goalOrHabitId);
      if (goal != null) {
        currentLongest = goal.longestStreak;
      }
    } else {
      final habit = await getHabit(userId, goalOrHabitId);
      if (habit != null) {
        currentLongest = habit.longestStreak;
      }
    }
    
    final updates = <String, dynamic>{
      'current_streak': newStreak,
    };
    
    // Actualizar longest_streak solo si el nuevo streak es mayor
    if (newStreak > currentLongest) {
      updates['longest_streak'] = newStreak;
    }
    
    if (isGoal) {
      await _firestoreService.updateGoal(userId, goalOrHabitId, updates);
    } else {
      await _firestoreService.updateHabit(userId, goalOrHabitId, updates);
    }
  }
  
  @override
  Future<Map<String, int>> getStreaks(String userId) async {
    final goals = await _firestoreService.getGoals(userId);
    final habits = await _firestoreService.getHabits(userId);
    
    final streaks = <String, int>{};
    for (final goal in goals) {
      if (goal.id != null) {
        streaks['goal_${goal.id}'] = goal.currentStreak;
      }
    }
    for (final habit in habits) {
      if (habit.id != null) {
        streaks['habit_${habit.id}'] = habit.currentStreak;
      }
    }
    return streaks;
  }
  
  // Helpers
  String _goalStatusToString(GoalStatus status) {
    switch (status) {
      case GoalStatus.paused:
        return 'paused';
      case GoalStatus.completed:
        return 'completed';
      case GoalStatus.archived:
        return 'archived';
      default:
        return 'active';
    }
  }
  
  bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
           date1.month == date2.month &&
           date1.day == date2.day;
  }
}
