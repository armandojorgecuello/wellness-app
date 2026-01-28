import 'package:isar/isar.dart';
import '../../../models/emotion_entry.dart';

part 'local_emotion_entry.g.dart';

/// Modelo local de Isar para EmotionEntry.
/// Almacena las entradas emocionales cuando no hay conexión.
@collection
class LocalEmotionEntry {
  Id id = Isar.autoIncrement;

  /// ID de Firestore (null si aún no se ha sincronizado)
  String? firestoreId;

  /// ID del usuario propietario
  @Index()
  late String userId;

  /// Fecha de la entrada
  @Index()
  late DateTime date;

  /// Nivel de ánimo (1-10)
  late double moodLevel;

  /// Lista de emociones seleccionadas
  late List<String> emotions;

  /// Notas adicionales
  late String notes;

  /// Si necesita sincronización con Firestore
  @Index()
  late bool needsSync;

  /// Tipo de operación pendiente: 'create', 'update', 'delete'
  String? pendingOperation;

  /// Fecha de última modificación local
  late DateTime lastModified;

  /// Convierte desde el modelo de dominio
  static LocalEmotionEntry fromDomain(EmotionEntry entry, String userId) {
    return LocalEmotionEntry()
      ..firestoreId = entry.id
      ..userId = userId
      ..date = entry.date
      ..moodLevel = entry.moodLevel
      ..emotions = entry.emotions
      ..notes = entry.notes
      ..needsSync = entry.id == null
      ..pendingOperation = entry.id == null ? 'create' : null
      ..lastModified = DateTime.now();
  }

  /// Convierte al modelo de dominio
  EmotionEntry toDomain() {
    return EmotionEntry(
      id: firestoreId,
      date: date,
      moodLevel: moodLevel,
      emotions: emotions,
      notes: notes,
    );
  }

  /// Marca como sincronizado
  void markAsSynced(String newFirestoreId) {
    firestoreId = newFirestoreId;
    needsSync = false;
    pendingOperation = null;
  }
}
