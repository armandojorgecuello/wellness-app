import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';
import 'package:url_launcher/url_launcher.dart';

/// Servicio para gestionar los widgets de pantalla de inicio y bloqueo.
///
/// Funcionalidades:
/// - Configurar número de emergencia en widgets
/// - Actualizar widgets cuando cambian los datos
/// - Manejar deep links desde widgets
class HomeWidgetService {
  static const String _appGroupId = 'group.com.wellnessapp.mobile';
  static const String _androidWidgetName = 'EmergencyWidgetProvider';
  static const String _iOSWidgetName = 'EmergencyWidget';

  /// Inicializa el servicio de widgets.
  static Future<void> initialize() async {
    // Configurar App Group para iOS
    await HomeWidget.setAppGroupId(_appGroupId);

    // Registrar callback para cuando se abre la app desde widget
    HomeWidget.registerInteractivityCallback(backgroundCallback);
  }

  /// Callback estático para manejar interacciones con el widget.
  @pragma('vm:entry-point')
  static Future<void> backgroundCallback(Uri? uri) async {
    if (uri == null) return;

    if (uri.host == 'emergency') {
      final phoneNumber = uri.queryParameters['call'] ??
          uri.queryParameters['number'] ??
          '911';
      await _makeEmergencyCall(phoneNumber);
    }
  }

  /// Actualiza los datos del widget de emergencia.
  static Future<void> updateEmergencyWidget({
    required String emergencyNumber,
    String emergencyName = 'Emergencia',
  }) async {
    try {
      // Guardar datos para el widget
      await HomeWidget.saveWidgetData('emergency_number', emergencyNumber);
      await HomeWidget.saveWidgetData('emergency_name', emergencyName);

      // Actualizar widget en Android
      if (Platform.isAndroid) {
        await HomeWidget.updateWidget(
          name: _androidWidgetName,
          androidName: _androidWidgetName,
          qualifiedAndroidName: 'com.wellnessapp.mobile.$_androidWidgetName',
        );
      }

      // Actualizar widget en iOS
      if (Platform.isIOS) {
        await HomeWidget.updateWidget(
          name: _iOSWidgetName,
          iOSName: _iOSWidgetName,
        );
        // También actualizar el widget de lock screen
        await HomeWidget.updateWidget(
          name: 'EmergencyLockScreenWidget',
          iOSName: 'EmergencyLockScreenWidget',
        );
      }

      debugPrint('Widget de emergencia actualizado: $emergencyNumber');
    } catch (e) {
      debugPrint('Error actualizando widget: $e');
    }
  }

  /// Obtiene el URI inicial si la app fue abierta desde un widget.
  static Future<Uri?> getInitialUri() async {
    try {
      return await HomeWidget.initiallyLaunchedFromHomeWidget();
    } catch (e) {
      debugPrint('Error obteniendo URI inicial: $e');
      return null;
    }
  }

  /// Stream de URIs cuando la app está en background y se toca el widget.
  static Stream<Uri?> get widgetClicked => HomeWidget.widgetClicked;

  /// Maneja el URI recibido del widget.
  static Future<void> handleWidgetUri(Uri? uri) async {
    if (uri == null) return;

    debugPrint('Widget URI recibido: $uri');

    if (uri.host == 'emergency') {
      final phoneNumber = uri.queryParameters['call'] ??
          uri.queryParameters['number'];
      if (phoneNumber != null) {
        await _makeEmergencyCall(phoneNumber);
      }
    }
  }

  /// Realiza una llamada de emergencia.
  static Future<void> _makeEmergencyCall(String phoneNumber) async {
    final cleanNumber = phoneNumber.replaceAll(RegExp(r'[^\d+]'), '');
    if (cleanNumber.isEmpty) return;

    final uri = Uri.parse('tel:$cleanNumber');
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      }
    } catch (e) {
      debugPrint('Error realizando llamada: $e');
    }
  }

  /// Verifica si los widgets están soportados en este dispositivo.
  static Future<bool> isSupported() async {
    if (Platform.isAndroid) {
      return true; // Android siempre soporta widgets
    }
    if (Platform.isIOS) {
      // iOS 14+ soporta widgets
      return true;
    }
    return false;
  }

  /// Solicita al usuario que agregue el widget (solo iOS 17+).
  static Future<void> requestToPinWidget() async {
    if (Platform.isIOS) {
      // En iOS no hay API para esto, el usuario debe agregarlo manualmente
      debugPrint('El usuario debe agregar el widget manualmente en iOS');
    }
    if (Platform.isAndroid) {
      try {
        await HomeWidget.requestPinWidget(
          name: _androidWidgetName,
          androidName: _androidWidgetName,
          qualifiedAndroidName: 'com.wellnessapp.mobile.$_androidWidgetName',
        );
      } catch (e) {
        debugPrint('Error solicitando pin de widget: $e');
      }
    }
  }
}
