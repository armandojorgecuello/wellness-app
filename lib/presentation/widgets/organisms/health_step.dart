import 'package:flutter/material.dart';
import 'package:wellness_app/l10n/app_localizations.dart';
import '../organisms/health_step_content.dart';

class HealthStepBuilder {
  static Step build({
    required BuildContext context,
    required int currentStep,
    required double sleepHours,
    required int exerciseMinutes,
    required List<String> meals,
    required ValueChanged<double> onSleepChanged,
    required ValueChanged<int> onExerciseChanged,
    required ValueChanged<String> onMealToggled,
  }) {
    return Step(
      title: Text(AppLocalizations.of(context)!.health),
      isActive: currentStep >= 1,
      content: HealthStepContent(
        sleepHours: sleepHours,
        exerciseMinutes: exerciseMinutes,
        meals: meals,
        onSleepChanged: onSleepChanged,
        onExerciseChanged: onExerciseChanged,
        onMealToggled: onMealToggled,
      ),
    );
  }
}
