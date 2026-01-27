import 'dart:convert';
import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'notification_service.dart';

enum TipCategory {
  stress,
  finances,
  health,
  emotions,
}

class DailyTipsService {
  static final DailyTipsService _instance = DailyTipsService._internal();
  factory DailyTipsService() => _instance;
  DailyTipsService._internal();

  final NotificationService notificationService = NotificationService();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static const String _lastTipDateKey = 'last_tip_date';
  static const String _cachedTipsKey = 'cached_daily_tips';
  static const String _notificationHourKey = 'notification_hour';
  static const String _notificationMinuteKey = 'notification_minute';
  static const String _notificationsEnabledKey = 'daily_tips_enabled';
  static const String _localeKey = 'app_locale';

  static const int _defaultNotificationHour = 9;
  static const int _defaultNotificationMinute = 0;

  Future<String> _getCurrentLocale() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_localeKey) ?? 'en';
  }

  // IDs de notificaciones
  static const int _dailyTipNotificationId = 1001;

  Future<void> initialize() async {
    await notificationService.initialize();
  }

  Future<bool> areNotificationsEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_notificationsEnabledKey) ?? false;
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_notificationsEnabledKey, enabled);

    if (enabled) {
      await scheduleDailyTipNotification();
    } else {
      await notificationService.cancelNotification(_dailyTipNotificationId);
    }
  }

  Future<Map<String, int>> getNotificationTime() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'hour': prefs.getInt(_notificationHourKey) ?? _defaultNotificationHour,
      'minute': prefs.getInt(_notificationMinuteKey) ?? _defaultNotificationMinute,
    };
  }

  Future<void> setNotificationTime(int hour, int minute) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_notificationHourKey, hour);
    await prefs.setInt(_notificationMinuteKey, minute);

    final enabled = await areNotificationsEnabled();
    if (enabled) {
      await scheduleDailyTipNotification();
    }
  }

  Future<void> scheduleDailyTipNotification() async {
    final time = await getNotificationTime();
    final tip = await generateDailyTip();

    await notificationService.cancelNotification(_dailyTipNotificationId);

    await notificationService.scheduleDailyNotification(
      id: _dailyTipNotificationId,
      title: await _getTitleForCategory(tip['category']),
      body: tip['tip'],
      hour: time['hour']!,
      minute: time['minute']!,
      payload: jsonEncode(tip),
    );
  }

  Future<String> _getTitleForCategory(String? category) async {
    final locale = await _getCurrentLocale();
    final isSpanish = locale == 'es';
    
    switch (category) {
      case 'stress':
        return isSpanish ? 'Consejo para manejar el estrés' : 'Stress Management Tip';
      case 'finances':
        return isSpanish ? 'Tip financiero del día' : 'Daily Financial Tip';
      case 'health':
        return isSpanish ? 'Consejo saludable' : 'Health Tip';
      case 'emotions':
        return isSpanish ? 'Bienestar emocional' : 'Emotional Wellness';
      default:
        return isSpanish ? 'Tu consejo diario' : 'Your Daily Tip';
    }
  }

  /// Generar tip diario desde Firestore (generado por Cloud Functions)
  /// Esto evita llamadas directas a Gemini desde la app
  Future<Map<String, dynamic>> generateDailyTip() async {
    final prefs = await SharedPreferences.getInstance();
    final today = DateTime.now().toIso8601String().split('T')[0];

    // Verificar caché local primero
    final lastDate = prefs.getString(_lastTipDateKey);
    if (lastDate == today) {
      final cached = prefs.getString(_cachedTipsKey);
      if (cached != null) {
        return jsonDecode(cached);
      }
    }

    // Seleccionar categoria aleatoria
    const categories = TipCategory.values;
    final random = Random();
    final category = categories[random.nextInt(categories.length)];

    try {
      // Intentar obtener tip desde Firestore (generado por Cloud Functions)
      final tipDoc = await _firestore
          .collection('daily_tips')
          .doc('${today}_${category.name}')
          .get();

      String tip;
      if (tipDoc.exists && tipDoc.data() != null) {
        // Usar tip generado por Cloud Functions
        tip = tipDoc.data()!['tip'] ?? '';
      } else {
        // Fallback a tip predeterminado si no existe en Firestore
        final defaultTip = await _getDefaultTip(category);
        tip = defaultTip['tip'];
      }

      final tipData = {
        'tip': tip,
        'category': category.name,
        'date': today,
      };

      // Cachear el tip localmente
      await prefs.setString(_lastTipDateKey, today);
      await prefs.setString(_cachedTipsKey, jsonEncode(tipData));

      return tipData;
    } catch (e) {
      // Usar tip predeterminado si falla
      return await _getDefaultTip(category);
    }
  }


  Future<Map<String, dynamic>> _getDefaultTip(TipCategory category) async {
    final locale = await _getCurrentLocale();
    final isSpanish = locale == 'es';
    
    final defaultTips = {
      TipCategory.stress: isSpanish ? [
        'Toma 3 respiraciones profundas ahora mismo. Siente cómo tu cuerpo se relaja con cada exhalación.',
        'Dedica 5 minutos a escuchar tu música favorita. La música reduce el cortisol y mejora tu estado de ánimo.',
        'Estira tu cuerpo durante 2 minutos. La tensión física y mental están conectadas.',
      ] : [
        'Take 3 deep breaths right now. Feel how your body relaxes with each exhalation.',
        'Spend 5 minutes listening to your favorite music. Music reduces cortisol and improves your mood.',
        'Stretch your body for 2 minutes. Physical and mental tension are connected.',
      ],
      TipCategory.finances: isSpanish ? [
        'Revisa tus suscripciones hoy. Cancela las que no uses y ahorra dinero cada mes.',
        'Establece una meta de ahorro pequeña esta semana. Cada peso cuenta para tu futuro.',
        'Antes de gastar, pregúntate: ¿lo necesito o lo quiero? Esta reflexión cambia hábitos.',
      ] : [
        'Review your subscriptions today. Cancel the ones you don\'t use and save money every month.',
        'Set a small savings goal this week. Every dollar counts for your future.',
        'Before spending, ask yourself: do I need it or do I want it? This reflection changes habits.',
      ],
      TipCategory.health: isSpanish ? [
        'Bebe un vaso de agua ahora mismo. La hidratación mejora tu energía y concentración.',
        'Camina 10 minutos hoy. Es el ejercicio más subestimado para la salud.',
        'Come una fruta o verdura extra hoy. Pequeños cambios generan grandes resultados.',
      ] : [
        'Drink a glass of water right now. Hydration improves your energy and concentration.',
        'Walk 10 minutes today. It\'s the most underestimated exercise for health.',
        'Eat an extra fruit or vegetable today. Small changes generate great results.',
      ],
      TipCategory.emotions: isSpanish ? [
        'Sonríe durante 30 segundos. Tu cerebro no distingue entre sonrisas reales y forzadas.',
        'Envía un mensaje positivo a alguien que aprecias. Dar alegría la multiplica.',
        'Escribe cómo te sientes ahora. Nombrar las emociones ayuda a procesarlas.',
      ] : [
        'Smile for 30 seconds. Your brain doesn\'t distinguish between real and forced smiles.',
        'Send a positive message to someone you appreciate. Giving joy multiplies it.',
        'Write down how you feel right now. Naming emotions helps process them.',
      ],
    };

    final tips = defaultTips[category]!;
    final random = Random();
    final tip = tips[random.nextInt(tips.length)];

    return {
      'tip': tip,
      'category': category.name,
      'date': DateTime.now().toIso8601String().split('T')[0],
    };
  }

  Future<void> sendTestNotification() async {
    final tip = await generateDailyTip();
    await notificationService.showNotification(
      id: 9999,
      title: await _getTitleForCategory(tip['category']),
      body: tip['tip'],
      payload: jsonEncode(tip),
    );
  }
}
