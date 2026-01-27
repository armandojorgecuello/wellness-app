import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wellness_app/l10n/app_localizations.dart';
import '../../../utils/responsive.dart';
import '../../providers/stats_provider.dart';
import '../molecules/stat_card.dart';
import '../molecules/section_title.dart';
import '../../../config/theme.dart';
import '../../../utils/formatters.dart';

class ProfileStatsSection extends ConsumerWidget {
  final String userId;
  
  const ProfileStatsSection({
    super.key,
    required this.userId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final averageMood = ref.watch(averageMoodProvider(userId));
    final averageSleep = ref.watch(averageSleepProvider(userId));
    final averageStress = ref.watch(averageStressProvider(userId));
    final totalSpent = ref.watch(totalSpentThisMonthProvider(userId));
    final padding = context.getResponsivePadding();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(title: AppLocalizations.of(context)!.generalSummary),
        SizedBox(height: padding),
        ResponsiveGrid(
          mobileColumns: 2,
          tabletColumns: 2,
          desktopColumns: 4,
          largeDesktopColumns: 4,
          spacing: padding,
          runSpacing: padding,
          children: [
            StatCard(
              title: AppLocalizations.of(context)!.averageMood,
              value: '${averageMood.toStringAsFixed(1)}/10',
              icon: Icons.mood,
              color: AppTheme.emotionColor,
              subtitle: AppLocalizations.of(context)!.last30Days,
            ),
            StatCard(
              title: AppLocalizations.of(context)!.sleepHours,
              value: '${averageSleep.toStringAsFixed(1)}h',
              icon: Icons.bedtime,
              color: AppTheme.healthColor,
              subtitle: AppLocalizations.of(context)!.average,
            ),
            StatCard(
              title: AppLocalizations.of(context)!.stressLevelTitle,
              value: '${averageStress.toStringAsFixed(1)}/10',
              icon: Icons.psychology,
              color: AppTheme.stressColor,
              subtitle: AppLocalizations.of(context)!.thisMonth,
            ),
            StatCard(
              title: AppLocalizations.of(context)!.expenses,
              value: Formatters.formatCurrency(totalSpent),
              icon: Icons.account_balance_wallet,
              color: AppTheme.financeColor,
              subtitle: AppLocalizations.of(context)!.thisMonth,
            ),
          ],
        ),
      ],
    );
  }
}
