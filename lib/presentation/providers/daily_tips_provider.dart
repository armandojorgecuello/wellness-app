import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../services/daily_tips_service.dart';

part 'daily_tips_provider.g.dart';

@riverpod
DailyTipsService dailyTipsService(Ref ref) {
  return DailyTipsService();
}

@riverpod
class DailyTipsNotifier extends _$DailyTipsNotifier {
  @override
  Future<DailyTipsState> build() async {
    final service = ref.watch(dailyTipsServiceProvider);
    final enabled = await service.areNotificationsEnabled();
    final time = await service.getNotificationTime();

    return DailyTipsState(
      isEnabled: enabled,
      hour: time['hour']!,
      minute: time['minute']!,
    );
  }

  Future<void> toggleNotifications(bool enabled) async {
    final service = ref.read(dailyTipsServiceProvider);

    if (enabled) {
      final granted = await service.notificationService.requestPermissions();
      if (!granted) return;
    }

    await service.setNotificationsEnabled(enabled);
    state = AsyncValue.data(
      state.value!.copyWith(isEnabled: enabled),
    );
  }

  Future<void> setNotificationTime(int hour, int minute) async {
    final service = ref.read(dailyTipsServiceProvider);
    await service.setNotificationTime(hour, minute);
    state = AsyncValue.data(
      state.value!.copyWith(hour: hour, minute: minute),
    );
  }

  Future<void> sendTestNotification() async {
    final service = ref.read(dailyTipsServiceProvider);
    await service.sendTestNotification();
  }
}

class DailyTipsState {
  final bool isEnabled;
  final int hour;
  final int minute;

  const DailyTipsState({
    required this.isEnabled,
    required this.hour,
    required this.minute,
  });

  DailyTipsState copyWith({
    bool? isEnabled,
    int? hour,
    int? minute,
  }) {
    return DailyTipsState(
      isEnabled: isEnabled ?? this.isEnabled,
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
    );
  }

  String get formattedTime {
    final h = hour.toString().padLeft(2, '0');
    final m = minute.toString().padLeft(2, '0');
    return '$h:$m';
  }
}
