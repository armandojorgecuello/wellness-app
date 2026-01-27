import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wellness_app/l10n/app_localizations.dart';
import '../../../config/theme.dart';
import '../../widgets/organisms/goals_tab_view.dart';
import '../../widgets/organisms/create_goal_dialog.dart';
import '../../widgets/organisms/create_habit_dialog.dart';
import '../../providers/goals_provider.dart';

class GoalsPage extends ConsumerStatefulWidget {
  const GoalsPage({super.key});

  @override
  ConsumerState<GoalsPage> createState() => _GoalsPageState();
}

class _GoalsPageState extends ConsumerState<GoalsPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      setState(() {}); // Rebuild to update FAB
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(l10n.goals),
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: l10n.myGoals),
            Tab(text: l10n.myHabits),
            Tab(text: l10n.myBadges),
          ],
          indicatorColor: AppTheme.primaryColor,
          labelColor: AppTheme.primaryColor,
          unselectedLabelColor: AppTheme.textSecondary,
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          GoalsTabView(tabIndex: 0),
          HabitsTabView(tabIndex: 1),
          BadgesTabView(),
        ],
      ),
      floatingActionButton: _buildFAB(context),
    );
  }

  Widget? _buildFAB(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    
    if (_tabController.index == 2) return null; // No FAB en badges
    
    return FloatingActionButton.extended(
      heroTag: 'goals_fab',
      onPressed: () {
        if (_tabController.index == 0) {
          _showCreateGoalDialog(context);
        } else {
          _showCreateHabitDialog(context);
        }
      },
      icon: const Icon(Icons.add),
      label: Text(_tabController.index == 0 ? l10n.addGoal : l10n.addHabit),
    );
  }

  void _showCreateGoalDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => CreateGoalDialog(
        onGoalCreated: () => ref.read(goalsNotifierProvider.notifier).refresh(),
      ),
    );
  }

  void _showCreateHabitDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => CreateHabitDialog(
        onHabitCreated: () => ref.read(habitsNotifierProvider.notifier).refresh(),
      ),
    );
  }
}
