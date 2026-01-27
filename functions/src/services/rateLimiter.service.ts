import * as admin from 'firebase-admin';
import * as functions from 'firebase-functions';

/**
 * Servicio para limitar y controlar el uso de Gemini API
 * Previene abuso y optimiza costos
 */
export class RateLimiterService {
  private db = admin.firestore();

  // Cache en memoria para rate limits (evita lecturas repetidas)
  private rateLimitCache: Map<string, { allowed: boolean; reason?: string; timestamp: number }> = new Map();
  private readonly CACHE_TTL = 60000; // 1 minuto

  /**
   * Verificar si se puede hacer una llamada a Gemini (OPTIMIZADO con caché)
   */
  async canMakeGeminiCall(
    userId: string,
    functionName: string
  ): Promise<{ allowed: boolean; reason?: string }> {
    const today = new Date().toISOString().split('T')[0];
    const weekStart = this.getWeekStart();
    const cacheKey = `${userId}_${functionName}_${today}`;

    // Verificar caché en memoria primero (evita lectura de Firestore)
    const cached = this.rateLimitCache.get(cacheKey);
    if (cached && Date.now() - cached.timestamp < this.CACHE_TTL) {
      return { allowed: cached.allowed, reason: cached.reason };
    }

    try {
      // Obtener documento de uso (solo lectura)
      const usageRef = this.db
        .collection('users')
        .doc(userId)
        .collection('ai_usage')
        .doc('gemini_limits');

      const usageDoc = await usageRef.get();
      const usage = usageDoc.exists ? (usageDoc.data() || {}) : {};

      // Límites por función
      const limits = this.getLimits(functionName);

      // Verificar límite diario
      const dailyCount = (usage[`${functionName}_daily_${today}`] as number) || 0;
      if (dailyCount >= limits.daily) {
        const result = {
          allowed: false,
          reason: `Límite diario alcanzado para ${functionName}. Intenta mañana.`,
        };
        this.rateLimitCache.set(cacheKey, { ...result, timestamp: Date.now() });
        return result;
      }

      // Verificar límite semanal
      const weeklyCount = (usage[`${functionName}_weekly_${weekStart}`] as number) || 0;
      if (weeklyCount >= limits.weekly) {
        const result = {
          allowed: false,
          reason: `Límite semanal alcanzado para ${functionName}. Intenta la próxima semana.`,
        };
        this.rateLimitCache.set(cacheKey, { ...result, timestamp: Date.now() });
        return result;
      }

      const result = { allowed: true };
      this.rateLimitCache.set(cacheKey, { ...result, timestamp: Date.now() });
      return result;
    } catch (error: any) {
      functions.logger.error('Error checking rate limit', error);
      // En caso de error, permitir la llamada (fail open)
      return { allowed: true };
    }
  }

  /**
   * Registrar uso de Gemini (OPTIMIZADO: batch writes cuando sea posible)
   */
  async recordUsage(userId: string, functionName: string): Promise<void> {
    const today = new Date().toISOString().split('T')[0];
    const weekStart = this.getWeekStart();

    const usageRef = this.db
      .collection('users')
      .doc(userId)
      .collection('ai_usage')
      .doc('gemini_limits');

    // Usar update en lugar de set para evitar sobrescribir otros campos
    // Solo actualizar campos necesarios (reduce escritura)
    await usageRef.update({
      [`${functionName}_daily_${today}`]: admin.firestore.FieldValue.increment(1),
      [`${functionName}_weekly_${weekStart}`]: admin.firestore.FieldValue.increment(1),
      // Removido: lastUsed, lastFunction (no críticos, ahorran escritura)
    });

    // Invalidar caché para este usuario
    const cacheKey = `${userId}_${functionName}_${today}`;
    this.rateLimitCache.delete(cacheKey);
  }

  /**
   * Obtener límites por función
   * Estos límites pueden variar según el tier de suscripción
   */
  private getLimits(functionName: string): { daily: number; weekly: number } {
    // Límites optimizados para minimizar costos (más restrictivos)
    const baseLimits: { [key: string]: { daily: number; weekly: number } } = {
      analyzeCorrelations: { daily: 3, weekly: 15 }, // Reducido de 5/20
      generateRoutine: { daily: 5, weekly: 30 }, // Reducido de 10/50
      chatWithAI: { daily: 10, weekly: 50 }, // Reducido de 20/100
      getDailyRecommendations: { daily: 2, weekly: 10 }, // Reducido de 3/15
    };

    return baseLimits[functionName] || { daily: 5, weekly: 25 };
  }

  private getWeekStart(): string {
    const now = new Date();
    const day = now.getDay();
    const diff = now.getDate() - day; // Restar días hasta el lunes
    const monday = new Date(now.setDate(diff));
    return monday.toISOString().split('T')[0];
  }

  /**
   * Limpiar registros antiguos (ejecutar periódicamente)
   */
  async cleanupOldRecords(): Promise<void> {
    const thirtyDaysAgo = new Date();
    thirtyDaysAgo.setDate(thirtyDaysAgo.getDate() - 30);

    // Esta función se ejecutaría como Cloud Function programada
    // para limpiar registros antiguos de uso
  }
}
