class HealthEntryEntity {
  final String? id;
  final DateTime date;
  final double sleepHours;
  final int exerciseMinutes;
  final List<String> meals;
  
  const HealthEntryEntity({
    this.id,
    required this.date,
    required this.sleepHours,
    required this.exerciseMinutes,
    required this.meals,
  });
}
