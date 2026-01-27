import '../../domain/repositories/community_repository.dart';
import '../../models/community_post.dart';
import '../../models/support_group.dart';
import '../../models/group_message.dart';
import '../../models/group_post.dart';
import '../../models/weekly_challenge.dart';
import '../../models/challenge_participant.dart';
import '../../services/firestore_service.dart';

class CommunityRepositoryImpl implements CommunityRepository {
  final FirestoreService _firestoreService;

  CommunityRepositoryImpl(this._firestoreService);

  // ============== POSTS ==============

  @override
  Future<String> createPost(CommunityPost post) async {
    return await _firestoreService.createCommunityPost(post);
  }

  @override
  Stream<List<CommunityPost>> getPostsStream({int limit = 20}) {
    return _firestoreService.getCommunityPostsStream(limit: limit);
  }

  @override
  Future<void> toggleLike(String postId, String userId) async {
    await _firestoreService.togglePostLike(postId, userId);
  }

  @override
  Future<void> deletePost(String postId) async {
    await _firestoreService.deleteCommunityPost(postId);
  }

  // ============== GROUPS ==============

  @override
  Future<String> createGroup(SupportGroup group) async {
    return await _firestoreService.createSupportGroup(group);
  }

  @override
  Stream<List<SupportGroup>> getPublicGroupsStream({int limit = 20}) {
    return _firestoreService.getSupportGroupsStream(limit: limit);
  }

  @override
  Future<List<SupportGroup>> getUserGroups(String userId) async {
    return await _firestoreService.getUserGroups(userId);
  }

  @override
  Future<SupportGroup?> getGroup(String groupId) async {
    return await _firestoreService.getSupportGroup(groupId);
  }

  @override
  Future<void> joinGroup(String groupId, String userId) async {
    await _firestoreService.joinGroup(groupId, userId);
  }

  @override
  Future<void> leaveGroup(String groupId, String userId) async {
    await _firestoreService.leaveGroup(groupId, userId);
  }

  @override
  Future<void> deleteGroup(String groupId) async {
    await _firestoreService.deleteSupportGroup(groupId);
  }

  // ============== GROUP MESSAGES ==============

  @override
  Future<void> sendMessage(String groupId, GroupMessage message) async {
    await _firestoreService.sendGroupMessage(groupId, message);
  }

  @override
  Stream<List<GroupMessage>> getMessagesStream(String groupId, {int limit = 50}) {
    return _firestoreService.getGroupMessagesStream(groupId, limit: limit);
  }

  // ============== GROUP POSTS (FEEDS) ==============

  @override
  Future<String> createGroupPost(String groupId, GroupPost post) async {
    return await _firestoreService.createGroupPost(post);
  }

  @override
  Stream<List<GroupPost>> getGroupPostsStream(String groupId, {int limit = 50}) {
    return _firestoreService.getGroupPostsStream(groupId, limit: limit);
  }

  @override
  Future<void> toggleGroupPostLike(String groupId, String postId, String userId) async {
    await _firestoreService.toggleGroupPostLike(groupId, postId, userId);
  }

  @override
  Future<void> deleteGroupPost(String groupId, String postId) async {
    await _firestoreService.deleteGroupPost(groupId, postId);
  }

  // ============== CHALLENGES ==============

  @override
  Future<String> createChallenge(WeeklyChallenge challenge) async {
    return await _firestoreService.createWeeklyChallenge(challenge);
  }

  @override
  Stream<List<WeeklyChallenge>> getActiveChallengesStream() {
    return _firestoreService.getActiveChallengesStream();
  }

  @override
  Future<WeeklyChallenge?> getChallenge(String challengeId) async {
    return await _firestoreService.getChallenge(challengeId);
  }

  @override
  Future<void> joinChallenge(
    String challengeId,
    ChallengeParticipant participant,
  ) async {
    await _firestoreService.joinChallenge(challengeId, participant);
  }

  @override
  Future<ChallengeParticipant?> getParticipant(
    String challengeId,
    String userId,
  ) async {
    return await _firestoreService.getChallengeParticipant(challengeId, userId);
  }

  @override
  Future<void> updateProgress(
    String challengeId,
    String userId,
    double progress, {
    bool isCompleted = false,
  }) async {
    await _firestoreService.updateChallengeProgress(
      challengeId,
      userId,
      progress,
      isCompleted: isCompleted,
    );
  }

  @override
  Stream<List<ChallengeParticipant>> getLeaderboardStream(
    String challengeId, {
    int limit = 20,
  }) {
    return _firestoreService.getChallengeLeaderboardStream(
      challengeId,
      limit: limit,
    );
  }

  @override
  Future<bool> isUserInChallenge(String challengeId, String userId) async {
    return await _firestoreService.isUserInChallenge(challengeId, userId);
  }
}
