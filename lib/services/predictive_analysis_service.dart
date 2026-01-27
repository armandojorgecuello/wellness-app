import '../models/emotion_entry.dart';
import '../models/health_entry.dart';
import '../models/finance_entry.dart';
import '../models/stress_entry.dart';
import '../models/alert.dart';

class PredictiveAnalysisService {
  // Umbrales para detección de patrones
  static const double lowMoodThreshold = 3.0; // Escala 1-10
  static const double highStressThreshold = 7.0; // Escala 1-10
  static const double poorSleepThreshold = 6.0; // Horas de sueño
  static const int consecutiveDaysForAlert = 3; // Días consecutivos para alerta

  /// Analiza los datos del usuario y genera alertas si detecta patrones de riesgo
  Future<List<Alert>> analyzeAndGenerateAlerts({
    required String userId,
    required List<EmotionEntry> emotions,
    required List<HealthEntry> health,
    required List<FinanceEntry> finances,
    required List<StressEntry> stress,
  }) async {
    final alerts = <Alert>[];

    // Analizar emociones - bajo ánimo consecutivo
    final moodAlerts = _analyzeMoodPatterns(userId, emotions);
    alerts.addAll(moodAlerts);

    // Analizar estrés - alto estrés consecutivo
    final stressAlerts = _analyzeStressPatterns(userId, stress);
    alerts.addAll(stressAlerts);

    // Analizar sueño - sueño insuficiente
    final sleepAlerts = _analyzeSleepPatterns(userId, health);
    alerts.addAll(sleepAlerts);

    // Analizar finanzas - preocupaciones financieras
    final financeAlerts = _analyzeFinancePatterns(userId, finances);
    alerts.addAll(financeAlerts);

    // Analizar salud general - tendencia declinante
    final healthAlerts = _analyzeHealthTrends(userId, health, emotions);
    alerts.addAll(healthAlerts);

    // Analizar correlaciones y patrones complejos
    final patternAlerts = _analyzeComplexPatterns(
      userId,
      emotions,
      health,
      finances,
      stress,
    );
    alerts.addAll(patternAlerts);

    return alerts;
  }

  /// Analiza patrones de bajo ánimo
  List<Alert> _analyzeMoodPatterns(String userId, List<EmotionEntry> emotions) {
    final alerts = <Alert>[];
    
    if (emotions.length < consecutiveDaysForAlert) {
      return alerts;
    }

    // Ordenar por fecha (más reciente primero)
    final sortedEmotions = List<EmotionEntry>.from(emotions)
      ..sort((a, b) => b.date.compareTo(a.date));

    // Verificar últimos N días consecutivos
    int consecutiveLowDays = 0;
    double averageMood = 0.0;
    final recentDates = <DateTime>[];

    for (int i = 0; i < sortedEmotions.length && i < 7; i++) {
      final entry = sortedEmotions[i];
      final daysDiff = DateTime.now().difference(entry.date).inDays;
      
      if (daysDiff <= consecutiveDaysForAlert) {
        if (entry.moodLevel <= lowMoodThreshold) {
          consecutiveLowDays++;
          averageMood += entry.moodLevel;
          recentDates.add(entry.date);
        } else {
          // Si hay un día bueno, reiniciar el conteo
          if (consecutiveLowDays > 0) break;
        }
      }
    }

    if (consecutiveLowDays >= consecutiveDaysForAlert) {
      averageMood = averageMood / consecutiveLowDays;
      final severity = _calculateMoodSeverity(averageMood, consecutiveLowDays);
      
      alerts.add(Alert(
        userId: userId,
        type: AlertType.lowMood,
        severity: severity,
        title: 'Bajo ánimo detectado',
        message: 'Has tenido $consecutiveLowDays días consecutivos con ánimo bajo (promedio: ${averageMood.toStringAsFixed(1)}/10).',
        recommendation: _getMoodRecommendation(consecutiveLowDays, averageMood),
        detectedAt: DateTime.now(),
        metadata: {
          'consecutive_days': consecutiveLowDays,
          'average_mood': averageMood,
          'dates': recentDates.map((d) => d.toIso8601String()).toList(),
        },
      ));
    }

    return alerts;
  }

  /// Analiza patrones de alto estrés
  List<Alert> _analyzeStressPatterns(String userId, List<StressEntry> stress) {
    final alerts = <Alert>[];
    
    if (stress.length < consecutiveDaysForAlert) {
      return alerts;
    }

    final sortedStress = List<StressEntry>.from(stress)
      ..sort((a, b) => b.date.compareTo(a.date));

    int consecutiveHighDays = 0;
    double averageStress = 0.0;
    final recentDates = <DateTime>[];

    for (int i = 0; i < sortedStress.length && i < 7; i++) {
      final entry = sortedStress[i];
      final daysDiff = DateTime.now().difference(entry.date).inDays;
      
      if (daysDiff <= consecutiveDaysForAlert) {
        if (entry.level >= highStressThreshold) {
          consecutiveHighDays++;
          averageStress += entry.level;
          recentDates.add(entry.date);
        } else {
          if (consecutiveHighDays > 0) break;
        }
      }
    }

    if (consecutiveHighDays >= consecutiveDaysForAlert) {
      averageStress = averageStress / consecutiveHighDays;
      final severity = _calculateStressSeverity(averageStress, consecutiveHighDays);
      
      alerts.add(Alert(
        userId: userId,
        type: AlertType.highStress,
        severity: severity,
        title: 'Alto estrés detectado',
        message: 'Has tenido $consecutiveHighDays días consecutivos con alto estrés (promedio: ${averageStress.toStringAsFixed(1)}/10).',
        recommendation: _getStressRecommendation(consecutiveHighDays, averageStress),
        detectedAt: DateTime.now(),
        metadata: {
          'consecutive_days': consecutiveHighDays,
          'average_stress': averageStress,
          'dates': recentDates.map((d) => d.toIso8601String()).toList(),
        },
      ));
    }

    return alerts;
  }

  /// Analiza patrones de sueño
  List<Alert> _analyzeSleepPatterns(String userId, List<HealthEntry> health) {
    final alerts = <Alert>[];
    
    if (health.length < consecutiveDaysForAlert) {
      return alerts;
    }

    final sortedHealth = List<HealthEntry>.from(health)
      ..sort((a, b) => b.date.compareTo(a.date));

    int consecutivePoorDays = 0;
    double averageSleep = 0.0;
    final recentDates = <DateTime>[];

    for (int i = 0; i < sortedHealth.length && i < 7; i++) {
      final entry = sortedHealth[i];
      final daysDiff = DateTime.now().difference(entry.date).inDays;
      
      if (daysDiff <= consecutiveDaysForAlert) {
        if (entry.sleepHours < poorSleepThreshold) {
          consecutivePoorDays++;
          averageSleep += entry.sleepHours;
          recentDates.add(entry.date);
        } else {
          if (consecutivePoorDays > 0) break;
        }
      }
    }

    if (consecutivePoorDays >= consecutiveDaysForAlert) {
      averageSleep = averageSleep / consecutivePoorDays;
      final severity = _calculateSleepSeverity(averageSleep, consecutivePoorDays);
      
      alerts.add(Alert(
        userId: userId,
        type: AlertType.poorSleep,
        severity: severity,
        title: 'Sueño insuficiente detectado',
        message: 'Has tenido $consecutivePoorDays días consecutivos con menos de $poorSleepThreshold horas de sueño (promedio: ${averageSleep.toStringAsFixed(1)}h).',
        recommendation: _getSleepRecommendation(consecutivePoorDays, averageSleep),
        detectedAt: DateTime.now(),
        metadata: {
          'consecutive_days': consecutivePoorDays,
          'average_sleep': averageSleep,
          'dates': recentDates.map((d) => d.toIso8601String()).toList(),
        },
      ));
    }

    return alerts;
  }

  /// Analiza patrones financieros
  List<Alert> _analyzeFinancePatterns(String userId, List<FinanceEntry> finances) {
    final alerts = <Alert>[];
    
    if (finances.length < consecutiveDaysForAlert) {
      return alerts;
    }

    final sortedFinances = List<FinanceEntry>.from(finances)
      ..sort((a, b) => b.date.compareTo(a.date));

    int consecutiveWorryDays = 0;
    final recentDates = <DateTime>[];

    for (int i = 0; i < sortedFinances.length && i < 7; i++) {
      final entry = sortedFinances[i];
      final daysDiff = DateTime.now().difference(entry.date).inDays;
      
      if (daysDiff <= consecutiveDaysForAlert) {
        if (entry.hadWorry) {
          consecutiveWorryDays++;
          recentDates.add(entry.date);
        } else {
          if (consecutiveWorryDays > 0) break;
        }
      }
    }

    if (consecutiveWorryDays >= consecutiveDaysForAlert) {
      final severity = consecutiveWorryDays >= 5 ? AlertSeverity.high : AlertSeverity.medium;
      
      alerts.add(Alert(
        userId: userId,
        type: AlertType.financialWorry,
        severity: severity,
        title: 'Preocupaciones financieras detectadas',
        message: 'Has reportado preocupaciones financieras durante $consecutiveWorryDays días consecutivos.',
        recommendation: _getFinanceRecommendation(consecutiveWorryDays),
        detectedAt: DateTime.now(),
        metadata: {
          'consecutive_days': consecutiveWorryDays,
          'dates': recentDates.map((d) => d.toIso8601String()).toList(),
        },
      ));
    }

    return alerts;
  }

  /// Analiza tendencias de salud general
  List<Alert> _analyzeHealthTrends(
    String userId,
    List<HealthEntry> health,
    List<EmotionEntry> emotions,
  ) {
    final alerts = <Alert>[];
    
    if (health.length < 7 || emotions.length < 7) {
      return alerts;
    }

    // Calcular tendencia de ejercicio (últimos 7 días vs anteriores 7 días)
    final sortedHealth = List<HealthEntry>.from(health)
      ..sort((a, b) => b.date.compareTo(a.date));

    if (sortedHealth.length >= 14) {
      double recentExercise = 0.0;
      double previousExercise = 0.0;
      
      for (int i = 0; i < sortedHealth.length && i < 14; i++) {
        if (i < 7) {
          recentExercise += sortedHealth[i].exerciseMinutes;
        } else {
          previousExercise += sortedHealth[i].exerciseMinutes;
        }
      }

      recentExercise = recentExercise / 7;
      previousExercise = previousExercise / 7;

      // Si hay una disminución significativa (>30%)
      if (previousExercise > 0 && (recentExercise / previousExercise) < 0.7) {
        alerts.add(Alert(
          userId: userId,
          type: AlertType.decliningHealth,
          severity: AlertSeverity.medium,
          title: 'Disminución en actividad física',
          message: 'Tu actividad física ha disminuido significativamente en los últimos días.',
          recommendation: 'Intenta incorporar al menos 15 minutos de ejercicio ligero diario. Puede ser una caminata corta o estiramientos.',
          detectedAt: DateTime.now(),
          metadata: {
            'recent_average': recentExercise,
            'previous_average': previousExercise,
            'decrease_percentage': ((previousExercise - recentExercise) / previousExercise * 100).toStringAsFixed(1),
          },
        ));
      }
    }

    return alerts;
  }

  /// Analiza patrones complejos y correlaciones
  List<Alert> _analyzeComplexPatterns(
    String userId,
    List<EmotionEntry> emotions,
    List<HealthEntry> health,
    List<FinanceEntry> finances,
    List<StressEntry> stress,
  ) {
    final alerts = <Alert>[];
    
    if (emotions.length < 5 || stress.length < 5) {
      return alerts;
    }

    // Patrón: Alto estrés + Bajo ánimo simultáneo
    final sortedEmotions = List<EmotionEntry>.from(emotions)
      ..sort((a, b) => b.date.compareTo(a.date));
    final sortedStress = List<StressEntry>.from(stress)
      ..sort((a, b) => b.date.compareTo(a.date));

    int combinedRiskDays = 0;
    for (int i = 0; i < 5 && i < sortedEmotions.length && i < sortedStress.length; i++) {
      final emotion = sortedEmotions[i];
      final stressEntry = sortedStress.firstWhere(
        (s) => s.date.day == emotion.date.day &&
               s.date.month == emotion.date.month &&
               s.date.year == emotion.date.year,
        orElse: () => StressEntry(date: emotion.date, level: 5.0, triggers: []),
      );

      if (emotion.moodLevel <= lowMoodThreshold && stressEntry.level >= highStressThreshold) {
        combinedRiskDays++;
      }
    }

    if (combinedRiskDays >= 3) {
      alerts.add(Alert(
        userId: userId,
        type: AlertType.patternDetected,
        severity: AlertSeverity.high,
        title: 'Patrón de riesgo combinado detectado',
        message: 'Se ha detectado una combinación de bajo ánimo y alto estrés en varios días recientes.',
        recommendation: 'Considera técnicas de relajación como meditación o respiración profunda. Si estos síntomas persisten, considera consultar con un profesional de salud mental.',
        detectedAt: DateTime.now(),
        metadata: {
          'pattern_type': 'low_mood_high_stress',
          'days_affected': combinedRiskDays,
        },
      ));
    }

    return alerts;
  }

  // Métodos auxiliares para calcular severidad y recomendaciones

  AlertSeverity _calculateMoodSeverity(double averageMood, int days) {
    if (averageMood <= 2.0 || days >= 5) return AlertSeverity.critical;
    if (averageMood <= 2.5 || days >= 4) return AlertSeverity.high;
    if (averageMood <= 3.0) return AlertSeverity.medium;
    return AlertSeverity.low;
  }

  AlertSeverity _calculateStressSeverity(double averageStress, int days) {
    if (averageStress >= 9.0 || days >= 5) return AlertSeverity.critical;
    if (averageStress >= 8.0 || days >= 4) return AlertSeverity.high;
    if (averageStress >= 7.0) return AlertSeverity.medium;
    return AlertSeverity.low;
  }

  AlertSeverity _calculateSleepSeverity(double averageSleep, int days) {
    if (averageSleep <= 4.0 || days >= 5) return AlertSeverity.critical;
    if (averageSleep <= 5.0 || days >= 4) return AlertSeverity.high;
    if (averageSleep <= 6.0) return AlertSeverity.medium;
    return AlertSeverity.low;
  }

  String _getMoodRecommendation(int days, double averageMood) {
    if (days >= 5 || averageMood <= 2.0) {
      return 'Es importante que consideres hablar con un profesional de salud mental. Mientras tanto, intenta actividades que te gusten, mantén contacto social y considera técnicas de mindfulness.';
    } else if (days >= 4) {
      return 'Intenta hacer algo que disfrutes hoy, como escuchar música, leer o salir a caminar. Considera hablar con alguien de confianza sobre cómo te sientes.';
    } else {
      return 'Intenta hacer una actividad que te guste, mantener una rutina regular y asegurarte de dormir bien. Si persiste, considera buscar apoyo.';
    }
  }

  String _getStressRecommendation(int days, double averageStress) {
    if (days >= 5 || averageStress >= 9.0) {
      return 'El estrés prolongado puede afectar tu salud. Considera técnicas de relajación, ejercicio ligero, y si es necesario, consulta con un profesional.';
    } else if (days >= 4) {
      return 'Intenta técnicas de respiración profunda, meditación de 5 minutos, o una caminata corta. Identifica las fuentes de estrés y considera cómo manejarlas.';
    } else {
      return 'Practica técnicas de relajación como respiración profunda o mindfulness. Asegúrate de tomar descansos regulares durante el día.';
    }
  }

  String _getSleepRecommendation(int days, double averageSleep) {
    if (days >= 5 || averageSleep <= 4.0) {
      return 'El sueño insuficiente puede afectar significativamente tu bienestar. Intenta establecer una rutina de sueño regular, evita pantallas antes de dormir y considera consultar con un profesional si persiste.';
    } else if (days >= 4) {
      return 'Intenta acostarte y levantarte a la misma hora, evita cafeína después del mediodía, y crea un ambiente relajante antes de dormir.';
    } else {
      return 'Intenta mantener un horario de sueño regular y crear una rutina relajante antes de acostarte. Evita pantallas al menos una hora antes de dormir.';
    }
  }

  String _getFinanceRecommendation(int days) {
    if (days >= 5) {
      return 'Las preocupaciones financieras persistentes pueden afectar tu bienestar. Considera crear un presupuesto, buscar asesoría financiera, o hablar con alguien de confianza sobre tus preocupaciones.';
    } else {
      return 'Intenta identificar las fuentes específicas de preocupación financiera. Considera crear un plan de gastos y buscar recursos de educación financiera.';
    }
  }
}
