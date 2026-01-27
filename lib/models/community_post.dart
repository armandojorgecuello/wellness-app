import 'package:cloud_firestore/cloud_firestore.dart';

enum PostType {
  goalCompleted,
  streakMilestone,
  badgeEarned,
  challengeProgress,
}

extension PostTypeExtension on PostType {
  String get value {
    switch (this) {
      case PostType.goalCompleted:
        return 'goal_completed';
      case PostType.streakMilestone:
        return 'streak_milestone';
      case PostType.badgeEarned:
        return 'badge_earned';
      case PostType.challengeProgress:
        return 'challenge_progress';
    }
  }

  static PostType fromString(String value) {
    switch (value) {
      case 'goal_completed':
        return PostType.goalCompleted;
      case 'streak_milestone':
        return PostType.streakMilestone;
      case 'badge_earned':
        return PostType.badgeEarned;
      case 'challenge_progress':
        return PostType.challengeProgress;
      default:
        return PostType.goalCompleted;
    }
  }
}

class CommunityPost {
  final String? id;
  final String authorId;
  final String authorName;
  final String? authorAvatarUrl;
  final PostType type;
  final String title;
  final String? description;
  final String? achievementIcon;
  final Map<String, dynamic>? metadata;
  final DateTime createdAt;
  final int likesCount;
  final int commentsCount;
  final List<String> likedBy;

  CommunityPost({
    this.id,
    required this.authorId,
    required this.authorName,
    this.authorAvatarUrl,
    required this.type,
    required this.title,
    this.description,
    this.achievementIcon,
    this.metadata,
    required this.createdAt,
    this.likesCount = 0,
    this.commentsCount = 0,
    this.likedBy = const [],
  });

  factory CommunityPost.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return CommunityPost(
      id: doc.id,
      authorId: data['author_id'] ?? '',
      authorName: data['author_name'] ?? '',
      authorAvatarUrl: data['author_avatar_url'],
      type: PostTypeExtension.fromString(data['type'] ?? 'goal_completed'),
      title: data['title'] ?? '',
      description: data['description'],
      achievementIcon: data['achievement_icon'],
      metadata: data['metadata'] != null
          ? Map<String, dynamic>.from(data['metadata'])
          : null,
      createdAt: (data['created_at'] as Timestamp?)?.toDate() ?? DateTime.now(),
      likesCount: data['likes_count'] ?? 0,
      commentsCount: data['comments_count'] ?? 0,
      likedBy:
          data['liked_by'] != null ? List<String>.from(data['liked_by']) : [],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'author_id': authorId,
      'author_name': authorName,
      'author_avatar_url': authorAvatarUrl,
      'type': type.value,
      'title': title,
      'description': description,
      'achievement_icon': achievementIcon,
      'metadata': metadata,
      'created_at': Timestamp.fromDate(createdAt),
      'likes_count': likesCount,
      'comments_count': commentsCount,
      'liked_by': likedBy,
    };
  }

  CommunityPost copyWith({
    String? id,
    String? authorId,
    String? authorName,
    String? authorAvatarUrl,
    PostType? type,
    String? title,
    String? description,
    String? achievementIcon,
    Map<String, dynamic>? metadata,
    DateTime? createdAt,
    int? likesCount,
    int? commentsCount,
    List<String>? likedBy,
  }) {
    return CommunityPost(
      id: id ?? this.id,
      authorId: authorId ?? this.authorId,
      authorName: authorName ?? this.authorName,
      authorAvatarUrl: authorAvatarUrl ?? this.authorAvatarUrl,
      type: type ?? this.type,
      title: title ?? this.title,
      description: description ?? this.description,
      achievementIcon: achievementIcon ?? this.achievementIcon,
      metadata: metadata ?? this.metadata,
      createdAt: createdAt ?? this.createdAt,
      likesCount: likesCount ?? this.likesCount,
      commentsCount: commentsCount ?? this.commentsCount,
      likedBy: likedBy ?? this.likedBy,
    );
  }

  bool isLikedBy(String userId) => likedBy.contains(userId);
}
