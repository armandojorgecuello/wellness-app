import 'package:cloud_firestore/cloud_firestore.dart';

class Badge {
  final String? id;
  final String userId;
  final String name;
  final String description;
  final String type; // BadgeType como string
  final String level; // BadgeLevel como string
  final DateTime earnedAt;
  final String icon;
  final Map<String, dynamic>? metadata;
  
  Badge({
    this.id,
    required this.userId,
    required this.name,
    required this.description,
    required this.type,
    required this.level,
    required this.earnedAt,
    required this.icon,
    this.metadata,
  });
  
  factory Badge.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Badge(
      id: doc.id,
      userId: data['user_id'] ?? '',
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      type: data['type'] ?? 'achievement',
      level: data['level'] ?? 'bronze',
      earnedAt: (data['earned_at'] as Timestamp?)?.toDate() ?? DateTime.now(),
      icon: data['icon'] ?? '🏆',
      metadata: data['metadata'] != null ? Map<String, dynamic>.from(data['metadata']) : null,
    );
  }
  
  Map<String, dynamic> toMap() {
    return {
      'user_id': userId,
      'name': name,
      'description': description,
      'type': type,
      'level': level,
      'earned_at': Timestamp.fromDate(earnedAt),
      'icon': icon,
      'metadata': metadata,
    };
  }
}
