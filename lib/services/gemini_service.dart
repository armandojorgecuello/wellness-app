import 'cloud_functions_service.dart';
import 'error_handler.dart';

/// Servicio que ahora usa Cloud Functions en lugar de llamar directamente a Gemini API
/// Esto permite caché compartido, optimización de costos y mejor control
class GeminiService {
  final CloudFunctionsService _cloudFunctions = CloudFunctionsService();

  /// Analizar correlaciones usando Cloud Functions (con caché compartido)
  Future<Map<String, dynamic>> analyzeCorrelations(
      Map<String, dynamic> userData) async {
    try {
      return await _cloudFunctions.analyzeCorrelations(userData);
    } catch (e, stackTrace) {
      ErrorHandler.logError('GeminiService.analyzeCorrelations', e, stackTrace);
      rethrow;
    }
  }

  /// Chat con IA usando Cloud Functions (con base de conocimiento)
  Future<String> chat(
    String message,
    Map<String, dynamic> userData,
    List<Map<String, String>> history,
  ) async {
    try {
      return await _cloudFunctions.chat(message, userData, history);
    } catch (e, stackTrace) {
      ErrorHandler.logError('GeminiService.chat', e, stackTrace);
      rethrow;
    }
  }

  /// Obtener recomendaciones diarias usando Cloud Functions (compartidas por categoría)
  Future<List<String>> getDailyRecommendations(
      Map<String, dynamic> userData) async {
    try {
      return await _cloudFunctions.getDailyRecommendations(userData);
    } catch (e, stackTrace) {
      ErrorHandler.logError('GeminiService.getDailyRecommendations', e, stackTrace);
      return [];
    }
  }

  /// Generar rutina usando Cloud Functions (con templates pre-generados)
  Future<Map<String, dynamic>> generateRoutine({
    required String
        type, // 'breathing', 'meditation', 'exercise', 'stress_management'
    int? durationMinutes,
    int? difficulty,
    Map<String, dynamic>? userData,
  }) async {
    try {
      return await _cloudFunctions.generateRoutine(
        type: type,
        durationMinutes: durationMinutes,
        difficulty: difficulty,
        userData: userData,
      );
    } catch (e, stackTrace) {
      ErrorHandler.logError('GeminiService.generateRoutine', e, stackTrace);
      rethrow;
    }
  }

  // Métodos de construcción de prompts removidos - ahora se manejan en Cloud Functions

  /// Generar plan de acción (usando chat con contexto de crisis)
  Future<Map<String, dynamic>> generateActionPlan(
      Map<String, dynamic> userData) async {
    try {
      final message = 'Necesito un plan de acción inmediato para manejar esta situación de crisis o emergencia.';
      final response = await _cloudFunctions.chat(message, userData, []);
      return {'action_plan': response};
    } catch (e, stackTrace) {
      ErrorHandler.logError('GeminiService.generateActionPlan', e, stackTrace);
      rethrow;
    }
  }
}
