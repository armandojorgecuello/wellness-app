import 'package:cloud_firestore/cloud_firestore.dart';

class HealthEntry {
  final String? id;
  final DateTime date;
  final double sleepHours;
  final int exerciseMinutes;
  final List<String> meals;
  
  HealthEntry({
    this.id,
    required this.date,
    required this.sleepHours,
    required this.exerciseMinutes,
    required this.meals,
  });
  
  factory HealthEntry.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return HealthEntry(
      id: doc.id,
      date: (data['date'] as Timestamp).toDate(),
      sleepHours: (data['sleep_hours'] ?? 7.0).toDouble(),
      exerciseMinutes: data['exercise_minutes'] ?? 0,
      meals: List<String>.from(data['meals'] ?? []),
    );
  }
  
  Map<String, dynamic> toMap() {
    return {
      'date': Timestamp.fromDate(date),
      'sleep_hours': sleepHours,
      'exercise_minutes': exerciseMinutes,
      'meals': meals,
    };
  }
}
