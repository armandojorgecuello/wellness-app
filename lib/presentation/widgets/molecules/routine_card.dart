import 'package:flutter/material.dart';
import '../../../config/constants.dart';
import '../../../models/routine.dart';
import 'package:wellness_app/l10n/app_localizations.dart';

class RoutineCard extends StatelessWidget {
  final Routine routine;
  final VoidCallback onTap;

  const RoutineCard({
    super.key,
    required this.routine,
    required this.onTap,
  });

  String _getTypeLabel(RoutineType type, AppLocalizations localizations) {
    switch (type) {
      case RoutineType.breathing:
        return localizations.breathing;
      case RoutineType.meditation:
        return localizations.meditation;
      case RoutineType.exercise:
        return localizations.exercise;
      case RoutineType.stressManagement:
        return localizations.stressManagement;
    }
  }

  IconData _getTypeIcon(RoutineType type) {
    switch (type) {
      case RoutineType.breathing:
        return Icons.air;
      case RoutineType.meditation:
        return Icons.self_improvement;
      case RoutineType.exercise:
        return Icons.fitness_center;
      case RoutineType.stressManagement:
        return Icons.psychology;
    }
  }

  Color _getTypeColor(RoutineType type, BuildContext context) {
    switch (type) {
      case RoutineType.breathing:
        return Colors.blue;
      case RoutineType.meditation:
        return Colors.purple;
      case RoutineType.exercise:
        return Colors.orange;
      case RoutineType.stressManagement:
        return Colors.green;
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final typeColor = _getTypeColor(routine.type, context);
    final theme = Theme.of(context);

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.radiusM),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppConstants.radiusM),
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.paddingM),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: typeColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppConstants.radiusM),
                ),
                child: Icon(
                  _getTypeIcon(routine.type),
                  color: typeColor,
                  size: 28,
                ),
              ),
              const SizedBox(width: AppConstants.paddingM),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      routine.title,
                      style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      routine.description,
                      style: theme.textTheme.bodySmall,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: AppConstants.paddingS,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppConstants.paddingS,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: typeColor.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(AppConstants.radiusS),
                            border: Border.all(
                              color: typeColor.withValues(alpha: 0.3),
                              width: 1,
                            ),
                          ),
                          child: Text(
                            _getTypeLabel(routine.type, localizations),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: typeColor,
                            ),
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.access_time,
                              size: 16,
                              color: theme.textTheme.bodySmall?.color,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${routine.durationMinutes} ${localizations.minutes}',
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: theme.textTheme.bodySmall?.color,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
