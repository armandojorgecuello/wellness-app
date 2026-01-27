// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'community_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$communityRepositoryHash() =>
    r'657ac067be19265aa1c773b3f5bf98736070b97d';

/// See also [communityRepository].
@ProviderFor(communityRepository)
final communityRepositoryProvider =
    AutoDisposeProvider<CommunityRepository>.internal(
  communityRepository,
  name: r'communityRepositoryProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$communityRepositoryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef CommunityRepositoryRef = AutoDisposeProviderRef<CommunityRepository>;
String _$communityPostsHash() => r'6cd070f16709468cd3d6e1d268e81a9afeb01d01';

/// See also [communityPosts].
@ProviderFor(communityPosts)
final communityPostsProvider =
    AutoDisposeStreamProvider<List<CommunityPost>>.internal(
  communityPosts,
  name: r'communityPostsProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$communityPostsHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef CommunityPostsRef = AutoDisposeStreamProviderRef<List<CommunityPost>>;
String _$publicGroupsHash() => r'a13b2f787a9f5d3bd1ff634ec6fbfb3820c716e4';

/// See also [publicGroups].
@ProviderFor(publicGroups)
final publicGroupsProvider =
    AutoDisposeStreamProvider<List<SupportGroup>>.internal(
  publicGroups,
  name: r'publicGroupsProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$publicGroupsHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef PublicGroupsRef = AutoDisposeStreamProviderRef<List<SupportGroup>>;
String _$userGroupsHash() => r'c1ab5a2f1fb1065d3487799be9d4ef6a37644adf';

/// Copied from Dart SDK
class _SystemHash {
  _SystemHash._();

  static int combine(int hash, int value) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + value);
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x0007ffff & hash) << 10));
    return hash ^ (hash >> 6);
  }

  static int finish(int hash) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x03ffffff & hash) << 3));
    // ignore: parameter_assignments
    hash = hash ^ (hash >> 11);
    return 0x1fffffff & (hash + ((0x00003fff & hash) << 15));
  }
}

/// See also [userGroups].
@ProviderFor(userGroups)
const userGroupsProvider = UserGroupsFamily();

/// See also [userGroups].
class UserGroupsFamily extends Family<AsyncValue<List<SupportGroup>>> {
  /// See also [userGroups].
  const UserGroupsFamily();

  /// See also [userGroups].
  UserGroupsProvider call(
    String userId,
  ) {
    return UserGroupsProvider(
      userId,
    );
  }

  @override
  UserGroupsProvider getProviderOverride(
    covariant UserGroupsProvider provider,
  ) {
    return call(
      provider.userId,
    );
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'userGroupsProvider';
}

/// See also [userGroups].
class UserGroupsProvider extends AutoDisposeFutureProvider<List<SupportGroup>> {
  /// See also [userGroups].
  UserGroupsProvider(
    String userId,
  ) : this._internal(
          (ref) => userGroups(
            ref as UserGroupsRef,
            userId,
          ),
          from: userGroupsProvider,
          name: r'userGroupsProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$userGroupsHash,
          dependencies: UserGroupsFamily._dependencies,
          allTransitiveDependencies:
              UserGroupsFamily._allTransitiveDependencies,
          userId: userId,
        );

  UserGroupsProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.userId,
  }) : super.internal();

  final String userId;

  @override
  Override overrideWith(
    FutureOr<List<SupportGroup>> Function(UserGroupsRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: UserGroupsProvider._internal(
        (ref) => create(ref as UserGroupsRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        userId: userId,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<List<SupportGroup>> createElement() {
    return _UserGroupsProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is UserGroupsProvider && other.userId == userId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, userId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin UserGroupsRef on AutoDisposeFutureProviderRef<List<SupportGroup>> {
  /// The parameter `userId` of this provider.
  String get userId;
}

class _UserGroupsProviderElement
    extends AutoDisposeFutureProviderElement<List<SupportGroup>>
    with UserGroupsRef {
  _UserGroupsProviderElement(super.provider);

  @override
  String get userId => (origin as UserGroupsProvider).userId;
}

String _$groupMessagesHash() => r'809135586ec0f08e57bd290fbaf9c0e30f6e5b35';

/// See also [groupMessages].
@ProviderFor(groupMessages)
const groupMessagesProvider = GroupMessagesFamily();

/// See also [groupMessages].
class GroupMessagesFamily extends Family<AsyncValue<List<GroupMessage>>> {
  /// See also [groupMessages].
  const GroupMessagesFamily();

  /// See also [groupMessages].
  GroupMessagesProvider call(
    String groupId,
  ) {
    return GroupMessagesProvider(
      groupId,
    );
  }

  @override
  GroupMessagesProvider getProviderOverride(
    covariant GroupMessagesProvider provider,
  ) {
    return call(
      provider.groupId,
    );
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'groupMessagesProvider';
}

/// See also [groupMessages].
class GroupMessagesProvider
    extends AutoDisposeStreamProvider<List<GroupMessage>> {
  /// See also [groupMessages].
  GroupMessagesProvider(
    String groupId,
  ) : this._internal(
          (ref) => groupMessages(
            ref as GroupMessagesRef,
            groupId,
          ),
          from: groupMessagesProvider,
          name: r'groupMessagesProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$groupMessagesHash,
          dependencies: GroupMessagesFamily._dependencies,
          allTransitiveDependencies:
              GroupMessagesFamily._allTransitiveDependencies,
          groupId: groupId,
        );

  GroupMessagesProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.groupId,
  }) : super.internal();

  final String groupId;

  @override
  Override overrideWith(
    Stream<List<GroupMessage>> Function(GroupMessagesRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: GroupMessagesProvider._internal(
        (ref) => create(ref as GroupMessagesRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        groupId: groupId,
      ),
    );
  }

  @override
  AutoDisposeStreamProviderElement<List<GroupMessage>> createElement() {
    return _GroupMessagesProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is GroupMessagesProvider && other.groupId == groupId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, groupId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin GroupMessagesRef on AutoDisposeStreamProviderRef<List<GroupMessage>> {
  /// The parameter `groupId` of this provider.
  String get groupId;
}

class _GroupMessagesProviderElement
    extends AutoDisposeStreamProviderElement<List<GroupMessage>>
    with GroupMessagesRef {
  _GroupMessagesProviderElement(super.provider);

  @override
  String get groupId => (origin as GroupMessagesProvider).groupId;
}

String _$activeChallengesHash() => r'53d34c87c20ea3716162a2afbd0fed272e347f94';

/// See also [activeChallenges].
@ProviderFor(activeChallenges)
final activeChallengesProvider =
    AutoDisposeStreamProvider<List<WeeklyChallenge>>.internal(
  activeChallenges,
  name: r'activeChallengesProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$activeChallengesHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef ActiveChallengesRef
    = AutoDisposeStreamProviderRef<List<WeeklyChallenge>>;
String _$challengeLeaderboardHash() =>
    r'885b9244edfc7259d58fbd21c39852f93eb4f7ea';

/// See also [challengeLeaderboard].
@ProviderFor(challengeLeaderboard)
const challengeLeaderboardProvider = ChallengeLeaderboardFamily();

/// See also [challengeLeaderboard].
class ChallengeLeaderboardFamily
    extends Family<AsyncValue<List<ChallengeParticipant>>> {
  /// See also [challengeLeaderboard].
  const ChallengeLeaderboardFamily();

  /// See also [challengeLeaderboard].
  ChallengeLeaderboardProvider call(
    String challengeId,
  ) {
    return ChallengeLeaderboardProvider(
      challengeId,
    );
  }

  @override
  ChallengeLeaderboardProvider getProviderOverride(
    covariant ChallengeLeaderboardProvider provider,
  ) {
    return call(
      provider.challengeId,
    );
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'challengeLeaderboardProvider';
}

/// See also [challengeLeaderboard].
class ChallengeLeaderboardProvider
    extends AutoDisposeStreamProvider<List<ChallengeParticipant>> {
  /// See also [challengeLeaderboard].
  ChallengeLeaderboardProvider(
    String challengeId,
  ) : this._internal(
          (ref) => challengeLeaderboard(
            ref as ChallengeLeaderboardRef,
            challengeId,
          ),
          from: challengeLeaderboardProvider,
          name: r'challengeLeaderboardProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$challengeLeaderboardHash,
          dependencies: ChallengeLeaderboardFamily._dependencies,
          allTransitiveDependencies:
              ChallengeLeaderboardFamily._allTransitiveDependencies,
          challengeId: challengeId,
        );

  ChallengeLeaderboardProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.challengeId,
  }) : super.internal();

  final String challengeId;

  @override
  Override overrideWith(
    Stream<List<ChallengeParticipant>> Function(
            ChallengeLeaderboardRef provider)
        create,
  ) {
    return ProviderOverride(
      origin: this,
      override: ChallengeLeaderboardProvider._internal(
        (ref) => create(ref as ChallengeLeaderboardRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        challengeId: challengeId,
      ),
    );
  }

  @override
  AutoDisposeStreamProviderElement<List<ChallengeParticipant>> createElement() {
    return _ChallengeLeaderboardProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is ChallengeLeaderboardProvider &&
        other.challengeId == challengeId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, challengeId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin ChallengeLeaderboardRef
    on AutoDisposeStreamProviderRef<List<ChallengeParticipant>> {
  /// The parameter `challengeId` of this provider.
  String get challengeId;
}

class _ChallengeLeaderboardProviderElement
    extends AutoDisposeStreamProviderElement<List<ChallengeParticipant>>
    with ChallengeLeaderboardRef {
  _ChallengeLeaderboardProviderElement(super.provider);

  @override
  String get challengeId =>
      (origin as ChallengeLeaderboardProvider).challengeId;
}

String _$userChallengeParticipationHash() =>
    r'358f8c3fec6ac84deeaf90aa0b7e0773ceaec3ab';

/// See also [userChallengeParticipation].
@ProviderFor(userChallengeParticipation)
const userChallengeParticipationProvider = UserChallengeParticipationFamily();

/// See also [userChallengeParticipation].
class UserChallengeParticipationFamily
    extends Family<AsyncValue<ChallengeParticipant?>> {
  /// See also [userChallengeParticipation].
  const UserChallengeParticipationFamily();

  /// See also [userChallengeParticipation].
  UserChallengeParticipationProvider call(
    String challengeId,
    String userId,
  ) {
    return UserChallengeParticipationProvider(
      challengeId,
      userId,
    );
  }

  @override
  UserChallengeParticipationProvider getProviderOverride(
    covariant UserChallengeParticipationProvider provider,
  ) {
    return call(
      provider.challengeId,
      provider.userId,
    );
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'userChallengeParticipationProvider';
}

/// See also [userChallengeParticipation].
class UserChallengeParticipationProvider
    extends AutoDisposeFutureProvider<ChallengeParticipant?> {
  /// See also [userChallengeParticipation].
  UserChallengeParticipationProvider(
    String challengeId,
    String userId,
  ) : this._internal(
          (ref) => userChallengeParticipation(
            ref as UserChallengeParticipationRef,
            challengeId,
            userId,
          ),
          from: userChallengeParticipationProvider,
          name: r'userChallengeParticipationProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$userChallengeParticipationHash,
          dependencies: UserChallengeParticipationFamily._dependencies,
          allTransitiveDependencies:
              UserChallengeParticipationFamily._allTransitiveDependencies,
          challengeId: challengeId,
          userId: userId,
        );

  UserChallengeParticipationProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.challengeId,
    required this.userId,
  }) : super.internal();

  final String challengeId;
  final String userId;

  @override
  Override overrideWith(
    FutureOr<ChallengeParticipant?> Function(
            UserChallengeParticipationRef provider)
        create,
  ) {
    return ProviderOverride(
      origin: this,
      override: UserChallengeParticipationProvider._internal(
        (ref) => create(ref as UserChallengeParticipationRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        challengeId: challengeId,
        userId: userId,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<ChallengeParticipant?> createElement() {
    return _UserChallengeParticipationProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is UserChallengeParticipationProvider &&
        other.challengeId == challengeId &&
        other.userId == userId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, challengeId.hashCode);
    hash = _SystemHash.combine(hash, userId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin UserChallengeParticipationRef
    on AutoDisposeFutureProviderRef<ChallengeParticipant?> {
  /// The parameter `challengeId` of this provider.
  String get challengeId;

  /// The parameter `userId` of this provider.
  String get userId;
}

class _UserChallengeParticipationProviderElement
    extends AutoDisposeFutureProviderElement<ChallengeParticipant?>
    with UserChallengeParticipationRef {
  _UserChallengeParticipationProviderElement(super.provider);

  @override
  String get challengeId =>
      (origin as UserChallengeParticipationProvider).challengeId;
  @override
  String get userId => (origin as UserChallengeParticipationProvider).userId;
}

String _$groupPostsHash() => r'e7b4327c94d9611effae10b0515b545713a515f4';

/// See also [groupPosts].
@ProviderFor(groupPosts)
const groupPostsProvider = GroupPostsFamily();

/// See also [groupPosts].
class GroupPostsFamily extends Family<AsyncValue<List<GroupPost>>> {
  /// See also [groupPosts].
  const GroupPostsFamily();

  /// See also [groupPosts].
  GroupPostsProvider call(
    String groupId,
  ) {
    return GroupPostsProvider(
      groupId,
    );
  }

  @override
  GroupPostsProvider getProviderOverride(
    covariant GroupPostsProvider provider,
  ) {
    return call(
      provider.groupId,
    );
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'groupPostsProvider';
}

/// See also [groupPosts].
class GroupPostsProvider extends AutoDisposeStreamProvider<List<GroupPost>> {
  /// See also [groupPosts].
  GroupPostsProvider(
    String groupId,
  ) : this._internal(
          (ref) => groupPosts(
            ref as GroupPostsRef,
            groupId,
          ),
          from: groupPostsProvider,
          name: r'groupPostsProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$groupPostsHash,
          dependencies: GroupPostsFamily._dependencies,
          allTransitiveDependencies:
              GroupPostsFamily._allTransitiveDependencies,
          groupId: groupId,
        );

  GroupPostsProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.groupId,
  }) : super.internal();

  final String groupId;

  @override
  Override overrideWith(
    Stream<List<GroupPost>> Function(GroupPostsRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: GroupPostsProvider._internal(
        (ref) => create(ref as GroupPostsRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        groupId: groupId,
      ),
    );
  }

  @override
  AutoDisposeStreamProviderElement<List<GroupPost>> createElement() {
    return _GroupPostsProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is GroupPostsProvider && other.groupId == groupId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, groupId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin GroupPostsRef on AutoDisposeStreamProviderRef<List<GroupPost>> {
  /// The parameter `groupId` of this provider.
  String get groupId;
}

class _GroupPostsProviderElement
    extends AutoDisposeStreamProviderElement<List<GroupPost>>
    with GroupPostsRef {
  _GroupPostsProviderElement(super.provider);

  @override
  String get groupId => (origin as GroupPostsProvider).groupId;
}

String _$postActionsHash() => r'ba7bbd0a21899eff761cd4020db47574221b3116';

/// See also [PostActions].
@ProviderFor(PostActions)
final postActionsProvider =
    AutoDisposeAsyncNotifierProvider<PostActions, void>.internal(
  PostActions.new,
  name: r'postActionsProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$postActionsHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$PostActions = AutoDisposeAsyncNotifier<void>;
String _$groupActionsHash() => r'21a9efd4a1afa526f1687f6be9d331e258689ef3';

/// See also [GroupActions].
@ProviderFor(GroupActions)
final groupActionsProvider =
    AutoDisposeAsyncNotifierProvider<GroupActions, void>.internal(
  GroupActions.new,
  name: r'groupActionsProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$groupActionsHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$GroupActions = AutoDisposeAsyncNotifier<void>;
String _$groupChatActionsHash() => r'37b4fa41c7ac6267dafc1960fb99ff27085f992e';

/// See also [GroupChatActions].
@ProviderFor(GroupChatActions)
final groupChatActionsProvider =
    AutoDisposeAsyncNotifierProvider<GroupChatActions, void>.internal(
  GroupChatActions.new,
  name: r'groupChatActionsProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$groupChatActionsHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$GroupChatActions = AutoDisposeAsyncNotifier<void>;
String _$challengeActionsHash() => r'0e7a7dddd5153388020f57d06b71bbbb104f4de8';

/// See also [ChallengeActions].
@ProviderFor(ChallengeActions)
final challengeActionsProvider =
    AutoDisposeAsyncNotifierProvider<ChallengeActions, void>.internal(
  ChallengeActions.new,
  name: r'challengeActionsProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$challengeActionsHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$ChallengeActions = AutoDisposeAsyncNotifier<void>;
String _$groupPostActionsHash() => r'312d2ec189641c915657302927c2bed4ca71eb1c';

/// See also [GroupPostActions].
@ProviderFor(GroupPostActions)
final groupPostActionsProvider =
    AutoDisposeAsyncNotifierProvider<GroupPostActions, void>.internal(
  GroupPostActions.new,
  name: r'groupPostActionsProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$groupPostActionsHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$GroupPostActions = AutoDisposeAsyncNotifier<void>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
