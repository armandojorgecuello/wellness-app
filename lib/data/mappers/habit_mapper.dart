import '../../domain/entities/habit_entity.dart';
import '../../models/habit.dart';

class HabitMapper {
  static HabitEntity toEntity(Habit model) {
    return HabitEntity(
      id: model.id,
      userId: model.userId,
      name: model.name,
      description: model.description,
      type: _stringToHabitType(model.type),
      isActive: model.isActive,
      createdAt: model.createdAt,
      currentStreak: model.currentStreak,
      longestStreak: model.longestStreak,
      lastCompletedDate: model.lastCompletedDate,
      completedDates: model.completedDates,
      reminderHour: model.reminderHour,
      reminderMinute: model.reminderMinute,
    );
  }
  
  static Habit toModel(HabitEntity entity) {
    return Habit(
      id: entity.id,
      userId: entity.userId,
      name: entity.name,
      description: entity.description,
      type: _habitTypeToString(entity.type),
      isActive: entity.isActive,
      createdAt: entity.createdAt,
      currentStreak: entity.currentStreak,
      longestStreak: entity.longestStreak,
      lastCompletedDate: entity.lastCompletedDate,
      completedDates: entity.completedDates,
      reminderHour: entity.reminderHour,
      reminderMinute: entity.reminderMinute,
    );
  }
  
  static HabitType _stringToHabitType(String value) {
    switch (value) {
      case 'sleep':
        return HabitType.sleep;
      case 'exercise':
        return HabitType.exercise;
      case 'meditation':
        return HabitType.meditation;
      case 'reading':
        return HabitType.reading;
      case 'water':
        return HabitType.water;
      case 'finance':
        return HabitType.finance;
      case 'mood':
        return HabitType.mood;
      default:
        return HabitType.custom;
    }
  }
  
  static String _habitTypeToString(HabitType type) {
    switch (type) {
      case HabitType.sleep:
        return 'sleep';
      case HabitType.exercise:
        return 'exercise';
      case HabitType.meditation:
        return 'meditation';
      case HabitType.reading:
        return 'reading';
      case HabitType.water:
        return 'water';
      case HabitType.finance:
        return 'finance';
      case HabitType.mood:
        return 'mood';
      default:
        return 'custom';
    }
  }
}
