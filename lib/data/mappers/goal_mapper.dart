import '../../domain/entities/goal_entity.dart';
import '../../models/goal.dart';

class GoalMapper {
  static GoalEntity toEntity(Goal model) {
    return GoalEntity(
      id: model.id,
      userId: model.userId,
      title: model.title,
      description: model.description,
      type: _stringToGoalType(model.type),
      frequency: _stringToGoalFrequency(model.frequency),
      status: _stringToGoalStatus(model.status),
      targetValue: model.targetValue,
      unit: model.unit,
      createdAt: model.createdAt,
      completedAt: model.completedAt,
      dueDate: model.dueDate,
      currentStreak: model.currentStreak,
      longestStreak: model.longestStreak,
      lastCompletedDate: model.lastCompletedDate,
    );
  }
  
  static Goal toModel(GoalEntity entity) {
    return Goal(
      id: entity.id,
      userId: entity.userId,
      title: entity.title,
      description: entity.description,
      type: _goalTypeToString(entity.type),
      frequency: _goalFrequencyToString(entity.frequency),
      status: _goalStatusToString(entity.status),
      targetValue: entity.targetValue,
      unit: entity.unit,
      createdAt: entity.createdAt,
      completedAt: entity.completedAt,
      dueDate: entity.dueDate,
      currentStreak: entity.currentStreak,
      longestStreak: entity.longestStreak,
      lastCompletedDate: entity.lastCompletedDate,
    );
  }
  
  static GoalType _stringToGoalType(String value) {
    switch (value) {
      case 'sleep':
        return GoalType.sleep;
      case 'exercise':
        return GoalType.exercise;
      case 'finance':
        return GoalType.finance;
      case 'mood':
        return GoalType.mood;
      case 'stress':
        return GoalType.stress;
      default:
        return GoalType.custom;
    }
  }
  
  static String _goalTypeToString(GoalType type) {
    switch (type) {
      case GoalType.sleep:
        return 'sleep';
      case GoalType.exercise:
        return 'exercise';
      case GoalType.finance:
        return 'finance';
      case GoalType.mood:
        return 'mood';
      case GoalType.stress:
        return 'stress';
      default:
        return 'custom';
    }
  }
  
  static GoalFrequency _stringToGoalFrequency(String value) {
    switch (value) {
      case 'weekly':
        return GoalFrequency.weekly;
      case 'monthly':
        return GoalFrequency.monthly;
      default:
        return GoalFrequency.daily;
    }
  }
  
  static String _goalFrequencyToString(GoalFrequency frequency) {
    switch (frequency) {
      case GoalFrequency.weekly:
        return 'weekly';
      case GoalFrequency.monthly:
        return 'monthly';
      default:
        return 'daily';
    }
  }
  
  static GoalStatus _stringToGoalStatus(String value) {
    switch (value) {
      case 'paused':
        return GoalStatus.paused;
      case 'completed':
        return GoalStatus.completed;
      case 'archived':
        return GoalStatus.archived;
      default:
        return GoalStatus.active;
    }
  }
  
  static String _goalStatusToString(GoalStatus status) {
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
}
