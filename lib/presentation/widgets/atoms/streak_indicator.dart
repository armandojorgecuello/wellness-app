import 'package:flutter/material.dart';
import 'package:wellness_app/l10n/app_localizations.dart';
import '../../../config/theme.dart';
import '../../../config/constants.dart';

class StreakIndicator extends StatelessWidget {
  final int currentStreak;
  final int longestStreak;

  const StreakIndicator({
    super.key,
    required this.currentStreak,
    required this.longestStreak,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(AppConstants.paddingS),
      decoration: BoxDecoration(
        color: AppTheme.primaryColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.local_fire_department,
            color: AppTheme.primaryColor,
            size: 20,
          ),
          const SizedBox(width: AppConstants.paddingXS),
          Text(
            '${l10n.currentStreak}: $currentStreak ${l10n.days}',
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: AppTheme.primaryColor,
            ),
          ),
          if (longestStreak > currentStreak) ...[
            const SizedBox(width: AppConstants.paddingS),
            Container(
              width: 1,
              height: 16,
              color: AppTheme.textSecondary.withValues(alpha: 0.3),
            ),
            const SizedBox(width: AppConstants.paddingS),
            Text(
              '${l10n.longestStreak}: $longestStreak ${l10n.days}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
