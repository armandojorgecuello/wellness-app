import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wellness_app/l10n/app_localizations.dart';
import '../../../config/theme.dart';
import '../../../config/constants.dart';
import '../../../domain/entities/habit_entity.dart';
import '../../providers/goals_provider.dart';
import '../atoms/streak_indicator.dart';
import '../organisms/create_habit_dialog.dart';

class HabitCard extends ConsumerWidget {
  final HabitEntity habit;

  const HabitCard({super.key, required this.habit});

  Color _getTypeColor(HabitType type) {
    switch (type) {
      case HabitType.sleep:
        return AppTheme.healthColor;
      case HabitType.exercise:
        return AppTheme.accentColor;
      case HabitType.meditation:
        return AppTheme.stressColor;
      case HabitType.reading:
        return AppTheme.primaryColor;
      case HabitType.water:
        return AppTheme.financeColor;
      case HabitType.finance:
        return AppTheme.financeColor;
      case HabitType.mood:
        return AppTheme.emotionColor;
      default:
        return AppTheme.primaryColor;
    }
  }

  String _getTypeIcon(HabitType type) {
    switch (type) {
      case HabitType.sleep:
        return '😴';
      case HabitType.exercise:
        return '💪';
      case HabitType.meditation:
        return '🧘';
      case HabitType.reading:
        return '📚';
      case HabitType.water:
        return '💧';
      case HabitType.finance:
        return '💰';
      case HabitType.mood:
        return '😊';
      default:
        return '✨';
    }
  }

  bool _isCompletedToday() {
    if (habit.lastCompletedDate == null) return false;
    final today = DateTime.now();
    final lastCompleted = habit.lastCompletedDate!;
    return today.year == lastCompleted.year &&
           today.month == lastCompleted.month &&
           today.day == lastCompleted.day;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final typeColor = _getTypeColor(habit.type);
    final typeIcon = _getTypeIcon(habit.type);
    final isCompleted = _isCompletedToday();

    return Card(
      child: InkWell(
        onTap: isCompleted ? null : () => _completeHabit(context, ref),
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
                      color: isCompleted 
                          ? typeColor.withValues(alpha: 0.2)
                          : typeColor.withValues(alpha: 0.1),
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
                          habit.name,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                            decoration: isCompleted ? TextDecoration.lineThrough : null,
                            color: isCompleted ? AppTheme.textSecondary : null,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (habit.description != null && habit.description!.isNotEmpty)
                          Text(
                            habit.description!,
                            style: theme.textTheme.bodySmall,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
                    ),
                  ),
                  if (isCompleted)
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppTheme.accentColor.withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check_circle,
                        color: AppTheme.accentColor,
                        size: 24,
                      ),
                    )
                  else
                    PopupMenuButton(
                      icon: const Icon(Icons.more_vert),
                      itemBuilder: (context) => [
                        PopupMenuItem(
                          child: Row(
                            children: [
                              const Icon(Icons.edit, size: 20),
                              const SizedBox(width: 8),
                              Text(l10n.editHabit),
                            ],
                          ),
                          onTap: () => _editHabit(context, ref),
                        ),
                        PopupMenuItem(
                          child: Row(
                            children: [
                              const Icon(Icons.check_circle, size: 20),
                              const SizedBox(width: 8),
                              Text(l10n.complete),
                            ],
                          ),
                          onTap: () => _completeHabit(context, ref),
                        ),
                        PopupMenuItem(
                          child: Row(
                            children: [
                              const Icon(Icons.delete, size: 20, color: Colors.red),
                              const SizedBox(width: 8),
                              Text(l10n.deleteHabit, style: const TextStyle(color: Colors.red)),
                            ],
                          ),
                          onTap: () => _deleteHabit(context, ref),
                        ),
                      ],
                    ),
                ],
              ),
              const SizedBox(height: AppConstants.paddingM),
              StreakIndicator(
                currentStreak: habit.currentStreak,
                longestStreak: habit.longestStreak,
              ),
              if (habit.reminderHour != null && habit.reminderMinute != null) ...[
                const SizedBox(height: AppConstants.paddingS),
                Row(
                  children: [
                    const Icon(
                      Icons.notifications,
                      size: 16,
                      color: AppTheme.textSecondary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${habit.reminderHour.toString().padLeft(2, '0')}:${habit.reminderMinute.toString().padLeft(2, '0')}',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _completeHabit(BuildContext context, WidgetRef ref) async {
    if (habit.id == null) return;
    
    final success = await ref.read(habitsNotifierProvider.notifier).completeHabit(habit.id!);
    
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(success ? AppLocalizations.of(context)!.habitCompleted : 'Error'),
          backgroundColor: success ? AppTheme.accentColor : Colors.red,
        ),
      );
    }
  }

  void _editHabit(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => CreateHabitDialog(
        habit: habit,
        onHabitCreated: () => ref.read(habitsNotifierProvider.notifier).refresh(),
      ),
    );
  }

  void _deleteHabit(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteHabit),
        content: Text(l10n.deleteHabitConfirmation),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text(l10n.deleteHabit),
          ),
        ],
      ),
    );

    if (confirmed == true && habit.id != null) {
      await ref.read(habitsNotifierProvider.notifier).deleteHabit(habit.id!);
    }
  }
}
