class StressEntryEntity {
  final String? id;
  final DateTime date;
  final double level;
  final List<String> triggers;
  
  const StressEntryEntity({
    this.id,
    required this.date,
    required this.level,
    required this.triggers,
  });
}
