import 'package:flutter/material.dart';
import 'package:wellness_app/l10n/app_localizations.dart';
import '../../../config/theme.dart';
import '../../../utils/responsive.dart';
import '../molecules/slider_field.dart';
import '../molecules/chip_selector.dart';

class HealthStepContent extends StatelessWidget {
  final double sleepHours;
  final int exerciseMinutes;
  final List<String> meals;
  final ValueChanged<double> onSleepChanged;
  final ValueChanged<int> onExerciseChanged;
  final ValueChanged<String> onMealToggled;
  
  List<String> _getMealOptions(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return [l10n.healthy, l10n.processed, l10n.sweets];
  }
  
  const HealthStepContent({
    super.key,
    required this.sleepHours,
    required this.exerciseMinutes,
    required this.meals,
    required this.onSleepChanged,
    required this.onExerciseChanged,
    required this.onMealToggled,
  });

  @override
  Widget build(BuildContext context) {
    final padding = context.getResponsivePadding();
    
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.of(context)!.howDidYouTakeCareOfYourBodyToday,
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
            label: AppLocalizations.of(context)!.sleepHoursLabel(sleepHours.toStringAsFixed(1)),
            value: sleepHours,
            min: 0,
            max: 12,
            divisions: 24,
            activeColor: AppTheme.healthColor,
            onChanged: onSleepChanged,
            formatValue: (val) => '${val.toStringAsFixed(1)}h',
          ),
          
          SizedBox(height: padding),
          
          SliderField(
            label: AppLocalizations.of(context)!.exerciseMinutes(exerciseMinutes),
            value: exerciseMinutes.toDouble(),
            min: 0,
            max: 180,
            divisions: 36,
            activeColor: AppTheme.healthColor,
            onChanged: (val) => onExerciseChanged(val.round()),
            formatValue: (val) => '${val.round()} min',
          ),
          
          SizedBox(height: padding),
          
          ChipSelector(
            title: AppLocalizations.of(context)!.nutrition,
            options: _getMealOptions(context),
            selectedOptions: meals,
            selectedColor: AppTheme.healthColor,
            onSelectionChanged: onMealToggled,
          ),
        ],
      ),
    );
  }
}
