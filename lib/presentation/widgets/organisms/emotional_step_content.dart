import 'package:flutter/material.dart';
import 'package:wellness_app/l10n/app_localizations.dart';
import '../../../config/theme.dart';
import '../../../config/constants.dart';
import '../../../utils/responsive.dart';
import '../molecules/slider_field.dart';
import '../molecules/chip_selector.dart';

class EmotionalStepContent extends StatelessWidget {
  final double moodLevel;
  final List<String> selectedEmotions;
  final TextEditingController notesController;
  final ValueChanged<double> onMoodChanged;
  final ValueChanged<String> onEmotionToggled;
  
  List<String> _getEmotions(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return [
      l10n.joy, l10n.sadness, l10n.anxiety, l10n.anger,
      l10n.calm, l10n.tired, l10n.gratitude, l10n.frustration
    ];
  }
  
  const EmotionalStepContent({
    super.key,
    required this.moodLevel,
    required this.selectedEmotions,
    required this.notesController,
    required this.onMoodChanged,
    required this.onEmotionToggled,
  });

  @override
  Widget build(BuildContext context) {
    final padding = context.getResponsivePadding();
    
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.of(context)!.howDoYouFeelToday,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w600,
              fontSize: context.getResponsiveFontSize(
                mobile: 16,
                tablet: 18,
                desktop: 20,
              ),
            ),
          ),
          SizedBox(height: padding),
          
          SliderField(
            label: AppLocalizations.of(context)!.moodLevel(moodLevel.round()),
            value: moodLevel,
            min: 1,
            max: 10,
            divisions: 9,
            activeColor: AppTheme.emotionColor,
            onChanged: onMoodChanged,
            formatValue: (val) => val.round().toString(),
            getEmoji: (level) {
              if (level <= 2) return '😢';
              if (level <= 4) return '😕';
              if (level <= 6) return '😐';
              if (level <= 8) return '🙂';
              return '😄';
            },
          ),
          
          SizedBox(height: padding),
          
          ChipSelector(
            title: AppLocalizations.of(context)!.predominantEmotions,
            options: _getEmotions(context),
            selectedOptions: selectedEmotions,
            selectedColor: AppTheme.emotionColor,
            onSelectionChanged: onEmotionToggled,
          ),
          
          SizedBox(height: padding),
          
          TextField(
            controller: notesController,
            decoration: InputDecoration(
              labelText: AppLocalizations.of(context)!.additionalNotes,
              hintText: AppLocalizations.of(context)!.additionalNotesHint,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppConstants.radiusM),
              ),
            ),
            maxLines: 3,
          ),
        ],
      ),
    );
  }
}
