import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/emotion_entry.dart';
import '../models/stress_entry.dart';
import '../models/health_entry.dart';
import 'firestore_service.dart';
import 'notification_service.dart';
import 'error_handler.dart';

/// Tipos de recordatorios inteligentes
enum SmartReminderType {
  contextual, // Recordatorios contextuales (después de día estresante, etc.)
  hydration, // Recordatorios de hidratación
  rest, // Recordatorios de descanso
  pattern, // Recordatorios basados en patrones detectados
}

/// Modelo para un recordatorio inteligente
class SmartReminder {
  final SmartReminderType type;
  final String title;
  final String message;
  final DateTime scheduledTime;
  final int notificationId;
  final Map<String, dynamic>? metadata;

  SmartReminder({
    required this.type,
    required this.title,
    required this.message,
    required this.scheduledTime,
    required this.notificationId,
    this.metadata,
  });

  Map<String, dynamic> toMap() {
    return {
      'type': type.name,
      'title': title,
      'message': message,
      'scheduledTime': Timestamp.fromDate(scheduledTime),
      'notificationId': notificationId,
      'metadata': metadata ?? {},
    };
  }

  factory SmartReminder.fromMap(Map<String, dynamic> map) {
    return SmartReminder(
      type: SmartReminderType.values.firstWhere(
        (e) => e.name == map['type'],
        orElse: () => SmartReminderType.contextual,
      ),
      title: map['title'] ?? '',
      message: map['message'] ?? '',
      scheduledTime: (map['scheduledTime'] as Timestamp).toDate(),
      notificationId: map['notificationId'] ?? 0,
      metadata: map['metadata'] as Map<String, dynamic>?,
    );
  }
}

class SmartRemindersService {
  final FirestoreService _firestoreService = FirestoreService();
  final NotificationService _notificationService = NotificationService();
  
  static const String _enabledKey = 'smart_reminders_enabled';
  static const String _hydrationEnabledKey = 'hydration_reminders_enabled';
  static const String _restEnabledKey = 'rest_reminders_enabled';
  static const String _contextualEnabledKey = 'contextual_reminders_enabled';
  static const String _patternEnabledKey = 'pattern_reminders_enabled';
  
  // IDs base para notificaciones
  static const int _hydrationBaseId = 2000;
  static const int _restBaseId = 2100;
  static const int _contextualBaseId = 2200;
  static const int _patternBaseId = 2300;

  // Configuración de recordatorios
  static const int _hydrationIntervalHours = 2; // Cada 2 horas
  static const int _hydrationStartHour = 8; // Empezar a las 8 AM
  static const int _hydrationEndHour = 22; // Terminar a las 10 PM
  static const int _restReminderHour = 21; // Recordatorio de descanso a las 9 PM

  /// Inicializar el servicio
  Future<void> initialize() async {
    await _notificationService.initialize();
  }

  /// Verificar si los recordatorios inteligentes están habilitados
  Future<bool> areSmartRemindersEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_enabledKey) ?? false;
  }

  /// Habilitar/deshabilitar recordatorios inteligentes
  Future<void> setSmartRemindersEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_enabledKey, enabled);
    
    if (enabled) {
      await scheduleAllReminders();
    } else {
      await cancelAllSmartReminders();
    }
  }

  /// Verificar si un tipo específico de recordatorio está habilitado
  Future<bool> isReminderTypeEnabled(SmartReminderType type) async {
    final prefs = await SharedPreferences.getInstance();
    switch (type) {
      case SmartReminderType.hydration:
        return prefs.getBool(_hydrationEnabledKey) ?? true;
      case SmartReminderType.rest:
        return prefs.getBool(_restEnabledKey) ?? true;
      case SmartReminderType.contextual:
        return prefs.getBool(_contextualEnabledKey) ?? true;
      case SmartReminderType.pattern:
        return prefs.getBool(_patternEnabledKey) ?? true;
    }
  }

  /// Habilitar/deshabilitar un tipo específico de recordatorio
  Future<void> setReminderTypeEnabled(SmartReminderType type, bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    switch (type) {
      case SmartReminderType.hydration:
        await prefs.setBool(_hydrationEnabledKey, enabled);
        break;
      case SmartReminderType.rest:
        await prefs.setBool(_restEnabledKey, enabled);
        break;
      case SmartReminderType.contextual:
        await prefs.setBool(_contextualEnabledKey, enabled);
        break;
      case SmartReminderType.pattern:
        await prefs.setBool(_patternEnabledKey, enabled);
        break;
    }
    
    if (await areSmartRemindersEnabled()) {
      await scheduleAllReminders();
    }
  }

  /// Analizar datos del usuario y generar recordatorios contextuales
  Future<void> analyzeAndScheduleContextualReminders(String userId) async {
    if (!await isReminderTypeEnabled(SmartReminderType.contextual)) {
      return;
    }

    try {
      // Obtener datos de los últimos 7 días
      final userData = await _firestoreService.getAllUserData(userId, days: 7);
      
      final stressEntries = (userData['stress'] as List)
          .map((e) => _mapToStressEntry(e))
          .toList();
      final emotionEntries = (userData['emotions'] as List)
          .map((e) => _mapToEmotionEntry(e))
          .toList();
      final healthEntries = (userData['health'] as List)
          .map((e) => _mapToHealthEntry(e))
          .toList();

      // Analizar día actual
      final today = DateTime.now();
      final todayStress = _getTodayEntry(stressEntries, today);
      final todayEmotion = _getTodayEntry(emotionEntries, today);
      final todayHealth = _getTodayEntry(healthEntries, today);

      // Detectar día estresante
      if (todayStress != null && todayStress.level >= 7.0) {
        await _scheduleStressRecoveryReminder(userId, todayStress.level);
      }

      // Detectar bajo ánimo
      if (todayEmotion != null && todayEmotion.moodLevel <= 3.0) {
        await _scheduleMoodBoostReminder(userId, todayEmotion.moodLevel);
      }

      // Detectar falta de sueño
      if (todayHealth != null && todayHealth.sleepHours < 6.0) {
        await _scheduleSleepReminder(userId, todayHealth.sleepHours);
      }

      // Analizar patrones de la semana
      await _analyzeWeeklyPatterns(userId, stressEntries, emotionEntries, healthEntries);

    } catch (e, stackTrace) {
      ErrorHandler.logError('SmartRemindersService.analyzeAndScheduleContextualReminders', e, stackTrace);
    }
  }

  /// Programar todos los recordatorios
  Future<void> scheduleAllReminders() async {
    // Este método será llamado desde el provider con el userId
    // Por ahora solo programamos los recordatorios recurrentes
  }

  /// Programar recordatorios de hidratación
  Future<void> scheduleHydrationReminders() async {
    if (!await isReminderTypeEnabled(SmartReminderType.hydration)) {
      return;
    }

    try {
      int reminderIndex = 0;

      // Programar recordatorios cada 2 horas desde las 8 AM hasta las 10 PM
      for (int hour = _hydrationStartHour; hour <= _hydrationEndHour; hour += _hydrationIntervalHours) {
        await _notificationService.scheduleDailyNotification(
          id: _hydrationBaseId + reminderIndex,
          title: '💧 Recuerda hidratarte',
          body: 'Es hora de tomar agua. Mantenerte hidratado es importante para tu bienestar.',
          hour: hour,
          minute: 0,
        );

        reminderIndex++;
      }
    } catch (e, stackTrace) {
      ErrorHandler.logError('SmartRemindersService.scheduleHydrationReminders', e, stackTrace);
    }
  }

  /// Programar recordatorios de descanso
  Future<void> scheduleRestReminders() async {
    if (!await isReminderTypeEnabled(SmartReminderType.rest)) {
      return;
    }

    try {
      await _notificationService.scheduleDailyNotification(
        id: _restBaseId,
        title: '🌙 Hora de descansar',
        body: 'Es momento de relajarte y prepararte para un buen descanso. Apaga las pantallas y dedica tiempo a ti mismo.',
        hour: _restReminderHour,
        minute: 0,
      );
    } catch (e, stackTrace) {
      ErrorHandler.logError('SmartRemindersService.scheduleRestReminders', e, stackTrace);
    }
  }

  /// Programar recordatorio de recuperación después de día estresante
  Future<void> _scheduleStressRecoveryReminder(String userId, double stressLevel) async {
    try {
      await _notificationService.scheduleDailyNotification(
        id: _contextualBaseId + 1,
        title: '🧘 Tiempo de recuperación',
        body: 'Ayer fue un día estresante. Hoy es un buen momento para practicar técnicas de relajación o meditación.',
        hour: 9,
        minute: 0,
      );
    } catch (e, stackTrace) {
      ErrorHandler.logError('SmartRemindersService._scheduleStressRecoveryReminder', e, stackTrace);
    }
  }

  /// Programar recordatorio para mejorar el ánimo
  Future<void> _scheduleMoodBoostReminder(String userId, double moodLevel) async {
    try {
      // Programar para esta tarde
      final now = DateTime.now();
      final afternoonTime = DateTime(now.year, now.month, now.day, 15, 0);
      
      if (afternoonTime.isAfter(now)) {
        await _notificationService.showNotification(
          id: _contextualBaseId + 2,
          title: '☀️ Mejora tu día',
          body: 'Notamos que tu ánimo está bajo. ¿Qué tal si haces algo que disfrutes o te conectas con alguien especial?',
        );
      } else {
        // Si ya pasó la tarde, programar para mañana
        await _notificationService.scheduleDailyNotification(
          id: _contextualBaseId + 2,
          title: '☀️ Mejora tu día',
          body: 'Notamos que tu ánimo está bajo. ¿Qué tal si haces algo que disfrutes o te conectas con alguien especial?',
          hour: 15,
          minute: 0,
        );
      }
    } catch (e, stackTrace) {
      ErrorHandler.logError('SmartRemindersService._scheduleMoodBoostReminder', e, stackTrace);
    }
  }

  /// Programar recordatorio de sueño
  Future<void> _scheduleSleepReminder(String userId, double sleepHours) async {
    try {
      // Programar para esta noche
      await _notificationService.scheduleDailyNotification(
        id: _contextualBaseId + 3,
        title: '😴 Prioriza tu descanso',
        body: 'Anoche dormiste menos de lo recomendado. Intenta acostarte más temprano esta noche para recuperar energía.',
        hour: 20,
        minute: 30,
      );
    } catch (e, stackTrace) {
      ErrorHandler.logError('SmartRemindersService._scheduleSleepReminder', e, stackTrace);
    }
  }

  /// Analizar patrones semanales y generar recordatorios
  Future<void> _analyzeWeeklyPatterns(
    String userId,
    List<StressEntry> stressEntries,
    List<EmotionEntry> emotionEntries,
    List<HealthEntry> healthEntries,
  ) async {
    if (!await isReminderTypeEnabled(SmartReminderType.pattern)) {
      return;
    }

    try {
      // Detectar patrón de estrés alto los lunes
      final mondayStresses = stressEntries
          .where((e) => e.date.weekday == DateTime.monday && e.level >= 7.0)
          .length;
      
      if (mondayStresses >= 2) {
        // Si hay al menos 2 lunes estresantes, programar recordatorio preventivo
        final nextMonday = _getNextWeekday(DateTime.monday);
        if (nextMonday.difference(DateTime.now()).inDays <= 2) {
          await _notificationService.scheduleDailyNotification(
            id: _patternBaseId + 1,
            title: '📅 Prepárate para la semana',
            body: 'Basado en tus patrones, los lunes suelen ser estresantes. Planifica actividades relajantes para empezar la semana mejor.',
            hour: 8,
            minute: 0,
          );
        }
      }

      // Detectar patrón de bajo ánimo los fines de semana
      final weekendEmotions = emotionEntries
          .where((e) {
            final weekday = e.date.weekday;
            return (weekday == DateTime.saturday || weekday == DateTime.sunday) &&
                   e.moodLevel <= 3.0;
          })
          .length;
      
      if (weekendEmotions >= 2) {
        final nextSaturday = _getNextWeekday(DateTime.saturday);
        if (nextSaturday.difference(DateTime.now()).inDays <= 2) {
          await _notificationService.scheduleDailyNotification(
            id: _patternBaseId + 2,
            title: '🎉 Planifica tu fin de semana',
            body: 'Los fines de semana pueden ser difíciles. Planifica actividades que disfrutes para mantener tu ánimo alto.',
            hour: 9,
            minute: 0,
          );
        }
      }
    } catch (e, stackTrace) {
      ErrorHandler.logError('SmartRemindersService._analyzeWeeklyPatterns', e, stackTrace);
    }
  }

  /// Cancelar todos los recordatorios inteligentes
  Future<void> cancelAllSmartReminders() async {
    try {
      // Cancelar recordatorios de hidratación
      for (int i = 0; i < 8; i++) {
        await _notificationService.cancelNotification(_hydrationBaseId + i);
      }

      // Cancelar recordatorios de descanso
      await _notificationService.cancelNotification(_restBaseId);

      // Cancelar recordatorios contextuales
      for (int i = 1; i <= 3; i++) {
        await _notificationService.cancelNotification(_contextualBaseId + i);
      }

      // Cancelar recordatorios de patrones
      for (int i = 1; i <= 2; i++) {
        await _notificationService.cancelNotification(_patternBaseId + i);
      }
    } catch (e, stackTrace) {
      ErrorHandler.logError('SmartRemindersService.cancelAllSmartReminders', e, stackTrace);
    }
  }

  // Métodos auxiliares

  StressEntry _mapToStressEntry(Map<String, dynamic> map) {
    return StressEntry(
      date: (map['date'] as Timestamp).toDate(),
      level: (map['level'] ?? 5.0).toDouble(),
      triggers: List<String>.from(map['triggers'] ?? []),
    );
  }

  EmotionEntry _mapToEmotionEntry(Map<String, dynamic> map) {
    return EmotionEntry(
      date: (map['date'] as Timestamp).toDate(),
      moodLevel: (map['mood'] ?? 5.0).toDouble(),
      emotions: List<String>.from(map['emotions'] ?? []),
      notes: map['notes'] ?? '',
    );
  }

  HealthEntry _mapToHealthEntry(Map<String, dynamic> map) {
    return HealthEntry(
      date: (map['date'] as Timestamp).toDate(),
      sleepHours: (map['sleep_hours'] ?? 7.0).toDouble(),
      exerciseMinutes: map['exercise_minutes'] ?? 0,
      meals: List<String>.from(map['meals'] ?? []),
    );
  }

  T? _getTodayEntry<T>(List<T> entries, DateTime today) {
    try {
      return entries.firstWhere(
        (entry) {
          final date = (entry as dynamic).date as DateTime;
          return date.year == today.year &&
                 date.month == today.month &&
                 date.day == today.day;
        },
        orElse: () => null as T,
      );
    } catch (e) {
      return null;
    }
  }

  DateTime _getNextWeekday(int weekday) {
    final now = DateTime.now();
    final daysUntil = (weekday - now.weekday) % 7;
    return now.add(Duration(days: daysUntil == 0 ? 7 : daysUntil));
  }
}
