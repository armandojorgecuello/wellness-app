package com.wellnessapp.mobile

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.net.Uri
import android.widget.RemoteViews
import android.Manifest
import android.content.pm.PackageManager
import androidx.core.content.ContextCompat
import es.antonborri.home_widget.HomeWidgetPlugin

/**
 * Widget Provider para el botón de emergencia en Android.
 *
 * Funciona en:
 * - Pantalla de inicio (Home Screen)
 * - Pantalla de bloqueo (Lock Screen / Keyguard)
 *
 * Integrado con home_widget para comunicación con Flutter.
 *
 * CÓMO USAR:
 * 1. El usuario agrega el widget desde la configuración de widgets
 * 2. Selecciona "Wellness - Emergencia" de la lista
 * 3. El widget aparece en la pantalla de inicio o bloqueo
 */
class EmergencyWidgetProvider : AppWidgetProvider() {

    companion object {
        const val ACTION_EMERGENCY_CALL = "com.wellnessapp.mobile.EMERGENCY_CALL"
        const val ACTION_OPEN_APP = "com.wellnessapp.mobile.OPEN_APP"
        private const val PREFS_NAME = "WellnessWidgetPrefs"
        private const val KEY_EMERGENCY_NUMBER = "emergency_number"
        private const val KEY_EMERGENCY_NAME = "emergency_name"
        private const val DEFAULT_EMERGENCY_NUMBER = "911"
        private const val DEFAULT_EMERGENCY_NAME = "Emergencia"
    }

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        for (appWidgetId in appWidgetIds) {
            updateAppWidget(context, appWidgetManager, appWidgetId)
        }
    }

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)

        when (intent.action) {
            ACTION_EMERGENCY_CALL -> {
                val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
                val phoneNumber = prefs.getString(KEY_EMERGENCY_NUMBER, DEFAULT_EMERGENCY_NUMBER)
                    ?: DEFAULT_EMERGENCY_NUMBER
                makeEmergencyCall(context, phoneNumber)
            }
            ACTION_OPEN_APP -> {
                openApp(context)
            }
        }
    }

    private fun updateAppWidget(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int
    ) {
        // Obtener datos guardados por Flutter via home_widget
        val widgetData = HomeWidgetPlugin.getData(context)
        val emergencyNumber = widgetData.getString("emergency_number", DEFAULT_EMERGENCY_NUMBER)
            ?: DEFAULT_EMERGENCY_NUMBER
        val emergencyName = widgetData.getString("emergency_name", DEFAULT_EMERGENCY_NAME)
            ?: DEFAULT_EMERGENCY_NAME

        // Guardar en SharedPreferences para acceso desde onReceive
        context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            .edit()
            .putString(KEY_EMERGENCY_NUMBER, emergencyNumber)
            .putString(KEY_EMERGENCY_NAME, emergencyName)
            .apply()

        val layoutId = context.resources.getIdentifier(
            "emergency_widget",
            "layout",
            context.packageName
        )

        if (layoutId == 0) {
            return
        }

        val views = RemoteViews(context.packageName, layoutId)

        // Intent para llamada de emergencia
        val callIntent = Intent(context, EmergencyWidgetProvider::class.java).apply {
            action = ACTION_EMERGENCY_CALL
        }
        val callPendingIntent = PendingIntent.getBroadcast(
            context,
            appWidgetId,
            callIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        // Configurar vistas
        val buttonId = context.resources.getIdentifier("emergency_button", "id", context.packageName)
        val numberId = context.resources.getIdentifier("emergency_number", "id", context.packageName)

        if (buttonId != 0) {
            views.setOnClickPendingIntent(buttonId, callPendingIntent)
        }
        if (numberId != 0) {
            views.setTextViewText(numberId, emergencyNumber)
        }

        appWidgetManager.updateAppWidget(appWidgetId, views)
    }

    private fun makeEmergencyCall(context: Context, phoneNumber: String) {
        try {
            // Verificar permiso
            if (ContextCompat.checkSelfPermission(
                    context,
                    Manifest.permission.CALL_PHONE
                ) != PackageManager.PERMISSION_GRANTED
            ) {
                // Sin permiso, abrir la app para solicitarlo
                openAppWithPermissionRequest(context)
                return
            }

            val cleanNumber = phoneNumber.replace(Regex("[^0-9+]"), "")
            if (cleanNumber.isEmpty()) {
                return
            }

            val callIntent = Intent(Intent.ACTION_CALL).apply {
                data = Uri.parse("tel:$cleanNumber")
                flags = Intent.FLAG_ACTIVITY_NEW_TASK
            }
            context.startActivity(callIntent)

        } catch (e: Exception) {
            // Fallback: abrir el marcador
            try {
                val dialIntent = Intent(Intent.ACTION_DIAL).apply {
                    data = Uri.parse("tel:$phoneNumber")
                    flags = Intent.FLAG_ACTIVITY_NEW_TASK
                }
                context.startActivity(dialIntent)
            } catch (e2: Exception) {
                openApp(context)
            }
        }
    }

    private fun openApp(context: Context) {
        val intent = Intent(context, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            putExtra("route", "/emergency")
        }
        context.startActivity(intent)
    }

    private fun openAppWithPermissionRequest(context: Context) {
        val intent = Intent(context, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            putExtra("requestCallPermission", true)
            putExtra("route", "/emergency")
        }
        context.startActivity(intent)
    }
}
