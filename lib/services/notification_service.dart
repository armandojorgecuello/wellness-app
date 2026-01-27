import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:permission_handler/permission_handler.dart';
import 'error_handler.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  static const String _channelId = 'wellness_daily_tips';
  static const String _localeKey = 'app_locale';

  Future<String> _getChannelName() async {
    final prefs = await SharedPreferences.getInstance();
    final locale = prefs.getString(_localeKey) ?? 'en';
    return locale == 'es' ? 'Consejos Diarios' : 'Daily Tips';
  }

  Future<String> _getChannelDescription() async {
    final prefs = await SharedPreferences.getInstance();
    final locale = prefs.getString(_localeKey) ?? 'en';
    return locale == 'es' 
        ? 'Notificaciones con consejos diarios de bienestar'
        : 'Notifications with daily wellness tips';
  }

  bool _isInitialized = false;

  Future<void> initialize() async {
    if (_isInitialized) return;

    // Solo inicializar en plataformas móviles
    if (kIsWeb) {
      debugPrint('Notificaciones no soportadas en web');
      return;
    }

    try {
      // Inicializar timezone correctamente
      tz_data.initializeTimeZones();
      tz.setLocalLocation(tz.getLocation('America/Bogota'));

      const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
      const iosSettings = DarwinInitializationSettings(
        requestAlertPermission: false, // No pedir permisos automáticamente
        requestBadgePermission: false,
        requestSoundPermission: false,
      );

      const initSettings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );

      await _notifications.initialize(
        initSettings,
        onDidReceiveNotificationResponse: _onNotificationTapped,
      );

      if (Platform.isAndroid) {
        await _createNotificationChannel();
      }

      _isInitialized = true;
      debugPrint('NotificationService inicializado correctamente');
    } catch (e, stackTrace) {
      ErrorHandler.logError('NotificationService.initialize', e, stackTrace);
    }
  }

  Future<void> _createNotificationChannel() async {
    final channelName = await _getChannelName();
    final channelDescription = await _getChannelDescription();
    
    final androidChannel = AndroidNotificationChannel(
      _channelId,
      channelName,
      description: channelDescription,
      importance: Importance.high,
      playSound: true,
      enableVibration: true,
    );

    final androidPlugin = _notifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    
    // Eliminar el canal existente si existe (para recrearlo con el nuevo idioma)
    await androidPlugin?.deleteNotificationChannel(_channelId);
    
    // Crear el canal con el nuevo idioma
    await androidPlugin?.createNotificationChannel(androidChannel);
  }

  Future<void> updateNotificationChannel() async {
    if (Platform.isAndroid) {
      await _createNotificationChannel();
    }
  }

  void _onNotificationTapped(NotificationResponse response) {
    // Manejar cuando el usuario toca la notificación
    debugPrint('Notification tapped: ${response.payload}');
  }

  Future<bool> requestPermissions() async {
    if (Platform.isIOS) {
      final granted = await _notifications
          .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          );
      return granted ?? false;
    } else if (Platform.isAndroid) {
      final androidPlugin = _notifications
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();
      final granted = await androidPlugin?.requestNotificationsPermission();
      return granted ?? false;
    }
    return false;
  }

  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    final channelName = await _getChannelName();
    final channelDescription = await _getChannelDescription();
    
    final androidDetails = AndroidNotificationDetails(
      _channelId,
      channelName,
      channelDescription: channelDescription,
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
      icon: '@mipmap/ic_launcher',
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    final details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.show(id, title, body, details, payload: payload);
  }

  Future<void> scheduleDailyNotification({
    required int id,
    required String title,
    required String body,
    required int hour,
    required int minute,
    String? payload,
  }) async {
    try {
      final now = tz.TZDateTime.now(tz.local);
      var scheduledDate = tz.TZDateTime(
        tz.local,
        now.year,
        now.month,
        now.day,
        hour,
        minute,
      );

      // Si la hora ya pasó hoy, programar para mañana
      if (scheduledDate.isBefore(now)) {
        scheduledDate = scheduledDate.add(const Duration(days: 1));
      }

      final channelName = await _getChannelName();
      final channelDescription = await _getChannelDescription();
      
      final androidDetails = AndroidNotificationDetails(
        _channelId,
        channelName,
        channelDescription: channelDescription,
        importance: Importance.high,
        priority: Priority.high,
        showWhen: true,
        icon: '@mipmap/ic_launcher',
      );

      const iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );

      final details = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      // Intentar usar exactAllowWhileIdle primero (requiere SCHEDULE_EXACT_ALARM)
      // Si falla, el catch manejará el fallback a inexactAllowWhileIdle
      await _notifications.zonedSchedule(
        id,
        title,
        body,
        scheduledDate,
        details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.time,
        payload: payload,
      );
    } catch (e, stackTrace) {
      ErrorHandler.logError('NotificationService.scheduleDailyNotification', e, stackTrace);
      // Intentar con modo más permisivo como fallback
      try {
        final now = tz.TZDateTime.now(tz.local);
        var scheduledDate = tz.TZDateTime(
          tz.local,
          now.year,
          now.month,
          now.day,
          hour,
          minute,
        );

        if (scheduledDate.isBefore(now)) {
          scheduledDate = scheduledDate.add(const Duration(days: 1));
        }

        final channelName = await _getChannelName();
        final channelDescription = await _getChannelDescription();
        
        final androidDetails = AndroidNotificationDetails(
          _channelId,
          channelName,
          channelDescription: channelDescription,
          importance: Importance.high,
          priority: Priority.high,
          showWhen: true,
          icon: '@mipmap/ic_launcher',
        );

        const iosDetails = DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        );

        final details = NotificationDetails(
          android: androidDetails,
          iOS: iosDetails,
        );

        await _notifications.zonedSchedule(
          id,
          title,
          body,
          scheduledDate,
          details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
          matchDateTimeComponents: DateTimeComponents.time,
          payload: payload,
        );
      } catch (fallbackError, stackTrace) {
        ErrorHandler.logError('NotificationService.scheduleDailyNotification (fallback)', fallbackError, stackTrace);
        rethrow;
      }
    }
  }

  Future<void> cancelNotification(int id) async {
    await _notifications.cancel(id);
  }

  Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
  }

  Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    return await _notifications.pendingNotificationRequests();
  }

  /// Verificar si el permiso de alarmas exactas está concedido (Android 12+)
  Future<bool> isExactAlarmPermissionGranted() async {
    if (!Platform.isAndroid) return true;

    final status = await Permission.scheduleExactAlarm.status;
    return status.isGranted;
  }

  /// Solicitar permiso de alarmas exactas (Android 12+)
  /// Retorna true si el permiso fue concedido
  Future<bool> requestExactAlarmPermission() async {
    if (!Platform.isAndroid) return true;

    final status = await Permission.scheduleExactAlarm.request();
    return status.isGranted;
  }

  /// Verificar si la optimización de batería está desactivada para la app
  Future<bool> isBatteryOptimizationDisabled() async {
    if (!Platform.isAndroid) return true;

    final status = await Permission.ignoreBatteryOptimizations.status;
    return status.isGranted;
  }

  /// Solicitar desactivar la optimización de batería
  /// Esto abre la configuración del sistema para que el usuario lo haga manualmente
  Future<bool> requestDisableBatteryOptimization() async {
    if (!Platform.isAndroid) return true;

    final status = await Permission.ignoreBatteryOptimizations.request();
    return status.isGranted;
  }

  /// Abrir la configuración de la app para permisos
  Future<void> openNotificationSettings() async {
    await openAppSettings();
  }

  /// Verificar todos los permisos necesarios para notificaciones en background
  Future<Map<String, bool>> checkAllBackgroundPermissions() async {
    if (!Platform.isAndroid) {
      return {
        'notifications': true,
        'exactAlarm': true,
        'batteryOptimization': true,
      };
    }

    final notificationStatus = await Permission.notification.status;
    final exactAlarmStatus = await Permission.scheduleExactAlarm.status;
    final batteryStatus = await Permission.ignoreBatteryOptimizations.status;

    return {
      'notifications': notificationStatus.isGranted,
      'exactAlarm': exactAlarmStatus.isGranted,
      'batteryOptimization': batteryStatus.isGranted,
    };
  }

  /// Solicitar todos los permisos necesarios para notificaciones en background
  Future<Map<String, bool>> requestAllBackgroundPermissions() async {
    if (!Platform.isAndroid) {
      return {
        'notifications': true,
        'exactAlarm': true,
        'batteryOptimization': true,
      };
    }

    // Solicitar permiso de notificaciones
    final notificationStatus = await Permission.notification.request();

    // Solicitar permiso de alarmas exactas
    final exactAlarmStatus = await Permission.scheduleExactAlarm.request();

    // Solicitar desactivar optimización de batería
    final batteryStatus = await Permission.ignoreBatteryOptimizations.request();

    return {
      'notifications': notificationStatus.isGranted,
      'exactAlarm': exactAlarmStatus.isGranted,
      'batteryOptimization': batteryStatus.isGranted,
    };
  }
}
