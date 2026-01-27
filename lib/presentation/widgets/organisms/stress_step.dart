import 'package:flutter/material.dart';
import 'package:wellness_app/l10n/app_localizations.dart';
import '../organisms/stress_step_content.dart';

class StressStepBuilder {
  static Step build({
    required BuildContext context,
    required int currentStep,
    required double stressLevel,
    required List<String> stressTriggers,
    required ValueChanged<double> onStressChanged,
    required ValueChanged<String> onTriggerToggled,
  }) {
    return Step(
      title: Text(AppLocalizations.of(context)!.stress),
      isActive: currentStep >= 3,
      content: StressStepContent(
        stressLevel: stressLevel,
        stressTriggers: stressTriggers,
        onStressChanged: onStressChanged,
        onTriggerToggled: onTriggerToggled,
      ),
    );
  }
}
