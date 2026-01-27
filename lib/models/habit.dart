import 'package:cloud_firestore/cloud_firestore.dart';

class Habit {
  final String? id;
  final String userId;
  final String name;
  final String? description;
  final String type; // HabitType como string
  final bool isActive;
  final DateTime createdAt;
  final int currentStreak;
  final int longestStreak;
  final DateTime? lastCompletedDate;
  final List<DateTime> completedDates;
  final int? reminderHour;
  final int? reminderMinute;
  
  Habit({
    this.id,
    required this.userId,
    required this.name,
    this.description,
    required this.type,
    this.isActive = true,
    required this.createdAt,
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.lastCompletedDate,
    this.completedDates = const [],
    this.reminderHour,
    this.reminderMinute,
  });
  
  factory Habit.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Habit(
      id: doc.id,
      userId: data['user_id'] ?? '',
      name: data['name'] ?? '',
      description: data['description'],
      type: data['type'] ?? 'custom',
      isActive: data['is_active'] ?? true,
      createdAt: (data['created_at'] as Timestamp?)?.toDate() ?? DateTime.now(),
      currentStreak: data['current_streak'] ?? 0,
      longestStreak: data['longest_streak'] ?? 0,
      lastCompletedDate: (data['last_completed_date'] as Timestamp?)?.toDate(),
      completedDates: (data['completed_dates'] as List<dynamic>?)
          ?.map((e) => (e as Timestamp).toDate())
          .toList() ?? [],
      reminderHour: data['reminder_hour'],
      reminderMinute: data['reminder_minute'],
    );
  }
  
  Map<String, dynamic> toMap() {
    return {
      'user_id': userId,
      'name': name,
      'description': description,
      'type': type,
      'is_active': isActive,
      'created_at': Timestamp.fromDate(createdAt),
      'current_streak': currentStreak,
      'longest_streak': longestStreak,
      'last_completed_date': lastCompletedDate != null ? Timestamp.fromDate(lastCompletedDate!) : null,
      'completed_dates': completedDates.map((d) => Timestamp.fromDate(d)).toList(),
      'reminder_hour': reminderHour,
      'reminder_minute': reminderMinute,
    };
  }
}
