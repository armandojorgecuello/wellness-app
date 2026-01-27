import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wellness_app/l10n/app_localizations.dart';
import '../../../config/theme.dart';
import '../../../config/constants.dart';
import '../../../utils/haptic_feedback_helper.dart';
import '../../../domain/entities/goal_entity.dart';
import '../../providers/goals_provider.dart';
import '../atoms/streak_indicator.dart';
import '../organisms/create_goal_dialog.dart';

class GoalCard extends ConsumerWidget {
  final GoalEntity goal;

  const GoalCard({super.key, required this.goal});

  Color _getTypeColor(GoalType type) {
    switch (type) {
      case GoalType.sleep:
        return AppTheme.healthColor;
      case GoalType.exercise:
        return AppTheme.accentColor;
      case GoalType.finance:
        return AppTheme.financeColor;
      case GoalType.mood:
        return AppTheme.emotionColor;
      case GoalType.stress:
        return AppTheme.stressColor;
      default:
        return AppTheme.primaryColor;
    }
  }

  String _getTypeIcon(GoalType type) {
    switch (type) {
      case GoalType.sleep:
        return '😴';
      case GoalType.exercise:
        return '💪';
      case GoalType.finance:
        return '💰';
      case GoalType.mood:
        return '😊';
      case GoalType.stress:
        return '🧘';
      default:
        return '🎯';
    }
  }

  String _getFrequencyText(GoalFrequency frequency, BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    switch (frequency) {
      case GoalFrequency.daily:
        return l10n.daily;
      case GoalFrequency.weekly:
        return l10n.weekly;
      case GoalFrequency.monthly:
        return l10n.monthly;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final typeColor = _getTypeColor(goal.type);
    final typeIcon = _getTypeIcon(goal.type);

    return Hero(
      tag: 'goal_${goal.id ?? goal.title}',
      child: Card(
        child: InkWell(
          onTap: () {
            HapticFeedbackHelper.lightImpact();
            _showOptions(context, ref);
          },
          borderRadius: BorderRadius.circular(16),
          child: Padding(
          padding: const EdgeInsets.all(AppConstants.paddingM),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: typeColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Text(
                        typeIcon,
                        style: const TextStyle(fontSize: 24),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppConstants.paddingM),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          goal.title,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (goal.description != null && goal.description!.isNotEmpty)
                          Text(
                            goal.description!,
                            style: theme.textTheme.bodySmall,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
                    ),
                  ),
                  PopupMenuButton(
                    icon: const Icon(Icons.more_vert),
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        child: Row(
                          children: [
                            const Icon(Icons.edit, size: 20),
                            const SizedBox(width: 8),
                            Text(l10n.editGoal),
                          ],
                        ),
                        onTap: () => _editGoal(context, ref),
                      ),
                      PopupMenuItem(
                        child: Row(
                          children: [
                            const Icon(Icons.check_circle, size: 20),
                            const SizedBox(width: 8),
                            Text(l10n.complete),
                          ],
                        ),
                        onTap: () => _completeGoal(context, ref),
                      ),
                      PopupMenuItem(
                        child: Row(
                          children: [
                            const Icon(Icons.delete, size: 20, color: Colors.red),
                            const SizedBox(width: 8),
                            Text(l10n.deleteGoal, style: const TextStyle(color: Colors.red)),
                          ],
                        ),
                        onTap: () => _deleteGoal(context, ref),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: AppConstants.paddingM),
              Row(
                children: [
                  Expanded(
                    child: _InfoChip(
                      icon: Icons.track_changes,
                      label: '${goal.targetValue} ${goal.unit ?? ''}',
                      color: typeColor,
                    ),
                  ),
                  const SizedBox(width: AppConstants.paddingS),
                  Expanded(
                    child: _InfoChip(
                      icon: Icons.repeat,
                      label: _getFrequencyText(goal.frequency, context),
                      color: typeColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppConstants.paddingM),
              StreakIndicator(
                currentStreak: goal.currentStreak,
                longestStreak: goal.longestStreak,
              ),
            ],
          ),
        ),
      ),
      ),
    );
  }

  void _showOptions(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      builder: (context) => _GoalOptionsSheet(goal: goal),
    );
  }

  void _completeGoal(BuildContext context, WidgetRef ref) async {
    if (goal.id == null) return;
    
    HapticFeedbackHelper.mediumImpact();
    final success = await ref.read(goalsNotifierProvider.notifier).completeGoal(goal.id!);
    
    if (context.mounted) {
      if (success) {
        HapticFeedbackHelper.heavyImpact();
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(success ? AppLocalizations.of(context)!.goalCompleted : 'Error'),
          backgroundColor: success ? AppTheme.accentColor : Colors.red,
        ),
      );
    }
  }

  void _editGoal(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => CreateGoalDialog(
        goal: goal,
        onGoalCreated: () => ref.read(goalsNotifierProvider.notifier).refresh(),
      ),
    );
  }

  void _deleteGoal(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    HapticFeedbackHelper.mediumImpact();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteGoal),
        content: Text(l10n.deleteGoalConfirmation),
        actions: [
          TextButton(
            onPressed: () {
              HapticFeedbackHelper.lightImpact();
              Navigator.pop(context, false);
            },
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () {
              HapticFeedbackHelper.heavyImpact();
              Navigator.pop(context, true);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text(l10n.deleteGoal),
          ),
        ],
      ),
    );

    if (confirmed == true && goal.id != null) {
      await ref.read(goalsNotifierProvider.notifier).deleteGoal(goal.id!);
    }
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _InfoChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.paddingS,
        vertical: AppConstants.paddingXS,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: color,
                fontWeight: FontWeight.w500,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class _GoalOptionsSheet extends StatelessWidget {
  final GoalEntity goal;

  const _GoalOptionsSheet({required this.goal});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.paddingL),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            goal.title,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppConstants.paddingM),
          // Aquí se pueden agregar más opciones
        ],
      ),
    );
  }
}
