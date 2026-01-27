class EmotionEntryEntity {
  final String? id;
  final DateTime date;
  final double moodLevel;
  final List<String> emotions;
  final String notes;
  
  const EmotionEntryEntity({
    this.id,
    required this.date,
    required this.moodLevel,
    required this.emotions,
    this.notes = '',
  });
}
