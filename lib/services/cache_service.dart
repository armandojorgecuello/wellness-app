import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class CacheService {
  static const String _emotionsKey = 'cached_emotions';
  static const String _healthKey = 'cached_health';
  static const String _financesKey = 'cached_finances';
  static const String _stressKey = 'cached_stress';
  static const String _insightsKey = 'cached_insights';
  static const String _lastSyncKey = 'last_sync';
  static const String _pendingCheckInsKey = 'pending_check_ins';

  SharedPreferences? _prefs;

  Future<SharedPreferences> get prefs async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!;
  }

  // Cache de emociones
  Future<void> cacheEmotions(String userId, List<Map<String, dynamic>> entries) async {
    final p = await prefs;
    await p.setString('${_emotionsKey}_$userId', jsonEncode(entries));
  }

  Future<List<Map<String, dynamic>>> getCachedEmotions(String userId) async {
    final p = await prefs;
    final data = p.getString('${_emotionsKey}_$userId');
    if (data == null) return [];
    return List<Map<String, dynamic>>.from(jsonDecode(data));
  }

  // Cache de salud
  Future<void> cacheHealth(String userId, List<Map<String, dynamic>> entries) async {
    final p = await prefs;
    await p.setString('${_healthKey}_$userId', jsonEncode(entries));
  }

  Future<List<Map<String, dynamic>>> getCachedHealth(String userId) async {
    final p = await prefs;
    final data = p.getString('${_healthKey}_$userId');
    if (data == null) return [];
    return List<Map<String, dynamic>>.from(jsonDecode(data));
  }

  // Cache de finanzas
  Future<void> cacheFinances(String userId, List<Map<String, dynamic>> entries) async {
    final p = await prefs;
    await p.setString('${_financesKey}_$userId', jsonEncode(entries));
  }

  Future<List<Map<String, dynamic>>> getCachedFinances(String userId) async {
    final p = await prefs;
    final data = p.getString('${_financesKey}_$userId');
    if (data == null) return [];
    return List<Map<String, dynamic>>.from(jsonDecode(data));
  }

  // Cache de estrés
  Future<void> cacheStress(String userId, List<Map<String, dynamic>> entries) async {
    final p = await prefs;
    await p.setString('${_stressKey}_$userId', jsonEncode(entries));
  }

  Future<List<Map<String, dynamic>>> getCachedStress(String userId) async {
    final p = await prefs;
    final data = p.getString('${_stressKey}_$userId');
    if (data == null) return [];
    return List<Map<String, dynamic>>.from(jsonDecode(data));
  }

  // Cache de insights
  Future<void> cacheInsights(String userId, List<Map<String, dynamic>> insights) async {
    final p = await prefs;
    await p.setString('${_insightsKey}_$userId', jsonEncode(insights));
  }

  Future<List<Map<String, dynamic>>> getCachedInsights(String userId) async {
    final p = await prefs;
    final data = p.getString('${_insightsKey}_$userId');
    if (data == null) return [];
    return List<Map<String, dynamic>>.from(jsonDecode(data));
  }

  // Check-ins pendientes (para sincronizar cuando haya conexión)
  Future<void> addPendingCheckIn(String userId, Map<String, dynamic> checkIn) async {
    final p = await prefs;
    final pending = await getPendingCheckIns(userId);
    pending.add(checkIn);
    await p.setString('${_pendingCheckInsKey}_$userId', jsonEncode(pending));
  }

  Future<List<Map<String, dynamic>>> getPendingCheckIns(String userId) async {
    final p = await prefs;
    final data = p.getString('${_pendingCheckInsKey}_$userId');
    if (data == null) return [];
    return List<Map<String, dynamic>>.from(jsonDecode(data));
  }

  Future<void> clearPendingCheckIns(String userId) async {
    final p = await prefs;
    await p.remove('${_pendingCheckInsKey}_$userId');
  }

  // Última sincronización
  Future<void> updateLastSync(String userId) async {
    final p = await prefs;
    await p.setString('${_lastSyncKey}_$userId', DateTime.now().toIso8601String());
  }

  Future<DateTime?> getLastSync(String userId) async {
    final p = await prefs;
    final data = p.getString('${_lastSyncKey}_$userId');
    if (data == null) return null;
    return DateTime.parse(data);
  }

  // Limpiar todo el caché de un usuario
  Future<void> clearUserCache(String userId) async {
    final p = await prefs;
    await p.remove('${_emotionsKey}_$userId');
    await p.remove('${_healthKey}_$userId');
    await p.remove('${_financesKey}_$userId');
    await p.remove('${_stressKey}_$userId');
    await p.remove('${_insightsKey}_$userId');
    await p.remove('${_lastSyncKey}_$userId');
    await p.remove('${_pendingCheckInsKey}_$userId');
  }
}
