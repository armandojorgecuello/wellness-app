import 'package:cloud_firestore/cloud_firestore.dart';

class ChallengeParticipant {
  final String? id;
  final String challengeId;
  final String userId;
  final String userName;
  final String? userAvatarUrl;
  final double currentProgress;
  final DateTime joinedAt;
  final DateTime? completedAt;
  final bool isCompleted;

  ChallengeParticipant({
    this.id,
    required this.challengeId,
    required this.userId,
    required this.userName,
    this.userAvatarUrl,
    this.currentProgress = 0.0,
    required this.joinedAt,
    this.completedAt,
    this.isCompleted = false,
  });

  factory ChallengeParticipant.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ChallengeParticipant(
      id: doc.id,
      challengeId: data['challenge_id'] ?? '',
      userId: data['user_id'] ?? '',
      userName: data['user_name'] ?? '',
      userAvatarUrl: data['user_avatar_url'],
      currentProgress: (data['current_progress'] ?? 0.0).toDouble(),
      joinedAt: (data['joined_at'] as Timestamp?)?.toDate() ?? DateTime.now(),
      completedAt: (data['completed_at'] as Timestamp?)?.toDate(),
      isCompleted: data['is_completed'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'challenge_id': challengeId,
      'user_id': userId,
      'user_name': userName,
      'user_avatar_url': userAvatarUrl,
      'current_progress': currentProgress,
      'joined_at': Timestamp.fromDate(joinedAt),
      'completed_at':
          completedAt != null ? Timestamp.fromDate(completedAt!) : null,
      'is_completed': isCompleted,
    };
  }

  ChallengeParticipant copyWith({
    String? id,
    String? challengeId,
    String? userId,
    String? userName,
    String? userAvatarUrl,
    double? currentProgress,
    DateTime? joinedAt,
    DateTime? completedAt,
    bool? isCompleted,
  }) {
    return ChallengeParticipant(
      id: id ?? this.id,
      challengeId: challengeId ?? this.challengeId,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      userAvatarUrl: userAvatarUrl ?? this.userAvatarUrl,
      currentProgress: currentProgress ?? this.currentProgress,
      joinedAt: joinedAt ?? this.joinedAt,
      completedAt: completedAt ?? this.completedAt,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  double getProgressPercent(double targetValue) {
    if (targetValue <= 0) return 0;
    return (currentProgress / targetValue).clamp(0.0, 1.0);
  }
}
