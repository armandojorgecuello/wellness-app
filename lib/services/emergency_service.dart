import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';
import '../models/emergency_contact.dart';
import 'auth_service.dart';
import 'error_handler.dart';

// ╔══════════════════════════════════════════════════════════════════════════════╗
// ║              DOCUMENTACIÓN: SERVICIO DE EMERGENCIA (FLUTTER/DART)            ║
// ╠══════════════════════════════════════════════════════════════════════════════╣
// ║                                                                              ║
// ║  DESCRIPCIÓN GENERAL                                                         ║
// ║  ──────────────────                                                          ║
// ║  Este servicio es el puente entre la UI de Flutter y el código nativo        ║
// ║  (Android/iOS) para realizar acciones de emergencia:                         ║
// ║  • Llamadas telefónicas DIRECTAS (sin abrir app de teléfono)                 ║
// ║  • SMS automáticos con ubicación GPS                                         ║
// ║  • Obtención de ubicación para incluir en mensajes                           ║
// ║                                                                              ║
// ║  ARQUITECTURA                                                                ║
// ║  ────────────                                                                ║
// ║                                                                              ║
// ║  ┌─────────────────────────────────────────────────────────────────────┐    ║
// ║  │                         EmergencyPage (UI)                          │    ║
// ║  │                    lib/presentation/pages/emergency/                │    ║
// ║  └────────────────────────────────┬────────────────────────────────────┘    ║
// ║                                   │                                          ║
// ║                                   ▼                                          ║
// ║  ┌─────────────────────────────────────────────────────────────────────┐    ║
// ║  │                    EmergencyService (ESTE ARCHIVO)                  │    ║
// ║  │                      lib/services/emergency_service.dart            │    ║
// ║  │                                                                     │    ║
// ║  │  Métodos públicos:                                                  │    ║
// ║  │  • triggerEmergencyAction() → Llamada + SMS simultáneos             │    ║
// ║  │  • makeEmergencyCall()      → Solo llamada                          │    ║
// ║  │  • sendRiskAlertSMS()       → Solo SMS                              │    ║
// ║  │  • checkPermissions()       → Verificar permisos                    │    ║
// ║  │  • requestAllPermissions()  → Solicitar permisos                    │    ║
// ║  └────────────────────────────────┬────────────────────────────────────┘    ║
// ║                                   │                                          ║
// ║                          MethodChannel                                       ║
// ║                   "com.wellnessapp.mobile/emergency"                         ║
// ║                                   │                                          ║
// ║              ┌────────────────────┴────────────────────┐                    ║
// ║              ▼                                         ▼                    ║
// ║  ┌─────────────────────────┐            ┌─────────────────────────┐        ║
// ║  │   MainActivity.kt       │            │   AppDelegate.swift     │        ║
// ║  │      (Android)          │            │       (iOS)             │        ║
// ║  │                         │            │                         │        ║
// ║  │  Intent.ACTION_CALL     │            │  tel:// URL scheme      │        ║
// ║  │  (llamada directa)      │            │  (requiere confirmación)│        ║
// ║  └─────────────────────────┘            └─────────────────────────┘        ║
// ║                                                                              ║
// ║  FLUJO COMPLETO DE triggerEmergencyAction()                                 ║
// ║  ───────────────────────────────────────────                                ║
// ║                                                                              ║
// ║  1. Usuario presiona botón de emergencia                                    ║
// ║  2. EmergencyPage llama a triggerEmergencyAction()                          ║
// ║  3. Se obtienen datos del usuario (número personalizado, contacto)          ║
// ║  4. Se valida el formato del número telefónico                              ║
// ║  5. Se ejecuta llamada vía _callEmergencyNumber() → MethodChannel           ║
// ║  6. Si hay contacto de emergencia:                                          ║
// ║     a. Se obtiene ubicación GPS vía MethodChannel                           ║
// ║     b. Se construye mensaje con ubicación + link Google Maps                ║
// ║     c. Se envía SMS vía MethodChannel                                       ║
// ║  7. Se retorna EmergencyActionResult con estado de cada acción              ║
// ║                                                                              ║
// ║  CLASES PRINCIPALES                                                         ║
// ║  ──────────────────                                                         ║
// ║                                                                              ║
// ║  • EmergencyService      → Servicio principal con métodos públicos          ║
// ║  • EmergencyActionResult → Resultado con estado de llamada y SMS            ║
// ║  • EmergencyException    → Excepción con código y mensaje amigable          ║
// ║                                                                              ║
// ║  MANEJO DE ERRORES                                                          ║
// ║  ─────────────────                                                          ║
// ║                                                                              ║
// ║  • PERMISSION_DENIED  → Usuario rechazó permiso                             ║
// ║  • INVALID_NUMBER     → Número vacío o formato inválido                     ║
// ║  • CALL_FAILED        → Error al iniciar llamada                            ║
// ║  • SMS_FAILED         → Error al enviar SMS                                 ║
// ║  • AUTH_ERROR         → Usuario no autenticado                              ║
// ║  • NO_CONTACT         → Sin contacto de emergencia configurado              ║
// ║                                                                              ║
// ║  DIFERENCIAS ANDROID vs iOS                                                 ║
// ║  ──────────────────────────                                                 ║
// ║                                                                              ║
// ║  ANDROID:                                                                   ║
// ║  • Llamada: Intent.ACTION_CALL → Llamada DIRECTA sin UI                     ║
// ║  • SMS: SmsManager.sendTextMessage() → SMS silencioso                       ║
// ║  • Ubicación: FusedLocationProviderClient → Alta precisión                  ║
// ║                                                                              ║
// ║  iOS:                                                                        ║
// ║  • Llamada: tel:// URL → Muestra confirmación del sistema (inevitable)      ║
// ║  • SMS: sms: URL → Abre Mensajes pre-llenado (iOS no permite SMS silencioso)║
// ║  • Ubicación: CLLocationManager → requestLocation()                         ║
// ║                                                                              ║
// ║  USO DESDE LA UI                                                            ║
// ║  ───────────────                                                            ║
// ║                                                                              ║
// ║  // Solicitar permisos al iniciar pantalla                                  ║
// ║  @override                                                                  ║
// ║  void initState() {                                                         ║
// ║    super.initState();                                                       ║
// ║    _emergencyService.requestAllPermissions();                               ║
// ║  }                                                                          ║
// ║                                                                              ║
// ║  // Ejecutar acción de emergencia completa                                  ║
// ║  void _onEmergencyPressed() async {                                         ║
// ║    try {                                                                    ║
// ║      final result = await _emergencyService.triggerEmergencyAction(         ║
// ║        emergencyNumber: '911',                                              ║
// ║      );                                                                     ║
// ║      if (result.allSucceeded) {                                             ║
// ║        // Éxito total                                                       ║
// ║      } else if (result.anySucceeded) {                                      ║
// ║        // Éxito parcial - mostrar detalles                                  ║
// ║      } else {                                                               ║
// ║        // Falló todo - mostrar errores                                      ║
// ║      }                                                                      ║
// ║    } on EmergencyException catch (e) {                                      ║
// ║      showError(e.userFriendlyMessage);                                      ║
// ║    }                                                                        ║
// ║  }                                                                          ║
// ║                                                                              ║
// ║  // Solo llamada (sin SMS)                                                  ║
// ║  await _emergencyService.makeEmergencyCall(emergencyNumber: '911');         ║
// ║                                                                              ║
// ╚══════════════════════════════════════════════════════════════════════════════╝

/// Resultado de una acción de emergencia.
///
/// Contiene el estado de éxito/fallo de cada componente (llamada y SMS),
/// junto con mensajes de error específicos si alguno falló.
///
/// Ejemplo de uso:
/// ```dart
/// final result = await emergencyService.triggerEmergencyAction(...);
/// if (result.allSucceeded) {
///   print('Todo funcionó');
/// } else {
///   print(result.summary); // Muestra qué funcionó y qué falló
/// }
/// ```
class EmergencyActionResult {
  final bool callSucceeded;
  final bool smsSucceeded;
  final String? callError;
  final String? smsError;
  final String? locationError;

  EmergencyActionResult({
    required this.callSucceeded,
    required this.smsSucceeded,
    this.callError,
    this.smsError,
    this.locationError,
  });

  bool get allSucceeded => callSucceeded && smsSucceeded;
  bool get anySucceeded => callSucceeded || smsSucceeded;

  String get summary {
    final List<String> messages = [];
    if (callSucceeded) {
      messages.add('Llamada iniciada correctamente');
    } else if (callError != null) {
      messages.add('Error en llamada: $callError');
    }
    if (smsSucceeded) {
      messages.add('SMS enviado correctamente');
    } else if (smsError != null) {
      messages.add('Error en SMS: $smsError');
    }
    return messages.join('\n');
  }
}

/// Excepción específica para errores de emergencia
class EmergencyException implements Exception {
  final String code;
  final String message;
  final dynamic details;

  EmergencyException(this.code, this.message, [this.details]);

  @override
  String toString() => 'EmergencyException($code): $message';

  /// Mensajes amigables para el usuario según el código de error
  String get userFriendlyMessage {
    switch (code) {
      case 'PERMISSION_DENIED':
        return 'Se requiere permiso para realizar esta acción. Por favor, otorga los permisos necesarios en la configuración.';
      case 'INVALID_NUMBER':
        return 'El número de teléfono no es válido.';
      case 'CALL_FAILED':
        return 'No se pudo realizar la llamada. Verifica que el dispositivo pueda hacer llamadas.';
      case 'SMS_FAILED':
        return 'No se pudo enviar el SMS. Verifica tu plan de mensajes.';
      case 'LOCATION_UNAVAILABLE':
        return 'No se pudo obtener tu ubicación. El SMS se enviará sin ella.';
      case 'NOT_AVAILABLE':
        return 'Esta función no está disponible en tu dispositivo.';
      default:
        return message;
    }
  }
}

/// Servicio para manejar acciones de emergencia.
///
/// Este servicio actúa como puente entre Flutter y el código nativo (Android/iOS)
/// para realizar acciones de emergencia que requieren acceso a APIs del sistema
/// operativo que no están disponibles directamente en Flutter.
///
/// ## Funcionalidades principales:
///
/// 1. **Llamadas directas**: Inicia llamadas telefónicas sin abrir la app del teléfono
/// 2. **SMS automáticos**: Envía SMS con ubicación GPS al contacto de emergencia
/// 3. **Ubicación GPS**: Obtiene coordenadas para incluir en mensajes de emergencia
///
/// ## Comunicación con código nativo:
///
/// Usa [MethodChannel] con el nombre `com.wellnessapp.mobile/emergency` para
/// comunicarse con:
/// - Android: `MainActivity.kt` (Kotlin)
/// - iOS: `AppDelegate.swift` (Swift)
///
/// ## Métodos principales:
///
/// | Método | Descripción |
/// |--------|-------------|
/// | [triggerEmergencyAction] | Llamada + SMS simultáneos |
/// | [makeEmergencyCall] | Solo llamada directa |
/// | [sendRiskAlertSMS] | Solo SMS de alerta |
/// | [checkPermissions] | Verifica permisos actuales |
/// | [requestAllPermissions] | Solicita todos los permisos |
///
/// ## Ejemplo de uso:
///
/// ```dart
/// final service = EmergencyService();
///
/// // Solicitar permisos (hacer al iniciar pantalla)
/// await service.requestAllPermissions();
///
/// // Ejecutar emergencia completa
/// final result = await service.triggerEmergencyAction(
///   emergencyNumber: '911',
///   countryCode: 'US',
/// );
///
/// print(result.summary);
/// ```
class EmergencyService {
  final AuthService _authService = AuthService();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Canal de comunicación con código nativo.
  ///
  /// Este nombre DEBE coincidir exactamente con el definido en:
  /// - Android: `MainActivity.kt` → `private val CHANNEL = "..."`
  /// - iOS: `AppDelegate.swift` → `FlutterMethodChannel(name: "...")`
  static const MethodChannel _channel = MethodChannel('com.wellnessapp.mobile/emergency');

  // ═══════════════════════════════════════════════════════════════════════════
  // MÉTODOS DE PERMISOS
  // ═══════════════════════════════════════════════════════════════════════════

  /// Verifica si todos los permisos necesarios están otorgados.
  ///
  /// Retorna un mapa con el estado de cada permiso:
  /// - `call`: Permiso para hacer llamadas (CALL_PHONE en Android)
  /// - `sms`: Permiso para enviar SMS (SEND_SMS en Android)
  /// - `locationFine`: Permiso de ubicación precisa (GPS)
  /// - `locationCoarse`: Permiso de ubicación aproximada (red)
  ///
  /// Ejemplo:
  /// ```dart
  /// final perms = await checkPermissions();
  /// if (!perms['call']!) {
  ///   showMessage('Necesitas otorgar permiso de llamadas');
  /// }
  /// ```
  Future<Map<String, bool>> checkPermissions() async {
    try {
      final result = await _channel.invokeMethod<Map<Object?, Object?>>('checkPermissions');
      if (result != null) {
        return Map<String, bool>.from(result.map((k, v) => MapEntry(k.toString(), v as bool)));
      }
      return {
        'call': false,
        'sms': false,
        'locationFine': false,
        'locationCoarse': false,
      };
    } on PlatformException catch (e) {
      ErrorHandler.logError('EmergencyService.checkPermissions', e, null);
      return {
        'call': false,
        'sms': false,
        'locationFine': false,
        'locationCoarse': false,
      };
    }
  }

  /// Solicita todos los permisos necesarios de una vez.
  ///
  /// **IMPORTANTE**: Llamar este método al entrar a la pantalla de emergencia
  /// para que los permisos estén listos cuando el usuario necesite usarlos.
  ///
  /// En Android, esto mostrará un diálogo del sistema pidiendo:
  /// - Permiso de llamadas telefónicas
  /// - Permiso de SMS
  /// - Permiso de ubicación
  ///
  /// En iOS, solo pide permiso de ubicación (llamadas y SMS no requieren permiso).
  ///
  /// Retorna `true` si todos los permisos fueron otorgados, `false` en caso contrario.
  ///
  /// Ejemplo:
  /// ```dart
  /// @override
  /// void initState() {
  ///   super.initState();
  ///   _emergencyService.requestAllPermissions(); // Solicitar al iniciar
  /// }
  /// ```
  Future<bool> requestAllPermissions() async {
    try {
      final result = await _channel.invokeMethod<bool>('requestPermissions');
      return result ?? false;
    } on PlatformException catch (e) {
      ErrorHandler.logError('EmergencyService.requestAllPermissions', e, null);
      return false;
    }
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // MÉTODOS DE ACCIÓN DE EMERGENCIA
  // ═══════════════════════════════════════════════════════════════════════════

  /// Realiza una acción de emergencia completa: LLAMADA + SMS.
  ///
  /// ## Flujo de ejecución:
  ///
  /// ```
  /// ┌─────────────────────────────────────────────────────────────────┐
  /// │ 1. Obtener datos del usuario autenticado                       │
  /// │    └─ customEmergencyNumber (si configuró uno personalizado)   │
  /// ├─────────────────────────────────────────────────────────────────┤
  /// │ 2. Determinar número a llamar:                                 │
  /// │    emergencyNumber (parámetro)                                 │
  /// │    → customEmergencyNumber (del usuario)                       │
  /// │    → número por defecto según país (911, 112, etc.)            │
  /// ├─────────────────────────────────────────────────────────────────┤
  /// │ 3. Validar formato del número telefónico                       │
  /// ├─────────────────────────────────────────────────────────────────┤
  /// │ 4. Obtener contacto de emergencia primario de Firestore        │
  /// ├─────────────────────────────────────────────────────────────────┤
  /// │ 5. EJECUTAR LLAMADA                                            │
  /// │    └─ _callEmergencyNumber() → MethodChannel → Código nativo   │
  /// ├─────────────────────────────────────────────────────────────────┤
  /// │ 6. ENVIAR SMS (si hay contacto)                                │
  /// │    ├─ Obtener ubicación GPS                                    │
  /// │    ├─ Construir mensaje con: nombre, fecha, ubicación, link    │
  /// │    └─ _sendEmergencySMS() → MethodChannel → Código nativo      │
  /// ├─────────────────────────────────────────────────────────────────┤
  /// │ 7. Retornar EmergencyActionResult con estado de cada acción    │
  /// └─────────────────────────────────────────────────────────────────┘
  /// ```
  ///
  /// ## Parámetros:
  ///
  /// - [emergencyNumber]: Número a llamar. Si es null, usa el número
  ///   personalizado del usuario o el por defecto del país.
  /// - [emergencyMessage]: Mensaje personalizado para el SMS. Si es null,
  ///   se genera automáticamente con ubicación.
  /// - [countryCode]: Código de país (CO, US, ES, etc.) para determinar
  ///   el número de emergencia por defecto.
  ///
  /// ## Retorna:
  ///
  /// [EmergencyActionResult] con:
  /// - `callSucceeded`: true si la llamada se inició correctamente
  /// - `smsSucceeded`: true si el SMS se envió correctamente
  /// - `callError`: mensaje de error de la llamada (si falló)
  /// - `smsError`: mensaje de error del SMS (si falló)
  /// - `locationError`: mensaje de error de ubicación (si falló pero SMS se envió sin ella)
  ///
  /// ## Ejemplo:
  ///
  /// ```dart
  /// final result = await emergencyService.triggerEmergencyAction(
  ///   emergencyNumber: '911',
  ///   countryCode: 'US',
  /// );
  ///
  /// if (result.allSucceeded) {
  ///   showSuccess('Llamada iniciada y SMS enviado');
  /// } else if (result.anySucceeded) {
  ///   showWarning(result.summary);
  /// } else {
  ///   showError('No se pudo completar la acción');
  /// }
  /// ```
  ///
  /// ## Excepciones:
  ///
  /// Puede lanzar [EmergencyException] con códigos:
  /// - `AUTH_ERROR`: Usuario no autenticado
  /// - `USER_DATA_ERROR`: No se pudieron obtener datos del usuario
  /// - `INVALID_NUMBER`: Número de teléfono inválido
  Future<EmergencyActionResult> triggerEmergencyAction({
    String? emergencyNumber,
    String? emergencyMessage,
    String? countryCode,
  }) async {
    bool callSucceeded = false;
    bool smsSucceeded = false;
    String? callError;
    String? smsError;
    String? locationError;

    try {
      final user = _authService.currentUser;
      if (user == null) {
        throw EmergencyException('AUTH_ERROR', 'Usuario no autenticado');
      }

      // Obtener datos del usuario
      final userData = await _authService.getUserData(user.uid);
      if (userData == null) {
        throw EmergencyException('USER_DATA_ERROR', 'No se pudieron obtener los datos del usuario');
      }

      // Obtener número de emergencia
      final numberToCall = emergencyNumber ??
          userData.customEmergencyNumber ??
          _getDefaultEmergencyNumber(countryCode);

      // Validar formato del número
      if (!_isValidPhoneNumber(numberToCall)) {
        throw EmergencyException('INVALID_NUMBER', 'El número de emergencia no es válido: $numberToCall');
      }

      // Obtener contacto de emergencia primario
      final primaryContact = await _getPrimaryEmergencyContact(user.uid);

      // Ejecutar llamada
      try {
        await _callEmergencyNumber(numberToCall);
        callSucceeded = true;
      } on EmergencyException catch (e) {
        callError = e.userFriendlyMessage;
        ErrorHandler.logError('EmergencyService.triggerEmergencyAction (call)', e, null);
      }

      // Ejecutar SMS si hay contacto
      if (primaryContact != null) {
        try {
          final result = await _sendEmergencySMS(primaryContact, userData.name, emergencyMessage);
          smsSucceeded = result['smsSucceeded'] as bool;
          locationError = result['locationError'] as String?;
        } on EmergencyException catch (e) {
          smsError = e.userFriendlyMessage;
          ErrorHandler.logError('EmergencyService.triggerEmergencyAction (sms)', e, null);
        }
      } else {
        smsError = 'No hay contacto de emergencia configurado';
      }

      return EmergencyActionResult(
        callSucceeded: callSucceeded,
        smsSucceeded: smsSucceeded,
        callError: callError,
        smsError: smsError,
        locationError: locationError,
      );
    } catch (e, stackTrace) {
      ErrorHandler.logError('EmergencyService.triggerEmergencyAction', e, stackTrace);

      if (e is EmergencyException) {
        rethrow;
      }

      throw EmergencyException('UNKNOWN_ERROR', 'Error inesperado: ${e.toString()}');
    }
  }

  /// Valida que un número de teléfono tenga un formato mínimamente válido
  bool _isValidPhoneNumber(String number) {
    // Remover espacios y caracteres especiales excepto + al inicio
    final cleaned = number.replaceAll(RegExp(r'[^\d+]'), '');

    // Debe tener al menos 3 dígitos (algunos números de emergencia son cortos como 911, 112)
    // y no más de 15 (estándar internacional)
    if (cleaned.isEmpty) return false;

    final digitsOnly = cleaned.replaceAll('+', '');
    return digitsOnly.length >= 2 && digitsOnly.length <= 15;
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

  // ═══════════════════════════════════════════════════════════════════════════
  // MÉTODOS PRIVADOS DE COMUNICACIÓN NATIVA
  // ═══════════════════════════════════════════════════════════════════════════

  /// Realiza una llamada telefónica DIRECTA usando código nativo.
  ///
  /// ## Flujo de comunicación:
  ///
  /// ```
  /// Flutter (Dart)                    Android (Kotlin) / iOS (Swift)
  /// ──────────────                    ────────────────────────────────
  ///
  /// _callEmergencyNumber(number)
  ///         │
  ///         │  MethodChannel.invokeMethod('makePhoneCall', {phoneNumber})
  ///         │
  ///         ▼
  ///                                   MainActivity.kt::makePhoneCall()
  ///                                           │
  ///                                           ├─ Verificar permiso CALL_PHONE
  ///                                           │   └─ Si no tiene → solicitar
  ///                                           │
  ///                                           ├─ Limpiar número (solo dígitos y +)
  ///                                           │
  ///                                           ├─ Crear Intent(ACTION_CALL)
  ///                                           │   └─ data = "tel:$number"
  ///                                           │
  ///                                           └─ startActivity(intent)
  ///                                                   │
  ///                                                   ▼
  ///                                           ┌─────────────────┐
  ///                                           │ LLAMADA DIRECTA │
  ///                                           │ (Sin abrir UI)  │
  ///                                           └─────────────────┘
  /// ```
  ///
  /// ## Diferencia con ACTION_DIAL:
  ///
  /// - **ACTION_CALL** (usado aquí): Inicia la llamada INMEDIATAMENTE
  /// - **ACTION_DIAL**: Solo abre el dialer con el número pre-llenado
  ///
  /// ## Permisos requeridos:
  ///
  /// Android: `android.permission.CALL_PHONE` (permiso peligroso, requiere runtime)
  /// iOS: No requiere permiso, pero muestra diálogo de confirmación del sistema
  ///
  /// Lanza [EmergencyException] si:
  /// - El permiso fue denegado (PERMISSION_DENIED)
  /// - La llamada falló por otro motivo (CALL_FAILED)
  Future<void> _callEmergencyNumber(String number) async {
    try {
      // Invoca el método nativo 'makePhoneCall' definido en:
      // - Android: MainActivity.kt::executePhoneCall()
      // - iOS: AppDelegate.swift::makePhoneCall()
      final result = await _channel.invokeMethod<bool>('makePhoneCall', {
        'phoneNumber': number,
      });

      if (result != true) {
        throw EmergencyException('CALL_FAILED', 'No se pudo realizar la llamada');
      }
    } on PlatformException catch (e) {
      // PlatformException viene del código nativo cuando hay error
      // e.code contiene el código de error (PERMISSION_DENIED, CALL_FAILED, etc.)
      ErrorHandler.logError('EmergencyService._callEmergencyNumber', e, null);
      throw EmergencyException(e.code, e.message ?? 'Error al realizar la llamada', e.details);
    }
  }

  /// Envía un SMS de emergencia al contacto especificado.
  ///
  /// ## Flujo:
  ///
  /// 1. Validar número del contacto
  /// 2. Obtener ubicación GPS actual (si está disponible)
  /// 3. Construir mensaje con: nombre, fecha/hora, ubicación, link de Google Maps
  /// 4. Enviar SMS vía MethodChannel → código nativo
  ///
  /// ## Mensaje generado (ejemplo):
  ///
  /// ```
  /// 🚨 EMERGENCIA 🚨
  ///
  /// Hola, soy Juan y necesito ayuda urgente.
  ///
  /// Fecha y hora: 15/1/2024 14:30
  ///
  /// 📍 MI UBICACIÓN:
  /// Latitud: 4.6097
  /// Longitud: -74.0817
  /// Mapa: https://maps.google.com/?q=4.6097,-74.0817
  ///
  /// Precisión: 10m
  ///
  /// Por favor, contáctame o llama a emergencias si es necesario.
  /// ```
  ///
  /// ## Diferencias Android vs iOS:
  ///
  /// - **Android**: SmsManager.sendTextMessage() → SMS silencioso
  /// - **iOS**: URL scheme sms: → Abre app Mensajes pre-llenada (iOS no permite SMS silencioso)
  ///
  /// Retorna un mapa con:
  /// - `smsSucceeded`: true si el SMS se envió correctamente
  /// - `locationError`: mensaje de error si no se pudo obtener ubicación (SMS se envía sin ella)
  Future<Map<String, dynamic>> _sendEmergencySMS(
    EmergencyContact contact,
    String userName,
    String? customMessage,
  ) async {
    String? locationError;

    try {
      // Validar número del contacto
      if (!_isValidPhoneNumber(contact.phoneNumber)) {
        throw EmergencyException('INVALID_NUMBER', 'El número del contacto no es válido');
      }

      // Obtener ubicación actual
      Map<String, dynamic>? locationData;
      try {
        final locationResult = await _channel.invokeMethod<Map<Object?, Object?>>('getCurrentLocation');
        if (locationResult != null) {
          locationData = Map<String, dynamic>.from(locationResult);
        }
      } on PlatformException catch (e) {
        // Si falla obtener la ubicación, continuamos sin ella pero guardamos el error
        locationError = 'No se pudo obtener ubicación: ${e.message}';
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
        throw EmergencyException('SMS_FAILED', 'No se pudo enviar el SMS');
      }

      return {
        'smsSucceeded': true,
        'locationError': locationError,
      };
    } on PlatformException catch (e) {
      ErrorHandler.logError('EmergencyService._sendEmergencySMS', e, null);
      throw EmergencyException(e.code, e.message ?? 'Error al enviar SMS', e.details);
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
        throw EmergencyException('AUTH_ERROR', 'Usuario no autenticado');
      }

      // Obtener datos del usuario
      final userData = await _authService.getUserData(user.uid);
      if (userData == null) {
        throw EmergencyException('USER_DATA_ERROR', 'No se pudieron obtener los datos del usuario');
      }

      // Obtener contacto de emergencia primario
      final primaryContact = await _getPrimaryEmergencyContact(user.uid);
      if (primaryContact == null) {
        throw EmergencyException('NO_CONTACT', 'No hay contacto de emergencia configurado');
      }

      // Enviar SMS con el mensaje personalizado
      await _sendEmergencySMS(
        primaryContact,
        userData.name,
        customMessage,
      );
    } catch (e, stackTrace) {
      ErrorHandler.logError('EmergencyService.sendRiskAlertSMS', e, stackTrace);

      if (e is EmergencyException) {
        rethrow;
      }

      throw EmergencyException('UNKNOWN_ERROR', 'Error inesperado: ${e.toString()}');
    }
  }

  /// Realiza solo una llamada de emergencia (sin SMS)
  Future<void> makeEmergencyCall({
    String? emergencyNumber,
    String? countryCode,
  }) async {
    try {
      final user = _authService.currentUser;
      if (user == null) {
        throw EmergencyException('AUTH_ERROR', 'Usuario no autenticado');
      }

      // Obtener datos del usuario
      final userData = await _authService.getUserData(user.uid);

      // Obtener número de emergencia
      final numberToCall = emergencyNumber ??
          userData?.customEmergencyNumber ??
          _getDefaultEmergencyNumber(countryCode);

      // Validar formato del número
      if (!_isValidPhoneNumber(numberToCall)) {
        throw EmergencyException('INVALID_NUMBER', 'El número de emergencia no es válido: $numberToCall');
      }

      await _callEmergencyNumber(numberToCall);
    } catch (e, stackTrace) {
      ErrorHandler.logError('EmergencyService.makeEmergencyCall', e, stackTrace);

      if (e is EmergencyException) {
        rethrow;
      }

      throw EmergencyException('UNKNOWN_ERROR', 'Error inesperado: ${e.toString()}');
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
