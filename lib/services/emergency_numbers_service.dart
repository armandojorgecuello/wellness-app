/// Servicio para obtener números de emergencia según el país
class EmergencyNumbersService {
  /// Base de datos de números de emergencia por país (código ISO 3166-1 alpha-2)
  static const Map<String, Map<String, dynamic>> emergencyNumbers = {
    // Estados Unidos
    'US': {
      'police': '911',
      'medical': '911',
      'fire': '911',
      'suicide_prevention': '988',
      'crisis_text': '741741',
      'mental_health': '1-800-662-4357',
      'name': 'Estados Unidos',
      'name_en': 'United States',
    },
    // México
    'MX': {
      'police': '911',
      'medical': '911',
      'fire': '911',
      'suicide_prevention': '800-273-8255',
      'crisis_text': null,
      'mental_health': '800-911-2000',
      'name': 'México',
      'name_en': 'Mexico',
    },
    // España
    'ES': {
      'police': '112',
      'medical': '112',
      'fire': '112',
      'suicide_prevention': '024',
      'crisis_text': null,
      'mental_health': '024',
      'name': 'España',
      'name_en': 'Spain',
    },
    // Argentina
    'AR': {
      'police': '911',
      'medical': '107',
      'fire': '100',
      'suicide_prevention': '135',
      'crisis_text': null,
      'mental_health': '135',
      'name': 'Argentina',
      'name_en': 'Argentina',
    },
    // Colombia
    'CO': {
      'police': '123',
      'medical': '123',
      'fire': '123',
      'suicide_prevention': '106',
      'crisis_text': null,
      'mental_health': '106',
      'name': 'Colombia',
      'name_en': 'Colombia',
    },
    // Chile
    'CL': {
      'police': '133',
      'medical': '131',
      'fire': '132',
      'suicide_prevention': '600-360-7777',
      'crisis_text': null,
      'mental_health': '600-360-7777',
      'name': 'Chile',
      'name_en': 'Chile',
    },
    // Perú
    'PE': {
      'police': '105',
      'medical': '116',
      'fire': '116',
      'suicide_prevention': '0800-10828',
      'crisis_text': null,
      'mental_health': '0800-10828',
      'name': 'Perú',
      'name_en': 'Peru',
    },
    // Reino Unido
    'GB': {
      'police': '999',
      'medical': '999',
      'fire': '999',
      'suicide_prevention': '116 123',
      'crisis_text': null,
      'mental_health': '116 123',
      'name': 'Reino Unido',
      'name_en': 'United Kingdom',
    },
    // Canadá
    'CA': {
      'police': '911',
      'medical': '911',
      'fire': '911',
      'suicide_prevention': '988',
      'crisis_text': '686868',
      'mental_health': '1-866-531-2600',
      'name': 'Canadá',
      'name_en': 'Canada',
    },
    // Brasil
    'BR': {
      'police': '190',
      'medical': '192',
      'fire': '193',
      'suicide_prevention': '188',
      'crisis_text': null,
      'mental_health': '188',
      'name': 'Brasil',
      'name_en': 'Brazil',
    },
    // Francia
    'FR': {
      'police': '17',
      'medical': '15',
      'fire': '18',
      'suicide_prevention': '3114',
      'crisis_text': null,
      'mental_health': '3114',
      'name': 'Francia',
      'name_en': 'France',
    },
    // Alemania
    'DE': {
      'police': '110',
      'medical': '112',
      'fire': '112',
      'suicide_prevention': '0800-111-0-111',
      'crisis_text': null,
      'mental_health': '0800-111-0-111',
      'name': 'Alemania',
      'name_en': 'Germany',
    },
    // Italia
    'IT': {
      'police': '113',
      'medical': '118',
      'fire': '115',
      'suicide_prevention': '800-860022',
      'crisis_text': null,
      'mental_health': '800-860022',
      'name': 'Italia',
      'name_en': 'Italy',
    },
  };

  /// Obtiene los números de emergencia para un país específico
  /// Si el país no está en la base de datos, retorna los de Estados Unidos por defecto
  static Map<String, dynamic> getEmergencyNumbersForCountry(String countryCode) {
    final code = countryCode.toUpperCase();
    return emergencyNumbers[code] ?? emergencyNumbers['US']!;
  }

  /// Obtiene todos los países disponibles
  static List<Map<String, String>> getAvailableCountries() {
    return emergencyNumbers.entries.map((entry) {
      return {
        'code': entry.key,
        'name': entry.value['name'] as String,
        'name_en': entry.value['name_en'] as String,
      };
    }).toList()
      ..sort((a, b) => a['name']!.compareTo(b['name']!));
  }

  /// Obtiene el número de emergencia general (911, 112, etc.)
  static String getGeneralEmergencyNumber(String countryCode) {
    final numbers = getEmergencyNumbersForCountry(countryCode);
    return numbers['police'] as String;
  }

  /// Obtiene el número de prevención de suicidio
  static String? getSuicidePreventionNumber(String countryCode) {
    final numbers = getEmergencyNumbersForCountry(countryCode);
    return numbers['suicide_prevention'] as String?;
  }

  /// Obtiene el número de línea de crisis por texto
  static String? getCrisisTextNumber(String countryCode) {
    final numbers = getEmergencyNumbersForCountry(countryCode);
    return numbers['crisis_text'] as String?;
  }

  /// Obtiene el número de salud mental
  static String? getMentalHealthNumber(String countryCode) {
    final numbers = getEmergencyNumbersForCountry(countryCode);
    return numbers['mental_health'] as String?;
  }
}
