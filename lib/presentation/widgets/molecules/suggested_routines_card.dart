import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wellness_app/l10n/app_localizations.dart';
import '../../../config/constants.dart';
import '../../../models/routine.dart';
import '../../providers/routines_provider.dart';
import '../../pages/routines/routine_detail_page.dart';
import 'routine_card.dart';
import 'section_title.dart';

class SuggestedRoutinesCard extends ConsumerWidget {
  final double? stressLevel;
  final double? moodLevel;

  const SuggestedRoutinesCard({
    super.key,
    this.stressLevel,
    this.moodLevel,
  });

  List<Routine> _getSuggestedRoutines(List<Routine> allRoutines) {
    final suggestions = <Routine>[];

    // If stress is high, suggest stress management and breathing
    if (stressLevel != null && stressLevel! >= 7) {
      suggestions.addAll(
        allRoutines.where((r) =>
            r.type == RoutineType.stressManagement || r.type == RoutineType.breathing),
      );
    }

    // If mood is low, suggest meditation and breathing
    if (moodLevel != null && moodLevel! <= 4) {
      suggestions.addAll(
        allRoutines.where((r) =>
            r.type == RoutineType.meditation || r.type == RoutineType.breathing),
      );
    }

    // If no specific suggestions, show breathing exercises (always helpful)
    if (suggestions.isEmpty) {
      suggestions.addAll(
        allRoutines.where((r) => r.type == RoutineType.breathing).take(2),
      );
    }

    // Remove duplicates and limit to 3
    return suggestions.toSet().take(3).toList();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localizations = AppLocalizations.of(context)!;
    final routinesAsync = ref.watch(routinesNotifierProvider);

    return routinesAsync.when(
      data: (routines) {
        final suggested = _getSuggestedRoutines(routines);
        
        if (suggested.isEmpty) {
          return const SizedBox.shrink();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionTitle(title: localizations.suggestedRoutines),
            if (stressLevel != null || moodLevel != null) ...[
              const SizedBox(height: AppConstants.paddingXS),
              Text(
                localizations.basedOnYourCheckIn,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
            const SizedBox(height: AppConstants.paddingS),
            ...suggested.map((routine) => Padding(
                  padding: const EdgeInsets.only(bottom: AppConstants.paddingS),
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
          ],
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
    );
  }
}
