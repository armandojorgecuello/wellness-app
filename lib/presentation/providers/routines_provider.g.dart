// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'routines_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$cloudFunctionsServiceHash() =>
    r'ffd40613017b6d6dd5036b14c924ef6f1e23c52b';

/// See also [cloudFunctionsService].
@ProviderFor(cloudFunctionsService)
final cloudFunctionsServiceProvider =
    AutoDisposeProvider<CloudFunctionsService>.internal(
  cloudFunctionsService,
  name: r'cloudFunctionsServiceProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$cloudFunctionsServiceHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef CloudFunctionsServiceRef
    = AutoDisposeProviderRef<CloudFunctionsService>;
String _$routinesServiceHash() => r'f8f9a52cb23c092b1e5942ece524d5612bcb9f3e';

/// See also [routinesService].
@ProviderFor(routinesService)
final routinesServiceProvider = AutoDisposeProvider<RoutinesService>.internal(
  routinesService,
  name: r'routinesServiceProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$routinesServiceHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef RoutinesServiceRef = AutoDisposeProviderRef<RoutinesService>;
String _$favoriteRoutineIdsHash() =>
    r'a84202a431a73f3f7b623fd099b68a4f21483153';

/// See also [favoriteRoutineIds].
@ProviderFor(favoriteRoutineIds)
final favoriteRoutineIdsProvider =
    AutoDisposeFutureProvider<List<String>>.internal(
  favoriteRoutineIds,
  name: r'favoriteRoutineIdsProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$favoriteRoutineIdsHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef FavoriteRoutineIdsRef = AutoDisposeFutureProviderRef<List<String>>;
String _$routinesNotifierHash() => r'12676e87836e2009709c7152006529a36c5125d3';

/// See also [RoutinesNotifier].
@ProviderFor(RoutinesNotifier)
final routinesNotifierProvider =
    AutoDisposeAsyncNotifierProvider<RoutinesNotifier, List<Routine>>.internal(
  RoutinesNotifier.new,
  name: r'routinesNotifierProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$routinesNotifierHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$RoutinesNotifier = AutoDisposeAsyncNotifier<List<Routine>>;
String _$routineCompletionsNotifierHash() =>
    r'1b6fff1768011b8a54f7afa13f03e7d6b183da10';

/// See also [RoutineCompletionsNotifier].
@ProviderFor(RoutineCompletionsNotifier)
final routineCompletionsNotifierProvider = AutoDisposeStreamNotifierProvider<
    RoutineCompletionsNotifier, List<RoutineCompletion>>.internal(
  RoutineCompletionsNotifier.new,
  name: r'routineCompletionsNotifierProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$routineCompletionsNotifierHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$RoutineCompletionsNotifier
    = AutoDisposeStreamNotifier<List<RoutineCompletion>>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
