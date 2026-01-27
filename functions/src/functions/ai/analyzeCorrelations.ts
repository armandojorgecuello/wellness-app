import * as functions from 'firebase-functions';
import { GeminiService } from '../../services/gemini.service';
import { CacheService } from '../../services/cache.service';
import { RateLimiterService } from '../../services/rateLimiter.service';
import { personalizeAnalysis } from '../../utils/dataProcessor';

const geminiService = new GeminiService();
const cacheService = new CacheService();
const rateLimiter = new RateLimiterService();

export const analyzeCorrelations = functions
  .runWith({
    timeoutSeconds: 45, // Reducido de 60s (ahorra tiempo de ejecución)
    memory: '256MB', // Reducido de 512MB (ahorra costos de memoria)
    maxInstances: 10, // Limitar instancias concurrentes (controla costos)
  })
  .https.onCall(async (data, context) => {
    // Validar autenticación
    if (!context.auth) {
      throw new functions.https.HttpsError(
        'unauthenticated',
        'User must be authenticated'
      );
    }

    const userId = context.auth.uid;
    const userData = data.userData;

    try {
      // 1. Buscar análisis similar en caché (NO consume quota)
      const cachedAnalysis = await cacheService.findSimilarAnalysis(userData);

      if (cachedAnalysis && cachedAnalysis.similarity > 0.85) {
        // 2. Personalizar análisis cacheado
        const personalized = personalizeAnalysis(cachedAnalysis.analysis, userData);
        
        // Log para analytics (no cuenta como uso de Gemini)
        functions.logger.info(`Using cached analysis for user ${userId}`);
        
        return personalized;
      }

      // 3. Verificar rate limiting antes de llamar a Gemini
      const rateLimitCheck = await rateLimiter.canMakeGeminiCall(
        userId,
        'analyzeCorrelations'
      );

      if (!rateLimitCheck.allowed) {
        // Si alcanzó el límite, intentar usar análisis más antiguo del caché
        functions.logger.warn(`Rate limit reached for user ${userId}, using fallback`);
        throw new functions.https.HttpsError(
          'resource-exhausted',
          rateLimitCheck.reason || 'Límite de uso alcanzado'
        );
      }

      // 4. Generar nuevo análisis con Gemini (solo si pasa rate limit)
      functions.logger.info(`Generating new analysis for user ${userId}`);
      const analysis = await geminiService.analyzeCorrelations(userData);

      // 5. Registrar uso
      await rateLimiter.recordUsage(userId, 'analyzeCorrelations');

      // 6. Guardar en caché para futuros usuarios
      await cacheService.saveAnalysis(userData, analysis);

      return analysis;
    } catch (error: any) {
      functions.logger.error('Error in analyzeCorrelations', error);
      
      // Si es error de rate limit, no envolver
      if (error.code === 'resource-exhausted') {
        throw error;
      }
      
      throw new functions.https.HttpsError(
        'internal',
        'Error analyzing correlations',
        error.message
      );
    }
  }
);
