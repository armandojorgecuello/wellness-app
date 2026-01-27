import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_gamification.dart';
import '../models/virtual_reward.dart';
import 'error_handler.dart';

class GamificationService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  // Configuración de puntos
  static const int pointsPerCheckIn = 10;
  static const int bonusPointsForStreak = 5; // Bonus por cada día de racha
  static const int maxStreakBonus = 50; // Máximo bonus por racha
  
  // Configuración de niveles
  // Fórmula: puntos para nivel N = basePoints * (multiplier ^ (N-1))
  static const int basePointsForLevel = 100;
  static const double levelMultiplier = 1.5;
  
  /// Calcula los puntos totales necesarios para alcanzar un nivel específico
  int calculateTotalPointsForLevel(int level) {
    if (level <= 1) return 0;
    
    int totalPoints = 0;
    for (int i = 2; i <= level; i++) {
      // Puntos necesarios para subir del nivel i-1 al nivel i
      int pointsForThisLevel = (basePointsForLevel * 
          (levelMultiplier * (i - 2))).round();
      totalPoints += pointsForThisLevel;
    }
    return totalPoints;
  }
  
  /// Calcula el nivel basado en los puntos totales
  int calculateLevelFromPoints(int totalPoints) {
    if (totalPoints < basePointsForLevel) return 1;
    
    int level = 1;
    int accumulatedPoints = 0;
    
    while (accumulatedPoints <= totalPoints) {
      level++;
      int pointsNeeded = calculateTotalPointsForLevel(level);
      if (pointsNeeded > totalPoints) {
        level--;
        break;
      }
      accumulatedPoints = pointsNeeded;
    }
    
    return level;
  }
  
  /// Obtiene o crea el perfil de gamificación del usuario
  Future<UserGamification> getUserGamification(String userId) async {
    try {
      final doc = await _firestore
          .collection('users')
          .doc(userId)
          .collection('gamification')
          .doc('profile')
          .get();
      
      if (doc.exists) {
        return UserGamification.fromFirestore(doc);
      } else {
        // Crear perfil inicial
        final now = DateTime.now();
        final initialGamification = UserGamification(
          userId: userId,
          createdAt: now,
          updatedAt: now,
        );
        await _firestore
            .collection('users')
            .doc(userId)
            .collection('gamification')
            .doc('profile')
            .set(initialGamification.toMap());
        return initialGamification;
      }
    } catch (e, stackTrace) {
      ErrorHandler.logError('GamificationService.getUserGamification', e, stackTrace);
      rethrow;
    }
  }
  
  /// Stream del perfil de gamificación
  Stream<UserGamification> getUserGamificationStream(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('gamification')
        .doc('profile')
        .snapshots()
        .map((doc) {
      if (doc.exists) {
        return UserGamification.fromFirestore(doc);
      } else {
        final now = DateTime.now();
        return UserGamification(
          userId: userId,
          createdAt: now,
          updatedAt: now,
        );
      }
    });
  }
  
  /// Otorga puntos por completar un check-in
  Future<GamificationResult> awardCheckInPoints(String userId) async {
    try {
      final gamification = await getUserGamification(userId);
      final now = DateTime.now();
      
      // Calcular puntos base
      int pointsEarned = pointsPerCheckIn;
      
      // Calcular racha
      int newStreak = gamification.currentStreak;
      int newLongestStreak = gamification.longestStreak;
      
      if (gamification.lastCheckInDate != null) {
        final lastDate = gamification.lastCheckInDate!;
        final daysDifference = now.difference(lastDate).inDays;
        
        if (daysDifference == 1) {
          // Racha continúa
          newStreak = gamification.currentStreak + 1;
        } else if (daysDifference > 1) {
          // Racha rota
          newStreak = 1;
        }
        // Si daysDifference == 0, es el mismo día, no hacemos nada
      } else {
        // Primer check-in
        newStreak = 1;
      }
      
      // Actualizar racha más larga
      if (newStreak > newLongestStreak) {
        newLongestStreak = newStreak;
      }
      
      // Bonus por racha (máximo 50 puntos)
      int streakBonus = (newStreak * bonusPointsForStreak).clamp(0, maxStreakBonus);
      pointsEarned += streakBonus;
      
      // Calcular nuevos puntos y nivel
      int newTotalPoints = gamification.totalPoints + pointsEarned;
      int newLevel = calculateLevelFromPoints(newTotalPoints);
      
      // Calcular puntos del nivel actual
      int pointsForCurrentLevel = calculateTotalPointsForLevel(newLevel);
      int pointsForNextLevel = calculateTotalPointsForLevel(newLevel + 1);
      int currentLevelPoints = newTotalPoints - pointsForCurrentLevel;
      int pointsToNextLevel = (pointsForNextLevel - newTotalPoints).clamp(0, 999999);
      
      // Verificar si subió de nivel
      bool leveledUp = newLevel > gamification.currentLevel;
      
      // Actualizar gamificación
      final updatedGamification = gamification.copyWith(
        totalPoints: newTotalPoints,
        currentLevel: newLevel,
        currentLevelPoints: currentLevelPoints,
        pointsToNextLevel: pointsToNextLevel,
        totalCheckIns: gamification.totalCheckIns + 1,
        currentStreak: newStreak,
        longestStreak: newLongestStreak,
        lastCheckInDate: now,
        updatedAt: now,
      );
      
      // Guardar en Firestore
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('gamification')
          .doc('profile')
          .set(updatedGamification.toMap());
      
      // Verificar recompensas desbloqueadas
      final newRewards = await checkAndUnlockRewards(userId, updatedGamification);
      
      return GamificationResult(
        pointsEarned: pointsEarned,
        newTotalPoints: newTotalPoints,
        newLevel: newLevel,
        leveledUp: leveledUp,
        newStreak: newStreak,
        unlockedRewards: newRewards,
      );
    } catch (e, stackTrace) {
      ErrorHandler.logError('GamificationService.awardCheckInPoints', e, stackTrace);
      rethrow;
    }
  }
  
  /// Verifica y desbloquea recompensas basadas en el progreso
  Future<List<VirtualReward>> checkAndUnlockRewards(
    String userId,
    UserGamification gamification,
  ) async {
    try {
      final unlockedRewards = <VirtualReward>[];
      
      // Obtener todas las recompensas disponibles
      final rewardsSnapshot = await _firestore
          .collection('rewards')
          .get();
      
      for (var doc in rewardsSnapshot.docs) {
        final reward = VirtualReward.fromFirestore(doc);
        
        // Verificar si ya está desbloqueada
        if (gamification.unlockedRewards.contains(reward.id)) {
          continue;
        }
        
        // Verificar si cumple los requisitos
        if (reward.canUnlock(gamification)) {
          // Desbloquear recompensa
          await _firestore
              .collection('users')
              .doc(userId)
              .collection('gamification')
              .doc('profile')
              .update({
            'unlocked_rewards': FieldValue.arrayUnion([reward.id]),
          });
          
          // Crear badge para el usuario
          await _firestore
              .collection('users')
              .doc(userId)
              .collection('badges')
              .add({
            'user_id': userId,
            'name': reward.name,
            'description': reward.description,
            'type': 'virtual_reward',
            'level': reward.rarity.toString().split('.').last,
            'earned_at': FieldValue.serverTimestamp(),
            'icon': reward.icon,
            'metadata': {
              'reward_id': reward.id,
              'reward_type': reward.type.toString().split('.').last,
            },
          });
          
          unlockedRewards.add(reward);
        }
      }
      
      return unlockedRewards;
    } catch (e, stackTrace) {
      ErrorHandler.logError('GamificationService.checkAndUnlockRewards', e, stackTrace);
      return [];
    }
  }
  
  /// Obtiene todas las recompensas desbloqueadas del usuario
  Future<List<VirtualReward>> getUnlockedRewards(String userId) async {
    try {
      final gamification = await getUserGamification(userId);
      
      if (gamification.unlockedRewards.isEmpty) {
        return [];
      }
      
      final rewardsSnapshot = await _firestore
          .collection('rewards')
          .where(FieldPath.documentId, whereIn: gamification.unlockedRewards)
          .get();
      
      return rewardsSnapshot.docs
          .map((doc) => VirtualReward.fromFirestore(doc))
          .toList();
    } catch (e, stackTrace) {
      ErrorHandler.logError('GamificationService.getUnlockedRewards', e, stackTrace);
      return [];
    }
  }
  
  /// Inicializa recompensas predeterminadas en Firestore
  Future<void> initializeDefaultRewards() async {
    try {
      final defaultRewards = [
        VirtualReward(
          id: 'first_checkin',
          name: 'Primer Paso',
          description: 'Completa tu primer check-in',
          type: RewardType.achievement,
          rarity: RewardRarity.common,
          icon: '🎯',
          requiredCheckIns: 1,
        ),
        VirtualReward(
          id: 'week_streak',
          name: 'Semana Consistente',
          description: 'Mantén una racha de 7 días',
          type: RewardType.badge,
          rarity: RewardRarity.rare,
          icon: '🔥',
          requiredStreak: 7,
        ),
        VirtualReward(
          id: 'month_streak',
          name: 'Mes Perfecto',
          description: 'Mantén una racha de 30 días',
          type: RewardType.badge,
          rarity: RewardRarity.epic,
          icon: '⭐',
          requiredStreak: 30,
        ),
        VirtualReward(
          id: 'level_5',
          name: 'Explorador',
          description: 'Alcanza el nivel 5',
          type: RewardType.title,
          rarity: RewardRarity.common,
          icon: '🧭',
          requiredLevel: 5,
        ),
        VirtualReward(
          id: 'level_10',
          name: 'Maestro',
          description: 'Alcanza el nivel 10',
          type: RewardType.title,
          rarity: RewardRarity.rare,
          icon: '👑',
          requiredLevel: 10,
        ),
        VirtualReward(
          id: 'level_20',
          name: 'Leyenda',
          description: 'Alcanza el nivel 20',
          type: RewardType.title,
          rarity: RewardRarity.legendary,
          icon: '🌟',
          requiredLevel: 20,
        ),
        VirtualReward(
          id: 'hundred_checkins',
          name: 'Centurión',
          description: 'Completa 100 check-ins',
          type: RewardType.achievement,
          rarity: RewardRarity.epic,
          icon: '💯',
          requiredCheckIns: 100,
        ),
      ];
      
      final batch = _firestore.batch();
      
      for (var reward in defaultRewards) {
        final docRef = _firestore.collection('rewards').doc(reward.id);
        batch.set(docRef, reward.toMap(), SetOptions(merge: true));
      }
      
      await batch.commit();
    } catch (e, stackTrace) {
      ErrorHandler.logError('GamificationService.initializeDefaultRewards', e, stackTrace);
      // No relanzamos el error, es opcional
    }
  }
}

/// Resultado de otorgar puntos por check-in
class GamificationResult {
  final int pointsEarned;
  final int newTotalPoints;
  final int newLevel;
  final bool leveledUp;
  final int newStreak;
  final List<VirtualReward> unlockedRewards;
  
  GamificationResult({
    required this.pointsEarned,
    required this.newTotalPoints,
    required this.newLevel,
    required this.leveledUp,
    required this.newStreak,
    this.unlockedRewards = const [],
  });
}
