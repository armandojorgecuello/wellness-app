import 'package:isar/isar.dart';
import '../../../models/stress_entry.dart';

part 'local_stress_entry.g.dart';

/// Modelo local de Isar para StressEntry.
@collection
class LocalStressEntry {
  Id id = Isar.autoIncrement;

  String? firestoreId;

  @Index()
  late String userId;

  @Index()
  late DateTime date;

  late double level;
  late List<String> triggers;

  @Index()
  late bool needsSync;

  String? pendingOperation;
  late DateTime lastModified;

  static LocalStressEntry fromDomain(StressEntry entry, String userId) {
    return LocalStressEntry()
      ..firestoreId = entry.id
      ..userId = userId
      ..date = entry.date
      ..level = entry.level
      ..triggers = entry.triggers
      ..needsSync = entry.id == null
      ..pendingOperation = entry.id == null ? 'create' : null
      ..lastModified = DateTime.now();
  }

  StressEntry toDomain() {
    return StressEntry(
      id: firestoreId,
      date: date,
      level: level,
      triggers: triggers,
    );
  }

  void markAsSynced(String newFirestoreId) {
    firestoreId = newFirestoreId;
    needsSync = false;
    pendingOperation = null;
  }
}
