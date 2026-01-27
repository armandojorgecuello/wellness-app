import 'package:shared_preferences/shared_preferences.dart';
import '../domain/entities/emotion_entry_entity.dart';
import '../domain/entities/stress_entry_entity.dart';
import 'emergency_service.dart';
import 'auth_service.dart';
import 'error_handler.dart';

/// Servicio para detectar factores de riesgo y enviar alertas automáticas
class RiskDetectionService {
  final EmergencyService _emergencyService = EmergencyService();
  final AuthService _authService = AuthService();
  
  static const String _riskAlertsEnabledKey = 'risk_alerts_enabled';
  static const String _lastAlertTimestampKey = 'last_risk_alert_timestamp';
  
  // Umbrales de riesgo
  static const double _criticalStressLevel = 9.0; // Estrés crítico
  static const double _criticalMoodLevel = 2.0; // Ánimo crítico
  static const int _alertCooldownMinutes = 60; // No enviar más de una alerta por hora
  
  // Palabras clave de riesgo en notas
  static const List<String> _riskKeywords = [
    'suicidio',
    'suicid',
    'morir',
    'matar',
    'desesperado',
    'desesperación',
    'sin esperanza',
    'no puedo más',
    'no aguanto',
    'quiero desaparecer',
    'no vale la pena',
    'mejor sin mí',
    'acabar con todo',
    'no quiero vivir',
    'prefiero morir',
    'angustiado',
    'angustia extrema',
    'pánico',
    'ataque de pánico',
    'crisis',
    'crisis emocional',
    'pensamientos negativos',
    'pensamientos oscuros',
  ];

  /// Verificar si las alertas de riesgo están habilitadas
  Future<bool> areRiskAlertsEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_riskAlertsEnabledKey) ?? true; // Habilitado por defecto
  }

  /// Habilitar/deshabilitar alertas de riesgo
  Future<void> setRiskAlertsEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_riskAlertsEnabledKey, enabled);
  }

  /// Analizar check-in y detectar factores de riesgo
  /// Retorna true si se detectó un factor de riesgo y se envió una alerta
  Future<bool> analyzeAndAlertIfNeeded({
    required String userId,
    EmotionEntryEntity? emotionEntry,
    StressEntryEntity? stressEntry,
  }) async {
    try {
      // Verificar si las alertas están habilitadas
      if (!await areRiskAlertsEnabled()) {
        return false;
      }

      // Verificar cooldown (no enviar múltiples alertas en poco tiempo)
      if (await _isInCooldown()) {
        return false;
      }

      // Detectar factores de riesgo
      final riskFactors = _detectRiskFactors(
        emotionEntry: emotionEntry,
        stressEntry: stressEntry,
      );

      if (riskFactors.isEmpty) {
        return false;
      }

      // Obtener datos del usuario para el mensaje
      final userData = await _authService.getUserData(userId);
      if (userData == null) {
        return false;
      }

      // Construir mensaje de alerta
      final alertMessage = _buildAlertMessage(
        userName: userData.name,
        riskFactors: riskFactors,
        emotionEntry: emotionEntry,
        stressEntry: stressEntry,
      );

      // Enviar alerta al contacto de emergencia
      await _sendRiskAlert(userId, alertMessage);

      // Registrar timestamp de la alerta
      await _recordAlertTimestamp();

      return true;
    } catch (e, stackTrace) {
      ErrorHandler.logError('RiskDetectionService.analyzeAndAlertIfNeeded', e, stackTrace);
      return false;
    }
  }

  /// Detectar factores de riesgo en los datos del check-in
  List<String> _detectRiskFactors({
    EmotionEntryEntity? emotionEntry,
    StressEntryEntity? stressEntry,
  }) {
    final factors = <String>[];

    // Detectar estrés crítico
    if (stressEntry != null && stressEntry.level >= _criticalStressLevel) {
      factors.add('Estrés extremo (${stressEntry.level.toStringAsFixed(1)}/10)');
    }

    // Detectar ánimo crítico
    if (emotionEntry != null && emotionEntry.moodLevel <= _criticalMoodLevel) {
      factors.add('Ánimo muy bajo (${emotionEntry.moodLevel.toStringAsFixed(1)}/10)');
    }

    // Detectar palabras clave de riesgo en notas
    if (emotionEntry != null && emotionEntry.notes.isNotEmpty) {
      final notesLower = emotionEntry.notes.toLowerCase();
      for (final keyword in _riskKeywords) {
        if (notesLower.contains(keyword.toLowerCase())) {
          factors.add('Indicadores de riesgo en las notas');
          break; // Solo agregar una vez
        }
      }
    }

    // Detectar emociones de alto riesgo
    if (emotionEntry != null) {
      final highRiskEmotions = ['ansiedad', 'tristeza', 'desesperación', 'pánico', 'angustia'];
      final hasHighRiskEmotion = emotionEntry.emotions.any(
        (emotion) => highRiskEmotions.any(
          (risk) => emotion.toLowerCase().contains(risk.toLowerCase()),
        ),
      );
      
      if (hasHighRiskEmotion && emotionEntry.moodLevel <= 3.0) {
        factors.add('Emociones de alto riesgo detectadas');
      }
    }

    return factors;
  }

  /// Construir mensaje de alerta para el contacto de emergencia
  String _buildAlertMessage({
    required String userName,
    required List<String> riskFactors,
    EmotionEntryEntity? emotionEntry,
    StressEntryEntity? stressEntry,
  }) {
    final now = DateTime.now();
    final dateTime = '${now.day}/${now.month}/${now.year} ${now.hour}:${now.minute.toString().padLeft(2, '0')}';
    
    var message = '🚨 ALERTA DE RIESGO 🚨\n\n'
        '$userName está pasando por un momento difícil y necesita apoyo.\n\n'
        'Fecha y hora: $dateTime\n\n'
        'FACTORES DE RIESGO DETECTADOS:\n';
    
    for (final factor in riskFactors) {
      message += '• $factor\n';
    }
    
    message += '\n';
    
    // Agregar detalles del estado actual
    if (emotionEntry != null) {
      message += 'ESTADO EMOCIONAL:\n';
      message += '• Ánimo: ${emotionEntry.moodLevel.toStringAsFixed(1)}/10\n';
      if (emotionEntry.emotions.isNotEmpty) {
        message += '• Emociones: ${emotionEntry.emotions.join(", ")}\n';
      }
      if (emotionEntry.notes.isNotEmpty) {
        message += '• Notas: ${emotionEntry.notes.substring(0, emotionEntry.notes.length > 200 ? 200 : emotionEntry.notes.length)}${emotionEntry.notes.length > 200 ? "..." : ""}\n';
      }
      message += '\n';
    }
    
    if (stressEntry != null) {
      message += 'NIVEL DE ESTRÉS:\n';
      message += '• Nivel: ${stressEntry.level.toStringAsFixed(1)}/10\n';
      if (stressEntry.triggers.isNotEmpty) {
        message += '• Factores: ${stressEntry.triggers.join(", ")}\n';
      }
      message += '\n';
    }
    
    message += 'Por favor, contacta a $userName lo antes posible para brindarle apoyo.\n\n'
        'Si consideras que es una emergencia, llama a los servicios de emergencia.\n\n'
        'Este mensaje fue enviado automáticamente desde la app de bienestar de $userName.';
    
    return message;
  }

  /// Enviar alerta de riesgo al contacto de emergencia
  Future<void> _sendRiskAlert(String userId, String message) async {
    try {
      // Enviar SMS usando el EmergencyService (solo SMS, sin llamada)
      await _emergencyService.sendRiskAlertSMS(
        customMessage: message,
      );
    } catch (e, stackTrace) {
      ErrorHandler.logError('RiskDetectionService._sendRiskAlert', e, stackTrace);
      // No re-lanzar la excepción para que no afecte el flujo del check-in
      // El error se loguea pero no interrumpe el guardado del check-in
    }
  }

  /// Verificar si estamos en período de cooldown
  Future<bool> _isInCooldown() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final lastAlertTimestamp = prefs.getInt(_lastAlertTimestampKey);
      
      if (lastAlertTimestamp == null) {
        return false;
      }

      final lastAlertTime = DateTime.fromMillisecondsSinceEpoch(lastAlertTimestamp);
      final now = DateTime.now();
      final difference = now.difference(lastAlertTime);

      return difference.inMinutes < _alertCooldownMinutes;
    } catch (e) {
      return false;
    }
  }

  /// Registrar timestamp de la alerta
  Future<void> _recordAlertTimestamp() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(
        _lastAlertTimestampKey,
        DateTime.now().millisecondsSinceEpoch,
      );
    } catch (e) {
      // Ignorar errores al guardar timestamp
    }
  }
}
