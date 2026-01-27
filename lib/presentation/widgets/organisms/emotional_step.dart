import 'package:flutter/material.dart';
import 'package:wellness_app/l10n/app_localizations.dart';
import '../organisms/emotional_step_content.dart';

class EmotionalStepBuilder {
  static Step build({
    required BuildContext context,
    required int currentStep,
    required double moodLevel,
    required List<String> selectedEmotions,
    required TextEditingController notesController,
    required ValueChanged<double> onMoodChanged,
    required ValueChanged<String> onEmotionToggled,
  }) {
    return Step(
      title: Text(AppLocalizations.of(context)!.emotionalState),
      isActive: currentStep >= 0,
      content: EmotionalStepContent(
        moodLevel: moodLevel,
        selectedEmotions: selectedEmotions,
        notesController: notesController,
        onMoodChanged: onMoodChanged,
        onEmotionToggled: onEmotionToggled,
      ),
    );
  }
}
