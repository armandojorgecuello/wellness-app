// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'data_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$emotionEntriesHash() => r'd9b1780dcd944efcfbdfc28571583f1a7d8be582';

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

/// See also [emotionEntries].
@ProviderFor(emotionEntries)
const emotionEntriesProvider = EmotionEntriesFamily();

/// See also [emotionEntries].
class EmotionEntriesFamily
    extends Family<AsyncValue<List<EmotionEntryEntity>>> {
  /// See also [emotionEntries].
  const EmotionEntriesFamily();

  /// See also [emotionEntries].
  EmotionEntriesProvider call(
    String userId,
  ) {
    return EmotionEntriesProvider(
      userId,
    );
  }

  @override
  EmotionEntriesProvider getProviderOverride(
    covariant EmotionEntriesProvider provider,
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
  String? get name => r'emotionEntriesProvider';
}

/// See also [emotionEntries].
class EmotionEntriesProvider
    extends AutoDisposeStreamProvider<List<EmotionEntryEntity>> {
  /// See also [emotionEntries].
  EmotionEntriesProvider(
    String userId,
  ) : this._internal(
          (ref) => emotionEntries(
            ref as EmotionEntriesRef,
            userId,
          ),
          from: emotionEntriesProvider,
          name: r'emotionEntriesProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$emotionEntriesHash,
          dependencies: EmotionEntriesFamily._dependencies,
          allTransitiveDependencies:
              EmotionEntriesFamily._allTransitiveDependencies,
          userId: userId,
        );

  EmotionEntriesProvider._internal(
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
    Stream<List<EmotionEntryEntity>> Function(EmotionEntriesRef provider)
        create,
  ) {
    return ProviderOverride(
      origin: this,
      override: EmotionEntriesProvider._internal(
        (ref) => create(ref as EmotionEntriesRef),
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
  AutoDisposeStreamProviderElement<List<EmotionEntryEntity>> createElement() {
    return _EmotionEntriesProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is EmotionEntriesProvider && other.userId == userId;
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
mixin EmotionEntriesRef
    on AutoDisposeStreamProviderRef<List<EmotionEntryEntity>> {
  /// The parameter `userId` of this provider.
  String get userId;
}

class _EmotionEntriesProviderElement
    extends AutoDisposeStreamProviderElement<List<EmotionEntryEntity>>
    with EmotionEntriesRef {
  _EmotionEntriesProviderElement(super.provider);

  @override
  String get userId => (origin as EmotionEntriesProvider).userId;
}

String _$healthEntriesHash() => r'19dd8ce2c83227b4d9185938c20b832f190ad336';

/// See also [healthEntries].
@ProviderFor(healthEntries)
const healthEntriesProvider = HealthEntriesFamily();

/// See also [healthEntries].
class HealthEntriesFamily extends Family<AsyncValue<List<HealthEntryEntity>>> {
  /// See also [healthEntries].
  const HealthEntriesFamily();

  /// See also [healthEntries].
  HealthEntriesProvider call(
    String userId,
  ) {
    return HealthEntriesProvider(
      userId,
    );
  }

  @override
  HealthEntriesProvider getProviderOverride(
    covariant HealthEntriesProvider provider,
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
  String? get name => r'healthEntriesProvider';
}

/// See also [healthEntries].
class HealthEntriesProvider
    extends AutoDisposeStreamProvider<List<HealthEntryEntity>> {
  /// See also [healthEntries].
  HealthEntriesProvider(
    String userId,
  ) : this._internal(
          (ref) => healthEntries(
            ref as HealthEntriesRef,
            userId,
          ),
          from: healthEntriesProvider,
          name: r'healthEntriesProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$healthEntriesHash,
          dependencies: HealthEntriesFamily._dependencies,
          allTransitiveDependencies:
              HealthEntriesFamily._allTransitiveDependencies,
          userId: userId,
        );

  HealthEntriesProvider._internal(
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
    Stream<List<HealthEntryEntity>> Function(HealthEntriesRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: HealthEntriesProvider._internal(
        (ref) => create(ref as HealthEntriesRef),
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
  AutoDisposeStreamProviderElement<List<HealthEntryEntity>> createElement() {
    return _HealthEntriesProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is HealthEntriesProvider && other.userId == userId;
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
mixin HealthEntriesRef
    on AutoDisposeStreamProviderRef<List<HealthEntryEntity>> {
  /// The parameter `userId` of this provider.
  String get userId;
}

class _HealthEntriesProviderElement
    extends AutoDisposeStreamProviderElement<List<HealthEntryEntity>>
    with HealthEntriesRef {
  _HealthEntriesProviderElement(super.provider);

  @override
  String get userId => (origin as HealthEntriesProvider).userId;
}

String _$financeEntriesHash() => r'e8e6356b618ccfe923e7a057f4a80c8b058aeedd';

/// See also [financeEntries].
@ProviderFor(financeEntries)
const financeEntriesProvider = FinanceEntriesFamily();

/// See also [financeEntries].
class FinanceEntriesFamily
    extends Family<AsyncValue<List<FinanceEntryEntity>>> {
  /// See also [financeEntries].
  const FinanceEntriesFamily();

  /// See also [financeEntries].
  FinanceEntriesProvider call(
    String userId,
  ) {
    return FinanceEntriesProvider(
      userId,
    );
  }

  @override
  FinanceEntriesProvider getProviderOverride(
    covariant FinanceEntriesProvider provider,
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
  String? get name => r'financeEntriesProvider';
}

/// See also [financeEntries].
class FinanceEntriesProvider
    extends AutoDisposeStreamProvider<List<FinanceEntryEntity>> {
  /// See also [financeEntries].
  FinanceEntriesProvider(
    String userId,
  ) : this._internal(
          (ref) => financeEntries(
            ref as FinanceEntriesRef,
            userId,
          ),
          from: financeEntriesProvider,
          name: r'financeEntriesProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$financeEntriesHash,
          dependencies: FinanceEntriesFamily._dependencies,
          allTransitiveDependencies:
              FinanceEntriesFamily._allTransitiveDependencies,
          userId: userId,
        );

  FinanceEntriesProvider._internal(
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
    Stream<List<FinanceEntryEntity>> Function(FinanceEntriesRef provider)
        create,
  ) {
    return ProviderOverride(
      origin: this,
      override: FinanceEntriesProvider._internal(
        (ref) => create(ref as FinanceEntriesRef),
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
  AutoDisposeStreamProviderElement<List<FinanceEntryEntity>> createElement() {
    return _FinanceEntriesProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is FinanceEntriesProvider && other.userId == userId;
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
mixin FinanceEntriesRef
    on AutoDisposeStreamProviderRef<List<FinanceEntryEntity>> {
  /// The parameter `userId` of this provider.
  String get userId;
}

class _FinanceEntriesProviderElement
    extends AutoDisposeStreamProviderElement<List<FinanceEntryEntity>>
    with FinanceEntriesRef {
  _FinanceEntriesProviderElement(super.provider);

  @override
  String get userId => (origin as FinanceEntriesProvider).userId;
}

String _$stressEntriesHash() => r'992320c05f184c5396a62d656d88a4c85df2e664';

/// See also [stressEntries].
@ProviderFor(stressEntries)
const stressEntriesProvider = StressEntriesFamily();

/// See also [stressEntries].
class StressEntriesFamily extends Family<AsyncValue<List<StressEntryEntity>>> {
  /// See also [stressEntries].
  const StressEntriesFamily();

  /// See also [stressEntries].
  StressEntriesProvider call(
    String userId,
  ) {
    return StressEntriesProvider(
      userId,
    );
  }

  @override
  StressEntriesProvider getProviderOverride(
    covariant StressEntriesProvider provider,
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
  String? get name => r'stressEntriesProvider';
}

/// See also [stressEntries].
class StressEntriesProvider
    extends AutoDisposeStreamProvider<List<StressEntryEntity>> {
  /// See also [stressEntries].
  StressEntriesProvider(
    String userId,
  ) : this._internal(
          (ref) => stressEntries(
            ref as StressEntriesRef,
            userId,
          ),
          from: stressEntriesProvider,
          name: r'stressEntriesProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$stressEntriesHash,
          dependencies: StressEntriesFamily._dependencies,
          allTransitiveDependencies:
              StressEntriesFamily._allTransitiveDependencies,
          userId: userId,
        );

  StressEntriesProvider._internal(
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
    Stream<List<StressEntryEntity>> Function(StressEntriesRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: StressEntriesProvider._internal(
        (ref) => create(ref as StressEntriesRef),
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
  AutoDisposeStreamProviderElement<List<StressEntryEntity>> createElement() {
    return _StressEntriesProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is StressEntriesProvider && other.userId == userId;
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
mixin StressEntriesRef
    on AutoDisposeStreamProviderRef<List<StressEntryEntity>> {
  /// The parameter `userId` of this provider.
  String get userId;
}

class _StressEntriesProviderElement
    extends AutoDisposeStreamProviderElement<List<StressEntryEntity>>
    with StressEntriesRef {
  _StressEntriesProviderElement(super.provider);

  @override
  String get userId => (origin as StressEntriesProvider).userId;
}

String _$insightsHash() => r'ee4e0cf992786ec384aaa918dcec890414f8a7c0';

/// See also [insights].
@ProviderFor(insights)
const insightsProvider = InsightsFamily();

/// See also [insights].
class InsightsFamily extends Family<AsyncValue<List<InsightEntity>>> {
  /// See also [insights].
  const InsightsFamily();

  /// See also [insights].
  InsightsProvider call(
    String userId,
  ) {
    return InsightsProvider(
      userId,
    );
  }

  @override
  InsightsProvider getProviderOverride(
    covariant InsightsProvider provider,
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
  String? get name => r'insightsProvider';
}

/// See also [insights].
class InsightsProvider extends AutoDisposeStreamProvider<List<InsightEntity>> {
  /// See also [insights].
  InsightsProvider(
    String userId,
  ) : this._internal(
          (ref) => insights(
            ref as InsightsRef,
            userId,
          ),
          from: insightsProvider,
          name: r'insightsProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$insightsHash,
          dependencies: InsightsFamily._dependencies,
          allTransitiveDependencies: InsightsFamily._allTransitiveDependencies,
          userId: userId,
        );

  InsightsProvider._internal(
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
    Stream<List<InsightEntity>> Function(InsightsRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: InsightsProvider._internal(
        (ref) => create(ref as InsightsRef),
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
  AutoDisposeStreamProviderElement<List<InsightEntity>> createElement() {
    return _InsightsProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is InsightsProvider && other.userId == userId;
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
mixin InsightsRef on AutoDisposeStreamProviderRef<List<InsightEntity>> {
  /// The parameter `userId` of this provider.
  String get userId;
}

class _InsightsProviderElement
    extends AutoDisposeStreamProviderElement<List<InsightEntity>>
    with InsightsRef {
  _InsightsProviderElement(super.provider);

  @override
  String get userId => (origin as InsightsProvider).userId;
}

String _$dataNotifierHash() => r'd59b0775db980ac0fb06074fe22cef8987b4186a';

/// See also [DataNotifier].
@ProviderFor(DataNotifier)
final dataNotifierProvider =
    AutoDisposeNotifierProvider<DataNotifier, DataState>.internal(
  DataNotifier.new,
  name: r'dataNotifierProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$dataNotifierHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$DataNotifier = AutoDisposeNotifier<DataState>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
