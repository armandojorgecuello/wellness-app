package com.wellnessapp.mobile

/**
 * ╔══════════════════════════════════════════════════════════════════════════════╗
 * ║                    DOCUMENTACIÓN: SISTEMA DE LLAMADAS DE EMERGENCIA          ║
 * ╠══════════════════════════════════════════════════════════════════════════════╣
 * ║                                                                              ║
 * ║  DESCRIPCIÓN GENERAL                                                         ║
 * ║  ──────────────────                                                          ║
 * ║  Este archivo implementa la funcionalidad nativa de Android para realizar    ║
 * ║  llamadas telefónicas DIRECTAS (sin abrir la app de teléfono), enviar SMS    ║
 * ║  automáticos y obtener la ubicación GPS del usuario.                         ║
 * ║                                                                              ║
 * ║  ARQUITECTURA DEL SISTEMA                                                    ║
 * ║  ────────────────────────                                                    ║
 * ║                                                                              ║
 * ║  ┌─────────────────┐    MethodChannel    ┌──────────────────┐               ║
 * ║  │   Flutter/Dart  │ ◄──────────────────► │  Android/Kotlin  │               ║
 * ║  │                 │                      │                  │               ║
 * ║  │ EmergencyService│    invokeMethod()   │  MainActivity    │               ║
 * ║  │      .dart      │ ──────────────────► │      .kt         │               ║
 * ║  │                 │                      │                  │               ║
 * ║  │                 │    result.success() │                  │               ║
 * ║  │                 │ ◄────────────────── │                  │               ║
 * ║  └─────────────────┘                      └──────────────────┘               ║
 * ║                                                   │                          ║
 * ║                                                   ▼                          ║
 * ║                                          ┌──────────────────┐               ║
 * ║                                          │   Android OS     │               ║
 * ║                                          │  Intent.ACTION_  │               ║
 * ║                                          │      CALL        │               ║
 * ║                                          └──────────────────┘               ║
 * ║                                                                              ║
 * ║  FLUJO DE UNA LLAMADA DIRECTA                                               ║
 * ║  ────────────────────────────                                               ║
 * ║                                                                              ║
 * ║  1. Usuario presiona botón de emergencia en Flutter                         ║
 * ║  2. EmergencyService.dart invoca MethodChannel "makePhoneCall"              ║
 * ║  3. MainActivity.kt recibe la solicitud                                     ║
 * ║  4. Se verifica si el permiso CALL_PHONE está otorgado                      ║
 * ║     ├─ SI: Se ejecuta la llamada inmediatamente                             ║
 * ║     └─ NO: Se guarda la acción pendiente y se solicita permiso              ║
 * ║            └─ Cuando el usuario acepta → se ejecuta la acción guardada      ║
 * ║  5. Se crea un Intent con ACTION_CALL (NO ACTION_DIAL)                      ║
 * ║  6. Android inicia la llamada DIRECTAMENTE sin mostrar UI                   ║
 * ║  7. Se retorna resultado a Flutter                                          ║
 * ║                                                                              ║
 * ║  DIFERENCIA ENTRE ACTION_CALL Y ACTION_DIAL                                 ║
 * ║  ──────────────────────────────────────────                                 ║
 * ║                                                                              ║
 * ║  • ACTION_DIAL: Abre la app de teléfono con el número pre-llenado.          ║
 * ║                 El usuario debe presionar el botón de llamar.               ║
 * ║                 NO requiere permiso CALL_PHONE.                             ║
 * ║                                                                              ║
 * ║  • ACTION_CALL: Inicia la llamada INMEDIATAMENTE sin interacción.           ║
 * ║                 La llamada comienza al instante.                            ║
 * ║                 REQUIERE permiso CALL_PHONE (peligroso).                    ║
 * ║                 ← ESTE ES EL QUE USAMOS PARA EMERGENCIAS                    ║
 * ║                                                                              ║
 * ║  PERMISOS REQUERIDOS (AndroidManifest.xml)                                  ║
 * ║  ─────────────────────────────────────────                                  ║
 * ║                                                                              ║
 * ║  <uses-permission android:name="android.permission.CALL_PHONE"/>            ║
 * ║  <uses-permission android:name="android.permission.SEND_SMS"/>              ║
 * ║  <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>  ║
 * ║  <uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>║
 * ║                                                                              ║
 * ║  MANEJO DE PERMISOS EN RUNTIME (Android 6.0+)                               ║
 * ║  ─────────────────────────────────────────────                              ║
 * ║                                                                              ║
 * ║  Android 6.0+ requiere solicitar permisos "peligrosos" en runtime:          ║
 * ║                                                                              ║
 * ║  1. Verificar con ContextCompat.checkSelfPermission()                       ║
 * ║  2. Si no está otorgado:                                                    ║
 * ║     a. Guardar la acción pendiente (número, resultado, mensaje)             ║
 * ║     b. Solicitar con ActivityCompat.requestPermissions()                    ║
 * ║     c. Esperar callback en onRequestPermissionsResult()                     ║
 * ║     d. Si acepta → ejecutar acción guardada                                 ║
 * ║     e. Si rechaza → retornar error a Flutter                                ║
 * ║                                                                              ║
 * ║  MÉTODOS DISPONIBLES VÍA METHODCHANNEL                                      ║
 * ║  ─────────────────────────────────────────                                  ║
 * ║                                                                              ║
 * ║  Canal: "com.wellnessapp.mobile/emergency"                                  ║
 * ║                                                                              ║
 * ║  ┌─────────────────────┬───────────────────┬─────────────────────────────┐  ║
 * ║  │ Método              │ Parámetros        │ Descripción                 │  ║
 * ║  ├─────────────────────┼───────────────────┼─────────────────────────────┤  ║
 * ║  │ makePhoneCall       │ phoneNumber:String│ Llamada directa sin UI     │  ║
 * ║  │ sendSMS             │ phoneNumber,      │ SMS silencioso (no abre    │  ║
 * ║  │                     │ message: String   │ app de mensajes)           │  ║
 * ║  │ getCurrentLocation  │ (ninguno)         │ Obtiene GPS actual         │  ║
 * ║  │ checkPermissions    │ (ninguno)         │ Verifica estado permisos   │  ║
 * ║  │ requestPermissions  │ (ninguno)         │ Solicita todos los permisos│  ║
 * ║  └─────────────────────┴───────────────────┴─────────────────────────────┘  ║
 * ║                                                                              ║
 * ║  CÓDIGOS DE ERROR                                                           ║
 * ║  ────────────────                                                           ║
 * ║                                                                              ║
 * ║  • PERMISSION_DENIED: Usuario rechazó el permiso                            ║
 * ║  • INVALID_NUMBER: Número de teléfono vacío o inválido                      ║
 * ║  • CALL_FAILED: Error al iniciar la llamada                                 ║
 * ║  • SMS_FAILED: Error al enviar el SMS                                       ║
 * ║  • LOCATION_UNAVAILABLE: No se pudo obtener ubicación                       ║
 * ║  • LOCATION_ERROR: Error general de ubicación                               ║
 * ║                                                                              ║
 * ║  DEPENDENCIAS                                                               ║
 * ║  ────────────                                                               ║
 * ║                                                                              ║
 * ║  build.gradle.kts:                                                          ║
 * ║  implementation("com.google.android.gms:play-services-location:21.1.0")     ║
 * ║                                                                              ║
 * ║  SEGURIDAD Y CONSIDERACIONES                                                ║
 * ║  ────────────────────────────                                               ║
 * ║                                                                              ║
 * ║  • Los números se limpian antes de usar (solo dígitos y +)                  ║
 * ║  • Los permisos se solicitan proactivamente al entrar a la pantalla         ║
 * ║  • Si falla un permiso, se informa al usuario con mensaje claro             ║
 * ║  • La ubicación tiene timeout de 10 segundos para no bloquear               ║
 * ║                                                                              ║
 * ╚══════════════════════════════════════════════════════════════════════════════╝
 */

import android.Manifest
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Looper
import android.telephony.SmsManager
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import com.google.android.gms.location.*
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * MainActivity - Punto de entrada de la aplicación Android.
 *
 * Implementa el MethodChannel para comunicación Flutter ↔ Android nativo.
 * Maneja llamadas directas, SMS silenciosos y obtención de ubicación GPS.
 */
class MainActivity : FlutterActivity() {

    // ═══════════════════════════════════════════════════════════════════════════
    // CONSTANTES
    // ═══════════════════════════════════════════════════════════════════════════

    /**
     * Nombre del canal de comunicación Flutter ↔ Android.
     * Debe coincidir EXACTAMENTE con el definido en EmergencyService.dart:
     * static const MethodChannel _channel = MethodChannel('com.wellnessapp.mobile/emergency');
     */
    private val CHANNEL = "com.wellnessapp.mobile/emergency"

    // Request codes para permisos
    private val CALL_PHONE_REQUEST_CODE = 1001
    private val SEND_SMS_REQUEST_CODE = 1002
    private val LOCATION_REQUEST_CODE = 1003

    // Almacenar acciones pendientes para ejecutar después de obtener permisos
    private var pendingCallResult: MethodChannel.Result? = null
    private var pendingCallNumber: String? = null

    private var pendingSmsResult: MethodChannel.Result? = null
    private var pendingSmsNumber: String? = null
    private var pendingSmsMessage: String? = null

    private var pendingLocationResult: MethodChannel.Result? = null

    // FusedLocationProviderClient para mejor precisión de ubicación
    private lateinit var fusedLocationClient: FusedLocationProviderClient

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // Inicializar el cliente de ubicación
        fusedLocationClient = LocationServices.getFusedLocationProviderClient(this)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "makePhoneCall" -> {
                    val phoneNumber = call.argument<String>("phoneNumber")
                    if (phoneNumber != null) {
                        makePhoneCall(phoneNumber, result)
                    } else {
                        result.error("INVALID_ARGUMENT", "Phone number is required", null)
                    }
                }
                "sendSMS" -> {
                    val phoneNumber = call.argument<String>("phoneNumber")
                    val message = call.argument<String>("message")
                    if (phoneNumber != null && message != null) {
                        sendSMS(phoneNumber, message, result)
                    } else {
                        result.error("INVALID_ARGUMENT", "Phone number and message are required", null)
                    }
                }
                "getCurrentLocation" -> {
                    getCurrentLocation(result)
                }
                "checkPermissions" -> {
                    checkPermissions(result)
                }
                "requestPermissions" -> {
                    requestAllPermissions(result)
                }
                else -> {
                    result.notImplemented()
                }
            }
        }
    }

    /**
     * Verifica el estado de todos los permisos necesarios
     */
    private fun checkPermissions(result: MethodChannel.Result) {
        val permissions = mapOf(
            "call" to (ContextCompat.checkSelfPermission(this, Manifest.permission.CALL_PHONE)
                == PackageManager.PERMISSION_GRANTED),
            "sms" to (ContextCompat.checkSelfPermission(this, Manifest.permission.SEND_SMS)
                == PackageManager.PERMISSION_GRANTED),
            "locationFine" to (ContextCompat.checkSelfPermission(this, Manifest.permission.ACCESS_FINE_LOCATION)
                == PackageManager.PERMISSION_GRANTED),
            "locationCoarse" to (ContextCompat.checkSelfPermission(this, Manifest.permission.ACCESS_COARSE_LOCATION)
                == PackageManager.PERMISSION_GRANTED)
        )
        result.success(permissions)
    }

    /**
     * Solicita todos los permisos necesarios de una vez
     */
    private fun requestAllPermissions(result: MethodChannel.Result) {
        val permissionsNeeded = mutableListOf<String>()

        if (ContextCompat.checkSelfPermission(this, Manifest.permission.CALL_PHONE)
            != PackageManager.PERMISSION_GRANTED) {
            permissionsNeeded.add(Manifest.permission.CALL_PHONE)
        }
        if (ContextCompat.checkSelfPermission(this, Manifest.permission.SEND_SMS)
            != PackageManager.PERMISSION_GRANTED) {
            permissionsNeeded.add(Manifest.permission.SEND_SMS)
        }
        if (ContextCompat.checkSelfPermission(this, Manifest.permission.ACCESS_FINE_LOCATION)
            != PackageManager.PERMISSION_GRANTED) {
            permissionsNeeded.add(Manifest.permission.ACCESS_FINE_LOCATION)
        }
        if (ContextCompat.checkSelfPermission(this, Manifest.permission.ACCESS_COARSE_LOCATION)
            != PackageManager.PERMISSION_GRANTED) {
            permissionsNeeded.add(Manifest.permission.ACCESS_COARSE_LOCATION)
        }

        if (permissionsNeeded.isEmpty()) {
            result.success(true)
        } else {
            // Guardar el resultado para responder después de la solicitud
            pendingLocationResult = result
            ActivityCompat.requestPermissions(
                this,
                permissionsNeeded.toTypedArray(),
                LOCATION_REQUEST_CODE
            )
        }
    }

    /**
     * Realiza una llamada telefónica directa
     */
    private fun makePhoneCall(phoneNumber: String, result: MethodChannel.Result) {
        try {
            // Verificar permiso
            if (ContextCompat.checkSelfPermission(this, Manifest.permission.CALL_PHONE)
                != PackageManager.PERMISSION_GRANTED) {

                // Guardar la acción pendiente
                pendingCallResult = result
                pendingCallNumber = phoneNumber

                // Solicitar permiso
                ActivityCompat.requestPermissions(
                    this,
                    arrayOf(Manifest.permission.CALL_PHONE),
                    CALL_PHONE_REQUEST_CODE
                )
                return
            }

            // Ejecutar la llamada
            executePhoneCall(phoneNumber, result)
        } catch (e: Exception) {
            result.error("CALL_FAILED", "Failed to make phone call: ${e.message}", null)
        }
    }

    /**
     * Ejecuta la llamada una vez que tenemos el permiso
     */
    private fun executePhoneCall(phoneNumber: String, result: MethodChannel.Result) {
        try {
            // Limpiar el número de teléfono (remover espacios y caracteres especiales excepto +)
            val cleanNumber = phoneNumber.replace(Regex("[^0-9+]"), "")

            if (cleanNumber.isEmpty()) {
                result.error("INVALID_NUMBER", "Phone number is empty or invalid", null)
                return
            }

            // ACTION_CALL inicia la llamada directamente sin abrir la app de teléfono
            val intent = Intent(Intent.ACTION_CALL).apply {
                data = Uri.parse("tel:$cleanNumber")
                flags = Intent.FLAG_ACTIVITY_NEW_TASK
            }

            startActivity(intent)
            result.success(true)
        } catch (e: SecurityException) {
            result.error("PERMISSION_ERROR", "Permission denied: ${e.message}", null)
        } catch (e: Exception) {
            result.error("CALL_FAILED", "Failed to make phone call: ${e.message}", null)
        }
    }

    /**
     * Envía un SMS directamente
     */
    private fun sendSMS(phoneNumber: String, message: String, result: MethodChannel.Result) {
        try {
            // Verificar permiso
            if (ContextCompat.checkSelfPermission(this, Manifest.permission.SEND_SMS)
                != PackageManager.PERMISSION_GRANTED) {

                // Guardar la acción pendiente
                pendingSmsResult = result
                pendingSmsNumber = phoneNumber
                pendingSmsMessage = message

                // Solicitar permiso
                ActivityCompat.requestPermissions(
                    this,
                    arrayOf(Manifest.permission.SEND_SMS),
                    SEND_SMS_REQUEST_CODE
                )
                return
            }

            // Ejecutar el envío
            executeSendSMS(phoneNumber, message, result)
        } catch (e: Exception) {
            result.error("SMS_FAILED", "Failed to send SMS: ${e.message}", null)
        }
    }

    /**
     * Ejecuta el envío de SMS una vez que tenemos el permiso
     */
    private fun executeSendSMS(phoneNumber: String, message: String, result: MethodChannel.Result) {
        try {
            // Limpiar el número de teléfono
            val cleanNumber = phoneNumber.replace(Regex("[^0-9+]"), "")

            if (cleanNumber.isEmpty()) {
                result.error("INVALID_NUMBER", "Phone number is empty or invalid", null)
                return
            }

            @Suppress("DEPRECATION")
            val smsManager = SmsManager.getDefault()
            val parts = smsManager.divideMessage(message)

            if (parts.size == 1) {
                smsManager.sendTextMessage(cleanNumber, null, message, null, null)
            } else {
                smsManager.sendMultipartTextMessage(cleanNumber, null, parts, null, null)
            }

            result.success(true)
        } catch (e: SecurityException) {
            result.error("PERMISSION_ERROR", "Permission denied: ${e.message}", null)
        } catch (e: Exception) {
            result.error("SMS_FAILED", "Failed to send SMS: ${e.message}", null)
        }
    }

    /**
     * Obtiene la ubicación actual usando FusedLocationProviderClient
     */
    private fun getCurrentLocation(result: MethodChannel.Result) {
        try {
            // Verificar permisos de ubicación
            val hasFineLocation = ContextCompat.checkSelfPermission(
                this,
                Manifest.permission.ACCESS_FINE_LOCATION
            ) == PackageManager.PERMISSION_GRANTED

            val hasCoarseLocation = ContextCompat.checkSelfPermission(
                this,
                Manifest.permission.ACCESS_COARSE_LOCATION
            ) == PackageManager.PERMISSION_GRANTED

            if (!hasFineLocation && !hasCoarseLocation) {
                // Guardar la acción pendiente
                pendingLocationResult = result

                ActivityCompat.requestPermissions(
                    this,
                    arrayOf(
                        Manifest.permission.ACCESS_FINE_LOCATION,
                        Manifest.permission.ACCESS_COARSE_LOCATION
                    ),
                    LOCATION_REQUEST_CODE
                )
                return
            }

            // Ejecutar obtención de ubicación
            executeGetLocation(result)
        } catch (e: Exception) {
            result.error("LOCATION_ERROR", "Error getting location: ${e.message}", null)
        }
    }

    /**
     * Ejecuta la obtención de ubicación usando FusedLocationProviderClient
     */
    private fun executeGetLocation(result: MethodChannel.Result) {
        try {
            // Primero intentar obtener la última ubicación conocida (más rápido)
            fusedLocationClient.lastLocation
                .addOnSuccessListener { location ->
                    if (location != null) {
                        val locationData = mapOf(
                            "latitude" to location.latitude,
                            "longitude" to location.longitude,
                            "accuracy" to location.accuracy.toDouble()
                        )
                        result.success(locationData)
                    } else {
                        // Si no hay última ubicación, solicitar una nueva
                        requestFreshLocation(result)
                    }
                }
                .addOnFailureListener { e ->
                    // Si falla, intentar solicitar ubicación fresca
                    requestFreshLocation(result)
                }
        } catch (e: SecurityException) {
            result.error("PERMISSION_ERROR", "Location permission denied", null)
        } catch (e: Exception) {
            result.error("LOCATION_ERROR", "Error getting location: ${e.message}", null)
        }
    }

    /**
     * Solicita una ubicación fresca cuando lastLocation no está disponible
     */
    private fun requestFreshLocation(result: MethodChannel.Result) {
        try {
            val locationRequest = LocationRequest.Builder(
                Priority.PRIORITY_HIGH_ACCURACY,
                1000L // Intervalo de 1 segundo
            ).apply {
                setWaitForAccurateLocation(false)
                setMinUpdateIntervalMillis(500)
                setMaxUpdates(1) // Solo necesitamos una actualización
            }.build()

            val locationCallback = object : LocationCallback() {
                override fun onLocationResult(locationResult: LocationResult) {
                    fusedLocationClient.removeLocationUpdates(this)

                    val location = locationResult.lastLocation
                    if (location != null) {
                        val locationData = mapOf(
                            "latitude" to location.latitude,
                            "longitude" to location.longitude,
                            "accuracy" to location.accuracy.toDouble()
                        )
                        result.success(locationData)
                    } else {
                        result.error("LOCATION_UNAVAILABLE", "Unable to get current location", null)
                    }
                }
            }

            fusedLocationClient.requestLocationUpdates(
                locationRequest,
                locationCallback,
                Looper.getMainLooper()
            )

            // Timeout después de 10 segundos
            android.os.Handler(Looper.getMainLooper()).postDelayed({
                fusedLocationClient.removeLocationUpdates(locationCallback)
            }, 10000)

        } catch (e: SecurityException) {
            result.error("PERMISSION_ERROR", "Location permission denied", null)
        } catch (e: Exception) {
            result.error("LOCATION_ERROR", "Error requesting location: ${e.message}", null)
        }
    }

    /**
     * Maneja los resultados de las solicitudes de permisos
     */
    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)

        when (requestCode) {
            CALL_PHONE_REQUEST_CODE -> {
                if (grantResults.isNotEmpty() && grantResults[0] == PackageManager.PERMISSION_GRANTED) {
                    // Permiso concedido, ejecutar la llamada pendiente
                    pendingCallNumber?.let { number ->
                        pendingCallResult?.let { result ->
                            executePhoneCall(number, result)
                        }
                    }
                } else {
                    // Permiso denegado
                    pendingCallResult?.error(
                        "PERMISSION_DENIED",
                        "Call permission was denied by user",
                        null
                    )
                }
                // Limpiar estado pendiente
                pendingCallResult = null
                pendingCallNumber = null
            }

            SEND_SMS_REQUEST_CODE -> {
                if (grantResults.isNotEmpty() && grantResults[0] == PackageManager.PERMISSION_GRANTED) {
                    // Permiso concedido, ejecutar el SMS pendiente
                    pendingSmsNumber?.let { number ->
                        pendingSmsMessage?.let { message ->
                            pendingSmsResult?.let { result ->
                                executeSendSMS(number, message, result)
                            }
                        }
                    }
                } else {
                    // Permiso denegado
                    pendingSmsResult?.error(
                        "PERMISSION_DENIED",
                        "SMS permission was denied by user",
                        null
                    )
                }
                // Limpiar estado pendiente
                pendingSmsResult = null
                pendingSmsNumber = null
                pendingSmsMessage = null
            }

            LOCATION_REQUEST_CODE -> {
                val fineLocationGranted = grantResults.isNotEmpty() &&
                    permissions.contains(Manifest.permission.ACCESS_FINE_LOCATION) &&
                    grantResults[permissions.indexOf(Manifest.permission.ACCESS_FINE_LOCATION)] == PackageManager.PERMISSION_GRANTED

                val coarseLocationGranted = permissions.contains(Manifest.permission.ACCESS_COARSE_LOCATION) &&
                    grantResults[permissions.indexOf(Manifest.permission.ACCESS_COARSE_LOCATION)] == PackageManager.PERMISSION_GRANTED

                if (fineLocationGranted || coarseLocationGranted) {
                    // Permiso concedido, ejecutar obtención de ubicación pendiente
                    pendingLocationResult?.let { result ->
                        executeGetLocation(result)
                    }
                } else {
                    // Permiso denegado
                    pendingLocationResult?.error(
                        "PERMISSION_DENIED",
                        "Location permission was denied by user",
                        null
                    )
                }
                // Limpiar estado pendiente
                pendingLocationResult = null
            }
        }
    }
}
