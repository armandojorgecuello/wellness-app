import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

/// Clase centralizada para manejo de errores en toda la aplicación
class ErrorHandler {
  static const String _unknownError = 'Ha ocurrido un error inesperado. Por favor, intenta nuevamente.';
  
  /// Maneja errores de Firebase Auth y retorna mensajes amigables
  static String handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'weak-password':
        return 'La contraseña es muy débil. Debe tener al menos 8 caracteres.';
      case 'email-already-in-use':
        return 'Este email ya está registrado. Por favor, inicia sesión.';
      case 'user-not-found':
        return 'No existe una cuenta con este email.';
      case 'wrong-password':
        return 'Contraseña incorrecta. Por favor, verifica e intenta nuevamente.';
      case 'invalid-email':
        return 'Email inválido. Por favor, verifica el formato.';
      case 'user-disabled':
        return 'Esta cuenta ha sido deshabilitada. Contacta al soporte.';
      case 'too-many-requests':
        return 'Demasiados intentos. Por favor, espera unos minutos antes de intentar nuevamente.';
      case 'network-request-failed':
        return 'Error de conexión. Por favor, verifica tu conexión a internet.';
      case 'internal-error':
        return 'Error interno del servidor. Por favor, verifica tu conexión a internet e intenta nuevamente.';
      case 'invalid-credential':
        return 'Credenciales inválidas. Por favor, verifica tu email y contraseña.';
      case 'operation-not-allowed':
        return 'Esta operación no está permitida. Contacta al soporte.';
      default:
        return 'Error de autenticación: ${e.message ?? e.code}';
    }
  }
  
  /// Maneja errores de Firestore y retorna mensajes amigables
  static String handleFirestoreException(FirebaseException e) {
    switch (e.code) {
      case 'permission-denied':
        return 'No tienes permiso para realizar esta acción.';
      case 'unavailable':
        return 'El servicio no está disponible. Por favor, verifica tu conexión.';
      case 'deadline-exceeded':
        return 'La operación tardó demasiado. Por favor, intenta nuevamente.';
      case 'not-found':
        return 'No se encontró el recurso solicitado.';
      case 'already-exists':
        return 'Este recurso ya existe.';
      case 'failed-precondition':
        return 'La operación falló debido a una condición previa.';
      case 'aborted':
        return 'La operación fue cancelada. Por favor, intenta nuevamente.';
      case 'out-of-range':
        return 'Los datos proporcionados están fuera del rango válido.';
      case 'unimplemented':
        return 'Esta funcionalidad aún no está implementada.';
      case 'internal':
        return 'Error interno del servidor. Por favor, intenta más tarde.';
      case 'data-loss':
        return 'Se perdió información durante la operación.';
      default:
        return 'Error de base de datos: ${e.message ?? e.code}';
    }
  }
  
  /// Maneja errores genéricos y retorna mensajes amigables
  static String handleGenericException(dynamic error) {
    if (error is FirebaseAuthException) {
      return handleAuthException(error);
    }
    
    if (error is FirebaseException) {
      return handleFirestoreException(error);
    }
    
    if (error is String) {
      return error;
    }
    
    final errorString = error.toString().toLowerCase();
    
    if (errorString.contains('network') || errorString.contains('connection')) {
      return 'Error de conexión. Por favor, verifica tu conexión a internet.';
    }
    
    if (errorString.contains('timeout')) {
      return 'La operación tardó demasiado. Por favor, intenta nuevamente.';
    }
    
    if (errorString.contains('permission') || errorString.contains('denied')) {
      return 'No tienes permiso para realizar esta acción.';
    }
    
    return _unknownError;
  }
  
  /// Registra errores de forma consistente
  static void logError(String context, dynamic error, [StackTrace? stackTrace]) {
    if (kDebugMode) {
      debugPrint('[$context] Error: $error');
      if (stackTrace != null) {
        debugPrint('Stack trace: $stackTrace');
      }
    }
    // En producción, aquí se podría enviar a un servicio de logging como Sentry, Firebase Crashlytics, etc.
  }
  
  /// Maneja y registra errores, retornando un mensaje amigable
  static String handleAndLog(String context, dynamic error, [StackTrace? stackTrace]) {
    logError(context, error, stackTrace);
    return handleGenericException(error);
  }
}
