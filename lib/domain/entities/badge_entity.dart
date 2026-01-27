/// Tipo de badge
enum BadgeType {
  streak,        // Racha de X días
  goalCompleted, // Objetivo completado
  milestone,     // Hito alcanzado
  consistency,   // Consistencia
  achievement,   // Logro especial
}

/// Nivel del badge
enum BadgeLevel {
  bronze,
  silver,
  gold,
  platinum,
}

class BadgeEntity {
  final String? id;
  final String userId;
  final String name;
  final String description;
  final BadgeType type;
  final BadgeLevel level;
  final DateTime earnedAt;
  final String icon; // Nombre del icono o emoji
  final Map<String, dynamic>? metadata; // Datos adicionales (streak, goalId, etc.)
  
  const BadgeEntity({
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
}
