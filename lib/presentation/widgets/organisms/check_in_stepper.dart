import 'package:flutter/material.dart';
import '../../../domain/entities/finance_entry_entity.dart';
import '../molecules/stepper_controls.dart';
import '../organisms/emotional_step.dart';
import '../organisms/health_step.dart';
import '../organisms/finance_step.dart';
import '../organisms/stress_step.dart';

class CheckInStepper extends StatelessWidget {
  final int currentStep;
  final double moodLevel;
  final List<String> selectedEmotions;
  final TextEditingController notesController;
  final double sleepHours;
  final int exerciseMinutes;
  final List<String> meals;
  final List<TransactionEntity> transactions;
  final bool hadFinancialWorry;
  final double stressLevel;
  final List<String> stressTriggers;
  final ValueChanged<double> onMoodChanged;
  final ValueChanged<String> onEmotionToggled;
  final ValueChanged<double> onSleepChanged;
  final ValueChanged<int> onExerciseChanged;
  final ValueChanged<String> onMealToggled;
  final ValueChanged<bool> onWorryChanged;
  final Function(TransactionEntity) onTransactionAdded;
  final ValueChanged<double> onStressChanged;
  final ValueChanged<String> onTriggerToggled;
  final VoidCallback? onStepContinue;
  final VoidCallback? onStepCancel;
  
  const CheckInStepper({
    super.key,
    required this.currentStep,
    required this.moodLevel,
    required this.selectedEmotions,
    required this.notesController,
    required this.sleepHours,
    required this.exerciseMinutes,
    required this.meals,
    required this.transactions,
    required this.hadFinancialWorry,
    required this.stressLevel,
    required this.stressTriggers,
    required this.onMoodChanged,
    required this.onEmotionToggled,
    required this.onSleepChanged,
    required this.onExerciseChanged,
    required this.onMealToggled,
    required this.onWorryChanged,
    required this.onTransactionAdded,
    required this.onStressChanged,
    required this.onTriggerToggled,
    this.onStepContinue,
    this.onStepCancel,
  });

  @override
  Widget build(BuildContext context) {
    return Stepper(
      currentStep: currentStep,
      onStepContinue: onStepContinue,
      onStepCancel: onStepCancel,
      physics: const NeverScrollableScrollPhysics(),
      controlsBuilder: (context, details) {
        return StepperControls(
          currentStep: currentStep,
          totalSteps: 4,
          onContinue: details.onStepContinue,
          onCancel: details.onStepCancel,
        );
      },
      steps: [
        EmotionalStepBuilder.build(
          context: context,
          currentStep: currentStep,
          moodLevel: moodLevel,
          selectedEmotions: selectedEmotions,
          notesController: notesController,
          onMoodChanged: onMoodChanged,
          onEmotionToggled: onEmotionToggled,
        ),
        HealthStepBuilder.build(
          context: context,
          currentStep: currentStep,
          sleepHours: sleepHours,
          exerciseMinutes: exerciseMinutes,
          meals: meals,
          onSleepChanged: onSleepChanged,
          onExerciseChanged: onExerciseChanged,
          onMealToggled: onMealToggled,
        ),
        FinanceStepBuilder.build(
          context: context,
          currentStep: currentStep,
          hadFinancialWorry: hadFinancialWorry,
          transactions: transactions,
          availableEmotions: selectedEmotions,
          onWorryChanged: onWorryChanged,
          onTransactionAdded: onTransactionAdded,
        ),
        StressStepBuilder.build(
          context: context,
          currentStep: currentStep,
          stressLevel: stressLevel,
          stressTriggers: stressTriggers,
          onStressChanged: onStressChanged,
          onTriggerToggled: onTriggerToggled,
        ),
      ],
    );
  }
}
