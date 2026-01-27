// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'daily_tips_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$dailyTipsServiceHash() => r'3c8f7991ba278407f9375d7f279b149d6d88d153';

/// See also [dailyTipsService].
@ProviderFor(dailyTipsService)
final dailyTipsServiceProvider = AutoDisposeProvider<DailyTipsService>.internal(
  dailyTipsService,
  name: r'dailyTipsServiceProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$dailyTipsServiceHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef DailyTipsServiceRef = AutoDisposeProviderRef<DailyTipsService>;
String _$dailyTipsNotifierHash() => r'0ed54f8022fd3fd27bf9ae093e5ecfc5c349e115';

/// See also [DailyTipsNotifier].
@ProviderFor(DailyTipsNotifier)
final dailyTipsNotifierProvider = AutoDisposeAsyncNotifierProvider<
    DailyTipsNotifier, DailyTipsState>.internal(
  DailyTipsNotifier.new,
  name: r'dailyTipsNotifierProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$dailyTipsNotifierHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$DailyTipsNotifier = AutoDisposeAsyncNotifier<DailyTipsState>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
