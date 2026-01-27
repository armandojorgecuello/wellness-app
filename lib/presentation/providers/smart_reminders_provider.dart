import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../services/smart_reminders_service.dart';
import 'auth_provider.dart';

final smartRemindersServiceProvider = Provider<SmartRemindersService>((ref) {
  return SmartRemindersService();
});

final smartRemindersEnabledProvider = FutureProvider<bool>((ref) async {
  final service = ref.watch(smartRemindersServiceProvider);
  return await service.areSmartRemindersEnabled();
});

final hydrationRemindersEnabledProvider = FutureProvider<bool>((ref) async {
  final service = ref.watch(smartRemindersServiceProvider);
  return await service.isReminderTypeEnabled(SmartReminderType.hydration);
});

final restRemindersEnabledProvider = FutureProvider<bool>((ref) async {
  final service = ref.watch(smartRemindersServiceProvider);
  return await service.isReminderTypeEnabled(SmartReminderType.rest);
});

final contextualRemindersEnabledProvider = FutureProvider<bool>((ref) async {
  final service = ref.watch(smartRemindersServiceProvider);
  return await service.isReminderTypeEnabled(SmartReminderType.contextual);
});

final patternRemindersEnabledProvider = FutureProvider<bool>((ref) async {
  final service = ref.watch(smartRemindersServiceProvider);
  return await service.isReminderTypeEnabled(SmartReminderType.pattern);
});

class SmartRemindersNotifier extends StateNotifier<AsyncValue<void>> {
  final SmartRemindersService _service;
  final Ref _ref;

  SmartRemindersNotifier(this._service, this._ref) : super(const AsyncValue.data(null));

  Future<void> initialize() async {
    await _service.initialize();
  }

  Future<void> toggleSmartReminders(bool enabled) async {
    state = const AsyncValue.loading();
    try {
      await _service.setSmartRemindersEnabled(enabled);
      state = const AsyncValue.data(null);
      _ref.invalidate(smartRemindersEnabledProvider);
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
    }
  }

  Future<void> toggleReminderType(SmartReminderType type, bool enabled) async {
    state = const AsyncValue.loading();
    try {
      await _service.setReminderTypeEnabled(type, enabled);
      state = const AsyncValue.data(null);
      
      // Invalidar los providers relevantes
      _ref.invalidate(hydrationRemindersEnabledProvider);
      _ref.invalidate(restRemindersEnabledProvider);
      _ref.invalidate(contextualRemindersEnabledProvider);
      _ref.invalidate(patternRemindersEnabledProvider);
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
    }
  }

  Future<void> analyzeAndScheduleContextualReminders() async {
    final authState = _ref.read(authNotifierProvider);
    final userId = authState.value?.user?.uid;
    
    if (userId == null) return;

    try {
      await _service.analyzeAndScheduleContextualReminders(userId);
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
    }
  }

  Future<void> scheduleAllReminders() async {
    try {
      await _service.scheduleHydrationReminders();
      await _service.scheduleRestReminders();
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
    }
  }
}

final smartRemindersNotifierProvider =
    StateNotifierProvider<SmartRemindersNotifier, AsyncValue<void>>((ref) {
  final service = ref.watch(smartRemindersServiceProvider);
  final notifier = SmartRemindersNotifier(service, ref);
  notifier.initialize();
  return notifier;
});
