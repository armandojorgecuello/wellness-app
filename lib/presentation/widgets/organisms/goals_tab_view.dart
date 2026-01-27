import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wellness_app/l10n/app_localizations.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../config/theme.dart';
import '../../../config/constants.dart';
import '../../providers/goals_provider.dart';
import '../molecules/goal_card.dart';
import '../molecules/habit_card.dart';
import '../molecules/badge_card.dart';
import '../molecules/shimmer_skeleton.dart';
import 'create_goal_dialog.dart';
import 'create_habit_dialog.dart';
import 'goals_filter_bar.dart';
import '../../../domain/entities/goal_entity.dart';
import '../../../domain/entities/habit_entity.dart';

class GoalsTabView extends ConsumerStatefulWidget {
  final int tabIndex;
  
  const GoalsTabView({super.key, this.tabIndex = 0});

  @override
  ConsumerState<GoalsTabView> createState() => _GoalsTabViewState();
}

class _GoalsTabViewState extends ConsumerState<GoalsTabView> {
  String _searchQuery = '';
  GoalType? _selectedGoalType;

  List<GoalEntity> _filterGoals(List<GoalEntity> goals) {
    var filtered = goals;
    
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((goal) {
        return goal.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
               (goal.description?.toLowerCase().contains(_searchQuery.toLowerCase()) ?? false);
      }).toList();
    }
    
    if (_selectedGoalType != null) {
      filtered = filtered.where((goal) => goal.type == _selectedGoalType).toList();
    }
    
    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final goalsAsync = ref.watch(goalsNotifierProvider);

    return Column(
      children: [
        GoalsFilterBar(
          onGoalTypeFilterChanged: (type) {
            setState(() => _selectedGoalType = type);
          },
          onHabitTypeFilterChanged: (_) {},
          onSearchChanged: (query) {
            setState(() => _searchQuery = query);
          },
          isGoalsTab: true,
        ),
        Expanded(
          child: goalsAsync.when(
            data: (goals) {
              final filteredGoals = _filterGoals(goals);
              
              if (filteredGoals.isEmpty) {
                return _EmptyState(
                  svgPath: 'assets/icons/empty_goals.svg',
                  title: goals.isEmpty ? l10n.noGoals : 'No se encontraron objetivos',
                  message: goals.isEmpty 
                      ? l10n.noGoalsMessage 
                      : 'Intenta con otros filtros o términos de búsqueda',
                  actionLabel: goals.isEmpty ? l10n.addGoal : null,
                  onAction: goals.isEmpty ? () => _showCreateGoalDialog(context, ref) : null,
                );
              }

              return RefreshIndicator(
                onRefresh: () => ref.read(goalsNotifierProvider.notifier).refresh(),
                child: ListView.builder(
                  padding: const EdgeInsets.all(AppConstants.paddingM),
                  itemCount: filteredGoals.length,
                  itemBuilder: (context, index) {
                    return TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0.0, end: 1.0),
                      duration: Duration(milliseconds: 300 + (index * 50)),
                      curve: Curves.easeOut,
                      builder: (context, value, child) {
                        return Opacity(
                          opacity: value,
                          child: Transform.translate(
                            offset: Offset(0, 20 * (1 - value)),
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: AppConstants.paddingM),
                              child: GoalCard(goal: filteredGoals[index]),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              );
            },
            loading: () => const ShimmerListExpanded(itemCount: 3),
            error: (error, stack) => Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Error: $error'),
                  const SizedBox(height: AppConstants.paddingM),
                  ElevatedButton(
                    onPressed: () => ref.read(goalsNotifierProvider.notifier).refresh(),
                    child: const Text('Reintentar'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _showCreateGoalDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => CreateGoalDialog(
        onGoalCreated: () => ref.read(goalsNotifierProvider.notifier).refresh(),
      ),
    );
  }
}

class HabitsTabView extends ConsumerStatefulWidget {
  final int tabIndex;
  
  const HabitsTabView({super.key, this.tabIndex = 1});

  @override
  ConsumerState<HabitsTabView> createState() => _HabitsTabViewState();
}

class _HabitsTabViewState extends ConsumerState<HabitsTabView> {
  String _searchQuery = '';
  HabitType? _selectedHabitType;

  List<HabitEntity> _filterHabits(List<HabitEntity> habits) {
    var filtered = habits;
    
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((habit) {
        return habit.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
               (habit.description?.toLowerCase().contains(_searchQuery.toLowerCase()) ?? false);
      }).toList();
    }
    
    if (_selectedHabitType != null) {
      filtered = filtered.where((habit) => habit.type == _selectedHabitType).toList();
    }
    
    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final habitsAsync = ref.watch(habitsNotifierProvider);

    return Column(
      children: [
        GoalsFilterBar(
          onGoalTypeFilterChanged: (_) {},
          onHabitTypeFilterChanged: (type) {
            setState(() => _selectedHabitType = type);
          },
          onSearchChanged: (query) {
            setState(() => _searchQuery = query);
          },
          isGoalsTab: false,
        ),
        Expanded(
          child: habitsAsync.when(
            data: (habits) {
              final filteredHabits = _filterHabits(habits);
              
              if (filteredHabits.isEmpty) {
                return _EmptyState(
                  svgPath: 'assets/icons/empty_habits.svg',
                  title: habits.isEmpty ? l10n.noHabits : 'No se encontraron hábitos',
                  message: habits.isEmpty 
                      ? l10n.noHabitsMessage 
                      : 'Intenta con otros filtros o términos de búsqueda',
                  actionLabel: habits.isEmpty ? l10n.addHabit : null,
                  onAction: habits.isEmpty ? () => _showCreateHabitDialog(context, ref) : null,
                );
              }

              return RefreshIndicator(
                onRefresh: () => ref.read(habitsNotifierProvider.notifier).refresh(),
                child: ListView.builder(
                  padding: const EdgeInsets.all(AppConstants.paddingM),
                  itemCount: filteredHabits.length,
                  itemBuilder: (context, index) {
                    return TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0.0, end: 1.0),
                      duration: Duration(milliseconds: 300 + (index * 50)),
                      curve: Curves.easeOut,
                      builder: (context, value, child) {
                        return Opacity(
                          opacity: value,
                          child: Transform.translate(
                            offset: Offset(0, 20 * (1 - value)),
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: AppConstants.paddingM),
                              child: HabitCard(habit: filteredHabits[index]),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              );
            },
            loading: () => const ShimmerListExpanded(itemCount: 3),
            error: (error, stack) => Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Error: $error'),
                  const SizedBox(height: AppConstants.paddingM),
                  ElevatedButton(
                    onPressed: () => ref.read(habitsNotifierProvider.notifier).refresh(),
                    child: const Text('Reintentar'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _showCreateHabitDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => CreateHabitDialog(
        onHabitCreated: () => ref.read(habitsNotifierProvider.notifier).refresh(),
      ),
    );
  }
}

class BadgesTabView extends ConsumerWidget {
  const BadgesTabView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final badgesAsync = ref.watch(badgesProvider);

    return badgesAsync.when(
      data: (badges) {
        if (badges.isEmpty) {
          return _EmptyState(
            svgPath: 'assets/icons/empty_goals.svg',
            title: l10n.noBadges,
            message: l10n.noBadgesMessage,
            showAction: false,
          );
        }

        return RefreshIndicator(
          onRefresh: () async => ref.invalidate(badgesProvider),
          child: GridView.builder(
            padding: const EdgeInsets.all(AppConstants.paddingM),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: AppConstants.paddingM,
              mainAxisSpacing: AppConstants.paddingM,
              childAspectRatio: 0.85,
            ),
            itemCount: badges.length,
            itemBuilder: (context, index) {
              return BadgeCard(badge: badges[index]);
            },
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Error: $error'),
            const SizedBox(height: AppConstants.paddingM),
            ElevatedButton(
              onPressed: () => ref.invalidate(badgesProvider),
              child: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool showAction;
  final String svgPath;

  const _EmptyState({
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.showAction = true,
    required this.svgPath,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.paddingXXL),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(
              svgPath,
              width: 150,
              height: 150,
              colorFilter: ColorFilter.mode(
                AppTheme.primaryColor.withValues(alpha: 0.6),
                BlendMode.srcIn,
              ),
            ),
            const SizedBox(height: AppConstants.paddingL),
            Text(
              title,
              style: Theme.of(context).textTheme.displaySmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppConstants.paddingM),
            Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            if (showAction && actionLabel != null && onAction != null) ...[
              const SizedBox(height: AppConstants.paddingXL),
              ElevatedButton.icon(
                onPressed: onAction,
                icon: const Icon(Icons.add),
                label: Text(actionLabel!),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppConstants.paddingL,
                    vertical: AppConstants.paddingM,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
