import '../../repositories/data_repository.dart';
import '../../entities/emotion_entry_entity.dart';
import '../../entities/health_entry_entity.dart';
import '../../entities/finance_entry_entity.dart';
import '../../entities/stress_entry_entity.dart';

class SaveCheckInUseCase {
  final DataRepository repository;
  
  SaveCheckInUseCase(this.repository);
  
  Future<bool> call({
    required String userId,
    required EmotionEntryEntity emotionEntry,
    required HealthEntryEntity healthEntry,
    required FinanceEntryEntity financeEntry,
    required StressEntryEntity stressEntry,
  }) async {
    try {
      await Future.wait([
        repository.saveEmotionEntry(userId, emotionEntry),
        repository.saveHealthEntry(userId, healthEntry),
        repository.saveFinanceEntry(userId, financeEntry),
        repository.saveStressEntry(userId, stressEntry),
      ]);
      return true;
    } catch (e) {
      return false;
    }
  }
}
