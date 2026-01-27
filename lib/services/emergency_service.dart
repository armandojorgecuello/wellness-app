import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';
import '../models/emergency_contact.dart';
import 'auth_service.dart';
import 'error_handler.dart';

/// Servicio para manejar acciones de emergencia
/// Permite llamar al número de emergencia y enviar SMS al contacto de emergencia con una sola acción
class EmergencyService {
  final AuthService _authService = AuthService();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static const MethodChannel _channel = MethodChannel('com.wellnessapp.mobile/emergency');

  /// Realiza una acción de emergencia completa:
  /// 1. Llama al número de emergencia
  /// 2. Envía un SMS al contacto de emergencia primario
  /// 
  /// [emergencyNumber] - Número de emergencia a llamar (opcional, se obtiene automáticamente si no se proporciona)
  /// [emergencyMessage] - Mensaje personalizado para el SMS (opcional)
  /// [countryCode] - Código de país para obtener número de emergencia por defecto (opcional)
  Future<void> triggerEmergencyAction({
    String? emergencyNumber,
    String? emergencyMessage,
    String? countryCode,
  }) async {
    try {
      final user = _authService.currentUser;
      if (user == null) {
        throw Exception('Usuario no autenticado');
      }

      // Obtener datos del usuario
      final userData = await _authService.getUserData(user.uid);
      if (userData == null) {
        throw Exception('No se pudieron obtener los datos del usuario');
      }

      // Obtener número de emergencia
      final numberToCall = emergencyNumber ?? 
          userData.customEmergencyNumber ?? 
          _getDefaultEmergencyNumber(countryCode);

      // Obtener contacto de emergencia primario
      final primaryContact = await _getPrimaryEmergencyContact(user.uid);

      // Realizar ambas acciones en paralelo
      await Future.wait([
        _callEmergencyNumber(numberToCall),
        if (primaryContact != null)
          _sendEmergencySMS(primaryContact, userData.name, emergencyMessage),
      ]);
    } catch (e, stackTrace) {
      ErrorHandler.logError('EmergencyService.triggerEmergencyAction', e, stackTrace);
      // Re-lanzar la excepción para que el UI pueda manejarla
      rethrow;
    }
  }

  /// Obtiene el contacto de emergencia primario del usuario
  Future<EmergencyContact?> _getPrimaryEmergencyContact(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('emergency_contacts')
          .where('isPrimary', isEqualTo: true)
          .limit(1)
          .get();

      if (snapshot.docs.isEmpty) {
        // Si no hay contacto primario, obtener el primero disponible
        final allContacts = await _firestore
            .collection('users')
            .doc(userId)
            .collection('emergency_contacts')
            .orderBy('createdAt', descending: false)
            .limit(1)
            .get();

        if (allContacts.docs.isEmpty) {
          return null;
        }

        return EmergencyContact.fromFirestore(allContacts.docs.first);
      }

      return EmergencyContact.fromFirestore(snapshot.docs.first);
    } catch (e, stackTrace) {
      ErrorHandler.logError('EmergencyService._getPrimaryEmergencyContact', e, stackTrace);
      return null;
    }
  }

  /// Realiza una llamada al número de emergencia usando código nativo
  Future<void> _callEmergencyNumber(String number) async {
    try {
      final result = await _channel.invokeMethod<bool>('makePhoneCall', {
        'phoneNumber': number,
      });
      
      if (result != true) {
        throw Exception('No se pudo realizar la llamada');
      }
    } on PlatformException catch (e) {
      ErrorHandler.logError('EmergencyService._callEmergencyNumber', e, null);
      // No re-lanzamos la excepción para que el SMS se pueda enviar aunque falle la llamada
    } catch (e, stackTrace) {
      ErrorHandler.logError('EmergencyService._callEmergencyNumber', e, stackTrace);
      // No re-lanzamos la excepción para que el SMS se pueda enviar aunque falle la llamada
    }
  }

  /// Envía un SMS al contacto de emergencia usando código nativo
  Future<void> _sendEmergencySMS(
    EmergencyContact contact,
    String userName,
    String? customMessage,
  ) async {
    try {
      // Obtener ubicación actual
      Map<String, dynamic>? locationData;
      try {
        final locationResult = await _channel.invokeMethod<Map<Object?, Object?>>('getCurrentLocation');
        if (locationResult != null) {
          locationData = Map<String, dynamic>.from(locationResult);
        }
      } catch (e) {
        // Si falla obtener la ubicación, continuamos sin ella
        ErrorHandler.logError('EmergencyService._sendEmergencySMS (location)', e, null);
      }

      // Construir el mensaje de emergencia con ubicación
      final message = customMessage ?? 
          _buildDefaultEmergencyMessage(userName, locationData);

      // Enviar SMS usando método nativo
      final result = await _channel.invokeMethod<bool>('sendSMS', {
        'phoneNumber': contact.phoneNumber,
        'message': message,
      });
      
      if (result != true) {
        throw Exception('No se pudo enviar el SMS');
      }
    } on PlatformException catch (e) {
      ErrorHandler.logError('EmergencyService._sendEmergencySMS', e, null);
      // No re-lanzamos la excepción para que la llamada se pueda realizar aunque falle el SMS
    } catch (e, stackTrace) {
      ErrorHandler.logError('EmergencyService._sendEmergencySMS', e, stackTrace);
      // No re-lanzamos la excepción para que la llamada se pueda realizar aunque falle el SMS
    }
  }

  /// Construye el mensaje de emergencia por defecto
  String _buildDefaultEmergencyMessage(String userName, Map<String, dynamic>? locationData) {
    final now = DateTime.now();
    final dateTime = '${now.day}/${now.month}/${now.year} ${now.hour}:${now.minute.toString().padLeft(2, '0')}';
    
    var message = '🚨 EMERGENCIA 🚨\n\n'
        'Hola, soy $userName y necesito ayuda urgente.\n\n'
        'Fecha y hora: $dateTime\n\n';
    
    // Agregar ubicación si está disponible
    if (locationData != null) {
      final latitude = locationData['latitude'] as double?;
      final longitude = locationData['longitude'] as double?;
      final accuracy = locationData['accuracy'] as double?;
      
      if (latitude != null && longitude != null) {
        message += '📍 MI UBICACIÓN:\n';
        message += 'Latitud: $latitude\n';
        message += 'Longitud: $longitude\n';
        
        // Agregar enlace de Google Maps
        message += 'Mapa: https://maps.google.com/?q=$latitude,$longitude\n\n';
        
        if (accuracy != null) {
          message += 'Precisión: ${accuracy.toStringAsFixed(0)}m\n\n';
        }
      }
    }
    
    message += 'Por favor, contáctame o llama a emergencias si es necesario.\n\n'
        'Este mensaje fue enviado automáticamente desde mi app de bienestar.';
    
    return message;
  }

  /// Envía solo un SMS de alerta de riesgo al contacto de emergencia (sin llamada)
  Future<void> sendRiskAlertSMS({
    String? customMessage,
  }) async {
    try {
      final user = _authService.currentUser;
      if (user == null) {
        throw Exception('Usuario no autenticado');
      }

      // Obtener datos del usuario
      final userData = await _authService.getUserData(user.uid);
      if (userData == null) {
        throw Exception('No se pudieron obtener los datos del usuario');
      }

      // Obtener contacto de emergencia primario
      final primaryContact = await _getPrimaryEmergencyContact(user.uid);
      if (primaryContact == null) {
        throw Exception('No hay contacto de emergencia configurado');
      }

      // Enviar SMS con el mensaje personalizado
      await _sendEmergencySMS(
        primaryContact,
        userData.name,
        customMessage,
      );
    } catch (e, stackTrace) {
      ErrorHandler.logError('EmergencyService.sendRiskAlertSMS', e, stackTrace);
      rethrow;
    }
  }

  /// Obtiene el número de emergencia por defecto según el código de país
  String _getDefaultEmergencyNumber(String? countryCode) {
    // Números de emergencia comunes por país
    final defaultNumbers = {
      'US': '911',
      'CA': '911',
      'MX': '911',
      'CO': '123',
      'AR': '911',
      'BR': '190',
      'CL': '131',
      'PE': '105',
      'ES': '112',
      'FR': '112',
      'DE': '112',
      'IT': '112',
      'GB': '999',
      'AU': '000',
    };

    if (countryCode != null && defaultNumbers.containsKey(countryCode)) {
      return defaultNumbers[countryCode]!;
    }

    // Número por defecto universal
    return '911';
  }
}
