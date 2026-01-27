import * as functions from 'firebase-functions';
import { GeminiService } from '../../services/gemini.service';
import { CacheService } from '../../services/cache.service';
import { RateLimiterService } from '../../services/rateLimiter.service';
import { categorizeUserPattern, personalizeRecommendations, getCategoryAverageData } from '../../utils/dataProcessor';

const geminiService = new GeminiService();
const cacheService = new CacheService();
const rateLimiter = new RateLimiterService();

export const getDailyRecommendations = functions
  .runWith({
    timeoutSeconds: 15, // Reducido (recomendaciones son rápidas con caché)
    memory: '128MB', // Reducido (recomendaciones son ligeras)
    maxInstances: 10,
  })
  .https.onCall(async (data, context) => {
    if (!context.auth) {
      throw new functions.https.HttpsError(
        'unauthenticated',
        'User must be authenticated'
      );
    }

    const { userData } = data;
    const userId = context.auth.uid;
    const dateKey = new Date().toISOString().split('T')[0];

    try {
      // 1. Verificar rate limiting
      const rateLimitCheck = await rateLimiter.canMakeGeminiCall(
        userId,
        'getDailyRecommendations'
      );

      if (!rateLimitCheck.allowed) {
        // Si alcanzó el límite, intentar usar recomendaciones genéricas del caché
        const fallbackCategory = 'wellness';
        const cached = await cacheService.getDailyRecommendations(fallbackCategory, dateKey);
        if (cached) {
          return { recommendations: cached };
        }
        throw new functions.https.HttpsError(
          'resource-exhausted',
          rateLimitCheck.reason || 'Límite de uso alcanzado'
        );
      }

      // 2. Identificar categoría de usuario (patrón)
      const userCategory = categorizeUserPattern(userData);

      // 3. Buscar recomendaciones del día para esta categoría (CACHÉ PRIMERO)
      const cachedRecommendations = await cacheService.getDailyRecommendations(
        userCategory,
        dateKey
      );

      if (cachedRecommendations) {
        // Usar caché (NO cuenta como uso de Gemini)
        functions.logger.info(`Using cached recommendations for category: ${userCategory}`);
        return {
          recommendations: personalizeRecommendations(cachedRecommendations, userData),
        };
      }

      // 4. Solo generar si NO existe en caché (una vez por categoría al día)
      functions.logger.info(`Generating new recommendations for category: ${userCategory}`);
      const categoryData = getCategoryAverageData(userCategory);
      const recommendations = await geminiService.getDailyRecommendations(categoryData);

      // 5. Registrar uso SOLO si se llamó a Gemini
      await rateLimiter.recordUsage(userId, 'getDailyRecommendations');

      // 6. Guardar para todos los usuarios de esta categoría
      await cacheService.saveDailyRecommendations(
        userCategory,
        dateKey,
        recommendations
      );

      return {
        recommendations: personalizeRecommendations(recommendations, userData),
      };
    } catch (error: any) {
      functions.logger.error('Error in getDailyRecommendations', error);

      if (error.code === 'resource-exhausted') {
        throw error;
      }

      throw new functions.https.HttpsError(
        'internal',
        'Error getting recommendations',
        error.message
      );
    }
  });
