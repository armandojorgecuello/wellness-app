import '../domain/entities/goal_entity.dart';
import '../domain/entities/habit_entity.dart';
import '../domain/entities/badge_entity.dart';
import '../domain/repositories/goals_repository.dart';
import 'error_handler.dart';

/// Servicio que maneja la lógica de negocio para objetivos, hábitos, rachas y badges
class GoalsService {
  final GoalsRepository _repository;
  
  GoalsService(this._repository);
  
  /// Calcula y actualiza la racha de un objetivo o hábito
  Future<int> calculateStreak(String userId, String goalOrHabitId, bool isGoal) async {
    try {
      final entity = isGoal 
          ? await _repository.getGoal(userId, goalOrHabitId)
          : await _repository.getHabit(userId, goalOrHabitId);
      
      if (entity == null) return 0;
      
      final lastCompleted = isGoal
          ? (entity as GoalEntity).lastCompletedDate
          : (entity as HabitEntity).lastCompletedDate;
      
      if (lastCompleted == null) return 0;
      
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final lastCompletedDay = DateTime(lastCompleted.year, lastCompleted.month, lastCompleted.day);
      
      // Si se completó hoy, la racha continúa
      if (_isSameDay(today, lastCompletedDay)) {
        final currentStreak = isGoal
            ? (entity as GoalEntity).currentStreak
            : (entity as HabitEntity).currentStreak;
        
        // Si la racha es 0, empezar en 1
        return currentStreak == 0 ? 1 : currentStreak;
      }
      
      // Si se completó ayer, incrementar la racha
      final yesterday = today.subtract(const Duration(days: 1));
      if (_isSameDay(yesterday, lastCompletedDay)) {
        final currentStreak = isGoal
            ? (entity as GoalEntity).currentStreak
            : (entity as HabitEntity).currentStreak;
        return currentStreak + 1;
      }
      
      // Si pasó más de un día, resetear la racha
      return 0;
    } catch (e, stackTrace) {
      ErrorHandler.logError('GoalsService.calculateStreak', e, stackTrace);
      return 0;
    }
  }
  
  /// Completa un objetivo y actualiza su racha
  Future<void> completeGoal(String userId, String goalId) async {
    try {
      final completedDate = DateTime.now();
      await _repository.completeGoal(userId, goalId, completedDate);
      
      // Calcular nueva racha
      final newStreak = await calculateStreak(userId, goalId, true);
      await _repository.updateStreak(userId, goalId, true, newStreak);
      
      // Verificar si se debe otorgar un badge
      await _checkAndAwardBadges(userId, goalId, true, newStreak);
    } catch (e, stackTrace) {
      ErrorHandler.logError('GoalsService.completeGoal', e, stackTrace);
      rethrow;
    }
  }
  
  /// Completa un hábito y actualiza su racha
  Future<void> completeHabit(String userId, String habitId) async {
    try {
      final completedDate = DateTime.now();
      await _repository.completeHabit(userId, habitId, completedDate);
      
      // Calcular nueva racha
      final newStreak = await calculateStreak(userId, habitId, false);
      await _repository.updateStreak(userId, habitId, false, newStreak);
      
      // Verificar si se debe otorgar un badge
      await _checkAndAwardBadges(userId, habitId, false, newStreak);
    } catch (e, stackTrace) {
      ErrorHandler.logError('GoalsService.completeHabit', e, stackTrace);
      rethrow;
    }
  }
  
  /// Verifica y otorga badges según las rachas y logros
  Future<void> _checkAndAwardBadges(String userId, String goalOrHabitId, bool isGoal, int streak) async {
    try {
      final badges = <BadgeEntity>[];
      
      // Badges por racha
      if (streak >= 7) {
        badges.add(_createStreakBadge(userId, 7, BadgeLevel.bronze));
      }
      if (streak >= 30) {
        badges.add(_createStreakBadge(userId, 30, BadgeLevel.silver));
      }
      if (streak >= 100) {
        badges.add(_createStreakBadge(userId, 100, BadgeLevel.gold));
      }
      if (streak >= 365) {
        badges.add(_createStreakBadge(userId, 365, BadgeLevel.platinum));
      }
      
      // Badge por completar objetivo
      if (isGoal) {
        final goal = await _repository.getGoal(userId, goalOrHabitId);
        if (goal != null && goal.status == GoalStatus.completed) {
          badges.add(_createGoalCompletedBadge(userId, goal));
        }
      }
      
      // Crear badges que no existan
      final existingBadges = await _repository.getBadges(userId);
      for (final badge in badges) {
        final exists = existingBadges.any((b) => 
          b.type == badge.type && 
          b.metadata?['streak'] == badge.metadata?['streak'] &&
          b.metadata?['goal_id'] == badge.metadata?['goal_id']
        );
        
        if (!exists) {
          await _repository.createBadge(badge);
        }
      }
    } catch (e, stackTrace) {
      ErrorHandler.logError('GoalsService._checkAndAwardBadges', e, stackTrace);
    }
  }
  
  /// Crea un badge de racha
  BadgeEntity _createStreakBadge(String userId, int streak, BadgeLevel level) {
    final icons = {
      BadgeLevel.bronze: '🔥',
      BadgeLevel.silver: '⚡',
      BadgeLevel.gold: '💎',
      BadgeLevel.platinum: '👑',
    };
    
    return BadgeEntity(
      userId: userId,
      name: 'Racha de $streak días',
      description: 'Has mantenido tu compromiso por $streak días consecutivos',
      type: BadgeType.streak,
      level: level,
      earnedAt: DateTime.now(),
      icon: icons[level] ?? '🏆',
      metadata: {'streak': streak},
    );
  }
  
  /// Crea un badge por completar objetivo
  BadgeEntity _createGoalCompletedBadge(String userId, GoalEntity goal) {
    return BadgeEntity(
      userId: userId,
      name: 'Objetivo completado',
      description: 'Has completado: ${goal.title}',
      type: BadgeType.goalCompleted,
      level: BadgeLevel.bronze,
      earnedAt: DateTime.now(),
      icon: '✅',
      metadata: {'goal_id': goal.id, 'goal_title': goal.title},
    );
  }
  
  /// Verifica si un objetivo se puede completar según su frecuencia
  bool canCompleteGoal(GoalEntity goal, DateTime date) {
    switch (goal.frequency) {
      case GoalFrequency.daily:
        return true; // Se puede completar cualquier día
      case GoalFrequency.weekly:
        // Verificar si ya se completó esta semana
        final weekStart = date.subtract(Duration(days: date.weekday - 1));
        if (goal.lastCompletedDate != null) {
          final lastWeekStart = goal.lastCompletedDate!.subtract(
            Duration(days: goal.lastCompletedDate!.weekday - 1)
          );
          return weekStart.isAfter(lastWeekStart);
        }
        return true;
      case GoalFrequency.monthly:
        // Verificar si ya se completó este mes
        if (goal.lastCompletedDate != null) {
          return date.month != goal.lastCompletedDate!.month ||
                 date.year != goal.lastCompletedDate!.year;
        }
        return true;
    }
  }
  
  /// Verifica si un hábito se puede completar (solo una vez por día)
  bool canCompleteHabit(HabitEntity habit, DateTime date) {
    return !habit.completedDates.any((d) => _isSameDay(d, date));
  }
  
  /// Helper para comparar fechas
  bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
           date1.month == date2.month &&
           date1.day == date2.day;
  }
}
