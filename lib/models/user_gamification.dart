import 'package:cloud_firestore/cloud_firestore.dart';

class UserGamification {
  final String userId;
  final int totalPoints;
  final int currentLevel;
  final int currentLevelPoints; // Puntos en el nivel actual
  final int pointsToNextLevel; // Puntos necesarios para el siguiente nivel
  final int totalCheckIns;
  final int currentStreak; // Racha actual de check-ins diarios
  final int longestStreak; // Racha más larga
  final DateTime? lastCheckInDate;
  final List<String> unlockedRewards; // IDs de recompensas desbloqueadas
  final DateTime createdAt;
  final DateTime updatedAt;
  
  UserGamification({
    required this.userId,
    this.totalPoints = 0,
    this.currentLevel = 1,
    this.currentLevelPoints = 0,
    this.pointsToNextLevel = 100, // Puntos necesarios para nivel 2
    this.totalCheckIns = 0,
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.lastCheckInDate,
    this.unlockedRewards = const [],
    required this.createdAt,
    required this.updatedAt,
  });
  
  factory UserGamification.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserGamification(
      userId: doc.id,
      totalPoints: data['total_points'] ?? 0,
      currentLevel: data['current_level'] ?? 1,
      currentLevelPoints: data['current_level_points'] ?? 0,
      pointsToNextLevel: data['points_to_next_level'] ?? 100,
      totalCheckIns: data['total_check_ins'] ?? 0,
      currentStreak: data['current_streak'] ?? 0,
      longestStreak: data['longest_streak'] ?? 0,
      lastCheckInDate: (data['last_check_in_date'] as Timestamp?)?.toDate(),
      unlockedRewards: List<String>.from(data['unlocked_rewards'] ?? []),
      createdAt: (data['created_at'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updated_at'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
  
  Map<String, dynamic> toMap() {
    return {
      'total_points': totalPoints,
      'current_level': currentLevel,
      'current_level_points': currentLevelPoints,
      'points_to_next_level': pointsToNextLevel,
      'total_check_ins': totalCheckIns,
      'current_streak': currentStreak,
      'longest_streak': longestStreak,
      'last_check_in_date': lastCheckInDate != null 
          ? Timestamp.fromDate(lastCheckInDate!) 
          : null,
      'unlocked_rewards': unlockedRewards,
      'created_at': Timestamp.fromDate(createdAt),
      'updated_at': Timestamp.fromDate(updatedAt),
    };
  }
  
  UserGamification copyWith({
    String? userId,
    int? totalPoints,
    int? currentLevel,
    int? currentLevelPoints,
    int? pointsToNextLevel,
    int? totalCheckIns,
    int? currentStreak,
    int? longestStreak,
    DateTime? lastCheckInDate,
    List<String>? unlockedRewards,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserGamification(
      userId: userId ?? this.userId,
      totalPoints: totalPoints ?? this.totalPoints,
      currentLevel: currentLevel ?? this.currentLevel,
      currentLevelPoints: currentLevelPoints ?? this.currentLevelPoints,
      pointsToNextLevel: pointsToNextLevel ?? this.pointsToNextLevel,
      totalCheckIns: totalCheckIns ?? this.totalCheckIns,
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
      lastCheckInDate: lastCheckInDate ?? this.lastCheckInDate,
      unlockedRewards: unlockedRewards ?? this.unlockedRewards,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
  
  // Calcula el progreso del nivel actual (0.0 a 1.0)
  double get levelProgress {
    if (pointsToNextLevel == 0) return 1.0;
    return (currentLevelPoints / pointsToNextLevel).clamp(0.0, 1.0);
  }
  
  // Verifica si el usuario subió de nivel
  bool get leveledUp {
    return currentLevelPoints >= pointsToNextLevel;
  }
}
