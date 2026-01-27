import 'package:flutter_tts/flutter_tts.dart';
import 'dart:async';

class TtsService {
  final FlutterTts _flutterTts = FlutterTts();
  bool _isInitialized = false;
  bool _isEnabled = true;
  String _currentLanguage = 'es-ES';

  bool get isEnabled => _isEnabled;

  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      await _flutterTts.setLanguage(_currentLanguage);
      await _flutterTts.setSpeechRate(0.5); // Velocidad moderada
      await _flutterTts.setVolume(1.0);
      await _flutterTts.setPitch(1.0);
      _isInitialized = true;
    } catch (e) {
      // Si falla la inicialización, continuamos sin TTS
      _isInitialized = false;
    }
  }

  Future<void> setLanguage(String languageCode) async {
    _currentLanguage = languageCode;
    if (_isInitialized) {
      try {
        await _flutterTts.setLanguage(languageCode);
      } catch (e) {
        // Si el idioma no está disponible, continuamos con el anterior
      }
    }
  }

  Future<void> speak(String text) async {
    if (!_isEnabled || !_isInitialized || text.isEmpty) return;

    try {
      await _flutterTts.stop(); // Detener cualquier audio anterior
      await _flutterTts.speak(text);
    } catch (e) {
      // Si falla, simplemente no reproducimos el audio
    }
  }

  Future<void> stop() async {
    if (!_isInitialized) return;
    try {
      await _flutterTts.stop();
    } catch (e) {
      // Ignorar errores al detener
    }
  }

  void setEnabled(bool enabled) {
    _isEnabled = enabled;
    if (!enabled) {
      stop();
    }
  }

  Future<void> setSpeechRate(double rate) async {
    if (!_isInitialized) return;
    try {
      await _flutterTts.setSpeechRate(rate.clamp(0.0, 1.0));
    } catch (e) {
      // Ignorar errores
    }
  }

  Future<void> dispose() async {
    await stop();
  }
}
