import '../models/weekly_challenge.dart';

/// Validador para asegurar que los desafíos sean saludables y apropiados
class ChallengeValidator {
  // Palabras prohibidas que indican desafíos no saludables
  static const List<String> _prohibitedWords = [
    'extremo',
    'peligroso',
    'riesgo',
    'ayuno extremo',
    'dieta extrema',
    'sin comer',
    'sin dormir',
    'competencia agresiva',
    'violencia',
    'drogas',
    'alcohol excesivo',
    'apuestas',
    'juego',
  ];

  // Tipos de desafíos permitidos (solo saludables)
  static const List<ChallengeType> _allowedTypes = [
    ChallengeType.steps,
    ChallengeType.sleep,
    ChallengeType.meditation,
    ChallengeType.checkIn,
    ChallengeType.savings,
    ChallengeType.hydration,
    ChallengeType.custom,
  ];

  // Límites saludables para cada tipo de desafío
  static const Map<ChallengeType, Map<String, double>> _healthyLimits = {
    ChallengeType.steps: {
      'min': 1000,
      'max': 50000, // Máximo razonable para pasos diarios
    },
    ChallengeType.sleep: {
      'min': 6,
      'max': 10, // Horas de sueño saludables
    },
    ChallengeType.meditation: {
      'min': 5,
      'max': 120, // Minutos de meditación razonables
    },
    ChallengeType.hydration: {
      'min': 1,
      'max': 5, // Litros de agua diarios razonables
    },
    ChallengeType.savings: {
      'min': 1,
      'max': 1000000, // Sin límite máximo para ahorros
    },
  };

  /// Valida que un desafío sea saludable
  static ValidationResult validate(WeeklyChallenge challenge) {
    // 1. Validar tipo permitido
    if (!_allowedTypes.contains(challenge.type)) {
      return ValidationResult(
        isValid: false,
        errorMessage: 'Tipo de desafío no permitido',
      );
    }

    // 2. Validar contenido del título y descripción
    final titleLower = challenge.title.toLowerCase();
    final descriptionLower = challenge.description.toLowerCase();
    
    for (final word in _prohibitedWords) {
      if (titleLower.contains(word) || descriptionLower.contains(word)) {
        return ValidationResult(
          isValid: false,
          errorMessage: 'El desafío contiene contenido no permitido. Por favor, asegúrate de que sea saludable y seguro.',
        );
      }
    }

    // 3. Validar límites saludables
    if (_healthyLimits.containsKey(challenge.type)) {
      final limits = _healthyLimits[challenge.type]!;
      final dailyTarget = challenge.targetValue / 
          challenge.endDate.difference(challenge.startDate).inDays;
      
      if (dailyTarget < limits['min']! || dailyTarget > limits['max']!) {
        return ValidationResult(
          isValid: false,
          errorMessage: 'El objetivo del desafío está fuera de los límites saludables recomendados.',
        );
      }
    }

    // 4. Validar duración razonable (mínimo 1 día, máximo 90 días)
    final duration = challenge.endDate.difference(challenge.startDate).inDays;
    if (duration < 1 || duration > 90) {
      return ValidationResult(
        isValid: false,
        errorMessage: 'La duración del desafío debe estar entre 1 y 90 días.',
      );
    }

    // 5. Validar que la fecha de inicio no sea en el pasado
    if (challenge.startDate.isBefore(DateTime.now().subtract(const Duration(days: 1)))) {
      return ValidationResult(
        isValid: false,
        errorMessage: 'La fecha de inicio no puede ser en el pasado.',
      );
    }

    // 6. Validar que la fecha de fin sea después de la de inicio
    if (challenge.endDate.isBefore(challenge.startDate) || 
        challenge.endDate.isAtSameMomentAs(challenge.startDate)) {
      return ValidationResult(
        isValid: false,
        errorMessage: 'La fecha de fin debe ser posterior a la fecha de inicio.',
      );
    }

    // 7. Validar que el título y descripción no estén vacíos
    if (challenge.title.trim().isEmpty) {
      return ValidationResult(
        isValid: false,
        errorMessage: 'El título del desafío no puede estar vacío.',
      );
    }

    if (challenge.description.trim().isEmpty) {
      return ValidationResult(
        isValid: false,
        errorMessage: 'La descripción del desafío no puede estar vacía.',
      );
    }

    // 8. Validar longitud mínima del título y descripción
    if (challenge.title.trim().length < 5) {
      return ValidationResult(
        isValid: false,
        errorMessage: 'El título debe tener al menos 5 caracteres.',
      );
    }

    if (challenge.description.trim().length < 10) {
      return ValidationResult(
        isValid: false,
        errorMessage: 'La descripción debe tener al menos 10 caracteres.',
      );
    }

    // 9. Validar que el valor objetivo sea positivo
    if (challenge.targetValue <= 0) {
      return ValidationResult(
        isValid: false,
        errorMessage: 'El objetivo del desafío debe ser mayor que cero.',
      );
    }

    // Todo validado correctamente
    return ValidationResult(isValid: true);
  }

  /// Obtiene sugerencias de valores saludables para un tipo de desafío
  static Map<String, dynamic> getHealthySuggestions(ChallengeType type) {
    switch (type) {
      case ChallengeType.steps:
        return {
          'suggested_daily': 10000,
          'unit': 'pasos',
          'description': 'Camina 10,000 pasos diarios para mantenerte activo',
        };
      case ChallengeType.sleep:
        return {
          'suggested_daily': 8,
          'unit': 'horas',
          'description': 'Duerme 8 horas diarias para un descanso óptimo',
        };
      case ChallengeType.meditation:
        return {
          'suggested_daily': 15,
          'unit': 'minutos',
          'description': 'Medita 15 minutos diarios para reducir el estrés',
        };
      case ChallengeType.hydration:
        return {
          'suggested_daily': 2,
          'unit': 'litros',
          'description': 'Bebe 2 litros de agua diarios para mantenerte hidratado',
        };
      case ChallengeType.checkIn:
        return {
          'suggested_daily': 1,
          'unit': 'check-in',
          'description': 'Haz un check-in diario para registrar tu bienestar',
        };
      case ChallengeType.savings:
        return {
          'suggested_daily': 10,
          'unit': 'dólares',
          'description': 'Ahorra 10 dólares diarios para construir tu futuro financiero',
        };
      case ChallengeType.custom:
        return {
          'suggested_daily': 1,
          'unit': 'unidad',
          'description': 'Define tu propio desafío saludable',
        };
    }
  }
}

/// Resultado de la validación
class ValidationResult {
  final bool isValid;
  final String? errorMessage;

  ValidationResult({
    required this.isValid,
    this.errorMessage,
  });
}
