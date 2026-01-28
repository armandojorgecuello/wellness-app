import 'env_config.dart';

class AppConstants {
  // Branding
  static const String appName = 'Wellness';
  static const String appSlogan = 'Equilibrio en cada paso';
  static const String appLogoPath = 'assets/icons/logo_wellness.svg';
  static const String appIconPath = 'assets/images/app_icon.png';

  // Espaciado
  static const double paddingXXS = 4.0;
  static const double paddingXS = 8.0;
  static const double paddingS = 12.0;
  static const double paddingM = 16.0;
  static const double paddingL = 24.0;
  static const double paddingXL = 32.0;
  static const double paddingXXL = 48.0;
  static const double paddingXXXL = 64.0;

  // Border Radius
  static const double radiusS = 8.0;
  static const double radiusM = 12.0;
  static const double radiusL = 16.0;
  static const double radiusXL = 24.0;

  // Dimensiones
  static const double buttonHeight = 56.0;
  static const double iconSize = 24.0;
  static const double iconSizeL = 32.0;

  // API Keys - Ahora se cargan desde variables de entorno
  static String get geminiApiKey => EnvConfig.geminiApiKey;
  static String get geminiApiUrl => EnvConfig.geminiApiUrl;

  // Límites
  static const int maxDailyCheckIns = 1;
  static const int dataHistoryDays = 90;
  static const int minPasswordLength = 6;

  // Mensajes - Ahora se obtienen desde localizaciones
  // static const String appName = 'Wellness App';
  // static const String appTagline = 'Tu bienestar integral en una app';
}

