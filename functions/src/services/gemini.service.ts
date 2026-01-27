import { GoogleGenerativeAI } from '@google/generative-ai';
import { getGeminiApiKey } from '../config/gemini';

export class GeminiService {
  private genAI: GoogleGenerativeAI;
  private model: any;

  constructor() {
    const apiKey = getGeminiApiKey();
    this.genAI = new GoogleGenerativeAI(apiKey);
    // Usar gemini-1.5-flash (más rápido y barato) en lugar de gemini-pro
    this.model = this.genAI.getGenerativeModel({ 
      model: 'gemini-1.5-flash',
      generationConfig: {
        temperature: 0.7,
        topK: 40,
        topP: 0.95,
        maxOutputTokens: 1024, // Reducido de 2048 para ahorrar tokens
      }
    });
  }

  async analyzeCorrelations(userData: any): Promise<any> {
    // Optimizar datos antes de enviar (reduce tokens)
    const optimizedData = this.optimizeUserData(userData);
    const prompt = this.buildCorrelationPrompt(optimizedData);
    
    const result = await this.model.generateContent(prompt);
    const response = await result.response;
    const text = response.text();
    return this.parseJSONResponse(text);
  }

  // Optimizar datos del usuario para reducir tokens
  private optimizeUserData(userData: any): any {
    // Limitar cantidad de datos históricos (solo últimos 30 días)
    const limitEntries = (arr: any[], max: number = 30) => {
      if (!Array.isArray(arr)) return arr;
      return arr.slice(0, max);
    };

    return {
      emotions: limitEntries(userData.emotions, 30),
      health: limitEntries(userData.health, 30),
      finances: limitEntries(userData.finances, 30),
      stress: limitEntries(userData.stress, 30),
    };
  }

  async generateRoutine(params: {
    type: string;
    durationMinutes?: number;
    difficulty?: number;
    userData?: any;
  }): Promise<any> {
    const prompt = this.buildRoutinePrompt(params);
    const result = await this.model.generateContent(prompt);
    const response = await result.response;
    const text = response.text();
    return this.parseJSONResponse(text);
  }

  async chat(message: string, userData: any, history: any[]): Promise<string> {
    // Optimizar datos y limitar historial (reduce tokens)
    const optimizedData = this.optimizeUserData(userData);
    const limitedHistory = history.slice(-3); // Solo últimos 3 mensajes (reducido de 5)
    
    const prompt = this.buildChatPrompt(message, optimizedData, limitedHistory);
    const result = await this.model.generateContent(prompt);
    const response = await result.response;
    const parsed = this.parseJSONResponse(response.text());
    return parsed.response || 'Lo siento, no pude procesar tu mensaje';
  }

  async getDailyRecommendations(userData: any): Promise<string[]> {
    const prompt = this.buildRecommendationsPrompt(userData);
    const result = await this.model.generateContent(prompt);
    const response = await result.response;
    const parsed = this.parseJSONResponse(response.text());
    return parsed.recommendations || [];
  }

  async generateTip(category: string): Promise<string> {
    const prompt = `Genera un consejo breve y motivador sobre ${category} para el día de hoy. Máximo 100 palabras. Responde solo con el consejo, sin formato adicional.`;
    const result = await this.model.generateContent(prompt);
    const response = await result.response;
    return response.text();
  }

  private buildCorrelationPrompt(userData: any): string {
    return `
Eres un experto en bienestar integral. Analiza los siguientes datos y encuentra correlaciones significativas:

DATOS EMOCIONALES:
${JSON.stringify(userData.emotions || {})}

DATOS DE SALUD:
${JSON.stringify(userData.health || {})}

DATOS FINANCIEROS:
${JSON.stringify(userData.finances || {})}

DATOS DE ESTRÉS:
${JSON.stringify(userData.stress || {})}

Proporciona un análisis en formato JSON con esta estructura:
{
  "correlaciones_principales": [
    {
      "tipo": "finanzas_estres",
      "descripcion": "Descripción clara de la correlación",
      "fuerza": "alta/media/baja",
      "impacto": "Cómo afecta al usuario",
      "datos_soporte": "Evidencia específica"
    }
  ],
  "patrones_identificados": ["Patrón 1", "Patrón 2"],
  "recomendaciones": [
    {
      "area": "salud/emociones/finanzas/estres",
      "accion": "Acción específica recomendada",
      "razon": "Por qué es importante",
      "prioridad": "alta/media/baja"
    }
  ],
  "insight_principal": "El insight más importante resumido en 2-3 líneas"
}

Sé específico con números y fechas cuando sea relevante.
`;
  }

  private buildRoutinePrompt(params: {
    type: string;
    durationMinutes?: number;
    difficulty?: number;
    userData?: any;
  }): string {
    const typeNames: { [key: string]: string } = {
      breathing: 'respiración',
      meditation: 'meditación',
      exercise: 'ejercicio',
      stress_management: 'manejo de estrés',
    };

    const typeName = typeNames[params.type] || params.type;
    const duration = params.durationMinutes || 5;
    const diff = params.difficulty || 1;

    return `
Eres un experto en bienestar con conocimiento profundo de técnicas CIENTÍFICAMENTE VALIDADAS.

TIPO SOLICITADO: ${typeName}
DURACIÓN: ${duration} minutos
DIFICULTAD: ${diff}/5
${params.userData ? `DATOS DEL USUARIO:\n${JSON.stringify(params.userData)}` : ''}

Responde SOLO en formato JSON con esta estructura exacta:
{
  "title": "Nombre de la técnica",
  "description": "Descripción de la técnica",
  "type": "${params.type}",
  "duration_minutes": ${duration},
  "difficulty": ${diff},
  "benefits": ["Beneficio 1", "Beneficio 2", "Beneficio 3"],
  "exercises": [
    {
      "id": "1",
      "title": "Título del paso",
      "description": "Descripción del paso",
      "type": "instruction|breathing|movement|meditation|rest",
      "duration_seconds": 30,
      "order": 0,
      "instructions": ["Instrucción específica"],
      "config": {
        "breathing_in": 4,
        "breathing_out": 4,
        "hold": 0
      }
    }
  ]
}
`;
  }

  private buildChatPrompt(message: string, userData: any, history: any[]): string {
    return `
Eres un asistente de bienestar personal empático y profesional.

DATOS DEL USUARIO:
${JSON.stringify(userData)}

HISTORIAL DE CONVERSACIÓN:
${history.map((m) => `${m.role}: ${m.content}`).join('\n')}

Usuario: ${message}

Responde de manera empática, práctica y basada en los datos del usuario. 
Si detectas algo preocupante (como alto estrés sostenido o gastos compulsivos), 
menciona opciones de ayuda profesional de manera cálida.

Responde en formato JSON:
{
  "response": "Tu respuesta aquí"
}
`;
  }

  private buildRecommendationsPrompt(userData: any): string {
    return `
Basándote en estos datos recientes del usuario:
${JSON.stringify(userData)}

Genera 3 recomendaciones específicas y accionables para hoy, considerando:
1. Su estado emocional reciente
2. Sus patrones de salud
3. Su situación financiera
4. Sus niveles de estrés

Responde en formato JSON:
{
  "recommendations": [
    "Recomendación 1 específica y motivadora",
    "Recomendación 2 específica y motivadora",
    "Recomendación 3 específica y motivadora"
  ]
}
`;
  }

  private parseJSONResponse(text: string): any {
    try {
      const jsonMatch = text.match(/\{[\s\S]*\}/);
      if (jsonMatch) {
        return JSON.parse(jsonMatch[0]);
      }
      return { error: 'Could not parse response', raw: text };
    } catch (e) {
      return { error: 'Invalid JSON response', raw: text };
    }
  }
}
