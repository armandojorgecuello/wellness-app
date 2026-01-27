import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Configuración de entorno - Acceso seguro a variables de entorno
class EnvConfig {
  // Singleton
  static final EnvConfig _instance = EnvConfig._internal();
  factory EnvConfig() => _instance;
  EnvConfig._internal();

  /// Inicializa las variables de entorno. Llamar en main() antes de runApp()
  static Future<void> init() async {
    await dotenv.load(fileName: '.env');
  }

  // Gemini AI
  static String get geminiApiKey =>
      dotenv.env['GEMINI_API_KEY'] ?? '';

  static String get geminiApiUrl =>
      dotenv.env['GEMINI_API_URL'] ??
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent';

  // Firebase Android
  static String get firebaseAndroidApiKey =>
      dotenv.env['FIREBASE_ANDROID_API_KEY'] ?? '';

  static String get firebaseAndroidAppId =>
      dotenv.env['FIREBASE_ANDROID_APP_ID'] ?? '';

  // Firebase iOS
  static String get firebaseIosApiKey =>
      dotenv.env['FIREBASE_IOS_API_KEY'] ?? '';

  static String get firebaseIosAppId =>
      dotenv.env['FIREBASE_IOS_APP_ID'] ?? '';

  // Firebase Common
  static String get firebaseMessagingSenderId =>
      dotenv.env['FIREBASE_MESSAGING_SENDER_ID'] ?? '';

  static String get firebaseProjectId =>
      dotenv.env['FIREBASE_PROJECT_ID'] ?? '';

  static String get firebaseStorageBucket =>
      dotenv.env['FIREBASE_STORAGE_BUCKET'] ?? '';

  static String get firebaseIosBundleId =>
      dotenv.env['FIREBASE_IOS_BUNDLE_ID'] ?? '';

  /// Valida que todas las variables críticas estén configuradas
  static bool validateConfig() {
    final requiredVars = [
      geminiApiKey,
      firebaseAndroidApiKey,
      firebaseIosApiKey,
      firebaseProjectId,
    ];

    return requiredVars.every((v) => v.isNotEmpty);
  }

  /// Retorna lista de variables faltantes
  static List<String> getMissingVars() {
    final vars = <String, String>{
      'GEMINI_API_KEY': geminiApiKey,
      'FIREBASE_ANDROID_API_KEY': firebaseAndroidApiKey,
      'FIREBASE_IOS_API_KEY': firebaseIosApiKey,
      'FIREBASE_PROJECT_ID': firebaseProjectId,
    };

    return vars.entries
        .where((e) => e.value.isEmpty)
        .map((e) => e.key)
        .toList();
  }
}
