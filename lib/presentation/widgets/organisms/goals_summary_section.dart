import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wellness_app/l10n/app_localizations.dart';
import '../../../config/theme.dart';
import '../../../config/constants.dart';
import '../../providers/goals_provider.dart';
import '../molecules/section_title.dart';

class GoalsSummarySection extends ConsumerWidget {
  final String userId;
  final VoidCallback onViewAllPressed;
  final bool showTitle;

  const GoalsSummarySection({
    super.key,
    required this.userId,
    required this.onViewAllPressed,
    this.showTitle = true,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final goalsAsync = ref.watch(goalsNotifierProvider);
    final habitsAsync = ref.watch(habitsNotifierProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showTitle) ...[
          SectionTitle(
            title: l10n.goals,
            actionLabel: l10n.viewAll,
            onActionPressed: onViewAllPressed,
          ),
          const SizedBox(height: AppConstants.paddingM),
        ],
        goalsAsync.when(
          data: (goals) => habitsAsync.when(
            data: (habits) {
              final activeGoals = goals.length;
              final activeHabits = habits.length;
              final totalStreak = goals.fold<int>(0, (sum, g) => sum + g.currentStreak) +
                                 habits.fold<int>(0, (sum, h) => sum + h.currentStreak);
              final completedToday = habits.where((h) {
                if (h.lastCompletedDate == null) return false;
                final today = DateTime.now();
                final lastCompleted = h.lastCompletedDate!;
                return today.year == lastCompleted.year &&
                       today.month == lastCompleted.month &&
                       today.day == lastCompleted.day;
              }).length;

              return Card(
                child: InkWell(
                  onTap: onViewAllPressed,
                  borderRadius: BorderRadius.circular(16),
                  child: Padding(
                    padding: const EdgeInsets.all(AppConstants.paddingL),
                    child: Row(
                      children: [
                        Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            gradient: AppTheme.primaryGradient,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Icon(
                            Icons.track_changes,
                            color: Colors.white,
                            size: 32,
                          ),
                        ),
                        const SizedBox(width: AppConstants.paddingL),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '$activeGoals ${l10n.goals.toLowerCase()}, $activeHabits ${l10n.habits.toLowerCase()}',
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: AppConstants.paddingXS),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.local_fire_department,
                                    size: 16,
                                    color: AppTheme.primaryColor,
                                  ),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      '$totalStreak ${l10n.days} ${l10n.streak.toLowerCase()}',
                                      style: Theme.of(context).textTheme.bodySmall,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  if (completedToday > 0) ...[
                                    const SizedBox(width: AppConstants.paddingM),
                                    const Icon(
                                      Icons.check_circle,
                                      size: 16,
                                      color: AppTheme.accentColor,
                                    ),
                                    const SizedBox(width: 4),
                                    Flexible(
                                      child: Text(
                                        '$completedToday ${l10n.completed.toLowerCase()} hoy',
                                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                          color: AppTheme.accentColor,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right),
                      ],
                    ),
                  ),
                ),
              );
            },
            loading: () => const _LoadingCard(),
            error: (_, __) => const SizedBox.shrink(),
          ),
          loading: () => const _LoadingCard(),
          error: (_, __) => const SizedBox.shrink(),
        ),
      ],
    );
  }
}

class _LoadingCard extends StatelessWidget {
  const _LoadingCard();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Container(
        height: 100,
        padding: const EdgeInsets.all(AppConstants.paddingL),
        child: const Center(child: CircularProgressIndicator()),
      ),
    );
  }
}
