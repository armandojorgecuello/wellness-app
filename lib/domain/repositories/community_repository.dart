import '../../models/community_post.dart';
import '../../models/support_group.dart';
import '../../models/group_message.dart';
import '../../models/group_post.dart';
import '../../models/weekly_challenge.dart';
import '../../models/challenge_participant.dart';

abstract class CommunityRepository {
  // Posts
  Future<String> createPost(CommunityPost post);
  Stream<List<CommunityPost>> getPostsStream({int limit = 20});
  Future<void> toggleLike(String postId, String userId);
  Future<void> deletePost(String postId);

  // Groups
  Future<String> createGroup(SupportGroup group);
  Stream<List<SupportGroup>> getPublicGroupsStream({int limit = 20});
  Future<List<SupportGroup>> getUserGroups(String userId);
  Future<SupportGroup?> getGroup(String groupId);
  Future<void> joinGroup(String groupId, String userId);
  Future<void> leaveGroup(String groupId, String userId);
  Future<void> deleteGroup(String groupId);

  // Group Messages
  Future<void> sendMessage(String groupId, GroupMessage message);
  Stream<List<GroupMessage>> getMessagesStream(String groupId, {int limit = 50});

  // Group Posts (Feeds)
  Future<String> createGroupPost(String groupId, GroupPost post);
  Stream<List<GroupPost>> getGroupPostsStream(String groupId, {int limit = 50});
  Future<void> toggleGroupPostLike(String groupId, String postId, String userId);
  Future<void> deleteGroupPost(String groupId, String postId);

  // Challenges
  Future<String> createChallenge(WeeklyChallenge challenge);
  Stream<List<WeeklyChallenge>> getActiveChallengesStream();
  Future<WeeklyChallenge?> getChallenge(String challengeId);
  Future<void> joinChallenge(String challengeId, ChallengeParticipant participant);
  Future<ChallengeParticipant?> getParticipant(String challengeId, String userId);
  Future<void> updateProgress(String challengeId, String userId, double progress, {bool isCompleted = false});
  Stream<List<ChallengeParticipant>> getLeaderboardStream(String challengeId, {int limit = 20});
  Future<bool> isUserInChallenge(String challengeId, String userId);
}
