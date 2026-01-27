import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wellness_app/l10n/app_localizations.dart';
import '../../../config/constants.dart';
import '../../../models/routine.dart';
import '../../providers/routines_provider.dart';
import '../../pages/routines/routine_detail_page.dart';
import '../molecules/routine_card.dart';
import '../molecules/section_title.dart';
import '../molecules/exercise_disclaimer.dart';

class RoutinesScaffold extends ConsumerWidget {
  const RoutinesScaffold({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final routinesAsync = ref.watch(routinesNotifierProvider);
    final localizations = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(localizations.routines),
        elevation: 0,
      ),
      body: routinesAsync.when(
        data: (routines) {
          if (routines.isEmpty) {
            return Center(
              child: Text(localizations.noRoutinesYet),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppConstants.paddingM),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Breathing & Meditation
                SectionTitle(title: localizations.breathingAndMeditation),
                const SizedBox(height: AppConstants.paddingS),
                ...routines
                    .where((r) => r.type == RoutineType.breathing || r.type == RoutineType.meditation)
                    .map((routine) => Padding(
                          padding: const EdgeInsets.only(bottom: AppConstants.paddingM),
                          child: RoutineCard(
                            routine: routine,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => RoutineDetailPage(routine: routine),
                                ),
                              );
                            },
                          ),
                        )),
                
                const SizedBox(height: AppConstants.paddingL),
                
                // Exercise Routines
                SectionTitle(title: localizations.exerciseRoutines),
                const SizedBox(height: AppConstants.paddingS),
                ...routines
                    .where((r) => r.type == RoutineType.exercise)
                    .map((routine) => Padding(
                          padding: const EdgeInsets.only(bottom: AppConstants.paddingM),
                          child: RoutineCard(
                            routine: routine,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => RoutineDetailPage(routine: routine),
                                ),
                              );
                            },
                          ),
                        )),
                
                const SizedBox(height: AppConstants.paddingL),
                
                // Stress Management
                SectionTitle(title: localizations.stressManagement),
                const SizedBox(height: AppConstants.paddingS),
                ...routines
                    .where((r) => r.type == RoutineType.stressManagement)
                    .map((routine) => Padding(
                          padding: const EdgeInsets.only(bottom: AppConstants.paddingM),
                          child: RoutineCard(
                            routine: routine,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => RoutineDetailPage(routine: routine),
                                ),
                              );
                            },
                          ),
                        )),
                
                const SizedBox(height: AppConstants.paddingL),
                
                // Disclaimer
                const ExerciseDisclaimer(),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Text(localizations.errorLoadingData),
        ),
      ),
    );
  }
}
