// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stats_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$averageMoodHash() => r'3acfbaac0e63a522d19437dd9d4cd1ec522d7084';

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

/// See also [averageMood].
@ProviderFor(averageMood)
const averageMoodProvider = AverageMoodFamily();

/// See also [averageMood].
class AverageMoodFamily extends Family<double> {
  /// See also [averageMood].
  const AverageMoodFamily();

  /// See also [averageMood].
  AverageMoodProvider call(
    String userId,
  ) {
    return AverageMoodProvider(
      userId,
    );
  }

  @override
  AverageMoodProvider getProviderOverride(
    covariant AverageMoodProvider provider,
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
  String? get name => r'averageMoodProvider';
}

/// See also [averageMood].
class AverageMoodProvider extends AutoDisposeProvider<double> {
  /// See also [averageMood].
  AverageMoodProvider(
    String userId,
  ) : this._internal(
          (ref) => averageMood(
            ref as AverageMoodRef,
            userId,
          ),
          from: averageMoodProvider,
          name: r'averageMoodProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$averageMoodHash,
          dependencies: AverageMoodFamily._dependencies,
          allTransitiveDependencies:
              AverageMoodFamily._allTransitiveDependencies,
          userId: userId,
        );

  AverageMoodProvider._internal(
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
    double Function(AverageMoodRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: AverageMoodProvider._internal(
        (ref) => create(ref as AverageMoodRef),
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
  AutoDisposeProviderElement<double> createElement() {
    return _AverageMoodProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is AverageMoodProvider && other.userId == userId;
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
mixin AverageMoodRef on AutoDisposeProviderRef<double> {
  /// The parameter `userId` of this provider.
  String get userId;
}

class _AverageMoodProviderElement extends AutoDisposeProviderElement<double>
    with AverageMoodRef {
  _AverageMoodProviderElement(super.provider);

  @override
  String get userId => (origin as AverageMoodProvider).userId;
}

String _$averageSleepHash() => r'8605ae211f654efcbe04f9da7c359510fdf5f79d';

/// See also [averageSleep].
@ProviderFor(averageSleep)
const averageSleepProvider = AverageSleepFamily();

/// See also [averageSleep].
class AverageSleepFamily extends Family<double> {
  /// See also [averageSleep].
  const AverageSleepFamily();

  /// See also [averageSleep].
  AverageSleepProvider call(
    String userId,
  ) {
    return AverageSleepProvider(
      userId,
    );
  }

  @override
  AverageSleepProvider getProviderOverride(
    covariant AverageSleepProvider provider,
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
  String? get name => r'averageSleepProvider';
}

/// See also [averageSleep].
class AverageSleepProvider extends AutoDisposeProvider<double> {
  /// See also [averageSleep].
  AverageSleepProvider(
    String userId,
  ) : this._internal(
          (ref) => averageSleep(
            ref as AverageSleepRef,
            userId,
          ),
          from: averageSleepProvider,
          name: r'averageSleepProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$averageSleepHash,
          dependencies: AverageSleepFamily._dependencies,
          allTransitiveDependencies:
              AverageSleepFamily._allTransitiveDependencies,
          userId: userId,
        );

  AverageSleepProvider._internal(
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
    double Function(AverageSleepRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: AverageSleepProvider._internal(
        (ref) => create(ref as AverageSleepRef),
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
  AutoDisposeProviderElement<double> createElement() {
    return _AverageSleepProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is AverageSleepProvider && other.userId == userId;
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
mixin AverageSleepRef on AutoDisposeProviderRef<double> {
  /// The parameter `userId` of this provider.
  String get userId;
}

class _AverageSleepProviderElement extends AutoDisposeProviderElement<double>
    with AverageSleepRef {
  _AverageSleepProviderElement(super.provider);

  @override
  String get userId => (origin as AverageSleepProvider).userId;
}

String _$averageStressHash() => r'de46a04cc1f384e6c3bf0c1f3096d6f98b529022';

/// See also [averageStress].
@ProviderFor(averageStress)
const averageStressProvider = AverageStressFamily();

/// See also [averageStress].
class AverageStressFamily extends Family<double> {
  /// See also [averageStress].
  const AverageStressFamily();

  /// See also [averageStress].
  AverageStressProvider call(
    String userId,
  ) {
    return AverageStressProvider(
      userId,
    );
  }

  @override
  AverageStressProvider getProviderOverride(
    covariant AverageStressProvider provider,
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
  String? get name => r'averageStressProvider';
}

/// See also [averageStress].
class AverageStressProvider extends AutoDisposeProvider<double> {
  /// See also [averageStress].
  AverageStressProvider(
    String userId,
  ) : this._internal(
          (ref) => averageStress(
            ref as AverageStressRef,
            userId,
          ),
          from: averageStressProvider,
          name: r'averageStressProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$averageStressHash,
          dependencies: AverageStressFamily._dependencies,
          allTransitiveDependencies:
              AverageStressFamily._allTransitiveDependencies,
          userId: userId,
        );

  AverageStressProvider._internal(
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
    double Function(AverageStressRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: AverageStressProvider._internal(
        (ref) => create(ref as AverageStressRef),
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
  AutoDisposeProviderElement<double> createElement() {
    return _AverageStressProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is AverageStressProvider && other.userId == userId;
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
mixin AverageStressRef on AutoDisposeProviderRef<double> {
  /// The parameter `userId` of this provider.
  String get userId;
}

class _AverageStressProviderElement extends AutoDisposeProviderElement<double>
    with AverageStressRef {
  _AverageStressProviderElement(super.provider);

  @override
  String get userId => (origin as AverageStressProvider).userId;
}

String _$totalSpentThisMonthHash() =>
    r'a2694cf81a6653cc44735a1bc784c987e9b85bf8';

/// See also [totalSpentThisMonth].
@ProviderFor(totalSpentThisMonth)
const totalSpentThisMonthProvider = TotalSpentThisMonthFamily();

/// See also [totalSpentThisMonth].
class TotalSpentThisMonthFamily extends Family<double> {
  /// See also [totalSpentThisMonth].
  const TotalSpentThisMonthFamily();

  /// See also [totalSpentThisMonth].
  TotalSpentThisMonthProvider call(
    String userId,
  ) {
    return TotalSpentThisMonthProvider(
      userId,
    );
  }

  @override
  TotalSpentThisMonthProvider getProviderOverride(
    covariant TotalSpentThisMonthProvider provider,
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
  String? get name => r'totalSpentThisMonthProvider';
}

/// See also [totalSpentThisMonth].
class TotalSpentThisMonthProvider extends AutoDisposeProvider<double> {
  /// See also [totalSpentThisMonth].
  TotalSpentThisMonthProvider(
    String userId,
  ) : this._internal(
          (ref) => totalSpentThisMonth(
            ref as TotalSpentThisMonthRef,
            userId,
          ),
          from: totalSpentThisMonthProvider,
          name: r'totalSpentThisMonthProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$totalSpentThisMonthHash,
          dependencies: TotalSpentThisMonthFamily._dependencies,
          allTransitiveDependencies:
              TotalSpentThisMonthFamily._allTransitiveDependencies,
          userId: userId,
        );

  TotalSpentThisMonthProvider._internal(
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
    double Function(TotalSpentThisMonthRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: TotalSpentThisMonthProvider._internal(
        (ref) => create(ref as TotalSpentThisMonthRef),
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
  AutoDisposeProviderElement<double> createElement() {
    return _TotalSpentThisMonthProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is TotalSpentThisMonthProvider && other.userId == userId;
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
mixin TotalSpentThisMonthRef on AutoDisposeProviderRef<double> {
  /// The parameter `userId` of this provider.
  String get userId;
}

class _TotalSpentThisMonthProviderElement
    extends AutoDisposeProviderElement<double> with TotalSpentThisMonthRef {
  _TotalSpentThisMonthProviderElement(super.provider);

  @override
  String get userId => (origin as TotalSpentThisMonthProvider).userId;
}
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
