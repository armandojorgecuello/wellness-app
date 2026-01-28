import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wellness_app/l10n/app_localizations.dart';
import 'package:confetti/confetti.dart';

import '../../../config/theme.dart';
import '../../../domain/entities/emotion_entry_entity.dart';
import '../../../domain/entities/finance_entry_entity.dart';
import '../../../domain/entities/health_entry_entity.dart';
import '../../../domain/entities/stress_entry_entity.dart';
import '../../../utils/responsive.dart';
import '../../../utils/haptic_feedback_helper.dart';
import '../../providers/auth_provider.dart';
import '../../providers/data_provider.dart';
import '../molecules/suggested_routines_card.dart';
import '../organisms/check_in_stepper.dart';

class CheckInScaffold extends ConsumerStatefulWidget {
  const CheckInScaffold({super.key});

  @override
  ConsumerState<CheckInScaffold> createState() => _CheckInScaffoldState();
}

class _CheckInScaffoldState extends ConsumerState<CheckInScaffold> {
  int _currentStep = 0;
  late ConfettiController _confettiController;

  double _moodLevel = 5;
  final List<String> _selectedEmotions = [];
  final _emotionalNotesController = TextEditingController();

  double _sleepHours = 7;
  int _exerciseMinutes = 0;
  final List<String> _meals = [];

  final List<TransactionEntity> _transactions = [];
  bool _hadFinancialWorry = false;

  double _stressLevel = 5;
  final List<String> _stressTriggers = [];

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 3));
  }

  @override
  void dispose() {
    _emotionalNotesController.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  void _onStepContinue() {
    HapticFeedbackHelper.selectionClick();
    if (_currentStep < 3) {
      setState(() => _currentStep++);
    } else {
      HapticFeedbackHelper.mediumImpact();
      _saveCheckIn();
    }
  }

  void _onStepCancel() {
    HapticFeedbackHelper.lightImpact();
    if (_currentStep > 0) {
      setState(() => _currentStep--);
    }
  }

  Future<void> _saveCheckIn() async {
    final authState = ref.read(authNotifierProvider);
    final dataNotifier = ref.read(dataNotifierProvider.notifier);

    final authData = authState.valueOrNull;
    if (authData?.user == null) return;

    final today = DateTime.now();

    final emotionEntry = EmotionEntryEntity(
      date: today,
      moodLevel: _moodLevel,
      emotions: _selectedEmotions,
      notes: _emotionalNotesController.text,
    );

    final healthEntry = HealthEntryEntity(
      date: today,
      sleepHours: _sleepHours,
      exerciseMinutes: _exerciseMinutes,
      meals: _meals,
    );

    final financeEntry = FinanceEntryEntity(
      date: today,
      transactions: _transactions,
      hadWorry: _hadFinancialWorry,
    );

    final stressEntry = StressEntryEntity(
      date: today,
      level: _stressLevel,
      triggers: _stressTriggers,
    );

    final success = await dataNotifier.saveCheckIn(
      userId: authData!.user!.uid,
      emotionEntry: emotionEntry,
      healthEntry: healthEntry,
      financeEntry: financeEntry,
      stressEntry: stressEntry,
    );

    if (success && mounted) {
      // Disparar confetti
      _confettiController.play();
      
      // Guardar el contexto de la página anterior (home) antes de hacer pop
      final homeContext = Navigator.of(context, rootNavigator: false).context;

      // Cerrar la página primero
      Navigator.of(context).pop();

      // Mostrar diálogo de confirmación después de un pequeño delay
      Future.delayed(const Duration(milliseconds: 300), () {
        // Usar el contexto guardado de la página home
        if (homeContext.mounted) {
          _showCheckInSuccessDialog(homeContext);
        }
      });
    } else if (mounted) {
      _showErrorDialog(
        context,
        title: AppLocalizations.of(context)!.error,
        message: AppLocalizations.of(context)!.errorSavingCheckIn,
        onRetry: () => _saveCheckIn(),
      );
    }
  }

  void _showCheckInSuccessDialog(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Row(
          children: [
            const Icon(
              Icons.check_circle,
              color: AppTheme.accentColor,
              size: 32,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                l10n.checkInSavedSuccessfully,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Text(
              l10n.checkInSavedSuccessfully,
              style: const TextStyle(fontSize: 16),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                _showSuggestedRoutines(context);
              },
              icon: const Icon(Icons.fitness_center),
              label: Text(l10n.viewAllRoutines),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.cancel),
          ),
        ],
      ),
    );
  }

  void _showSuggestedRoutines(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context)!.suggestedRoutines),
        content: SizedBox(
          width: double.maxFinite,
          child: SuggestedRoutinesCard(
            stressLevel: _stressLevel,
            moodLevel: _moodLevel,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(AppLocalizations.of(context)!.continueButton),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.pushNamed(context, '/routines');
            },
            child: Text(AppLocalizations.of(context)!.viewAllRoutines),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final progress = ((_currentStep + 1) / 4) * 100;
    
    return Stack(
      children: [
        Scaffold(
          appBar: AppBar(
            title: Row(
              children: [
                Expanded(
                  child: Text(AppLocalizations.of(context)!.dailyCheckIn),
                ),
                const SizedBox(width: 16),
                _buildProgressIndicator(progress),
              ],
            ),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          body: SafeArea(
            child: ResponsiveContainer(
              child: Theme(
                data: Theme.of(context),
                child: SingleChildScrollView(
                  padding: EdgeInsets.only(
                    bottom: MediaQuery.of(context).padding.bottom + 120,
                  ),
                  child: CheckInStepper(
                    currentStep: _currentStep,
                    moodLevel: _moodLevel,
                    selectedEmotions: _selectedEmotions,
                    notesController: _emotionalNotesController,
                    sleepHours: _sleepHours,
                    exerciseMinutes: _exerciseMinutes,
                    meals: _meals,
                    transactions: _transactions,
                    hadFinancialWorry: _hadFinancialWorry,
                    stressLevel: _stressLevel,
                    stressTriggers: _stressTriggers,
                    onMoodChanged: (val) => setState(() => _moodLevel = val),
                    onEmotionToggled: (emotion) {
                      setState(() {
                        if (_selectedEmotions.contains(emotion)) {
                          _selectedEmotions.remove(emotion);
                        } else {
                          _selectedEmotions.add(emotion);
                        }
                      });
                    },
                    onSleepChanged: (val) => setState(() => _sleepHours = val),
                    onExerciseChanged: (val) =>
                        setState(() => _exerciseMinutes = val),
                    onMealToggled: (meal) {
                      setState(() {
                        if (_meals.contains(meal)) {
                          _meals.remove(meal);
                        } else {
                          _meals.add(meal);
                        }
                      });
                    },
                    onWorryChanged: (val) =>
                        setState(() => _hadFinancialWorry = val),
                    onTransactionAdded: (transaction) {
                      setState(() => _transactions.add(transaction));
                    },
                    onStressChanged: (val) => setState(() => _stressLevel = val),
                    onTriggerToggled: (trigger) {
                      setState(() {
                        if (_stressTriggers.contains(trigger)) {
                          _stressTriggers.remove(trigger);
                        } else {
                          _stressTriggers.add(trigger);
                        }
                      });
                    },
                    onStepContinue: _onStepContinue,
                    onStepCancel: _onStepCancel,
                  ),
                ),
              ),
            ),
          ),
        ),
        // Confetti overlay
        Align(
          alignment: Alignment.topCenter,
          child: ConfettiWidget(
            confettiController: _confettiController,
            blastDirection: 3.14 / 2, // Hacia abajo
            maxBlastForce: 5,
            minBlastForce: 2,
            emissionFrequency: 0.05,
            numberOfParticles: 20,
            gravity: 0.1,
            shouldLoop: false,
            colors: const [
              Colors.green,
              Colors.blue,
              Colors.pink,
              Colors.orange,
              Colors.purple,
              Colors.yellow,
            ],
          ),
        ),
      ],
    );
  }

  void _showErrorDialog(
    BuildContext context, {
    required String title,
    required String message,
    VoidCallback? onRetry,
  }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Row(
          children: [
            const Icon(
              Icons.error_outline,
              color: Colors.red,
              size: 28,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message,
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.red.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, color: Colors.red, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Por favor, verifica tu conexión e intenta nuevamente.',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.red.shade700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(AppLocalizations.of(context)!.cancel),
          ),
          if (onRetry != null)
            ElevatedButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                onRetry();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: Colors.white,
              ),
              child: const Text('Reintentar'),
            ),
        ],
      ),
    );
  }

  Widget _buildProgressIndicator(double progress) {
    return SizedBox(
      width: 48,
      height: 48,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 48,
            height: 48,
            child: CircularProgressIndicator(
              value: progress / 100,
              strokeWidth: 4,
              backgroundColor: AppTheme.textSecondary.withValues(alpha: 0.2),
              valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primaryColor),
            ),
          ),
          Text(
            '${progress.toInt()}%',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppTheme.primaryColor,
            ),
          ),
        ],
      ),
    );
  }
}
