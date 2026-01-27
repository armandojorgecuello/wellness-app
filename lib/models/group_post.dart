import 'package:cloud_firestore/cloud_firestore.dart';

class GroupPost {
  final String? id;
  final String groupId;
  final String authorId;
  final String authorName;
  final String? authorAvatarUrl;
  final String content;
  final List<String>? imageUrls;
  final DateTime createdAt;
  final int likesCount;
  final int commentsCount;
  final List<String> likedBy;
  final String? linkedGoalId;
  final String? linkedHabitId;

  GroupPost({
    this.id,
    required this.groupId,
    required this.authorId,
    required this.authorName,
    this.authorAvatarUrl,
    required this.content,
    this.imageUrls,
    required this.createdAt,
    this.likesCount = 0,
    this.commentsCount = 0,
    this.likedBy = const [],
    this.linkedGoalId,
    this.linkedHabitId,
  });

  factory GroupPost.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return GroupPost(
      id: doc.id,
      groupId: data['group_id'] ?? '',
      authorId: data['author_id'] ?? '',
      authorName: data['author_name'] ?? '',
      authorAvatarUrl: data['author_avatar_url'],
      content: data['content'] ?? '',
      imageUrls: data['image_urls'] != null
          ? List<String>.from(data['image_urls'])
          : null,
      createdAt: (data['created_at'] as Timestamp?)?.toDate() ?? DateTime.now(),
      likesCount: data['likes_count'] ?? 0,
      commentsCount: data['comments_count'] ?? 0,
      likedBy: data['liked_by'] != null ? List<String>.from(data['liked_by']) : [],
      linkedGoalId: data['linked_goal_id'],
      linkedHabitId: data['linked_habit_id'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'group_id': groupId,
      'author_id': authorId,
      'author_name': authorName,
      'author_avatar_url': authorAvatarUrl,
      'content': content,
      'image_urls': imageUrls,
      'created_at': Timestamp.fromDate(createdAt),
      'likes_count': likesCount,
      'comments_count': commentsCount,
      'liked_by': likedBy,
      'linked_goal_id': linkedGoalId,
      'linked_habit_id': linkedHabitId,
    };
  }

  GroupPost copyWith({
    String? id,
    String? groupId,
    String? authorId,
    String? authorName,
    String? authorAvatarUrl,
    String? content,
    List<String>? imageUrls,
    DateTime? createdAt,
    int? likesCount,
    int? commentsCount,
    List<String>? likedBy,
    String? linkedGoalId,
    String? linkedHabitId,
  }) {
    return GroupPost(
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      authorId: authorId ?? this.authorId,
      authorName: authorName ?? this.authorName,
      authorAvatarUrl: authorAvatarUrl ?? this.authorAvatarUrl,
      content: content ?? this.content,
      imageUrls: imageUrls ?? this.imageUrls,
      createdAt: createdAt ?? this.createdAt,
      likesCount: likesCount ?? this.likesCount,
      commentsCount: commentsCount ?? this.commentsCount,
      likedBy: likedBy ?? this.likedBy,
      linkedGoalId: linkedGoalId ?? this.linkedGoalId,
      linkedHabitId: linkedHabitId ?? this.linkedHabitId,
    );
  }

  bool isLikedBy(String userId) => likedBy.contains(userId);
}
