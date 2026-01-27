import 'package:cloud_firestore/cloud_firestore.dart';

class Goal {
  final String? id;
  final String userId;
  final String title;
  final String? description;
  final String type; // GoalType como string
  final String frequency; // GoalFrequency como string
  final String status; // GoalStatus como string
  final double targetValue;
  final String? unit;
  final DateTime createdAt;
  final DateTime? completedAt;
  final DateTime? dueDate;
  final int currentStreak;
  final int longestStreak;
  final DateTime? lastCompletedDate;
  
  Goal({
    this.id,
    required this.userId,
    required this.title,
    this.description,
    required this.type,
    required this.frequency,
    required this.status,
    required this.targetValue,
    this.unit,
    required this.createdAt,
    this.completedAt,
    this.dueDate,
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.lastCompletedDate,
  });
  
  factory Goal.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Goal(
      id: doc.id,
      userId: data['user_id'] ?? '',
      title: data['title'] ?? '',
      description: data['description'],
      type: data['type'] ?? 'custom',
      frequency: data['frequency'] ?? 'daily',
      status: data['status'] ?? 'active',
      targetValue: (data['target_value'] ?? 0.0).toDouble(),
      unit: data['unit'],
      createdAt: (data['created_at'] as Timestamp?)?.toDate() ?? DateTime.now(),
      completedAt: (data['completed_at'] as Timestamp?)?.toDate(),
      dueDate: (data['due_date'] as Timestamp?)?.toDate(),
      currentStreak: data['current_streak'] ?? 0,
      longestStreak: data['longest_streak'] ?? 0,
      lastCompletedDate: (data['last_completed_date'] as Timestamp?)?.toDate(),
    );
  }
  
  Map<String, dynamic> toMap() {
    return {
      'user_id': userId,
      'title': title,
      'description': description,
      'type': type,
      'frequency': frequency,
      'status': status,
      'target_value': targetValue,
      'unit': unit,
      'created_at': Timestamp.fromDate(createdAt),
      'completed_at': completedAt != null ? Timestamp.fromDate(completedAt!) : null,
      'due_date': dueDate != null ? Timestamp.fromDate(dueDate!) : null,
      'current_streak': currentStreak,
      'longest_streak': longestStreak,
      'last_completed_date': lastCompletedDate != null ? Timestamp.fromDate(lastCompletedDate!) : null,
    };
  }
}
