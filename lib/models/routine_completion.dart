import 'package:cloud_firestore/cloud_firestore.dart';

class RoutineCompletion {
  final String? id;
  final String userId;
  final String routineId;
  final String routineTitle;
  final DateTime completedAt;
  final int durationSeconds;
  final bool completed; // Whether they finished the full routine
  final Map<String, dynamic>? metadata; // Additional data like mood before/after

  RoutineCompletion({
    this.id,
    required this.userId,
    required this.routineId,
    required this.routineTitle,
    required this.completedAt,
    required this.durationSeconds,
    this.completed = true,
    this.metadata,
  });

  factory RoutineCompletion.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return RoutineCompletion(
      id: doc.id,
      userId: data['user_id'] ?? '',
      routineId: data['routine_id'] ?? '',
      routineTitle: data['routine_title'] ?? '',
      completedAt: (data['completed_at'] as Timestamp).toDate(),
      durationSeconds: data['duration_seconds'] ?? 0,
      completed: data['completed'] ?? true,
      metadata: data['metadata'] != null ? Map<String, dynamic>.from(data['metadata']) : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'user_id': userId,
      'routine_id': routineId,
      'routine_title': routineTitle,
      'completed_at': Timestamp.fromDate(completedAt),
      'duration_seconds': durationSeconds,
      'completed': completed,
      'metadata': metadata,
    };
  }
}
