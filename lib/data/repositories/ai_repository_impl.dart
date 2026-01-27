import '../../domain/repositories/ai_repository.dart';
import '../../services/cloud_functions_service.dart';

/// Implementación del repositorio de IA usando Cloud Functions
/// Todas las llamadas pasan por Cloud Functions para optimización y caché
class AiRepositoryImpl implements AiRepository {
  final CloudFunctionsService _cloudFunctions;
  
  AiRepositoryImpl(this._cloudFunctions);
  
  @override
  Future<Map<String, dynamic>> analyzeCorrelations(Map<String, dynamic> userData) async {
    return await _cloudFunctions.analyzeCorrelations(userData);
  }
  
  @override
  Future<List<String>> getDailyRecommendations(Map<String, dynamic> userData) async {
    return await _cloudFunctions.getDailyRecommendations(userData);
  }
  
  @override
  Future<String> chat(String message, Map<String, dynamic> userData, List<Map<String, String>> history) async {
    return await _cloudFunctions.chat(message, userData, history);
  }
}
