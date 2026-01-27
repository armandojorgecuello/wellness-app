import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';
import '../../services/daily_tips_service.dart';
import '../../services/notification_service.dart';

part 'locale_provider.g.dart';

@riverpod
class LocaleNotifier extends _$LocaleNotifier {
  static const String _localeKey = 'app_locale';

  @override
  Future<Locale> build() async {
    final prefs = await SharedPreferences.getInstance();
    final localeCode = prefs.getString(_localeKey);
    if (localeCode != null) {
      return Locale(localeCode);
    }
    // Default to system locale or Spanish
    return const Locale('es');
  }

  Future<void> setLocale(Locale locale) async {
    final prefs = await SharedPreferences.getInstance();
    final oldLocale = prefs.getString(_localeKey);
    await prefs.setString(_localeKey, locale.languageCode);
    state = AsyncValue.data(locale);
    
    // Si cambió el idioma, actualizar notificaciones
    if (oldLocale != locale.languageCode) {
      final notificationService = NotificationService();
      await notificationService.updateNotificationChannel();
      
      final dailyTipsService = DailyTipsService();
      final notificationsEnabled = await dailyTipsService.areNotificationsEnabled();
      if (notificationsEnabled) {
        // Reprogramar las notificaciones con el nuevo idioma
        await dailyTipsService.scheduleDailyTipNotification();
      }
    }
  }

  Future<void> toggleLocale() async {
    final currentLocale = state.value ?? const Locale('es');
    final newLocale = currentLocale.languageCode == 'es' 
        ? const Locale('en') 
        : const Locale('es');
    await setLocale(newLocale);
  }
}
