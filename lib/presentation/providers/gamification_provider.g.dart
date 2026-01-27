// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'gamification_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$gamificationServiceHash() =>
    r'2990f5770f5a7d915194226f28af39d5a5b090fb';

/// See also [gamificationService].
@ProviderFor(gamificationService)
final gamificationServiceProvider =
    AutoDisposeProvider<GamificationService>.internal(
  gamificationService,
  name: r'gamificationServiceProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$gamificationServiceHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef GamificationServiceRef = AutoDisposeProviderRef<GamificationService>;
String _$userGamificationHash() => r'2c08dab4d61f5109e284cce8ee69bcf8d1c997db';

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

/// See also [userGamification].
@ProviderFor(userGamification)
const userGamificationProvider = UserGamificationFamily();

/// See also [userGamification].
class UserGamificationFamily extends Family<AsyncValue<UserGamification>> {
  /// See also [userGamification].
  const UserGamificationFamily();

  /// See also [userGamification].
  UserGamificationProvider call(
    String userId,
  ) {
    return UserGamificationProvider(
      userId,
    );
  }

  @override
  UserGamificationProvider getProviderOverride(
    covariant UserGamificationProvider provider,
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
  String? get name => r'userGamificationProvider';
}

/// See also [userGamification].
class UserGamificationProvider
    extends AutoDisposeStreamProvider<UserGamification> {
  /// See also [userGamification].
  UserGamificationProvider(
    String userId,
  ) : this._internal(
          (ref) => userGamification(
            ref as UserGamificationRef,
            userId,
          ),
          from: userGamificationProvider,
          name: r'userGamificationProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$userGamificationHash,
          dependencies: UserGamificationFamily._dependencies,
          allTransitiveDependencies:
              UserGamificationFamily._allTransitiveDependencies,
          userId: userId,
        );

  UserGamificationProvider._internal(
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
    Stream<UserGamification> Function(UserGamificationRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: UserGamificationProvider._internal(
        (ref) => create(ref as UserGamificationRef),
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
  AutoDisposeStreamProviderElement<UserGamification> createElement() {
    return _UserGamificationProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is UserGamificationProvider && other.userId == userId;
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
mixin UserGamificationRef on AutoDisposeStreamProviderRef<UserGamification> {
  /// The parameter `userId` of this provider.
  String get userId;
}

class _UserGamificationProviderElement
    extends AutoDisposeStreamProviderElement<UserGamification>
    with UserGamificationRef {
  _UserGamificationProviderElement(super.provider);

  @override
  String get userId => (origin as UserGamificationProvider).userId;
}

String _$gamificationNotifierHash() =>
    r'a9fc4cb6ffcca38d12c90e4d56d99e134066c919';

/// See also [GamificationNotifier].
@ProviderFor(GamificationNotifier)
final gamificationNotifierProvider = AutoDisposeNotifierProvider<
    GamificationNotifier, GamificationState>.internal(
  GamificationNotifier.new,
  name: r'gamificationNotifierProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$gamificationNotifierHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$GamificationNotifier = AutoDisposeNotifier<GamificationState>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
