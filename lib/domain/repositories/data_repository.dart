import '../entities/emotion_entry_entity.dart';
import '../entities/health_entry_entity.dart';
import '../entities/finance_entry_entity.dart';
import '../entities/stress_entry_entity.dart';
import '../entities/insight_entity.dart';

abstract class DataRepository {
  // Emotion Entries
  Future<void> saveEmotionEntry(String userId, EmotionEntryEntity entry);
  Stream<List<EmotionEntryEntity>> getEmotionEntriesStream(String userId, {int days = 30});
  
  // Health Entries
  Future<void> saveHealthEntry(String userId, HealthEntryEntity entry);
  Stream<List<HealthEntryEntity>> getHealthEntriesStream(String userId, {int days = 30});
  
  // Finance Entries
  Future<void> saveFinanceEntry(String userId, FinanceEntryEntity entry);
  Stream<List<FinanceEntryEntity>> getFinanceEntriesStream(String userId, {int days = 30});
  
  // Stress Entries
  Future<void> saveStressEntry(String userId, StressEntryEntity entry);
  Stream<List<StressEntryEntity>> getStressEntriesStream(String userId, {int days = 30});
  
  // Insights
  Future<void> saveInsight(String userId, Map<String, dynamic> insightData);
  Stream<List<InsightEntity>> getInsightsStream(String userId, {int limit = 10});
  
  // Utilities
  Future<bool> hasCheckInToday(String userId);
  Future<Map<String, dynamic>> getAllUserData(String userId, {int days = 30});

  // GDPR
  Future<Map<String, dynamic>> exportAllUserData(String userId);
  Future<void> deleteAllUserData(String userId);

  // Emergency Contacts
  Future<List<Map<String, dynamic>>> getEmergencyContacts(String userId);
  Future<void> addEmergencyContact(String userId, Map<String, dynamic> contact);
  Future<void> updateEmergencyContact(String userId, String contactId, Map<String, dynamic> contact);
  Future<void> deleteEmergencyContact(String userId, String contactId);
}
