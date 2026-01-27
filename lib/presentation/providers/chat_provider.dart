import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/repositories/ai_repository.dart';
import 'repositories_provider.dart';

part 'chat_provider.g.dart';

class ChatMessage {
  final String role;
  final String content;
  final DateTime timestamp;

  ChatMessage({
    required this.role,
    required this.content,
    required this.timestamp,
  });
}

@riverpod
class ChatNotifier extends _$ChatNotifier {
  @override
  List<ChatMessage> build() {
    return [];
  }

  Future<void> sendMessage(String message, String userId) async {
    // Agregar mensaje del usuario
    state = [
      ...state,
      ChatMessage(
        role: 'user',
        content: message,
        timestamp: DateTime.now(),
      ),
    ];

    try {
      // Obtener datos del usuario
      final dataRepository = ref.read(dataRepositoryProvider);
      final aiRepository = ref.read(aiRepositoryProvider);
      
      final userData = await dataRepository.getAllUserData(userId, days: 30);
      
      // Preparar historial
      final history = state
          .where((m) => m.role != 'system')
          .map((m) => {
                'role': m.role,
                'content': m.content,
              })
          .toList();

      // Obtener respuesta de IA usando el método chat
      final aiResponse = await _getChatResponse(message, userData, history, aiRepository);
      
      // Agregar respuesta de IA
      state = [
        ...state,
        ChatMessage(
          role: 'assistant',
          content: aiResponse,
          timestamp: DateTime.now(),
        ),
      ];
    } catch (e) {
      state = [
        ...state,
        ChatMessage(
          role: 'assistant',
          content: 'Lo siento, hubo un error al procesar tu mensaje. Por favor, intenta nuevamente.',
          timestamp: DateTime.now(),
        ),
      ];
    }
  }

  Future<String> _getChatResponse(
    String message,
    Map<String, dynamic> userData,
    List<Map<String, String>> history,
    AiRepository aiRepository,
  ) async {
    return await aiRepository.chat(message, userData, history);
  }

  void clearChat() {
    state = [];
  }
}
