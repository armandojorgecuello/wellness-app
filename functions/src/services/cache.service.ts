import * as admin from 'firebase-admin';

export class CacheService {
  private db = admin.firestore();

  // Generar hash simple de datos (sin información personal)
  private generateDataHash(data: any): string {
    // Remover IDs personales y fechas específicas
    const sanitized = {
      emotions: this.sanitizeData(data.emotions),
      health: this.sanitizeData(data.health),
      finances: this.sanitizeData(data.finances),
      stress: this.sanitizeData(data.stress),
    };
    return JSON.stringify(sanitized);
  }

  private sanitizeData(data: any): any {
    if (!data || typeof data !== 'object') return data;
    if (Array.isArray(data)) {
      return data.map((item) => this.sanitizeData(item));
    }
    const sanitized: any = {};
    for (const [key, value] of Object.entries(data)) {
      // Remover campos personales
      if (key === 'userId' || key === 'id' || key === 'email') continue;
      // Normalizar fechas a rangos
      if (key === 'date' && value) {
        sanitized[key] = 'normalized';
      } else {
        sanitized[key] = this.sanitizeData(value);
      }
    }
    return sanitized;
  }

  // Buscar análisis similar en caché (OPTIMIZADO: solo 1 lectura)
  async findSimilarAnalysis(userData: any): Promise<{ analysis: any; similarity: number } | null> {
    const dataHash = this.generateDataHash(userData);
    const docId = this.hashToDocId(dataHash);
    
    // Buscar directamente por doc ID (más rápido, menos costoso)
    const docRef = this.db
      .collection('ai_cache')
      .doc('correlations')
      .collection('hashes')
      .doc(docId);
    
    const doc = await docRef.get();

    if (doc.exists) {
      const cached = doc.data();
      // NO actualizar usageCount aquí (ahorra escritura)
      // Se puede actualizar de forma lazy o en batch
      return {
        analysis: cached?.analysis,
        similarity: 1.0,
      };
    }

    return null;
  }

  // Convertir hash a doc ID válido (más corto, más eficiente)
  private hashToDocId(hash: string): string {
    // Usar primeros 50 chars y reemplazar caracteres problemáticos
    return hash.substring(0, 50).replace(/[\/\#\?\[\]]/g, '_');
  }

  // Guardar análisis en caché (OPTIMIZADO: solo campos necesarios)
  async saveAnalysis(userData: any, analysis: any): Promise<void> {
    const dataHash = this.generateDataHash(userData);
    const docId = this.hashToDocId(dataHash);
    
    // Solo guardar campos esenciales (reduce almacenamiento)
    await this.db
      .collection('ai_cache')
      .doc('correlations')
      .collection('hashes')
      .doc(docId)
      .set({
        analysis, // Solo el análisis, sin metadata innecesaria
        createdAt: admin.firestore.FieldValue.serverTimestamp(),
        // Removido: hash, usageCount, lastUsed (ahorra espacio y escrituras)
      }, { merge: false }); // set en lugar de update para evitar lecturas
  }

  // Obtener template de rutina (OPTIMIZADO: solo lectura, sin update)
  async getRoutineTemplate(type: string, durationMinutes: number, difficulty: number): Promise<any> {
    const key = `${type}_${durationMinutes}_${difficulty}`;
    const doc = await this.db
      .collection('ai_cache')
      .doc('routines')
      .collection('templates')
      .doc(key)
      .get();

    if (doc.exists) {
      const data = doc.data();
      // NO actualizar usageCount (ahorra escritura)
      return data?.routine;
    }

    return null;
  }

  // Guardar template de rutina (OPTIMIZADO: solo campos esenciales)
  async saveRoutineTemplate(
    type: string,
    durationMinutes: number,
    difficulty: number,
    routine: any
  ): Promise<void> {
    const key = `${type}_${durationMinutes}_${difficulty}`;
    
    // Solo guardar lo esencial (reduce almacenamiento)
    await this.db
      .collection('ai_cache')
      .doc('routines')
      .collection('templates')
      .doc(key)
      .set({
        routine,
        createdAt: admin.firestore.FieldValue.serverTimestamp(),
        // Removido: usageCount, lastUsed (ahorra espacio)
      }, { merge: false });
  }

  // Obtener recomendaciones del día por categoría
  async getDailyRecommendations(category: string, date: string): Promise<any> {
    const key = `recommendations_${category}_${date}`;
    const doc = await this.db
      .collection('ai_cache')
      .doc('recommendations')
      .collection('daily')
      .doc(key)
      .get();

    if (doc.exists) {
      return doc.data()?.recommendations;
    }

    return null;
  }

  // Guardar recomendaciones del día (OPTIMIZADO: solo campos esenciales)
  async saveDailyRecommendations(category: string, date: string, recommendations: any): Promise<void> {
    const key = `recommendations_${category}_${date}`;
    
    // Solo guardar recomendaciones y fecha (category ya está en la key)
    await this.db
      .collection('ai_cache')
      .doc('recommendations')
      .collection('daily')
      .doc(key)
      .set({
        recommendations,
        date, // category no necesario (está en la key)
        // Removido: createdAt, category (ahorra espacio)
      }, { merge: false });
  }

  // Obtener consejo del día
  async getDailyTip(category: string, date: string): Promise<string | null> {
    const doc = await this.db
      .collection('daily_tips')
      .doc(`${date}_${category}`)
      .get();

    if (doc.exists) {
      return doc.data()?.tip || null;
    }

    return null;
  }
}
