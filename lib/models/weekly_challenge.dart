import 'package:cloud_firestore/cloud_firestore.dart';

enum ChallengeType {
  steps,
  sleep,
  meditation,
  checkIn,
  savings,
  hydration,
  custom,
}

extension ChallengeTypeExtension on ChallengeType {
  String get value {
    switch (this) {
      case ChallengeType.steps:
        return 'steps';
      case ChallengeType.sleep:
        return 'sleep';
      case ChallengeType.meditation:
        return 'meditation';
      case ChallengeType.checkIn:
        return 'check_in';
      case ChallengeType.savings:
        return 'savings';
      case ChallengeType.hydration:
        return 'hydration';
      case ChallengeType.custom:
        return 'custom';
    }
  }

  static ChallengeType fromString(String value) {
    switch (value) {
      case 'steps':
        return ChallengeType.steps;
      case 'sleep':
        return ChallengeType.sleep;
      case 'meditation':
        return ChallengeType.meditation;
      case 'check_in':
        return ChallengeType.checkIn;
      case 'savings':
        return ChallengeType.savings;
      case 'hydration':
        return ChallengeType.hydration;
      case 'custom':
      default:
        return ChallengeType.custom;
    }
  }
}

class WeeklyChallenge {
  final String? id;
  final String title;
  final String description;
  final ChallengeType type;
  final double targetValue;
  final String unit;
  final DateTime startDate;
  final DateTime endDate;
  final int participantsCount;
  final bool isActive;
  final String? badgeReward;
  final String? creatorId;

  WeeklyChallenge({
    this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.targetValue,
    required this.unit,
    required this.startDate,
    required this.endDate,
    this.participantsCount = 0,
    this.isActive = true,
    this.badgeReward,
    this.creatorId,
  });

  factory WeeklyChallenge.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return WeeklyChallenge(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      type: ChallengeTypeExtension.fromString(data['type'] ?? 'custom'),
      targetValue: (data['target_value'] ?? 0.0).toDouble(),
      unit: data['unit'] ?? '',
      startDate:
          (data['start_date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      endDate: (data['end_date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      participantsCount: data['participants_count'] ?? 0,
      isActive: data['is_active'] ?? true,
      badgeReward: data['badge_reward'],
      creatorId: data['creator_id'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'type': type.value,
      'target_value': targetValue,
      'unit': unit,
      'start_date': Timestamp.fromDate(startDate),
      'end_date': Timestamp.fromDate(endDate),
      'participants_count': participantsCount,
      'is_active': isActive,
      'badge_reward': badgeReward,
      'creator_id': creatorId,
    };
  }

  WeeklyChallenge copyWith({
    String? id,
    String? title,
    String? description,
    ChallengeType? type,
    double? targetValue,
    String? unit,
    DateTime? startDate,
    DateTime? endDate,
    int? participantsCount,
    bool? isActive,
    String? badgeReward,
    String? creatorId,
  }) {
    return WeeklyChallenge(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      type: type ?? this.type,
      targetValue: targetValue ?? this.targetValue,
      unit: unit ?? this.unit,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      participantsCount: participantsCount ?? this.participantsCount,
      isActive: isActive ?? this.isActive,
      badgeReward: badgeReward ?? this.badgeReward,
      creatorId: creatorId ?? this.creatorId,
    );
  }

  bool get isExpired => DateTime.now().isAfter(endDate);
  int get daysRemaining => endDate.difference(DateTime.now()).inDays;
  double get progressPercent => DateTime.now().difference(startDate).inDays /
      endDate.difference(startDate).inDays;
}
