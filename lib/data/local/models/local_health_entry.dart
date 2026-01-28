import 'package:isar/isar.dart';
import '../../../models/health_entry.dart';

part 'local_health_entry.g.dart';

/// Modelo local de Isar para HealthEntry.
@collection
class LocalHealthEntry {
  Id id = Isar.autoIncrement;

  String? firestoreId;

  @Index()
  late String userId;

  @Index()
  late DateTime date;

  late double sleepHours;
  late int exerciseMinutes;
  late List<String> meals;

  @Index()
  late bool needsSync;

  String? pendingOperation;
  late DateTime lastModified;

  static LocalHealthEntry fromDomain(HealthEntry entry, String userId) {
    return LocalHealthEntry()
      ..firestoreId = entry.id
      ..userId = userId
      ..date = entry.date
      ..sleepHours = entry.sleepHours
      ..exerciseMinutes = entry.exerciseMinutes
      ..meals = entry.meals
      ..needsSync = entry.id == null
      ..pendingOperation = entry.id == null ? 'create' : null
      ..lastModified = DateTime.now();
  }

  HealthEntry toDomain() {
    return HealthEntry(
      id: firestoreId,
      date: date,
      sleepHours: sleepHours,
      exerciseMinutes: exerciseMinutes,
      meals: meals,
    );
  }

  void markAsSynced(String newFirestoreId) {
    firestoreId = newFirestoreId;
    needsSync = false;
    pendingOperation = null;
  }
}
