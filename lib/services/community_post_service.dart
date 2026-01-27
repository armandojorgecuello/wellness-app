import '../models/community_post.dart';
import 'firestore_service.dart';

/// Servicio para crear posts de comunidad automáticamente
/// cuando los usuarios logran objetivos, ganan badges, etc.
class CommunityPostService {
  final FirestoreService _firestoreService;

  CommunityPostService({
    FirestoreService? firestoreService,
  }) : _firestoreService = firestoreService ?? FirestoreService();

  /// Crea un post cuando un usuario completa un objetivo
  Future<void> createGoalCompletedPost({
    required String userId,
    required String userName,
    String? userAvatarUrl,
    required String goalTitle,
    required String goalType,
    double? targetValue,
    String? unit,
  }) async {
    try {
      final post = CommunityPost(
        authorId: userId,
        authorName: userName,
        authorAvatarUrl: userAvatarUrl,
        type: PostType.goalCompleted,
        title: '¡Completé mi objetivo! 🎯',
        description: 'Logré completar: $goalTitle',
        achievementIcon: '🎯',
        metadata: {
          'goal_title': goalTitle,
          'goal_type': goalType,
          if (targetValue != null) 'target_value': targetValue,
          if (unit != null) 'unit': unit,
        },
        createdAt: DateTime.now(),
      );

      await _firestoreService.createCommunityPost(post);
    } catch (e) {
      // Silenciosamente falla si no se puede crear el post
      // No queremos interrumpir el flujo principal
      print('Error creating goal completed post: $e');
    }
  }

  /// Crea un post cuando un usuario alcanza una racha importante
  Future<void> createStreakMilestonePost({
    required String userId,
    required String userName,
    String? userAvatarUrl,
    required int streakDays,
    required String habitName,
  }) async {
    // Solo crear posts para rachas significativas (7, 30, 100 días)
    if (![7, 30, 50, 100, 200, 365].contains(streakDays)) {
      return;
    }

    try {
      final emoji = streakDays >= 365
          ? '🔥🔥🔥'
          : streakDays >= 100
              ? '🔥🔥'
              : streakDays >= 30
                  ? '🔥'
                  : '⭐';

      final post = CommunityPost(
        authorId: userId,
        authorName: userName,
        authorAvatarUrl: userAvatarUrl,
        type: PostType.streakMilestone,
        title: '¡$streakDays días de racha! $emoji',
        description: 'He mantenido mi hábito "$habitName" durante $streakDays días consecutivos',
        achievementIcon: emoji,
        metadata: {
          'streak_days': streakDays,
          'habit_name': habitName,
        },
        createdAt: DateTime.now(),
      );

      await _firestoreService.createCommunityPost(post);
    } catch (e) {
      print('Error creating streak milestone post: $e');
    }
  }

  /// Crea un post cuando un usuario gana un badge
  Future<void> createBadgeEarnedPost({
    required String userId,
    required String userName,
    String? userAvatarUrl,
    required String badgeName,
    required String badgeDescription,
    required String badgeIcon,
    required String badgeLevel,
  }) async {
    try {
      final post = CommunityPost(
        authorId: userId,
        authorName: userName,
        authorAvatarUrl: userAvatarUrl,
        type: PostType.badgeEarned,
        title: '¡Gané un nuevo badge! $badgeIcon',
        description: '$badgeName - $badgeDescription',
        achievementIcon: badgeIcon,
        metadata: {
          'badge_name': badgeName,
          'badge_description': badgeDescription,
          'badge_level': badgeLevel,
        },
        createdAt: DateTime.now(),
      );

      await _firestoreService.createCommunityPost(post);
    } catch (e) {
      print('Error creating badge earned post: $e');
    }
  }

  /// Crea un post cuando un usuario hace progreso significativo en un desafío
  Future<void> createChallengeProgressPost({
    required String userId,
    required String userName,
    String? userAvatarUrl,
    required String challengeTitle,
    required double progress,
    required double targetValue,
    bool isCompleted = false,
  }) async {
    // Solo crear posts cuando se completa o se alcanza el 50% o 75%
    if (!isCompleted && progress < targetValue * 0.5) {
      return;
    }

    try {
      final progressPercent = (progress / targetValue * 100).round();
      final emoji = isCompleted ? '🏆' : progressPercent >= 75 ? '🎯' : '📈';

      final post = CommunityPost(
        authorId: userId,
        authorName: userName,
        authorAvatarUrl: userAvatarUrl,
        type: PostType.challengeProgress,
        title: isCompleted
            ? '¡Completé el desafío! 🏆'
            : '¡$progressPercent% completado! $emoji',
        description: isCompleted
            ? 'Completé el desafío "$challengeTitle"'
            : 'He completado el $progressPercent% del desafío "$challengeTitle"',
        achievementIcon: emoji,
        metadata: {
          'challenge_title': challengeTitle,
          'progress': progress,
          'target_value': targetValue,
          'progress_percent': progressPercent,
          'is_completed': isCompleted,
        },
        createdAt: DateTime.now(),
      );

      await _firestoreService.createCommunityPost(post);
    } catch (e) {
      print('Error creating challenge progress post: $e');
    }
  }
}
