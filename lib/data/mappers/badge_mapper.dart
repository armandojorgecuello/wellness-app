import '../../domain/entities/badge_entity.dart';
import '../../models/badge.dart';

class BadgeMapper {
  static BadgeEntity toEntity(Badge model) {
    return BadgeEntity(
      id: model.id,
      userId: model.userId,
      name: model.name,
      description: model.description,
      type: _stringToBadgeType(model.type),
      level: _stringToBadgeLevel(model.level),
      earnedAt: model.earnedAt,
      icon: model.icon,
      metadata: model.metadata,
    );
  }
  
  static Badge toModel(BadgeEntity entity) {
    return Badge(
      id: entity.id,
      userId: entity.userId,
      name: entity.name,
      description: entity.description,
      type: _badgeTypeToString(entity.type),
      level: _badgeLevelToString(entity.level),
      earnedAt: entity.earnedAt,
      icon: entity.icon,
      metadata: entity.metadata,
    );
  }
  
  static BadgeType _stringToBadgeType(String value) {
    switch (value) {
      case 'streak':
        return BadgeType.streak;
      case 'goalCompleted':
        return BadgeType.goalCompleted;
      case 'milestone':
        return BadgeType.milestone;
      case 'consistency':
        return BadgeType.consistency;
      default:
        return BadgeType.achievement;
    }
  }
  
  static String _badgeTypeToString(BadgeType type) {
    switch (type) {
      case BadgeType.streak:
        return 'streak';
      case BadgeType.goalCompleted:
        return 'goalCompleted';
      case BadgeType.milestone:
        return 'milestone';
      case BadgeType.consistency:
        return 'consistency';
      default:
        return 'achievement';
    }
  }
  
  static BadgeLevel _stringToBadgeLevel(String value) {
    switch (value) {
      case 'silver':
        return BadgeLevel.silver;
      case 'gold':
        return BadgeLevel.gold;
      case 'platinum':
        return BadgeLevel.platinum;
      default:
        return BadgeLevel.bronze;
    }
  }
  
  static String _badgeLevelToString(BadgeLevel level) {
    switch (level) {
      case BadgeLevel.silver:
        return 'silver';
      case BadgeLevel.gold:
        return 'gold';
      case BadgeLevel.platinum:
        return 'platinum';
      default:
        return 'bronze';
    }
  }
}
