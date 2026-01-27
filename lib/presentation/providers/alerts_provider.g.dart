// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'alerts_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$alertsHash() => r'e3a7c46b654cefd31ac8735bdb78ac7adb040044';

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

/// See also [alerts].
@ProviderFor(alerts)
const alertsProvider = AlertsFamily();

/// See also [alerts].
class AlertsFamily extends Family<AsyncValue<List<Alert>>> {
  /// See also [alerts].
  const AlertsFamily();

  /// See also [alerts].
  AlertsProvider call(
    String userId,
  ) {
    return AlertsProvider(
      userId,
    );
  }

  @override
  AlertsProvider getProviderOverride(
    covariant AlertsProvider provider,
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
  String? get name => r'alertsProvider';
}

/// See also [alerts].
class AlertsProvider extends AutoDisposeStreamProvider<List<Alert>> {
  /// See also [alerts].
  AlertsProvider(
    String userId,
  ) : this._internal(
          (ref) => alerts(
            ref as AlertsRef,
            userId,
          ),
          from: alertsProvider,
          name: r'alertsProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$alertsHash,
          dependencies: AlertsFamily._dependencies,
          allTransitiveDependencies: AlertsFamily._allTransitiveDependencies,
          userId: userId,
        );

  AlertsProvider._internal(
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
    Stream<List<Alert>> Function(AlertsRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: AlertsProvider._internal(
        (ref) => create(ref as AlertsRef),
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
  AutoDisposeStreamProviderElement<List<Alert>> createElement() {
    return _AlertsProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is AlertsProvider && other.userId == userId;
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
mixin AlertsRef on AutoDisposeStreamProviderRef<List<Alert>> {
  /// The parameter `userId` of this provider.
  String get userId;
}

class _AlertsProviderElement
    extends AutoDisposeStreamProviderElement<List<Alert>> with AlertsRef {
  _AlertsProviderElement(super.provider);

  @override
  String get userId => (origin as AlertsProvider).userId;
}

String _$alertsNotifierHash() => r'50d75c819af3b6d3a3cdb9ce08dde69cecc4d9fc';

/// See also [AlertsNotifier].
@ProviderFor(AlertsNotifier)
final alertsNotifierProvider =
    AutoDisposeNotifierProvider<AlertsNotifier, AlertsState>.internal(
  AlertsNotifier.new,
  name: r'alertsNotifierProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$alertsNotifierHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$AlertsNotifier = AutoDisposeNotifier<AlertsState>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
