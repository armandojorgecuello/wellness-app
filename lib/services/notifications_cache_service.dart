import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/notification.dart';

class NotificationsCacheService {
  static const String _notificationsKey = 'cached_notifications';
  static const int _cacheDays = 7;

  SharedPreferences? _prefs;

  Future<SharedPreferences> get prefs async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!;
  }

  /// Guardar notificaciones en caché
  Future<void> cacheNotifications(String userId, List<Notification> notifications) async {
    final p = await prefs;
    final cacheData = notifications.map((n) => n.toCacheMap()).toList();
    await p.setString('${_notificationsKey}_$userId', jsonEncode(cacheData));
    await p.setString('${_notificationsKey}_${userId}_timestamp', 
        DateTime.now().toIso8601String());
  }

  /// Obtener notificaciones del caché (solo las de los últimos 7 días)
  Future<List<Notification>> getCachedNotifications(String userId) async {
    final p = await prefs;
    final data = p.getString('${_notificationsKey}_$userId');
    if (data == null) return [];

    try {
      final List<dynamic> decoded = jsonDecode(data);
      final notifications = decoded
          .map((map) => Notification.fromCacheMap(Map<String, dynamic>.from(map)))
          .toList();

      // Filtrar notificaciones de más de 7 días
      final cutoffDate = DateTime.now().subtract(const Duration(days: _cacheDays));
      final validNotifications = notifications
          .where((n) => n.createdAt.isAfter(cutoffDate))
          .toList();

      // Si hay notificaciones expiradas, actualizar el caché
      if (validNotifications.length < notifications.length) {
        await cacheNotifications(userId, validNotifications);
      }

      return validNotifications;
    } catch (e) {
      return [];
    }
  }

  /// Verificar si el caché está actualizado (menos de 1 hora)
  Future<bool> isCacheValid(String userId) async {
    final p = await prefs;
    final timestampStr = p.getString('${_notificationsKey}_${userId}_timestamp');
    if (timestampStr == null) return false;

    try {
      final timestamp = DateTime.parse(timestampStr);
      final now = DateTime.now();
      return now.difference(timestamp).inHours < 1;
    } catch (e) {
      return false;
    }
  }

  /// Limpiar caché de notificaciones
  Future<void> clearCache(String userId) async {
    final p = await prefs;
    await p.remove('${_notificationsKey}_$userId');
    await p.remove('${_notificationsKey}_${userId}_timestamp');
  }

  /// Marcar notificación como leída en caché
  Future<void> markAsRead(String userId, String notificationId) async {
    final notifications = await getCachedNotifications(userId);
    final updated = notifications.map((n) {
      if (n.id == notificationId) {
        return n.copyWith(read: true);
      }
      return n;
    }).toList();
    await cacheNotifications(userId, updated);
  }
}
