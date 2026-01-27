import 'package:cloud_functions/cloud_functions.dart';
import 'error_handler.dart';

/// Servicio para llamar a Cloud Functions en lugar de Gemini directamente
/// Esto permite caché compartido y optimización de costos
class CloudFunctionsService {
  final FirebaseFunctions _functions = FirebaseFunctions.instance;

  /// Analizar correlaciones usando Cloud Functions
  /// La función en el backend buscará en caché antes de llamar a Gemini
  Future<Map<String, dynamic>> analyzeCorrelations(
    Map<String, dynamic> userData,
  ) async {
    try {
      final callable = _functions.httpsCallable('analyzeCorrelations');
      final result = await callable.call({
        'userData': userData,
      });
      return Map<String, dynamic>.from(result.data);
    } catch (e, stackTrace) {
      ErrorHandler.logError('CloudFunctionsService.analyzeCorrelations', e, stackTrace);
      throw ErrorHandler.handleGenericException(e);
    }
  }

  /// Generar rutina usando Cloud Functions
  /// La función buscará templates pre-generados antes de usar Gemini
  Future<Map<String, dynamic>> generateRoutine({
    required String type,
    int? durationMinutes,
    int? difficulty,
    Map<String, dynamic>? userData,
  }) async {
    try {
      final callable = _functions.httpsCallable('generateRoutine');
      final result = await callable.call({
        'type': type,
        'durationMinutes': durationMinutes,
        'difficulty': difficulty,
        'userData': userData,
      });
      return Map<String, dynamic>.from(result.data);
    } catch (e, stackTrace) {
      ErrorHandler.logError('CloudFunctionsService.generateRoutine', e, stackTrace);
      throw ErrorHandler.handleGenericException(e);
    }
  }

  /// Chat con IA usando Cloud Functions
  /// La función puede usar base de conocimiento antes de Gemini
  Future<String> chat(
    String message,
    Map<String, dynamic> userData,
    List<Map<String, String>> history,
  ) async {
    try {
      final callable = _functions.httpsCallable('chatWithAI');
      final result = await callable.call({
        'message': message,
        'userData': userData,
        'history': history,
      });
      return result.data['response'] ?? 'No pude procesar tu mensaje';
    } catch (e, stackTrace) {
      ErrorHandler.logError('CloudFunctionsService.chat', e, stackTrace);
      throw ErrorHandler.handleGenericException(e);
    }
  }

  /// Obtener recomendaciones diarias usando Cloud Functions
  /// Las recomendaciones se generan una vez por categoría y se comparten
  Future<List<String>> getDailyRecommendations(
    Map<String, dynamic> userData,
  ) async {
    try {
      final callable = _functions.httpsCallable('getDailyRecommendations');
      final result = await callable.call({
        'userData': userData,
      });
      return List<String>.from(result.data['recommendations'] ?? []);
    } catch (e, stackTrace) {
      ErrorHandler.logError('CloudFunctionsService.getDailyRecommendations', e, stackTrace);
      throw ErrorHandler.handleGenericException(e);
    }
  }
}
