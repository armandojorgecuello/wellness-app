import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/emotion_entry.dart';
import '../models/health_entry.dart';
import '../models/finance_entry.dart';
import '../models/stress_entry.dart';
import '../models/insight.dart';
import '../models/goal.dart';
import '../models/habit.dart';
import '../models/badge.dart';
import '../models/alert.dart';
import '../models/routine_completion.dart';
import '../models/community_post.dart';
import '../models/support_group.dart';
import '../models/group_message.dart';
import '../models/group_post.dart';
import '../models/weekly_challenge.dart';
import '../models/challenge_participant.dart';
import '../models/notification.dart';
import 'error_handler.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  /// Método genérico para guardar entradas en Firestore
  Future<void> _saveEntry<T>(
    String userId,
    String collectionName,
    T entry,
    Map<String, dynamic> Function(T) toMap,
  ) async {
    try {
      final entryWithDate = entry as dynamic;
      final docId = entryWithDate.date.toIso8601String().split('T')[0];
      await _firestore
          .collection('users')
          .doc(userId)
          .collection(collectionName)
          .doc(docId)
          .set(toMap(entry));
    } catch (e, stackTrace) {
      ErrorHandler.logError('FirestoreService._saveEntry ($collectionName)', e, stackTrace);
      throw ErrorHandler.handleGenericException(e);
    }
  }
  
  /// Método genérico para obtener streams de entradas
  Stream<List<T>> _getEntriesStream<T>(
    String userId,
    String collectionName,
    T Function(DocumentSnapshot) fromFirestore, {
    int days = 30,
    int limit = 100,
  }) {
    final startDate = DateTime.now().subtract(Duration(days: days));
    return _firestore
        .collection('users')
        .doc(userId)
        .collection(collectionName)
        .where('date', isGreaterThan: Timestamp.fromDate(startDate))
        .orderBy('date', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => fromFirestore(doc))
            .toList());
  }
  
  // EMOTION ENTRIES
  Future<void> saveEmotionEntry(String userId, EmotionEntry entry) async {
    await _saveEntry<EmotionEntry>(
      userId,
      'emotions',
      entry,
      (e) => e.toMap(),
    );
  }
  
  Stream<List<EmotionEntry>> getEmotionEntriesStream(
    String userId,
    {int days = 30}
  ) {
    return _getEntriesStream<EmotionEntry>(
      userId,
      'emotions',
      (doc) => EmotionEntry.fromFirestore(doc),
      days: days,
    );
  }

  /// Obtiene entradas de emociones una sola vez (para sincronización).
  Future<List<EmotionEntry>> getEmotionEntriesOnce(
    String userId, {
    int days = 30,
  }) async {
    try {
      final startDate = DateTime.now().subtract(Duration(days: days));
      final snapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('emotions')
          .where('date', isGreaterThan: Timestamp.fromDate(startDate))
          .orderBy('date', descending: true)
          .limit(100)
          .get();
      return snapshot.docs
          .map((doc) => EmotionEntry.fromFirestore(doc))
          .toList();
    } catch (e, stackTrace) {
      ErrorHandler.logError('FirestoreService.getEmotionEntriesOnce', e, stackTrace);
      return [];
    }
  }

  // HEALTH ENTRIES
  Future<void> saveHealthEntry(String userId, HealthEntry entry) async {
    await _saveEntry<HealthEntry>(
      userId,
      'health',
      entry,
      (e) => e.toMap(),
    );
  }
  
  Stream<List<HealthEntry>> getHealthEntriesStream(
    String userId,
    {int days = 30}
  ) {
    return _getEntriesStream<HealthEntry>(
      userId,
      'health',
      (doc) => HealthEntry.fromFirestore(doc),
      days: days,
    );
  }

  /// Obtiene entradas de salud una sola vez (para sincronización).
  Future<List<HealthEntry>> getHealthEntriesOnce(
    String userId, {
    int days = 30,
  }) async {
    try {
      final startDate = DateTime.now().subtract(Duration(days: days));
      final snapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('health')
          .where('date', isGreaterThan: Timestamp.fromDate(startDate))
          .orderBy('date', descending: true)
          .limit(100)
          .get();
      return snapshot.docs
          .map((doc) => HealthEntry.fromFirestore(doc))
          .toList();
    } catch (e, stackTrace) {
      ErrorHandler.logError('FirestoreService.getHealthEntriesOnce', e, stackTrace);
      return [];
    }
  }

  // FINANCE ENTRIES
  Future<void> saveFinanceEntry(String userId, FinanceEntry entry) async {
    await _saveEntry<FinanceEntry>(
      userId,
      'finances',
      entry,
      (e) => e.toMap(),
    );
  }
  
  Stream<List<FinanceEntry>> getFinanceEntriesStream(
    String userId,
    {int days = 30}
  ) {
    return _getEntriesStream<FinanceEntry>(
      userId,
      'finances',
      (doc) => FinanceEntry.fromFirestore(doc),
      days: days,
    );
  }

  /// Obtiene entradas de finanzas una sola vez (para sincronización).
  Future<List<FinanceEntry>> getFinanceEntriesOnce(
    String userId, {
    int days = 30,
  }) async {
    try {
      final startDate = DateTime.now().subtract(Duration(days: days));
      final snapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('finances')
          .where('date', isGreaterThan: Timestamp.fromDate(startDate))
          .orderBy('date', descending: true)
          .limit(100)
          .get();
      return snapshot.docs
          .map((doc) => FinanceEntry.fromFirestore(doc))
          .toList();
    } catch (e, stackTrace) {
      ErrorHandler.logError('FirestoreService.getFinanceEntriesOnce', e, stackTrace);
      return [];
    }
  }

  // STRESS ENTRIES
  Future<void> saveStressEntry(String userId, StressEntry entry) async {
    await _saveEntry<StressEntry>(
      userId,
      'stress',
      entry,
      (e) => e.toMap(),
    );
  }
  
  Stream<List<StressEntry>> getStressEntriesStream(
    String userId,
    {int days = 30}
  ) {
    return _getEntriesStream<StressEntry>(
      userId,
      'stress',
      (doc) => StressEntry.fromFirestore(doc),
      days: days,
    );
  }

  /// Obtiene entradas de estrés una sola vez (para sincronización).
  Future<List<StressEntry>> getStressEntriesOnce(
    String userId, {
    int days = 30,
  }) async {
    try {
      final startDate = DateTime.now().subtract(Duration(days: days));
      final snapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('stress')
          .where('date', isGreaterThan: Timestamp.fromDate(startDate))
          .orderBy('date', descending: true)
          .limit(100)
          .get();
      return snapshot.docs
          .map((doc) => StressEntry.fromFirestore(doc))
          .toList();
    } catch (e, stackTrace) {
      ErrorHandler.logError('FirestoreService.getStressEntriesOnce', e, stackTrace);
      return [];
    }
  }

  // INSIGHTS
  Future<void> saveInsight(String userId, Map<String, dynamic> insightData) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('insights')
          .add({
        'data': insightData,
        'timestamp': FieldValue.serverTimestamp(),
        'type': 'correlation_analysis',
      });
    } catch (e, stackTrace) {
      ErrorHandler.logError('FirestoreService.saveInsight', e, stackTrace);
      throw ErrorHandler.handleGenericException(e);
    }
  }
  
  Stream<List<Insight>> getInsightsStream(String userId, {int limit = 10}) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('insights')
        .orderBy('timestamp', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Insight.fromFirestore(doc))
            .toList());
  }
  
  // UTILIDADES
  Future<bool> hasCheckInToday(String userId) async {
    try {
      String today = DateTime.now().toIso8601String().split('T')[0];
      
      DocumentSnapshot emotionDoc = await _firestore
          .collection('users')
          .doc(userId)
          .collection('emotions')
          .doc(today)
          .get();
      
      return emotionDoc.exists;
    } catch (e, stackTrace) {
      ErrorHandler.logError('FirestoreService.hasCheckInToday', e, stackTrace);
      return false;
    }
  }
  
  Future<Map<String, dynamic>> getAllUserData(
    String userId,
    {int days = 30}
  ) async {
    try {
      DateTime startDate = DateTime.now().subtract(Duration(days: days));

      QuerySnapshot emotionsSnapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('emotions')
          .where('date', isGreaterThan: Timestamp.fromDate(startDate))
          .get();

      QuerySnapshot healthSnapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('health')
          .where('date', isGreaterThan: Timestamp.fromDate(startDate))
          .get();

      QuerySnapshot financesSnapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('finances')
          .where('date', isGreaterThan: Timestamp.fromDate(startDate))
          .get();

      QuerySnapshot stressSnapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('stress')
          .where('date', isGreaterThan: Timestamp.fromDate(startDate))
          .get();

      return {
        'emotions': emotionsSnapshot.docs.map((d) => d.data()).toList(),
        'health': healthSnapshot.docs.map((d) => d.data()).toList(),
        'finances': financesSnapshot.docs.map((d) => d.data()).toList(),
        'stress': stressSnapshot.docs.map((d) => d.data()).toList(),
      };
    } catch (e, stackTrace) {
      ErrorHandler.logError('FirestoreService.getAllUserData', e, stackTrace);
      throw ErrorHandler.handleGenericException(e);
    }
  }

  // GDPR - Exportar todos los datos del usuario (sin límite de días)
  Future<Map<String, dynamic>> exportAllUserData(String userId) async {
    try {
      final userDoc = await _firestore.collection('users').doc(userId).get();

      QuerySnapshot emotionsSnapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('emotions')
          .get();

      QuerySnapshot healthSnapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('health')
          .get();

      QuerySnapshot financesSnapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('finances')
          .get();

      QuerySnapshot stressSnapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('stress')
          .get();

      QuerySnapshot insightsSnapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('insights')
          .get();

      return {
        'exportDate': DateTime.now().toIso8601String(),
        'userData': userDoc.data(),
        'emotions': emotionsSnapshot.docs.map((d) => d.data()).toList(),
        'health': healthSnapshot.docs.map((d) => d.data()).toList(),
        'finances': financesSnapshot.docs.map((d) => d.data()).toList(),
        'stress': stressSnapshot.docs.map((d) => d.data()).toList(),
        'insights': insightsSnapshot.docs.map((d) => d.data()).toList(),
      };
    } catch (e, stackTrace) {
      ErrorHandler.logError('FirestoreService.exportAllUserData', e, stackTrace);
      throw ErrorHandler.handleGenericException(e);
    }
  }

  // GDPR - Eliminar todos los datos del usuario
  Future<void> deleteAllUserData(String userId) async {
    try {
      final batch = _firestore.batch();

      // Eliminar emociones
      final emotionsSnapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('emotions')
          .get();
      for (final doc in emotionsSnapshot.docs) {
        batch.delete(doc.reference);
      }

      // Eliminar salud
      final healthSnapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('health')
          .get();
      for (final doc in healthSnapshot.docs) {
        batch.delete(doc.reference);
      }

      // Eliminar finanzas
      final financesSnapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('finances')
          .get();
      for (final doc in financesSnapshot.docs) {
        batch.delete(doc.reference);
      }

      // Eliminar estrés
      final stressSnapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('stress')
          .get();
      for (final doc in stressSnapshot.docs) {
        batch.delete(doc.reference);
      }

      // Eliminar insights
      final insightsSnapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('insights')
          .get();
      for (final doc in insightsSnapshot.docs) {
        batch.delete(doc.reference);
      }

      // Eliminar documento del usuario
      batch.delete(_firestore.collection('users').doc(userId));

      await batch.commit();
    } catch (e, stackTrace) {
      ErrorHandler.logError('FirestoreService.deleteAllUserData', e, stackTrace);
      throw ErrorHandler.handleGenericException(e);
    }
  }

  // EMERGENCY CONTACTS
  Future<List<Map<String, dynamic>>> getEmergencyContacts(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('emergency_contacts')
          .orderBy('isPrimary', descending: true)
          .orderBy('createdAt', descending: false)
          .get();
      
      return snapshot.docs.map((doc) => {
        'id': doc.id,
        ...doc.data(),
      }).toList();
    } catch (e, stackTrace) {
      ErrorHandler.logError('FirestoreService.getEmergencyContacts', e, stackTrace);
      throw ErrorHandler.handleGenericException(e);
    }
  }

  Future<void> addEmergencyContact(String userId, Map<String, dynamic> contact) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('emergency_contacts')
          .add(contact);
    } catch (e, stackTrace) {
      ErrorHandler.logError('FirestoreService.addEmergencyContact', e, stackTrace);
      throw ErrorHandler.handleGenericException(e);
    }
  }

  Future<void> updateEmergencyContact(
    String userId,
    String contactId,
    Map<String, dynamic> contact,
  ) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('emergency_contacts')
          .doc(contactId)
          .update(contact);
    } catch (e, stackTrace) {
      ErrorHandler.logError('FirestoreService.updateEmergencyContact', e, stackTrace);
      throw ErrorHandler.handleGenericException(e);
    }
  }

  Future<void> deleteEmergencyContact(String userId, String contactId) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('emergency_contacts')
          .doc(contactId)
          .delete();
    } catch (e, stackTrace) {
      ErrorHandler.logError('FirestoreService.deleteEmergencyContact', e, stackTrace);
      throw ErrorHandler.handleGenericException(e);
    }
  }
  
  // GOALS
  Future<String> createGoal(String userId, Goal goal) async {
    try {
      final docRef = await _firestore
          .collection('users')
          .doc(userId)
          .collection('goals')
          .add(goal.toMap());
      return docRef.id;
    } catch (e, stackTrace) {
      ErrorHandler.logError('FirestoreService.createGoal', e, stackTrace);
      throw ErrorHandler.handleGenericException(e);
    }
  }
  
  Future<List<Goal>> getGoals(String userId, {String? status}) async {
    try {
      Query query = _firestore
          .collection('users')
          .doc(userId)
          .collection('goals');
      
      if (status != null) {
        // Usar índice compuesto: status + created_at
        query = query
            .where('status', isEqualTo: status)
            .orderBy('created_at', descending: true);
      } else {
        // Sin filtro, solo ordenar por created_at
        query = query.orderBy('created_at', descending: true);
      }
      
      final snapshot = await query.get();
      return snapshot.docs.map((doc) => Goal.fromFirestore(doc)).toList();
    } catch (e, stackTrace) {
      ErrorHandler.logError('FirestoreService.getGoals', e, stackTrace);
      throw ErrorHandler.handleGenericException(e);
    }
  }
  
  Future<Goal?> getGoal(String userId, String goalId) async {
    try {
      final doc = await _firestore
          .collection('users')
          .doc(userId)
          .collection('goals')
          .doc(goalId)
          .get();
      
      if (doc.exists) {
        return Goal.fromFirestore(doc);
      }
      return null;
    } catch (e, stackTrace) {
      ErrorHandler.logError('FirestoreService.getGoal', e, stackTrace);
      throw ErrorHandler.handleGenericException(e);
    }
  }
  
  Future<void> updateGoal(String userId, String goalId, Map<String, dynamic> updates) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('goals')
          .doc(goalId)
          .update(updates);
    } catch (e, stackTrace) {
      ErrorHandler.logError('FirestoreService.updateGoal', e, stackTrace);
      throw ErrorHandler.handleGenericException(e);
    }
  }
  
  Future<void> deleteGoal(String userId, String goalId) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('goals')
          .doc(goalId)
          .delete();
    } catch (e, stackTrace) {
      ErrorHandler.logError('FirestoreService.deleteGoal', e, stackTrace);
      throw ErrorHandler.handleGenericException(e);
    }
  }
  
  // HABITS
  Future<String> createHabit(String userId, Habit habit) async {
    try {
      final docRef = await _firestore
          .collection('users')
          .doc(userId)
          .collection('habits')
          .add(habit.toMap());
      return docRef.id;
    } catch (e, stackTrace) {
      ErrorHandler.logError('FirestoreService.createHabit', e, stackTrace);
      throw ErrorHandler.handleGenericException(e);
    }
  }
  
  Future<List<Habit>> getHabits(String userId, {bool? isActive}) async {
    try {
      Query query = _firestore
          .collection('users')
          .doc(userId)
          .collection('habits');
      
      if (isActive != null) {
        // Usar índice compuesto: is_active + created_at
        query = query
            .where('is_active', isEqualTo: isActive)
            .orderBy('created_at', descending: true);
      } else {
        // Sin filtro, solo ordenar por created_at
        query = query.orderBy('created_at', descending: true);
      }
      
      final snapshot = await query.get();
      return snapshot.docs.map((doc) => Habit.fromFirestore(doc)).toList();
    } catch (e, stackTrace) {
      ErrorHandler.logError('FirestoreService.getHabits', e, stackTrace);
      throw ErrorHandler.handleGenericException(e);
    }
  }
  
  Future<Habit?> getHabit(String userId, String habitId) async {
    try {
      final doc = await _firestore
          .collection('users')
          .doc(userId)
          .collection('habits')
          .doc(habitId)
          .get();
      
      if (doc.exists) {
        return Habit.fromFirestore(doc);
      }
      return null;
    } catch (e, stackTrace) {
      ErrorHandler.logError('FirestoreService.getHabit', e, stackTrace);
      throw ErrorHandler.handleGenericException(e);
    }
  }
  
  Future<void> updateHabit(String userId, String habitId, Map<String, dynamic> updates) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('habits')
          .doc(habitId)
          .update(updates);
    } catch (e, stackTrace) {
      ErrorHandler.logError('FirestoreService.updateHabit', e, stackTrace);
      throw ErrorHandler.handleGenericException(e);
    }
  }
  
  Future<void> deleteHabit(String userId, String habitId) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('habits')
          .doc(habitId)
          .delete();
    } catch (e, stackTrace) {
      ErrorHandler.logError('FirestoreService.deleteHabit', e, stackTrace);
      throw ErrorHandler.handleGenericException(e);
    }
  }
  
  // BADGES
  Future<String> createBadge(String userId, Badge badge) async {
    try {
      final docRef = await _firestore
          .collection('users')
          .doc(userId)
          .collection('badges')
          .add(badge.toMap());
      return docRef.id;
    } catch (e, stackTrace) {
      ErrorHandler.logError('FirestoreService.createBadge', e, stackTrace);
      throw ErrorHandler.handleGenericException(e);
    }
  }
  
  Future<List<Badge>> getBadges(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('badges')
          .orderBy('earned_at', descending: true)
          .get();
      return snapshot.docs.map((doc) => Badge.fromFirestore(doc)).toList();
    } catch (e, stackTrace) {
      ErrorHandler.logError('FirestoreService.getBadges', e, stackTrace);
      throw ErrorHandler.handleGenericException(e);
    }
  }
  
  Future<Badge?> getBadge(String userId, String badgeId) async {
    try {
      final doc = await _firestore
          .collection('users')
          .doc(userId)
          .collection('badges')
          .doc(badgeId)
          .get();
      
      if (doc.exists) {
        return Badge.fromFirestore(doc);
      }
      return null;
    } catch (e, stackTrace) {
      ErrorHandler.logError('FirestoreService.getBadge', e, stackTrace);
      throw ErrorHandler.handleGenericException(e);
    }
  }

  // ALERTS
  Future<void> saveAlert(String userId, Alert alert) async {
    try {
      if (alert.id != null) {
        await _firestore
            .collection('users')
            .doc(userId)
            .collection('alerts')
            .doc(alert.id)
            .set(alert.toMap());
      } else {
        await _firestore
            .collection('users')
            .doc(userId)
            .collection('alerts')
            .add(alert.toMap());
      }
    } catch (e, stackTrace) {
      ErrorHandler.logError('FirestoreService.saveAlert', e, stackTrace);
      throw ErrorHandler.handleGenericException(e);
    }
  }

  Future<void> saveAlerts(String userId, List<Alert> alerts) async {
    try {
      final batch = _firestore.batch();
      final alertsRef = _firestore
          .collection('users')
          .doc(userId)
          .collection('alerts');

      for (final alert in alerts) {
        if (alert.id != null) {
          batch.set(alertsRef.doc(alert.id), alert.toMap());
        } else {
          batch.set(alertsRef.doc(), alert.toMap());
        }
      }

      await batch.commit();
    } catch (e, stackTrace) {
      ErrorHandler.logError('FirestoreService.saveAlerts', e, stackTrace);
      throw ErrorHandler.handleGenericException(e);
    }
  }

  Stream<List<Alert>> getAlertsStream(
    String userId, {
    bool activeOnly = true,
    int limit = 50,
  }) {
    try {
      Query query = _firestore
          .collection('users')
          .doc(userId)
          .collection('alerts');

      // Para usar el índice compuesto, primero aplicamos el where, luego el orderBy
      if (activeOnly) {
        query = query
            .where('is_active', isEqualTo: true)
            .orderBy('detected_at', descending: true);
      } else {
        query = query.orderBy('detected_at', descending: true);
      }

      query = query.limit(limit);

      return query.snapshots().map((snapshot) => snapshot.docs
          .map((doc) => Alert.fromFirestore(doc))
          .toList());
    } catch (e, stackTrace) {
      ErrorHandler.logError('FirestoreService.getAlertsStream', e, stackTrace);
      return Stream.value([]);
    }
  }

  Future<void> acknowledgeAlert(String userId, String alertId) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('alerts')
          .doc(alertId)
          .update({
        'acknowledged_at': FieldValue.serverTimestamp(),
        'is_active': false,
      });
    } catch (e, stackTrace) {
      ErrorHandler.logError('FirestoreService.acknowledgeAlert', e, stackTrace);
      throw ErrorHandler.handleGenericException(e);
    }
  }

  Future<void> deleteAlert(String userId, String alertId) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('alerts')
          .doc(alertId)
          .delete();
    } catch (e, stackTrace) {
      ErrorHandler.logError('FirestoreService.deleteAlert', e, stackTrace);
      throw ErrorHandler.handleGenericException(e);
    }
  }

  // ROUTINE COMPLETIONS
  Future<void> saveRoutineCompletion(String userId, RoutineCompletion completion) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('routine_completions')
          .add(completion.toMap());
    } catch (e, stackTrace) {
      ErrorHandler.logError('FirestoreService.saveRoutineCompletion', e, stackTrace);
      throw ErrorHandler.handleGenericException(e);
    }
  }

  Stream<List<RoutineCompletion>> getRoutineCompletionsStream(
    String userId, {
    int days = 30,
    int limit = 50,
  }) {
    final startDate = DateTime.now().subtract(Duration(days: days));
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('routine_completions')
        .where('completed_at', isGreaterThan: Timestamp.fromDate(startDate))
        .orderBy('completed_at', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => RoutineCompletion.fromFirestore(doc))
            .toList());
  }

  // ============== COMMUNITY POSTS ==============

  Future<String> createCommunityPost(CommunityPost post) async {
    try {
      final docRef = await _firestore
          .collection('community_posts')
          .add(post.toMap());
      return docRef.id;
    } catch (e, stackTrace) {
      ErrorHandler.logError('FirestoreService.createCommunityPost', e, stackTrace);
      throw ErrorHandler.handleGenericException(e);
    }
  }

  Stream<List<CommunityPost>> getCommunityPostsStream({int limit = 20}) {
    return _firestore
        .collection('community_posts')
        .orderBy('created_at', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => CommunityPost.fromFirestore(doc))
            .toList());
  }

  Future<List<CommunityPost>> getCommunityPosts({
    int limit = 20,
    DocumentSnapshot? startAfter,
  }) async {
    try {
      Query query = _firestore
          .collection('community_posts')
          .orderBy('created_at', descending: true)
          .limit(limit);

      if (startAfter != null) {
        query = query.startAfterDocument(startAfter);
      }

      final snapshot = await query.get();
      return snapshot.docs
          .map((doc) => CommunityPost.fromFirestore(doc))
          .toList();
    } catch (e, stackTrace) {
      ErrorHandler.logError('FirestoreService.getCommunityPosts', e, stackTrace);
      throw ErrorHandler.handleGenericException(e);
    }
  }

  Future<void> togglePostLike(String postId, String userId) async {
    try {
      final postRef = _firestore.collection('community_posts').doc(postId);
      final postDoc = await postRef.get();

      if (!postDoc.exists) return;

      final likedBy = List<String>.from(postDoc.data()?['liked_by'] ?? []);
      final isLiked = likedBy.contains(userId);

      if (isLiked) {
        likedBy.remove(userId);
      } else {
        likedBy.add(userId);
      }

      await postRef.update({
        'liked_by': likedBy,
        'likes_count': likedBy.length,
      });
    } catch (e, stackTrace) {
      ErrorHandler.logError('FirestoreService.togglePostLike', e, stackTrace);
      throw ErrorHandler.handleGenericException(e);
    }
  }

  Future<void> deleteCommunityPost(String postId) async {
    try {
      await _firestore.collection('community_posts').doc(postId).delete();
    } catch (e, stackTrace) {
      ErrorHandler.logError('FirestoreService.deleteCommunityPost', e, stackTrace);
      throw ErrorHandler.handleGenericException(e);
    }
  }

  // ============== SUPPORT GROUPS ==============

  Future<String> createSupportGroup(SupportGroup group) async {
    try {
      final docRef = await _firestore
          .collection('support_groups')
          .add(group.toMap());
      return docRef.id;
    } catch (e, stackTrace) {
      ErrorHandler.logError('FirestoreService.createSupportGroup', e, stackTrace);
      throw ErrorHandler.handleGenericException(e);
    }
  }

  Stream<List<SupportGroup>> getSupportGroupsStream({int limit = 20}) {
    return _firestore
        .collection('support_groups')
        .where('is_public', isEqualTo: true)
        .orderBy('last_activity_at', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => SupportGroup.fromFirestore(doc))
            .toList());
  }

  Future<List<SupportGroup>> getUserGroups(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('support_groups')
          .where('member_ids', arrayContains: userId)
          .orderBy('last_activity_at', descending: true)
          .get();
      return snapshot.docs
          .map((doc) => SupportGroup.fromFirestore(doc))
          .toList();
    } catch (e, stackTrace) {
      ErrorHandler.logError('FirestoreService.getUserGroups', e, stackTrace);
      throw ErrorHandler.handleGenericException(e);
    }
  }

  Future<SupportGroup?> getSupportGroup(String groupId) async {
    try {
      final doc = await _firestore
          .collection('support_groups')
          .doc(groupId)
          .get();
      if (doc.exists) {
        return SupportGroup.fromFirestore(doc);
      }
      return null;
    } catch (e, stackTrace) {
      ErrorHandler.logError('FirestoreService.getSupportGroup', e, stackTrace);
      throw ErrorHandler.handleGenericException(e);
    }
  }

  Future<void> joinGroup(String groupId, String userId) async {
    try {
      final groupRef = _firestore.collection('support_groups').doc(groupId);
      await groupRef.update({
        'member_ids': FieldValue.arrayUnion([userId]),
        'members_count': FieldValue.increment(1),
        'last_activity_at': FieldValue.serverTimestamp(),
      });
    } catch (e, stackTrace) {
      ErrorHandler.logError('FirestoreService.joinGroup', e, stackTrace);
      throw ErrorHandler.handleGenericException(e);
    }
  }

  Future<void> leaveGroup(String groupId, String userId) async {
    try {
      final groupRef = _firestore.collection('support_groups').doc(groupId);
      await groupRef.update({
        'member_ids': FieldValue.arrayRemove([userId]),
        'members_count': FieldValue.increment(-1),
      });
    } catch (e, stackTrace) {
      ErrorHandler.logError('FirestoreService.leaveGroup', e, stackTrace);
      throw ErrorHandler.handleGenericException(e);
    }
  }

  Future<void> deleteSupportGroup(String groupId) async {
    try {
      // Eliminar mensajes del grupo primero
      final messagesSnapshot = await _firestore
          .collection('support_groups')
          .doc(groupId)
          .collection('messages')
          .get();

      final batch = _firestore.batch();
      for (final doc in messagesSnapshot.docs) {
        batch.delete(doc.reference);
      }
      batch.delete(_firestore.collection('support_groups').doc(groupId));
      await batch.commit();
    } catch (e, stackTrace) {
      ErrorHandler.logError('FirestoreService.deleteSupportGroup', e, stackTrace);
      throw ErrorHandler.handleGenericException(e);
    }
  }

  // ============== GROUP MESSAGES ==============

  Future<void> sendGroupMessage(String groupId, GroupMessage message) async {
    try {
      await _firestore
          .collection('support_groups')
          .doc(groupId)
          .collection('messages')
          .add(message.toMap());

      // Actualizar última actividad del grupo
      await _firestore.collection('support_groups').doc(groupId).update({
        'last_activity_at': FieldValue.serverTimestamp(),
      });
    } catch (e, stackTrace) {
      ErrorHandler.logError('FirestoreService.sendGroupMessage', e, stackTrace);
      throw ErrorHandler.handleGenericException(e);
    }
  }

  Stream<List<GroupMessage>> getGroupMessagesStream(
    String groupId, {
    int limit = 50,
  }) {
    return _firestore
        .collection('support_groups')
        .doc(groupId)
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => GroupMessage.fromFirestore(doc))
            .toList()
            .reversed
            .toList());
  }

  // ============== GROUP POSTS (FEEDS) ==============

  Future<String> createGroupPost(GroupPost post) async {
    try {
      final docRef = await _firestore
          .collection('support_groups')
          .doc(post.groupId)
          .collection('posts')
          .add(post.toMap());

      // Actualizar última actividad del grupo
      await _firestore.collection('support_groups').doc(post.groupId).update({
        'last_activity_at': FieldValue.serverTimestamp(),
      });

      return docRef.id;
    } catch (e, stackTrace) {
      ErrorHandler.logError('FirestoreService.createGroupPost', e, stackTrace);
      throw ErrorHandler.handleGenericException(e);
    }
  }

  Stream<List<GroupPost>> getGroupPostsStream(
    String groupId, {
    int limit = 50,
  }) {
    return _firestore
        .collection('support_groups')
        .doc(groupId)
        .collection('posts')
        .orderBy('created_at', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => GroupPost.fromFirestore(doc))
            .toList());
  }

  Future<void> toggleGroupPostLike(String groupId, String postId, String userId) async {
    try {
      final postRef = _firestore
          .collection('support_groups')
          .doc(groupId)
          .collection('posts')
          .doc(postId);
      final postDoc = await postRef.get();

      if (!postDoc.exists) return;

      final likedBy = List<String>.from(postDoc.data()?['liked_by'] ?? []);
      final isLiked = likedBy.contains(userId);

      if (isLiked) {
        likedBy.remove(userId);
      } else {
        likedBy.add(userId);
      }

      await postRef.update({
        'liked_by': likedBy,
        'likes_count': likedBy.length,
      });
    } catch (e, stackTrace) {
      ErrorHandler.logError('FirestoreService.toggleGroupPostLike', e, stackTrace);
      throw ErrorHandler.handleGenericException(e);
    }
  }

  Future<void> deleteGroupPost(String groupId, String postId) async {
    try {
      await _firestore
          .collection('support_groups')
          .doc(groupId)
          .collection('posts')
          .doc(postId)
          .delete();
    } catch (e, stackTrace) {
      ErrorHandler.logError('FirestoreService.deleteGroupPost', e, stackTrace);
      throw ErrorHandler.handleGenericException(e);
    }
  }

  // ============== WEEKLY CHALLENGES ==============

  Future<String> createWeeklyChallenge(WeeklyChallenge challenge) async {
    try {
      final docRef = await _firestore
          .collection('weekly_challenges')
          .add(challenge.toMap());
      return docRef.id;
    } catch (e, stackTrace) {
      ErrorHandler.logError('FirestoreService.createWeeklyChallenge', e, stackTrace);
      throw ErrorHandler.handleGenericException(e);
    }
  }

  Stream<List<WeeklyChallenge>> getActiveChallengesStream({int limit = 20}) {
    return _firestore
        .collection('weekly_challenges')
        .where('is_active', isEqualTo: true)
        .where('end_date', isGreaterThan: Timestamp.fromDate(DateTime.now()))
        .orderBy('end_date', descending: false)
        .limit(limit)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => WeeklyChallenge.fromFirestore(doc))
            .toList());
  }

  Future<List<WeeklyChallenge>> getActiveChallenges() async {
    try {
      final snapshot = await _firestore
          .collection('weekly_challenges')
          .where('is_active', isEqualTo: true)
          .where('end_date', isGreaterThan: Timestamp.fromDate(DateTime.now()))
          .orderBy('end_date', descending: false)
          .get();
      return snapshot.docs
          .map((doc) => WeeklyChallenge.fromFirestore(doc))
          .toList();
    } catch (e, stackTrace) {
      ErrorHandler.logError('FirestoreService.getActiveChallenges', e, stackTrace);
      throw ErrorHandler.handleGenericException(e);
    }
  }

  Future<WeeklyChallenge?> getChallenge(String challengeId) async {
    try {
      final doc = await _firestore
          .collection('weekly_challenges')
          .doc(challengeId)
          .get();
      if (doc.exists) {
        return WeeklyChallenge.fromFirestore(doc);
      }
      return null;
    } catch (e, stackTrace) {
      ErrorHandler.logError('FirestoreService.getChallenge', e, stackTrace);
      throw ErrorHandler.handleGenericException(e);
    }
  }

  // ============== CHALLENGE PARTICIPANTS ==============

  Future<void> joinChallenge(
    String challengeId,
    ChallengeParticipant participant,
  ) async {
    try {
      // Agregar participante
      await _firestore
          .collection('weekly_challenges')
          .doc(challengeId)
          .collection('participants')
          .doc(participant.userId)
          .set(participant.toMap());

      // Incrementar contador
      await _firestore
          .collection('weekly_challenges')
          .doc(challengeId)
          .update({
        'participants_count': FieldValue.increment(1),
      });
    } catch (e, stackTrace) {
      ErrorHandler.logError('FirestoreService.joinChallenge', e, stackTrace);
      throw ErrorHandler.handleGenericException(e);
    }
  }

  Future<ChallengeParticipant?> getChallengeParticipant(
    String challengeId,
    String userId,
  ) async {
    try {
      final doc = await _firestore
          .collection('weekly_challenges')
          .doc(challengeId)
          .collection('participants')
          .doc(userId)
          .get();
      if (doc.exists) {
        return ChallengeParticipant.fromFirestore(doc);
      }
      return null;
    } catch (e, stackTrace) {
      ErrorHandler.logError('FirestoreService.getChallengeParticipant', e, stackTrace);
      throw ErrorHandler.handleGenericException(e);
    }
  }

  Future<void> updateChallengeProgress(
    String challengeId,
    String userId,
    double progress, {
    bool isCompleted = false,
  }) async {
    try {
      final updates = <String, dynamic>{
        'current_progress': progress,
        'is_completed': isCompleted,
      };

      if (isCompleted) {
        updates['completed_at'] = FieldValue.serverTimestamp();
      }

      await _firestore
          .collection('weekly_challenges')
          .doc(challengeId)
          .collection('participants')
          .doc(userId)
          .update(updates);
    } catch (e, stackTrace) {
      ErrorHandler.logError('FirestoreService.updateChallengeProgress', e, stackTrace);
      throw ErrorHandler.handleGenericException(e);
    }
  }

  Stream<List<ChallengeParticipant>> getChallengeLeaderboardStream(
    String challengeId, {
    int limit = 20,
  }) {
    return _firestore
        .collection('weekly_challenges')
        .doc(challengeId)
        .collection('participants')
        .orderBy('current_progress', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ChallengeParticipant.fromFirestore(doc))
            .toList());
  }

  Future<List<ChallengeParticipant>> getChallengeLeaderboard(
    String challengeId, {
    int limit = 20,
  }) async {
    try {
      final snapshot = await _firestore
          .collection('weekly_challenges')
          .doc(challengeId)
          .collection('participants')
          .orderBy('current_progress', descending: true)
          .limit(limit)
          .get();
      return snapshot.docs
          .map((doc) => ChallengeParticipant.fromFirestore(doc))
          .toList();
    } catch (e, stackTrace) {
      ErrorHandler.logError('FirestoreService.getChallengeLeaderboard', e, stackTrace);
      throw ErrorHandler.handleGenericException(e);
    }
  }

  Future<bool> isUserInChallenge(String challengeId, String userId) async {
    try {
      final doc = await _firestore
          .collection('weekly_challenges')
          .doc(challengeId)
          .collection('participants')
          .doc(userId)
          .get();
      return doc.exists;
    } catch (e, stackTrace) {
      ErrorHandler.logError('FirestoreService.isUserInChallenge', e, stackTrace);
      return false;
    }
  }

  // ============== NOTIFICATIONS ==============

  /// Obtener notificaciones del usuario (últimos 7 días)
  Stream<List<Notification>> getNotificationsStream(String userId, {int limit = 50}) {
    final cutoffDate = DateTime.now().subtract(const Duration(days: 7));
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('notifications')
        .where('created_at', isGreaterThan: Timestamp.fromDate(cutoffDate))
        .orderBy('created_at', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Notification.fromFirestore(doc))
            .toList());
  }

  /// Obtener notificaciones del usuario (últimos 7 días) - una sola vez
  Future<List<Notification>> getNotifications(String userId) async {
    try {
      final cutoffDate = DateTime.now().subtract(const Duration(days: 7));
      // Obtener todas las notificaciones y filtrar por fecha en memoria
      // ya que algunas pueden no tener created_at
      final snapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('notifications')
          .limit(100) // Limitar para evitar cargar demasiadas
          .get();
      
      final notifications = snapshot.docs
          .map((doc) => Notification.fromFirestore(doc))
          .where((notification) => notification.createdAt.isAfter(cutoffDate))
          .toList();
      
      // Ordenar manualmente por fecha descendente
      notifications.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      
      return notifications;
    } catch (e, stackTrace) {
      ErrorHandler.logError('FirestoreService.getNotifications', e, stackTrace);
      return [];
    }
  }

  /// Marcar notificación como leída
  Future<void> markNotificationAsRead(String userId, String notificationId) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('notifications')
          .doc(notificationId)
          .update({'read': true});
    } catch (e, stackTrace) {
      ErrorHandler.logError('FirestoreService.markNotificationAsRead', e, stackTrace);
    }
  }

  /// Marcar todas las notificaciones como leídas
  Future<void> markAllNotificationsAsRead(String userId) async {
    try {
      final cutoffDate = DateTime.now().subtract(const Duration(days: 7));
      final snapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('notifications')
          .where('read', isEqualTo: false)
          .limit(100)
          .get();

      final batch = _firestore.batch();
      int count = 0;
      for (final doc in snapshot.docs) {
        final notification = Notification.fromFirestore(doc);
        // Solo marcar las de los últimos 7 días
        if (notification.createdAt.isAfter(cutoffDate)) {
          batch.update(doc.reference, {'read': true});
          count++;
          if (count >= 500) break; // Límite de batch
        }
      }
      if (count > 0) {
        await batch.commit();
      }
    } catch (e, stackTrace) {
      ErrorHandler.logError('FirestoreService.markAllNotificationsAsRead', e, stackTrace);
    }
  }

  /// Guardar una notificación en Firestore
  /// Útil para crear notificaciones desde la app
  Future<String> saveNotification(String userId, Notification notification) async {
    try {
      final docRef = await _firestore
          .collection('users')
          .doc(userId)
          .collection('notifications')
          .add(notification.toMap());
      return docRef.id;
    } catch (e, stackTrace) {
      ErrorHandler.logError('FirestoreService.saveNotification', e, stackTrace);
      throw ErrorHandler.handleGenericException(e);
    }
  }
}
