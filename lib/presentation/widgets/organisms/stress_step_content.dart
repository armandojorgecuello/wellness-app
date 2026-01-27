import 'package:flutter/material.dart';
import 'package:wellness_app/l10n/app_localizations.dart';
import '../../../config/theme.dart';
import '../../../utils/responsive.dart';
import '../molecules/slider_field.dart';
import '../molecules/chip_selector.dart';

class StressStepContent extends StatelessWidget {
  final double stressLevel;
  final List<String> stressTriggers;
  final ValueChanged<double> onStressChanged;
  final ValueChanged<String> onTriggerToggled;
  
  List<String> _getStressors(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return [
      l10n.work, l10n.family, l10n.money, l10n.health,
      l10n.relationships, l10n.time, l10n.future, l10n.other
    ];
  }
  
  const StressStepContent({
    super.key,
    required this.stressLevel,
    required this.stressTriggers,
    required this.onStressChanged,
    required this.onTriggerToggled,
  });

  @override
  Widget build(BuildContext context) {
    final padding = context.getResponsivePadding();
    
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.of(context)!.howDidYouHandleStressToday,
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
            label: AppLocalizations.of(context)!.stressLevelLabel(stressLevel.round()),
            value: stressLevel,
            min: 1,
            max: 10,
            divisions: 9,
            activeColor: AppTheme.stressColor,
            onChanged: onStressChanged,
            formatValue: (val) => val.round().toString(),
            getEmoji: (level) {
              if (level <= 2) return '😌';
              if (level <= 4) return '😊';
              if (level <= 6) return '😐';
              if (level <= 8) return '😰';
              return '😱';
            },
          ),
          
          SizedBox(height: padding),
          
          ChipSelector(
            title: AppLocalizations.of(context)!.stressFactors,
            options: _getStressors(context),
            selectedOptions: stressTriggers,
            selectedColor: AppTheme.stressColor,
            onSelectionChanged: onTriggerToggled,
          ),
        ],
      ),
    );
  }
}
