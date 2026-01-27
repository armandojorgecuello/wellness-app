import '../models/notification.dart';
import 'firestore_service.dart';
import 'notifications_cache_service.dart';

class NotificationsService {
  final FirestoreService _firestoreService = FirestoreService();
  final NotificationsCacheService _cacheService = NotificationsCacheService();

  /// Obtener notificaciones (primero del caché, luego actualizar desde Firestore)
  Future<List<Notification>> getNotifications(String userId) async {
    try {
      // Obtener del caché primero para mostrar rápido
      final cachedNotifications = await _cacheService.getCachedNotifications(userId);

      // Si el caché es válido (menos de 1 hora), devolver del caché
      final isCacheValid = await _cacheService.isCacheValid(userId);
      if (isCacheValid && cachedNotifications.isNotEmpty) {
        return _sortNotifications(cachedNotifications);
      }

      // Obtener de Firestore
      final firestoreNotifications = await _firestoreService.getNotifications(userId);

      // Actualizar caché
      if (firestoreNotifications.isNotEmpty) {
        await _cacheService.cacheNotifications(userId, firestoreNotifications);
      }

      return _sortNotifications(firestoreNotifications);
    } catch (e) {
      // Si falla Firestore, devolver del caché
      final cachedNotifications = await _cacheService.getCachedNotifications(userId);
      return _sortNotifications(cachedNotifications);
    }
  }

  /// Stream de notificaciones desde Firestore
  Stream<List<Notification>> getNotificationsStream(String userId) {
    return _firestoreService.getNotificationsStream(userId).map((notifications) {
      // Actualizar caché cuando lleguen nuevas notificaciones
      _cacheService.cacheNotifications(userId, notifications);
      return _sortNotifications(notifications);
    });
  }

  /// Marcar notificación como leída
  Future<void> markAsRead(String userId, String notificationId) async {
    try {
      // Actualizar en Firestore
      await _firestoreService.markNotificationAsRead(userId, notificationId);
      // Actualizar en caché
      await _cacheService.markAsRead(userId, notificationId);
    } catch (e) {
      // Si falla Firestore, al menos actualizar caché
      await _cacheService.markAsRead(userId, notificationId);
    }
  }

  /// Marcar todas las notificaciones como leídas
  Future<void> markAllAsRead(String userId) async {
    try {
      await _firestoreService.markAllNotificationsAsRead(userId);
      // Limpiar caché para forzar recarga
      await _cacheService.clearCache(userId);
    } catch (e) {
      // Si falla, al menos limpiar caché
      await _cacheService.clearCache(userId);
    }
  }

  /// Ordenar notificaciones: primero las de hoy, luego por fecha descendente
  List<Notification> _sortNotifications(List<Notification> notifications) {
    final todayNotifications = notifications.where((n) => n.isToday).toList();
    final otherNotifications = notifications.where((n) => !n.isToday).toList();

    // Ordenar las de hoy por fecha descendente
    todayNotifications.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    // Ordenar las otras por fecha descendente
    otherNotifications.sort((a, b) => b.createdAt.compareTo(a.createdAt));

    // Primero las de hoy, luego las otras
    return [...todayNotifications, ...otherNotifications];
  }
}
