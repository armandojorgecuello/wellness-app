import 'package:flutter/material.dart';
import 'package:wellness_app/l10n/app_localizations.dart';
import '../../../config/theme.dart';
import '../../../config/constants.dart';
import '../../../domain/entities/goal_entity.dart';
import '../../../domain/entities/habit_entity.dart';

class GoalsFilterBar extends StatefulWidget {
  final Function(GoalType?) onGoalTypeFilterChanged;
  final Function(HabitType?) onHabitTypeFilterChanged;
  final Function(String) onSearchChanged;
  final bool isGoalsTab;

  const GoalsFilterBar({
    super.key,
    required this.onGoalTypeFilterChanged,
    required this.onHabitTypeFilterChanged,
    required this.onSearchChanged,
    required this.isGoalsTab,
  });

  @override
  State<GoalsFilterBar> createState() => _GoalsFilterBarState();
}

class _GoalsFilterBarState extends State<GoalsFilterBar> {
  final _searchController = TextEditingController();
  GoalType? _selectedGoalType;
  HabitType? _selectedHabitType;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppConstants.paddingM),
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Buscar...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        widget.onSearchChanged('');
                      },
                    )
                  : null,
            ),
            onChanged: widget.onSearchChanged,
          ),
        ),
        const SizedBox(height: AppConstants.paddingS),
        SizedBox(
          height: 40,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppConstants.paddingM),
            children: [
              _FilterChip(
                label: 'Todos',
                selected: widget.isGoalsTab 
                    ? _selectedGoalType == null
                    : _selectedHabitType == null,
                onSelected: () {
                  setState(() {
                    if (widget.isGoalsTab) {
                      _selectedGoalType = null;
                      widget.onGoalTypeFilterChanged(null);
                    } else {
                      _selectedHabitType = null;
                      widget.onHabitTypeFilterChanged(null);
                    }
                  });
                },
              ),
              if (widget.isGoalsTab) ...[
                ...GoalType.values.map((type) => _FilterChip(
                  label: _getGoalTypeLabel(type, l10n),
                  selected: _selectedGoalType == type,
                  onSelected: () {
                    setState(() {
                      _selectedGoalType = type;
                      widget.onGoalTypeFilterChanged(type);
                    });
                  },
                )),
              ] else ...[
                ...HabitType.values.map((type) => _FilterChip(
                  label: _getHabitTypeLabel(type, l10n),
                  selected: _selectedHabitType == type,
                  onSelected: () {
                    setState(() {
                      _selectedHabitType = type;
                      widget.onHabitTypeFilterChanged(type);
                    });
                  },
                )),
              ],
            ],
          ),
        ),
      ],
    );
  }

  String _getGoalTypeLabel(GoalType type, AppLocalizations l10n) {
    switch (type) {
      case GoalType.sleep:
        return l10n.sleep;
      case GoalType.exercise:
        return l10n.exercise;
      case GoalType.finance:
        return l10n.finance;
      case GoalType.mood:
        return l10n.mood;
      case GoalType.stress:
        return l10n.stress;
      default:
        return l10n.custom;
    }
  }

  String _getHabitTypeLabel(HabitType type, AppLocalizations l10n) {
    switch (type) {
      case HabitType.sleep:
        return l10n.sleep;
      case HabitType.exercise:
        return l10n.exercise;
      case HabitType.meditation:
        return l10n.meditation;
      case HabitType.reading:
        return l10n.reading;
      case HabitType.water:
        return l10n.water;
      case HabitType.finance:
        return l10n.finance;
      case HabitType.mood:
        return l10n.mood;
      default:
        return l10n.custom;
    }
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onSelected;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: AppConstants.paddingS),
      child: FilterChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onSelected(),
        selectedColor: AppTheme.primaryColor.withValues(alpha: 0.2),
        checkmarkColor: AppTheme.primaryColor,
        labelStyle: TextStyle(
          color: selected ? AppTheme.primaryColor : AppTheme.textSecondary,
          fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
        ),
      ),
    );
  }
}
