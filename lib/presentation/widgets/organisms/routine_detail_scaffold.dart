import 'package:flutter/material.dart';
import 'package:wellness_app/l10n/app_localizations.dart';
import '../../../config/constants.dart';
import '../../../models/routine.dart';
import '../../pages/routines/exercise_player_page.dart';
import '../atoms/primary_button.dart';
import '../molecules/exercise_disclaimer.dart';

class RoutineDetailScaffold extends StatelessWidget {
  final Routine routine;

  const RoutineDetailScaffold({
    super.key,
    required this.routine,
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

  Color _getTypeColor(RoutineType type) {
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
    final typeColor = _getTypeColor(routine.type);

    return Scaffold(
      appBar: AppBar(
        title: Text(routine.title),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.paddingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: typeColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppConstants.radiusM),
                  ),
                  child: Icon(
                    _getTypeIcon(routine.type),
                    color: typeColor,
                    size: 32,
                  ),
                ),
                const SizedBox(width: AppConstants.paddingM),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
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
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.access_time,
                            size: 16,
                            color: Theme.of(context).textTheme.bodySmall?.color,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${routine.durationMinutes} ${localizations.minutes}',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(width: AppConstants.paddingM),
                          Icon(
                            Icons.signal_cellular_alt,
                            size: 16,
                            color: Theme.of(context).textTheme.bodySmall?.color,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${localizations.difficulty}: ${routine.difficulty}/5',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: AppConstants.paddingL),
            
            // Description
            Text(
              routine.description,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            
            const SizedBox(height: AppConstants.paddingL),
            
            // Benefits
            if (routine.benefits.isNotEmpty) ...[
              Text(
                localizations.benefits,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: AppConstants.paddingS),
              ...routine.benefits.map((benefit) => Padding(
                    padding: const EdgeInsets.only(bottom: AppConstants.paddingXS),
                    child: Row(
                      children: [
                        Icon(
                          Icons.check_circle,
                          size: 20,
                          color: Theme.of(context).primaryColor,
                        ),
                        const SizedBox(width: AppConstants.paddingS),
                        Expanded(
                          child: Text(
                            benefit,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
                      ],
                    ),
                  )),
              const SizedBox(height: AppConstants.paddingL),
            ],
            
            // Exercises preview
            Text(
              localizations.exercises,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: AppConstants.paddingS),
            ...routine.exercises.map((exercise) => Padding(
                  padding: const EdgeInsets.only(bottom: AppConstants.paddingS),
                  child: ListTile(
                    leading: CircleAvatar(
                      child: Text('${exercise.order + 1}'),
                    ),
                    title: Text(exercise.title),
                    subtitle: exercise.description != null
                        ? Text(exercise.description!)
                        : null,
                    trailing: Text(
                      '${(exercise.durationSeconds / 60).toStringAsFixed(0)}m',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                )),
            
            const SizedBox(height: AppConstants.paddingXL),
            
            // Disclaimer
            const ExerciseDisclaimer(),
            
            const SizedBox(height: AppConstants.paddingL),
            
            // Start button
            PrimaryButton(
              text: localizations.startRoutine,
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ExercisePlayerPage(routine: routine),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
