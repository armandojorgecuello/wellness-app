import 'package:flutter/material.dart';
import '../../widgets/organisms/routine_detail_scaffold.dart';
import '../../../models/routine.dart';

class RoutineDetailPage extends StatelessWidget {
  final Routine routine;

  const RoutineDetailPage({
    super.key,
    required this.routine,
  });

  @override
  Widget build(BuildContext context) {
    return RoutineDetailScaffold(routine: routine);
  }
}
