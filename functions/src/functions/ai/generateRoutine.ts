import * as functions from 'firebase-functions';
import { GeminiService } from '../../services/gemini.service';
import { CacheService } from '../../services/cache.service';
import { RateLimiterService } from '../../services/rateLimiter.service';
import { personalizeRoutine } from '../../utils/dataProcessor';

const geminiService = new GeminiService();
const cacheService = new CacheService();
const rateLimiter = new RateLimiterService();

export const generateRoutine = functions
  .runWith({
    timeoutSeconds: 20, // Reducido (rutinas son más simples)
    memory: '256MB',
    maxInstances: 10, // Limitar instancias concurrentes
  })
  .https.onCall(async (data, context) => {
    if (!context.auth) {
      throw new functions.https.HttpsError(
        'unauthenticated',
        'User must be authenticated'
      );
    }

    const { type, durationMinutes = 5, difficulty = 1, userData } = data;

    try {
      // 1. Buscar rutina pre-generada
      const cachedRoutine = await cacheService.getRoutineTemplate(
        type,
        durationMinutes,
        difficulty
      );

      if (cachedRoutine) {
        // 2. Personalizar template (NO consume quota)
        functions.logger.info(`Using cached routine: ${type}_${durationMinutes}_${difficulty}`);
        return personalizeRoutine(cachedRoutine, userData);
      }

      // 3. Verificar rate limiting
      const rateLimitCheck = await rateLimiter.canMakeGeminiCall(
        context.auth.uid,
        'generateRoutine'
      );

      if (!rateLimitCheck.allowed) {
        throw new functions.https.HttpsError(
          'resource-exhausted',
          rateLimitCheck.reason || 'Límite de uso alcanzado'
        );
      }

      // 4. Generar nueva rutina solo si no existe template
      functions.logger.info(`Generating new routine: ${type}_${durationMinutes}_${difficulty}`);
      const routine = await geminiService.generateRoutine({
        type,
        durationMinutes,
        difficulty,
        userData,
      });

      // 5. Registrar uso
      await rateLimiter.recordUsage(context.auth.uid, 'generateRoutine');

      // 6. Guardar como template para futuros usuarios
      await cacheService.saveRoutineTemplate(type, durationMinutes, difficulty, routine);

      return routine;
    } catch (error: any) {
      functions.logger.error('Error in generateRoutine', error);
      throw new functions.https.HttpsError(
        'internal',
        'Error generating routine',
        error.message
      );
    }
  }
);
