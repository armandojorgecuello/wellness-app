import '../../domain/entities/stress_entry_entity.dart';
import '../../models/stress_entry.dart';

class StressEntryMapper {
  static StressEntryEntity toEntity(StressEntry model) {
    return StressEntryEntity(
      id: model.id,
      date: model.date,
      level: model.level,
      triggers: model.triggers,
    );
  }
  
  static StressEntry toModel(StressEntryEntity entity) {
    return StressEntry(
      id: entity.id,
      date: entity.date,
      level: entity.level,
      triggers: entity.triggers,
    );
  }
}
