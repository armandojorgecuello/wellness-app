import 'dart:convert';
import 'package:http/http.dart' as http;
import 'error_handler.dart';

/// Servicio para obtener números de emergencia usando Emergency Number API
/// API: https://emergencynumberapi.com/api/country/{countryCode}
class EmergencyNumbersApiService {
  static const String _apiBaseUrl = 'https://emergencynumberapi.com/api/country/';
  
  /// Cache local para evitar múltiples llamadas
  static final Map<String, Map<String, dynamic>> _cache = {};

  /// Obtiene números de emergencia desde la API
  /// Si la API falla, usa datos locales como fallback
  static Future<Map<String, dynamic>> getEmergencyNumbersForCountry(
    String countryCode,
  ) async {
    final code = countryCode.toUpperCase();
    
    // Verificar cache primero
    if (_cache.containsKey(code)) {
      return _cache[code]!;
    }

    try {
      // Llamar a la API
      final response = await http.get(
        Uri.parse('$_apiBaseUrl$code'),
      ).timeout(
        const Duration(seconds: 5),
        onTimeout: () {
          throw Exception('Timeout al obtener números de emergencia');
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        
        // Verificar si hay error en la respuesta
        if (data['error'] != null && data['error'].toString().isNotEmpty) {
          throw Exception(data['error']);
        }

        final apiData = data['data'];
        if (apiData != null) {
          final countryInfo = apiData['country'] ?? {};
          final ambulance = apiData['ambulance'] ?? {};
          final fire = apiData['fire'] ?? {};
          final police = apiData['police'] ?? {};
          final dispatch = apiData['dispatch'] ?? {};

          // Extraer números (pueden venir como arrays)
          final ambulanceNumbers = ambulance['all'] as List?;
          final fireNumbers = fire['all'] as List?;
          final policeNumbers = police['all'] as List?;
          final dispatchNumbers = dispatch['all'] as List?;

          // Función helper para obtener el primer número válido (no vacío)
          String? getFirstValidNumber(List? numbers) {
            if (numbers == null || numbers.isEmpty) return null;
            for (var num in numbers) {
              final numStr = num.toString().trim();
              if (numStr.isNotEmpty && numStr != 'null') {
                return numStr;
              }
            }
            return null;
          }

          // Usar el primer número disponible válido
          final medicalNumber = getFirstValidNumber(ambulanceNumbers) ??
              getFirstValidNumber(dispatchNumbers);
          
          final fireNumber = getFirstValidNumber(fireNumbers) ??
              getFirstValidNumber(dispatchNumbers);
          
          final policeNumber = getFirstValidNumber(policeNumbers) ??
              getFirstValidNumber(dispatchNumbers);
          
          // Si no hay números válidos de la API, usar fallback local
          if (medicalNumber == null && fireNumber == null && policeNumber == null) {
            throw Exception('API no devolvió números válidos');
          }

          // Construir respuesta con formato estándar
          // Usar dispatch como fallback si algún número específico no está disponible
          final generalNumber = policeNumber ?? medicalNumber ?? fireNumber;
          
          final emergencyNumbers = {
            'police': policeNumber ?? generalNumber ?? '911',
            'medical': medicalNumber ?? generalNumber ?? '911',
            'fire': fireNumber ?? generalNumber ?? '911',
            'name': countryInfo['name'] ?? code,
            'name_en': countryInfo['name'] ?? code,
            // Números adicionales de salud mental (no vienen de la API, usar locales)
            'suicide_prevention': _getLocalMentalHealthNumber(code),
            'crisis_text': _getLocalCrisisTextNumber(code),
            'mental_health': _getLocalMentalHealthNumber(code),
          };

          // Guardar en cache
          _cache[code] = emergencyNumbers;
          
          return emergencyNumbers;
        }
      }
      
      // Si llegamos aquí, la API no devolvió datos válidos
      throw Exception('No se pudieron obtener números de emergencia');
    } catch (e) {
      // Si falla la API, usar datos locales como fallback
      ErrorHandler.logError('EmergencyNumbersApiService.getEmergencyNumbersForCountry', e, null);
      return _getLocalEmergencyNumbers(code);
    }
  }

  /// Versión síncrona que usa solo datos locales (sin llamada a API)
  static Map<String, dynamic> getEmergencyNumbersForCountrySync(
    String countryCode,
  ) {
    final code = countryCode.toUpperCase();
    
    // Verificar cache primero
    if (_cache.containsKey(code)) {
      return _cache[code]!;
    }

    // Obtener números de emergencia desde base de datos local
    final emergencyNumbers = _getLocalEmergencyNumbers(code);
    
    // Guardar en cache
    _cache[code] = emergencyNumbers;
    
    return emergencyNumbers;
  }

  /// Obtiene número de salud mental desde datos locales
  static String? _getLocalMentalHealthNumber(String countryCode) {
    final localData = _getLocalMentalHealthData();
    return localData[countryCode];
  }

  /// Obtiene número de crisis por texto desde datos locales
  static String? _getLocalCrisisTextNumber(String countryCode) {
    final localData = _getLocalCrisisTextData();
    return localData[countryCode];
  }

  /// Datos locales de salud mental (no disponibles en la API)
  static Map<String, String?> _getLocalMentalHealthData() {
    return {
      'US': '1-800-662-4357',
      'MX': '800-911-2000',
      'ES': '024',
      'AR': '135',
      'CO': '106',
      'CL': '600-360-7777',
      'PE': '0800-10828',
      'GB': '116 123',
      'CA': '1-866-531-2600',
      'BR': '188',
      'FR': '3114',
      'DE': '0800-111-0-111',
      'IT': '800-860022',
    };
  }

  /// Datos locales de crisis por texto (no disponibles en la API)
  static Map<String, String?> _getLocalCrisisTextData() {
    return {
      'US': '741741',
      'CA': '686868',
    };
  }

  /// Base de datos local de emergencia como fallback completo
  /// Se usa cuando la API falla o no está disponible
  static Map<String, dynamic> _getLocalEmergencyNumbers(String countryCode) {
    final localData = {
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

    return localData[countryCode] ?? localData['CO']!;
  }

  /// Limpia el cache (útil para forzar actualización)
  static void clearCache() {
    _cache.clear();
  }
}
