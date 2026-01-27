import '../../domain/entities/health_entry_entity.dart';
import '../../models/health_entry.dart';

class HealthEntryMapper {
  static HealthEntryEntity toEntity(HealthEntry model) {
    return HealthEntryEntity(
      id: model.id,
      date: model.date,
      sleepHours: model.sleepHours,
      exerciseMinutes: model.exerciseMinutes,
      meals: model.meals,
    );
  }
  
  static HealthEntry toModel(HealthEntryEntity entity) {
    return HealthEntry(
      id: entity.id,
      date: entity.date,
      sleepHours: entity.sleepHours,
      exerciseMinutes: entity.exerciseMinutes,
      meals: entity.meals,
    );
  }
}
