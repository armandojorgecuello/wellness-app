import 'package:cloud_firestore/cloud_firestore.dart';
import 'user_gamification.dart';

enum RewardType {
  badge,
  title,
  avatar,
  theme,
  achievement,
}

enum RewardRarity {
  common,
  rare,
  epic,
  legendary,
}

class VirtualReward {
  final String id;
  final String name;
  final String description;
  final RewardType type;
  final RewardRarity rarity;
  final String icon; // Emoji o nombre de icono
  final int requiredLevel; // Nivel requerido para desbloquear
  final int? requiredPoints; // Puntos requeridos (opcional)
  final int? requiredStreak; // Racha requerida (opcional)
  final int? requiredCheckIns; // Check-ins totales requeridos (opcional)
  final Map<String, dynamic>? metadata; // Datos adicionales (colores, etc.)
  
  VirtualReward({
    required this.id,
    required this.name,
    required this.description,
    required this.type,
    required this.rarity,
    required this.icon,
    this.requiredLevel = 1,
    this.requiredPoints,
    this.requiredStreak,
    this.requiredCheckIns,
    this.metadata,
  });
  
  factory VirtualReward.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return VirtualReward(
      id: doc.id,
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      type: RewardType.values.firstWhere(
        (e) => e.toString().split('.').last == data['type'],
        orElse: () => RewardType.badge,
      ),
      rarity: RewardRarity.values.firstWhere(
        (e) => e.toString().split('.').last == data['rarity'],
        orElse: () => RewardRarity.common,
      ),
      icon: data['icon'] ?? '🏆',
      requiredLevel: data['required_level'] ?? 1,
      requiredPoints: data['required_points'],
      requiredStreak: data['required_streak'],
      requiredCheckIns: data['required_check_ins'],
      metadata: data['metadata'] != null 
          ? Map<String, dynamic>.from(data['metadata']) 
          : null,
    );
  }
  
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'type': type.toString().split('.').last,
      'rarity': rarity.toString().split('.').last,
      'icon': icon,
      'required_level': requiredLevel,
      'required_points': requiredPoints,
      'required_streak': requiredStreak,
      'required_check_ins': requiredCheckIns,
      'metadata': metadata,
    };
  }
  
  // Verifica si el usuario cumple los requisitos para esta recompensa
  bool canUnlock(UserGamification gamification) {
    if (gamification.currentLevel < requiredLevel) return false;
    if (requiredPoints != null && gamification.totalPoints < requiredPoints!) return false;
    if (requiredStreak != null && gamification.currentStreak < requiredStreak!) return false;
    if (requiredCheckIns != null && gamification.totalCheckIns < requiredCheckIns!) return false;
    return true;
  }
}
