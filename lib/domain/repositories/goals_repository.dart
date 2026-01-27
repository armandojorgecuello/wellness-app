import '../entities/goal_entity.dart';
import '../entities/habit_entity.dart';
import '../entities/badge_entity.dart';

abstract class GoalsRepository {
  // Goals
  Future<List<GoalEntity>> getGoals(String userId, {GoalStatus? status});
  Future<GoalEntity?> getGoal(String userId, String goalId);
  Future<String> createGoal(GoalEntity goal);
  Future<void> updateGoal(GoalEntity goal);
  Future<void> deleteGoal(String userId, String goalId);
  Future<void> completeGoal(String userId, String goalId, DateTime completedDate);
  
  // Habits
  Future<List<HabitEntity>> getHabits(String userId, {bool? isActive});
  Future<HabitEntity?> getHabit(String userId, String habitId);
  Future<String> createHabit(HabitEntity habit);
  Future<void> updateHabit(HabitEntity habit);
  Future<void> deleteHabit(String userId, String habitId);
  Future<void> completeHabit(String userId, String habitId, DateTime completedDate);
  Future<void> skipHabit(String userId, String habitId, DateTime skippedDate);
  
  // Badges
  Future<List<BadgeEntity>> getBadges(String userId);
  Future<BadgeEntity?> getBadge(String userId, String badgeId);
  Future<String> createBadge(BadgeEntity badge);
  
  // Streaks
  Future<void> updateStreak(String userId, String goalOrHabitId, bool isGoal, int newStreak);
  Future<Map<String, int>> getStreaks(String userId); // Retorna map de id -> streak
}
