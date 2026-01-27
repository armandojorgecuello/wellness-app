import 'package:cloud_firestore/cloud_firestore.dart';

enum GroupCategory {
  fitness,
  nutrition,
  sleep,
  stress,
  finance,
  mindfulness,
  general,
}

extension GroupCategoryExtension on GroupCategory {
  String get value {
    switch (this) {
      case GroupCategory.fitness:
        return 'fitness';
      case GroupCategory.nutrition:
        return 'nutrition';
      case GroupCategory.sleep:
        return 'sleep';
      case GroupCategory.stress:
        return 'stress';
      case GroupCategory.finance:
        return 'finance';
      case GroupCategory.mindfulness:
        return 'mindfulness';
      case GroupCategory.general:
        return 'general';
    }
  }

  static GroupCategory fromString(String value) {
    switch (value) {
      case 'fitness':
        return GroupCategory.fitness;
      case 'nutrition':
        return GroupCategory.nutrition;
      case 'sleep':
        return GroupCategory.sleep;
      case 'stress':
        return GroupCategory.stress;
      case 'finance':
        return GroupCategory.finance;
      case 'mindfulness':
        return GroupCategory.mindfulness;
      case 'general':
      default:
        return GroupCategory.general;
    }
  }
}

class SupportGroup {
  final String? id;
  final String name;
  final String description;
  final GroupCategory category;
  final String creatorId;
  final String? imageUrl;
  final DateTime createdAt;
  final int membersCount;
  final List<String> memberIds;
  final bool isPublic;
  final String? linkedGoalType;
  final DateTime? lastActivityAt;

  SupportGroup({
    this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.creatorId,
    this.imageUrl,
    required this.createdAt,
    this.membersCount = 0,
    this.memberIds = const [],
    this.isPublic = true,
    this.linkedGoalType,
    this.lastActivityAt,
  });

  factory SupportGroup.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return SupportGroup(
      id: doc.id,
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      category: GroupCategoryExtension.fromString(data['category'] ?? 'general'),
      creatorId: data['creator_id'] ?? '',
      imageUrl: data['image_url'],
      createdAt: (data['created_at'] as Timestamp?)?.toDate() ?? DateTime.now(),
      membersCount: data['members_count'] ?? 0,
      memberIds: data['member_ids'] != null
          ? List<String>.from(data['member_ids'])
          : [],
      isPublic: data['is_public'] ?? true,
      linkedGoalType: data['linked_goal_type'],
      lastActivityAt: (data['last_activity_at'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'category': category.value,
      'creator_id': creatorId,
      'image_url': imageUrl,
      'created_at': Timestamp.fromDate(createdAt),
      'members_count': membersCount,
      'member_ids': memberIds,
      'is_public': isPublic,
      'linked_goal_type': linkedGoalType,
      'last_activity_at':
          lastActivityAt != null ? Timestamp.fromDate(lastActivityAt!) : null,
    };
  }

  SupportGroup copyWith({
    String? id,
    String? name,
    String? description,
    GroupCategory? category,
    String? creatorId,
    String? imageUrl,
    DateTime? createdAt,
    int? membersCount,
    List<String>? memberIds,
    bool? isPublic,
    String? linkedGoalType,
    DateTime? lastActivityAt,
  }) {
    return SupportGroup(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      category: category ?? this.category,
      creatorId: creatorId ?? this.creatorId,
      imageUrl: imageUrl ?? this.imageUrl,
      createdAt: createdAt ?? this.createdAt,
      membersCount: membersCount ?? this.membersCount,
      memberIds: memberIds ?? this.memberIds,
      isPublic: isPublic ?? this.isPublic,
      linkedGoalType: linkedGoalType ?? this.linkedGoalType,
      lastActivityAt: lastActivityAt ?? this.lastActivityAt,
    );
  }

  bool isMember(String userId) => memberIds.contains(userId);
  bool isCreator(String userId) => creatorId == userId;
}
