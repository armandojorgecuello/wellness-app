import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/repositories/community_repository.dart';
import '../../data/repositories/community_repository_impl.dart';
import '../../models/community_post.dart';
import '../../models/support_group.dart';
import '../../models/weekly_challenge.dart';
import '../../models/challenge_participant.dart';
import '../../models/group_message.dart';
import '../../models/group_post.dart';
import '../../services/firestore_service.dart';
import '../../services/challenge_validator.dart';

part 'community_provider.g.dart';

// ============== REPOSITORY PROVIDER ==============

@riverpod
CommunityRepository communityRepository(Ref ref) {
  return CommunityRepositoryImpl(FirestoreService());
}

// ============== POSTS PROVIDER ============== 

@riverpod
Stream<List<CommunityPost>> communityPosts(Ref ref) {
  final repository = ref.watch(communityRepositoryProvider);
  return repository.getPostsStream(limit: 50);
}

@riverpod
class PostActions extends _$PostActions {
  @override
  FutureOr<void> build() {}

  Future<void> createPost(CommunityPost post) async {
    final repository = ref.read(communityRepositoryProvider);
    await repository.createPost(post);
  }

  Future<void> toggleLike(String postId, String userId) async {
    final repository = ref.read(communityRepositoryProvider);
    await repository.toggleLike(postId, userId);
  }

  Future<void> deletePost(String postId) async {
    final repository = ref.read(communityRepositoryProvider);
    await repository.deletePost(postId);
  }
}

// ============== GROUPS PROVIDERS ==============

@riverpod
Stream<List<SupportGroup>> publicGroups(Ref ref) {
  final repository = ref.watch(communityRepositoryProvider);
  return repository.getPublicGroupsStream(limit: 50);
}

@riverpod
Future<List<SupportGroup>> userGroups(Ref ref, String userId) async {
  final repository = ref.watch(communityRepositoryProvider);
  return repository.getUserGroups(userId);
}

@riverpod
class GroupActions extends _$GroupActions {
  @override
  FutureOr<void> build() {}

  Future<String> createGroup(SupportGroup group) async {
    final repository = ref.read(communityRepositoryProvider);
    return await repository.createGroup(group);
  }

  Future<void> joinGroup(String groupId, String userId) async {
    final repository = ref.read(communityRepositoryProvider);
    await repository.joinGroup(groupId, userId);
  }

  Future<void> leaveGroup(String groupId, String userId) async {
    final repository = ref.read(communityRepositoryProvider);
    await repository.leaveGroup(groupId, userId);
  }

  Future<void> deleteGroup(String groupId) async {
    final repository = ref.read(communityRepositoryProvider);
    await repository.deleteGroup(groupId);
  }
}

// ============== GROUP CHAT PROVIDER ==============

@riverpod
Stream<List<GroupMessage>> groupMessages(Ref ref, String groupId) {
  final repository = ref.watch(communityRepositoryProvider);
  return repository.getMessagesStream(groupId, limit: 100);
}

@riverpod
class GroupChatActions extends _$GroupChatActions {
  @override
  FutureOr<void> build() {}

  Future<void> sendMessage(String groupId, GroupMessage message) async {
    final repository = ref.read(communityRepositoryProvider);
    await repository.sendMessage(groupId, message);
  }
}

// ============== CHALLENGES PROVIDERS ==============

@riverpod
Stream<List<WeeklyChallenge>> activeChallenges(Ref ref) {
  final repository = ref.watch(communityRepositoryProvider);
  return repository.getActiveChallengesStream();
}

@riverpod
Stream<List<ChallengeParticipant>> challengeLeaderboard(
  Ref ref,
  String challengeId,
) {
  final repository = ref.watch(communityRepositoryProvider);
  return repository.getLeaderboardStream(challengeId, limit: 50);
}

@riverpod
Future<ChallengeParticipant?> userChallengeParticipation(
  Ref ref,
  String challengeId,
  String userId,
) async {
  final repository = ref.watch(communityRepositoryProvider);
  return repository.getParticipant(challengeId, userId);
}

@riverpod
class ChallengeActions extends _$ChallengeActions {
  @override
  FutureOr<void> build() {}

  Future<String> createChallenge(WeeklyChallenge challenge) async {
    // Validar que el desafío sea saludable antes de crearlo
    final validation = ChallengeValidator.validate(challenge);
    if (!validation.isValid) {
      throw Exception(validation.errorMessage ?? 'El desafío no es válido');
    }
    
    final repository = ref.read(communityRepositoryProvider);
    return await repository.createChallenge(challenge);
  }

  Future<void> joinChallenge(
    String challengeId,
    ChallengeParticipant participant,
  ) async {
    final repository = ref.read(communityRepositoryProvider);
    await repository.joinChallenge(challengeId, participant);
  }

  Future<void> updateProgress(
    String challengeId,
    String userId,
    double progress, {
    bool isCompleted = false,
  }) async {
    final repository = ref.read(communityRepositoryProvider);
    await repository.updateProgress(
      challengeId,
      userId,
      progress,
      isCompleted: isCompleted,
    );
  }

  Future<bool> isUserInChallenge(String challengeId, String userId) async {
    final repository = ref.read(communityRepositoryProvider);
    return await repository.isUserInChallenge(challengeId, userId);
  }
}

// ============== GROUP POSTS PROVIDERS ==============

@riverpod
Stream<List<GroupPost>> groupPosts(Ref ref, String groupId) {
  final repository = ref.watch(communityRepositoryProvider);
  return repository.getGroupPostsStream(groupId, limit: 50);
}

@riverpod
class GroupPostActions extends _$GroupPostActions {
  @override
  FutureOr<void> build() {}

  Future<String> createPost(String groupId, GroupPost post) async {
    final repository = ref.read(communityRepositoryProvider);
    return await repository.createGroupPost(groupId, post);
  }

  Future<void> toggleLike(String groupId, String postId, String userId) async {
    final repository = ref.read(communityRepositoryProvider);
    await repository.toggleGroupPostLike(groupId, postId, userId);
  }

  Future<void> deletePost(String groupId, String postId) async {
    final repository = ref.read(communityRepositoryProvider);
    await repository.deleteGroupPost(groupId, postId);
  }
}
