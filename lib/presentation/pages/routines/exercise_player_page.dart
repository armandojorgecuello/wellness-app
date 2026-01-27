import 'package:flutter/material.dart';
import '../../widgets/organisms/exercise_player_scaffold.dart';
import '../../../models/routine.dart';

class ExercisePlayerPage extends StatelessWidget {
  final Routine routine;

  const ExercisePlayerPage({
    super.key,
    required this.routine,
  });

  @override
  Widget build(BuildContext context) {
    return ExercisePlayerScaffold(routine: routine);
  }
}
