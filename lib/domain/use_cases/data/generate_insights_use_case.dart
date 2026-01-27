import '../../repositories/data_repository.dart';
import '../../repositories/ai_repository.dart';

class GenerateInsightsUseCase {
  final DataRepository dataRepository;
  final AiRepository aiRepository;
  
  GenerateInsightsUseCase(this.dataRepository, this.aiRepository);
  
  Future<void> call(String userId) async {
    final userData = await dataRepository.getAllUserData(userId, days: 30);
    final analysis = await aiRepository.analyzeCorrelations(userData);
    
    if (!analysis.containsKey('error')) {
      await dataRepository.saveInsight(userId, analysis);
    }
  }
}
