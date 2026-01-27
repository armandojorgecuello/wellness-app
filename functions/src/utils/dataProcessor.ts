/**
 * Utilidades para procesar y categorizar datos de usuarios
 */

export function categorizeUserPattern(userData: any): string {
  // Categorizar usuario basado en patrones comunes
  // Esto permite agrupar usuarios similares para compartir recomendaciones
  
  const stressLevel = calculateAverageStress(userData.stress);
  // emotionScore y financeScore se pueden usar en el futuro para categorización más precisa
  // const emotionScore = calculateEmotionScore(userData.emotions);
  // const financeScore = calculateFinanceScore(userData.finances);
  
  // Crear categoría basada en combinación de factores
  if (stressLevel > 7) {
    return 'high_stress';
  } else if (stressLevel > 4) {
    return 'moderate_stress';
  } else {
    return 'low_stress';
  }
}

function calculateAverageStress(stressData: any[]): number {
  if (!stressData || stressData.length === 0) return 0;
  const sum = stressData.reduce((acc: number, entry: any) => {
    return acc + (entry.level || 0);
  }, 0);
  return sum / stressData.length;
}

// Funciones para uso futuro (comentadas para evitar warnings de TypeScript)
// function calculateEmotionScore(emotionData: any[]): number {
//   if (!emotionData || emotionData.length === 0) return 5;
//   // Lógica para calcular score emocional
//   return 5; // Placeholder
// }

// function calculateFinanceScore(financeData: any[]): number {
//   if (!financeData || financeData.length === 0) return 5;
//   // Lógica para calcular score financiero
//   return 5; // Placeholder
// }

export function personalizeAnalysis(cachedAnalysis: any, userData: any): any {
  // Personalizar análisis cacheado con datos específicos del usuario
  return {
    ...cachedAnalysis,
    personalized: true,
    userSpecificData: {
      // Agregar datos específicos del usuario
    },
  };
}

export function personalizeRoutine(routine: any, userData: any): any {
  // Personalizar rutina con datos del usuario
  return {
    ...routine,
    personalized: true,
  };
}

export function personalizeRecommendations(recommendations: string[], userData: any): string[] {
  // Personalizar recomendaciones con datos del usuario
  return recommendations.map((rec) => {
    // Agregar personalización básica
    return rec;
  });
}

export function getCategoryAverageData(category: string): any {
  // Retornar datos promedio para una categoría
  // Esto se usaría para generar recomendaciones para toda la categoría
  return {
    category,
    // Datos promedio
  };
}
