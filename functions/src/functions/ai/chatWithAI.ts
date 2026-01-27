import * as functions from 'firebase-functions';
import { GeminiService } from '../../services/gemini.service';
import { RateLimiterService } from '../../services/rateLimiter.service';

const geminiService = new GeminiService();
const rateLimiter = new RateLimiterService();

// Base de conocimiento simple para preguntas comunes (evita llamadas a Gemini)
const commonAnswers: { [key: string]: string } = {
  'patrones': 'Puedo ayudarte a identificar patrones en tus datos. Revisa la sección de Insights para ver análisis detallados.',
  'correlaciones': 'Las correlaciones muestran relaciones entre tus emociones, salud, finanzas y estrés. Revisa Insights para más detalles.',
  'recomendaciones': 'Puedo darte recomendaciones personalizadas. Revisa la sección de Recomendaciones Diarias.',
  'rutinas': 'Puedo ayudarte a crear rutinas personalizadas. Ve a la sección de Rutinas para generar una nueva.',
};

export const chatWithAI = functions
  .runWith({
    timeoutSeconds: 20, // Reducido (chat debe ser rápido)
    memory: '256MB',
    maxInstances: 20, // Más instancias para chat (más concurrente)
  })
  .https.onCall(async (data, context) => {
    if (!context.auth) {
      throw new functions.https.HttpsError(
        'unauthenticated',
        'User must be authenticated'
      );
    }

    const { message, userData, history = [] } = data;
    const userId = context.auth.uid;

    // Validar que el mensaje no esté vacío
    if (!message || message.trim().length === 0) {
      throw new functions.https.HttpsError(
        'invalid-argument',
        'Message cannot be empty'
      );
    }

    // Limitar longitud del mensaje (evita tokens excesivos)
    if (message.length > 500) {
      throw new functions.https.HttpsError(
        'invalid-argument',
        'Message too long (max 500 characters)'
      );
    }

    try {
      // 1. Verificar rate limiting ANTES de cualquier procesamiento
      const rateLimitCheck = await rateLimiter.canMakeGeminiCall(
        userId,
        'chatWithAI'
      );

      if (!rateLimitCheck.allowed) {
        throw new functions.https.HttpsError(
          'resource-exhausted',
          rateLimitCheck.reason || 'Límite de uso alcanzado'
        );
      }

      // 2. Buscar respuesta en base de conocimiento simple (gratis)
      const messageLower = message.toLowerCase().trim();
      for (const [key, answer] of Object.entries(commonAnswers)) {
        if (messageLower.includes(key)) {
          functions.logger.info(`Using common answer for: ${key}`);
          return { response: answer };
        }
      }

      // 3. Limitar historial (reduce tokens)
      const limitedHistory = history.slice(-5); // Solo últimos 5 mensajes

      // 4. Solo usar Gemini si es necesario
      functions.logger.info(`Calling Gemini for user ${userId}`);
      const response = await geminiService.chat(message, userData, limitedHistory);

      // 5. Registrar uso
      await rateLimiter.recordUsage(userId, 'chatWithAI');

      return { response };
    } catch (error: any) {
      functions.logger.error('Error in chatWithAI', error);

      // Si es error de rate limit, no envolver
      if (error.code === 'resource-exhausted') {
        throw error;
      }

      throw new functions.https.HttpsError(
        'internal',
        'Error in chat',
        error.message
      );
    }
  });
