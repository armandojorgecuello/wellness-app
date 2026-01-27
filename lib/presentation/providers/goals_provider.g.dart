// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'goals_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$badgesHash() => r'5aac4a7c6244becaa89fcda8d04d8208575fcc65';

/// See also [badges].
@ProviderFor(badges)
final badgesProvider = AutoDisposeFutureProvider<List<BadgeEntity>>.internal(
  badges,
  name: r'badgesProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$badgesHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef BadgesRef = AutoDisposeFutureProviderRef<List<BadgeEntity>>;
String _$goalsNotifierHash() => r'866857664260999f830555633b0ca6ebb5729507';

/// See also [GoalsNotifier].
@ProviderFor(GoalsNotifier)
final goalsNotifierProvider =
    AutoDisposeAsyncNotifierProvider<GoalsNotifier, List<GoalEntity>>.internal(
  GoalsNotifier.new,
  name: r'goalsNotifierProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$goalsNotifierHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$GoalsNotifier = AutoDisposeAsyncNotifier<List<GoalEntity>>;
String _$habitsNotifierHash() => r'f65f1bd4f37fef196ff8069b03d2651ceb487f40';

/// See also [HabitsNotifier].
@ProviderFor(HabitsNotifier)
final habitsNotifierProvider = AutoDisposeAsyncNotifierProvider<HabitsNotifier,
    List<HabitEntity>>.internal(
  HabitsNotifier.new,
  name: r'habitsNotifierProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$habitsNotifierHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$HabitsNotifier = AutoDisposeAsyncNotifier<List<HabitEntity>>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
