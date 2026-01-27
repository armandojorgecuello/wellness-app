package com.wellnessapp.mobile

import android.Manifest
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.location.Location
import android.location.LocationManager
import android.net.Uri
import android.telephony.SmsManager
import android.telephony.TelephonyManager
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.wellnessapp.mobile/emergency"
    private val CALL_PHONE_REQUEST_CODE = 1001
    private val SEND_SMS_REQUEST_CODE = 1002
    private val LOCATION_REQUEST_CODE = 1003

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        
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
                else -> {
                    result.notImplemented()
                }
            }
        }
    }

    private fun makePhoneCall(phoneNumber: String, result: MethodChannel.Result) {
        try {
            // Verificar permiso
            if (ContextCompat.checkSelfPermission(this, Manifest.permission.CALL_PHONE) 
                != PackageManager.PERMISSION_GRANTED) {
                // Solicitar permiso
                ActivityCompat.requestPermissions(
                    this,
                    arrayOf(Manifest.permission.CALL_PHONE),
                    CALL_PHONE_REQUEST_CODE
                )
                result.error("PERMISSION_DENIED", "CALL_PHONE permission is required", null)
                return
            }

            // Realizar la llamada directamente sin abrir la app de teléfono
            // ACTION_CALL inicia la llamada inmediatamente
            val intent = Intent(Intent.ACTION_CALL)
            intent.data = Uri.parse("tel:$phoneNumber")
            intent.flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_NO_USER_ACTION
            startActivity(intent)
            
            result.success(true)
        } catch (e: Exception) {
            result.error("CALL_FAILED", "Failed to make phone call: ${e.message}", null)
        }
    }

    private fun sendSMS(phoneNumber: String, message: String, result: MethodChannel.Result) {
        try {
            // Verificar permiso
            if (ContextCompat.checkSelfPermission(this, Manifest.permission.SEND_SMS) 
                != PackageManager.PERMISSION_GRANTED) {
                // Solicitar permiso
                ActivityCompat.requestPermissions(
                    this,
                    arrayOf(Manifest.permission.SEND_SMS),
                    SEND_SMS_REQUEST_CODE
                )
                result.error("PERMISSION_DENIED", "SEND_SMS permission is required", null)
                return
            }

            // Enviar SMS directamente
            val smsManager = SmsManager.getDefault()
            val parts = smsManager.divideMessage(message)
            
            if (parts.size == 1) {
                // Mensaje corto, enviar directamente
                smsManager.sendTextMessage(phoneNumber, null, message, null, null)
            } else {
                // Mensaje largo, enviar en partes
                smsManager.sendMultipartTextMessage(phoneNumber, null, parts, null, null)
            }
            
            result.success(true)
        } catch (e: Exception) {
            result.error("SMS_FAILED", "Failed to send SMS: ${e.message}", null)
        }
    }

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
                ActivityCompat.requestPermissions(
                    this,
                    arrayOf(
                        Manifest.permission.ACCESS_FINE_LOCATION,
                        Manifest.permission.ACCESS_COARSE_LOCATION
                    ),
                    LOCATION_REQUEST_CODE
                )
                result.error("PERMISSION_DENIED", "Location permissions are required", null)
                return
            }

            val locationManager = getSystemService(Context.LOCATION_SERVICE) as LocationManager
            var location: Location? = null

            // Intentar obtener ubicación del GPS primero
            if (hasFineLocation) {
                try {
                    location = locationManager.getLastKnownLocation(LocationManager.GPS_PROVIDER)
                } catch (e: SecurityException) {
                    // Ignorar
                }
            }

            // Si no hay GPS, intentar con red
            if (location == null && hasCoarseLocation) {
                try {
                    location = locationManager.getLastKnownLocation(LocationManager.NETWORK_PROVIDER)
                } catch (e: SecurityException) {
                    // Ignorar
                }
            }

            if (location != null) {
                val locationData = mapOf(
                    "latitude" to location.latitude,
                    "longitude" to location.longitude,
                    "accuracy" to location.accuracy
                )
                result.success(locationData)
            } else {
                result.error("LOCATION_UNAVAILABLE", "Unable to get current location", null)
            }
        } catch (e: Exception) {
            result.error("LOCATION_ERROR", "Error getting location: ${e.message}", null)
        }
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        // Los permisos se manejan automáticamente en los métodos makePhoneCall y sendSMS
    }
}
