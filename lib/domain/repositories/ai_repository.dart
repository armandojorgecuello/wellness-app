abstract class AiRepository {
  Future<Map<String, dynamic>> analyzeCorrelations(Map<String, dynamic> userData);
  Future<List<String>> getDailyRecommendations(Map<String, dynamic> userData);
  Future<String> chat(String message, Map<String, dynamic> userData, List<Map<String, String>> history);
}
