import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wellness_app/l10n/app_localizations.dart';
import '../../../config/constants.dart';
import '../../../models/routine.dart';
import '../../../models/exercise.dart';
import '../../../services/tts_service.dart';
import '../../providers/routines_provider.dart';
import '../molecules/exercise_step_widget.dart';

class ExercisePlayerScaffold extends ConsumerStatefulWidget {
  final Routine routine;

  const ExercisePlayerScaffold({
    super.key,
    required this.routine,
  });

  @override
  ConsumerState<ExercisePlayerScaffold> createState() => _ExercisePlayerScaffoldState();
}

class _ExercisePlayerScaffoldState extends ConsumerState<ExercisePlayerScaffold> {
  int _currentExerciseIndex = 0;
  int _remainingSeconds = 0;
  Timer? _timer;
  bool _isPaused = false;
  bool _isCompleted = false;
  DateTime? _startTime;
  int _totalDurationSeconds = 0;
  late TtsService _ttsService;
  bool _ttsEnabled = true;
  String? _currentBreathingPhase; // Para rastrear la fase actual de respiración

  @override
  void initState() {
    super.initState();
    _ttsService = TtsService();
    _initializeTts();
    _startTime = DateTime.now();
    // Configurar idioma después del primer frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final locale = Localizations.localeOf(context);
      final languageCode = locale.languageCode == 'es' ? 'es-ES' : 'en-US';
      _ttsService.setLanguage(languageCode);
      _startExercise();
    });
  }

  Future<void> _initializeTts() async {
    await _ttsService.initialize();
    // El idioma se configurará cuando tengamos acceso al contexto
  }

  @override
  void dispose() {
    _timer?.cancel();
    _ttsService.dispose();
    super.dispose();
  }

  // Obtener la fase actual de respiración
  String? _getCurrentBreathingPhase(Exercise exercise) {
    if (exercise.type != ExerciseType.breathing) return null;
    
    final breathingIn = exercise.breathingInSeconds ?? 4;
    final breathingOut = exercise.breathingOutSeconds ?? 4;
    final hold = exercise.holdSeconds ?? 0;
    final holdAfterExhale = exercise.config?['hold_after_exhale'] as int? ?? 0;
    
    final totalCycle = breathingIn + hold + breathingOut + holdAfterExhale;
    final elapsed = exercise.durationSeconds - _remainingSeconds;
    final cyclePosition = elapsed % totalCycle;
    
    if (cyclePosition < breathingIn) {
      return 'inhale';
    } else if (cyclePosition < breathingIn + hold) {
      return 'hold';
    } else if (cyclePosition < breathingIn + hold + breathingOut) {
      return 'exhale';
    } else {
      return 'hold_after_exhale';
    }
  }

  // Obtener el texto a leer según la fase de respiración
  String _getBreathingActionText(String phase, AppLocalizations localizations) {
    final locale = Localizations.localeOf(context);
    final isSpanish = locale.languageCode == 'es';
    
    switch (phase) {
      case 'inhale':
        return isSpanish ? 'Inhala' : 'Breathe in';
      case 'exhale':
        return isSpanish ? 'Exhala' : 'Breathe out';
      case 'hold':
      case 'hold_after_exhale':
        return isSpanish ? 'Mantén' : 'Hold';
      default:
        return '';
    }
  }

  // Leer solo el título del ejercicio al inicio
  Future<void> _speakExerciseTitle() async {
    if (!_ttsEnabled) return;
    
    final exercise = widget.routine.exercises[_currentExerciseIndex];
    await _ttsService.speak(exercise.title);
  }

  // Leer solo la acción actual de respiración
  Future<void> _speakBreathingAction() async {
    if (!_ttsEnabled) return;
    
    final exercise = widget.routine.exercises[_currentExerciseIndex];
    if (exercise.type != ExerciseType.breathing) return;
    
    final phase = _getCurrentBreathingPhase(exercise);
    if (phase == null || phase == _currentBreathingPhase) return;
    
    // Actualizar la fase actual (no necesita setState porque no afecta la UI)
    _currentBreathingPhase = phase;
    
    final localizations = AppLocalizations.of(context)!;
    final actionText = _getBreathingActionText(phase, localizations);
    
    if (actionText.isNotEmpty) {
      await _ttsService.speak(actionText);
    }
  }

  void _startExercise() {
    final exercise = widget.routine.exercises[_currentExerciseIndex];
    setState(() {
      _remainingSeconds = exercise.durationSeconds;
      _isPaused = false;
      _currentBreathingPhase = null; // Resetear la fase al cambiar de ejercicio
    });
    _startTimer();
    // Solo leer el título al inicio, no toda la pantalla
    _speakExerciseTitle();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!_isPaused) {
        setState(() {
          if (_remainingSeconds > 0) {
            _remainingSeconds--;
            _totalDurationSeconds++;
          } else {
            _nextExercise();
          }
        });
        
        // Para ejercicios de respiración, leer la acción cuando cambia la fase
        // Esto se hace fuera de setState porque es async y actualiza su propio estado
        final exercise = widget.routine.exercises[_currentExerciseIndex];
        if (exercise.type == ExerciseType.breathing) {
          _speakBreathingAction();
        }
      }
    });
  }

  void _nextExercise() {
    if (_currentExerciseIndex < widget.routine.exercises.length - 1) {
      setState(() {
        _currentExerciseIndex++;
      });
      _startExercise();
    } else {
      _completeRoutine();
    }
  }

  void _previousExercise() {
    if (_currentExerciseIndex > 0) {
      setState(() {
        _currentExerciseIndex--;
      });
      _startExercise();
    }
  }

  void _togglePause() {
    setState(() {
      _isPaused = !_isPaused;
    });
    if (!_isPaused) {
      _startTimer();
    } else {
      _ttsService.stop();
    }
  }

  void _toggleTts() {
    setState(() {
      _ttsEnabled = !_ttsEnabled;
    });
    _ttsService.setEnabled(_ttsEnabled);
    if (!_ttsEnabled) {
      _ttsService.stop();
    } else {
      // Solo leer el título cuando se reactiva el TTS
      _speakExerciseTitle();
    }
  }

  Future<void> _completeRoutine() async {
    _timer?.cancel();
    await _ttsService.stop();
    setState(() {
      _isCompleted = true;
    });

    final success = await ref.read(routineCompletionsNotifierProvider.notifier).completeRoutine(
          widget.routine.id ?? widget.routine.title,
          widget.routine.title,
          _totalDurationSeconds,
          metadata: {
            'started_at': _startTime?.toIso8601String(),
            'completed_at': DateTime.now().toIso8601String(),
          },
        );

    if (mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          title: Text(AppLocalizations.of(context)!.routineCompleted),
          content: Text(success
              ? AppLocalizations.of(context)!.routineCompletedSuccessfully
              : AppLocalizations.of(context)!.errorSavingRoutine),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close dialog
                Navigator.of(context).pop(); // Go back
              },
              child: Text(AppLocalizations.of(context)!.continueButton),
            ),
          ],
        ),
      );
    }
  }

  void _exitRoutine() {
    _timer?.cancel();
    _ttsService.stop();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context)!.exitRoutine),
        content: Text(AppLocalizations.of(context)!.exitRoutineConfirmation),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(AppLocalizations.of(context)!.cancel),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pop();
            },
            child: Text(AppLocalizations.of(context)!.exit),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final exercise = widget.routine.exercises[_currentExerciseIndex];
    final progress = (_currentExerciseIndex + 1) / widget.routine.exercises.length;

    if (_isCompleted) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.check_circle,
                size: 80,
                color: Theme.of(context).primaryColor,
              ),
              const SizedBox(height: AppConstants.paddingL),
              Text(
                localizations.routineCompleted,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.routine.title),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: _exitRoutine,
        ),
        actions: [
          IconButton(
            icon: Icon(_ttsEnabled ? Icons.volume_up : Icons.volume_off),
            onPressed: _toggleTts,
            tooltip: _ttsEnabled 
                ? AppLocalizations.of(context)!.disableVoiceInstructions
                : AppLocalizations.of(context)!.enableVoiceInstructions,
          ),
          IconButton(
            icon: Icon(_isPaused ? Icons.play_arrow : Icons.pause),
            onPressed: _togglePause,
          ),
        ],
      ),
      body: Column(
        children: [
          // Progress bar
          LinearProgressIndicator(
            value: progress,
            backgroundColor: Theme.of(context).dividerColor,
            minHeight: 4,
          ),
          
          // Exercise content
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(AppConstants.paddingL),
              child: ExerciseStepWidget(
                exercise: exercise,
                remainingSeconds: _remainingSeconds,
                isPaused: _isPaused,
              ),
            ),
          ),
          
          // Controls
          Container(
            padding: const EdgeInsets.all(AppConstants.paddingM),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 4,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                if (_currentExerciseIndex > 0)
                  IconButton(
                    icon: const Icon(Icons.skip_previous),
                    onPressed: _previousExercise,
                    tooltip: localizations.previous,
                  )
                else
                  const SizedBox(width: 48),
                
                Text(
                  '${_currentExerciseIndex + 1} / ${widget.routine.exercises.length}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                
                if (_currentExerciseIndex < widget.routine.exercises.length - 1)
                  IconButton(
                    icon: const Icon(Icons.skip_next),
                    onPressed: _nextExercise,
                    tooltip: localizations.next,
                  )
                else
                  IconButton(
                    icon: const Icon(Icons.check),
                    onPressed: _completeRoutine,
                    tooltip: localizations.finish,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
