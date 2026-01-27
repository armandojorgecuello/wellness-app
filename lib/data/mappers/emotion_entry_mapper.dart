import '../../domain/entities/emotion_entry_entity.dart';
import '../../models/emotion_entry.dart';

class EmotionEntryMapper {
  static EmotionEntryEntity toEntity(EmotionEntry model) {
    return EmotionEntryEntity(
      id: model.id,
      date: model.date,
      moodLevel: model.moodLevel,
      emotions: model.emotions,
      notes: model.notes,
    );
  }
  
  static EmotionEntry toModel(EmotionEntryEntity entity) {
    return EmotionEntry(
      id: entity.id,
      date: entity.date,
      moodLevel: entity.moodLevel,
      emotions: entity.emotions,
      notes: entity.notes,
    );
  }
}
