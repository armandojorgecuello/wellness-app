import 'package:flutter/services.dart';

class HapticFeedbackHelper {
  /// Feedback ligero para acciones comunes (taps, selecciones)
  static void lightImpact() {
    HapticFeedback.lightImpact();
  }

  /// Feedback medio para acciones importantes (guardar, completar)
  static void mediumImpact() {
    HapticFeedback.mediumImpact();
  }

  /// Feedback fuerte para acciones críticas (eliminar, confirmar)
  static void heavyImpact() {
    HapticFeedback.heavyImpact();
  }

  /// Feedback de selección (para switches, toggles)
  static void selectionClick() {
    HapticFeedback.selectionClick();
  }

  /// Feedback vibratorio para notificaciones
  static void vibrate() {
    HapticFeedback.vibrate();
  }
}
