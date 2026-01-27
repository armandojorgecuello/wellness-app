import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wellness_app/l10n/app_localizations.dart';
import '../../../config/constants.dart';
import '../../../domain/entities/goal_entity.dart';
import '../../providers/goals_provider.dart';
import '../../providers/auth_provider.dart';

class CreateGoalDialog extends ConsumerStatefulWidget {
  final VoidCallback onGoalCreated;
  final GoalEntity? goal;

  const CreateGoalDialog({
    super.key,
    required this.onGoalCreated,
    this.goal,
  });

  @override
  ConsumerState<CreateGoalDialog> createState() => _CreateGoalDialogState();
}

class _CreateGoalDialogState extends ConsumerState<CreateGoalDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _targetValueController = TextEditingController();
  final _unitController = TextEditingController();
  
  GoalType _selectedType = GoalType.custom;
  GoalFrequency _selectedFrequency = GoalFrequency.daily;
  bool _isLoading = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _targetValueController.dispose();
    _unitController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final mediaQuery = MediaQuery.of(context);
    final screenHeight = mediaQuery.size.height;
    final screenWidth = mediaQuery.size.width;
    
    // Calcular dimensiones responsive
    final maxWidth = screenWidth < 600 ? screenWidth * 0.95 : 500.0;
    final maxHeight = screenHeight * 0.9; // 90% de la altura de la pantalla
    final padding = screenWidth < 600 ? AppConstants.paddingM : AppConstants.paddingL;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      insetPadding: EdgeInsets.symmetric(
        horizontal: screenWidth < 600 ? AppConstants.paddingM : AppConstants.paddingXL,
        vertical: screenHeight < 600 ? AppConstants.paddingS : AppConstants.paddingXL,
      ),
      child: Container(
        constraints: BoxConstraints(
          maxWidth: maxWidth,
          maxHeight: maxHeight,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header fijo
            Padding(
              padding: EdgeInsets.all(padding),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.goal != null ? l10n.editGoal : l10n.createGoal,
                      style: theme.textTheme.displaySmall,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            // Contenido scrolleable
            Flexible(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: padding),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextFormField(
                        controller: _titleController,
                        decoration: InputDecoration(
                          labelText: l10n.goalTitle,
                          prefixIcon: const Icon(Icons.title),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return l10n.pleaseEnter(l10n.goalTitle);
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: AppConstants.paddingM),
                      TextFormField(
                        controller: _descriptionController,
                        decoration: InputDecoration(
                          labelText: l10n.description,
                          prefixIcon: const Icon(Icons.description),
                        ),
                        maxLines: 3,
                      ),
                      const SizedBox(height: AppConstants.paddingM),
                      Text(
                        l10n.type,
                        style: theme.textTheme.titleSmall,
                      ),
                      const SizedBox(height: AppConstants.paddingS),
                      // Tags con mejor manejo de espacio
                      Wrap(
                        spacing: AppConstants.paddingS,
                        runSpacing: AppConstants.paddingS,
                        alignment: WrapAlignment.start,
                        children: GoalType.values.map((type) {
                          final isSelected = _selectedType == type;
                          return FilterChip(
                            label: Text(
                              _getTypeLabel(type, l10n),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                              style: TextStyle(
                                color: isSelected
                                    ? theme.colorScheme.onPrimary
                                    : theme.textTheme.bodyMedium?.color ?? Colors.black87,
                                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                                fontSize: 14,
                              ),
                            ),
                            selected: isSelected,
                            onSelected: (selected) {
                              if (selected) setState(() => _selectedType = type);
                            },
                            backgroundColor: theme.colorScheme.surface,
                            selectedColor: theme.colorScheme.primary,
                            checkmarkColor: theme.colorScheme.onPrimary,
                            side: BorderSide(
                              color: isSelected
                                  ? theme.colorScheme.primary
                                  : theme.colorScheme.outline.withValues(alpha: 0.3),
                              width: 1,
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: AppConstants.paddingM),
                      // Campos de valor y unidad - responsive
                      screenWidth < 600
                          ? Column(
                              children: [
                                TextFormField(
                                  controller: _targetValueController,
                                  decoration: InputDecoration(
                                    labelText: l10n.targetValue,
                                    prefixIcon: const Icon(Icons.track_changes),
                                  ),
                                  keyboardType: TextInputType.number,
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return l10n.pleaseEnter(l10n.targetValue);
                                    }
                                    if (double.tryParse(value) == null) {
                                      return 'Invalid number';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: AppConstants.paddingM),
                                TextFormField(
                                  controller: _unitController,
                                  decoration: InputDecoration(
                                    labelText: l10n.unit,
                                    prefixIcon: const Icon(Icons.straighten),
                                  ),
                                ),
                              ],
                            )
                          : Row(
                              children: [
                                Expanded(
                                  child: TextFormField(
                                    controller: _targetValueController,
                                    decoration: InputDecoration(
                                      labelText: l10n.targetValue,
                                      prefixIcon: const Icon(Icons.track_changes),
                                    ),
                                    keyboardType: TextInputType.number,
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return l10n.pleaseEnter(l10n.targetValue);
                                      }
                                      if (double.tryParse(value) == null) {
                                        return 'Invalid number';
                                      }
                                      return null;
                                    },
                                  ),
                                ),
                                const SizedBox(width: AppConstants.paddingM),
                                Expanded(
                                  child: TextFormField(
                                    controller: _unitController,
                                    decoration: InputDecoration(
                                      labelText: l10n.unit,
                                      prefixIcon: const Icon(Icons.straighten),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                      const SizedBox(height: AppConstants.paddingM),
                      Text(
                        l10n.frequency,
                        style: theme.textTheme.titleSmall,
                      ),
                      const SizedBox(height: AppConstants.paddingS),
                      // SegmentedButton responsive - usar Wrap en pantallas pequeñas
                      screenWidth < 400
                          ? Wrap(
                              spacing: AppConstants.paddingS,
                              runSpacing: AppConstants.paddingS,
                              children: [
                                ChoiceChip(
                                  label: Text(
                                    l10n.daily,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: _selectedFrequency == GoalFrequency.daily
                                          ? theme.colorScheme.onPrimary
                                          : theme.textTheme.bodyMedium?.color ?? Colors.black87,
                                      fontWeight: _selectedFrequency == GoalFrequency.daily
                                          ? FontWeight.w600
                                          : FontWeight.normal,
                                      fontSize: 14,
                                    ),
                                  ),
                                  selected: _selectedFrequency == GoalFrequency.daily,
                                  onSelected: (selected) {
                                    if (selected) {
                                      setState(() => _selectedFrequency = GoalFrequency.daily);
                                    }
                                  },
                                  backgroundColor: theme.colorScheme.surface,
                                  selectedColor: theme.colorScheme.primary,
                                  side: BorderSide(
                                    color: _selectedFrequency == GoalFrequency.daily
                                        ? theme.colorScheme.primary
                                        : theme.colorScheme.outline.withValues(alpha: 0.3),
                                    width: 1,
                                  ),
                                ),
                                ChoiceChip(
                                  label: Text(
                                    l10n.weekly,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: _selectedFrequency == GoalFrequency.weekly
                                          ? theme.colorScheme.onPrimary
                                          : theme.textTheme.bodyMedium?.color ?? Colors.black87,
                                      fontWeight: _selectedFrequency == GoalFrequency.weekly
                                          ? FontWeight.w600
                                          : FontWeight.normal,
                                      fontSize: 14,
                                    ),
                                  ),
                                  selected: _selectedFrequency == GoalFrequency.weekly,
                                  onSelected: (selected) {
                                    if (selected) {
                                      setState(() => _selectedFrequency = GoalFrequency.weekly);
                                    }
                                  },
                                  backgroundColor: theme.colorScheme.surface,
                                  selectedColor: theme.colorScheme.primary,
                                  side: BorderSide(
                                    color: _selectedFrequency == GoalFrequency.weekly
                                        ? theme.colorScheme.primary
                                        : theme.colorScheme.outline.withValues(alpha: 0.3),
                                    width: 1,
                                  ),
                                ),
                                ChoiceChip(
                                  label: Text(
                                    l10n.monthly,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: _selectedFrequency == GoalFrequency.monthly
                                          ? theme.colorScheme.onPrimary
                                          : theme.textTheme.bodyMedium?.color ?? Colors.black87,
                                      fontWeight: _selectedFrequency == GoalFrequency.monthly
                                          ? FontWeight.w600
                                          : FontWeight.normal,
                                      fontSize: 14,
                                    ),
                                  ),
                                  selected: _selectedFrequency == GoalFrequency.monthly,
                                  onSelected: (selected) {
                                    if (selected) {
                                      setState(() => _selectedFrequency = GoalFrequency.monthly);
                                    }
                                  },
                                  backgroundColor: theme.colorScheme.surface,
                                  selectedColor: theme.colorScheme.primary,
                                  side: BorderSide(
                                    color: _selectedFrequency == GoalFrequency.monthly
                                        ? theme.colorScheme.primary
                                        : theme.colorScheme.outline.withValues(alpha: 0.3),
                                    width: 1,
                                  ),
                                ),
                              ],
                            )
                          : SegmentedButton<GoalFrequency>(
                              style: SegmentedButton.styleFrom(
                                backgroundColor: theme.colorScheme.surface,
                                selectedBackgroundColor: theme.colorScheme.primary,
                                selectedForegroundColor: theme.colorScheme.onPrimary,
                                foregroundColor: theme.textTheme.bodyMedium?.color ?? Colors.black87,
                                side: BorderSide(
                                  color: theme.colorScheme.outline.withValues(alpha: 0.3),
                                  width: 1,
                                ),
                              ),
                              segments: [
                                ButtonSegment(
                                  value: GoalFrequency.daily,
                                  label: Text(
                                    l10n.daily,
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 1,
                                    style: const TextStyle(
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                                ButtonSegment(
                                  value: GoalFrequency.weekly,
                                  label: Text(
                                    l10n.weekly,
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 1,
                                    style: const TextStyle(
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                                ButtonSegment(
                                  value: GoalFrequency.monthly,
                                  label: Text(
                                    l10n.monthly,
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 1,
                                    style: const TextStyle(
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                              ],
                              selected: {_selectedFrequency},
                              onSelectionChanged: (Set<GoalFrequency> newSelection) {
                                setState(() => _selectedFrequency = newSelection.first);
                              },
                            ),
                      SizedBox(height: padding),
                    ],
                  ),
                ),
              ),
            ),
            // Botones fijos en la parte inferior
            Padding(
              padding: EdgeInsets.all(padding),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Flexible(
                    child: TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(
                        l10n.cancel,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppConstants.paddingM),
                  Flexible(
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _createGoal,
                      child: _isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(
                              l10n.save,
                              overflow: TextOverflow.ellipsis,
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getTypeLabel(GoalType type, AppLocalizations l10n) {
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

  Future<void> _createGoal() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final authState = ref.read(authNotifierProvider);
    final userId = authState.value?.user?.uid;
    
    if (userId == null) {
      setState(() => _isLoading = false);
      return;
    }

    if (widget.goal != null) {
      // Editar objetivo existente
      final updatedGoal = widget.goal!.copyWith(
        title: _titleController.text,
        description: _descriptionController.text.isEmpty 
            ? null 
            : _descriptionController.text,
        type: _selectedType,
        frequency: _selectedFrequency,
        targetValue: double.parse(_targetValueController.text),
        unit: _unitController.text.isEmpty ? null : _unitController.text,
      );
      final success = await ref.read(goalsNotifierProvider.notifier).updateGoal(updatedGoal);
      
      setState(() => _isLoading = false);
      
      if (mounted) {
        if (success) {
          Navigator.pop(context);
          widget.onGoalCreated();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Error updating goal')),
          );
        }
      }
      return;
    }

    // Crear nuevo objetivo
    final goal = GoalEntity(
      userId: userId,
      title: _titleController.text,
      description: _descriptionController.text.isEmpty 
          ? null 
          : _descriptionController.text,
      type: _selectedType,
      frequency: _selectedFrequency,
      targetValue: double.parse(_targetValueController.text),
      unit: _unitController.text.isEmpty ? null : _unitController.text,
      createdAt: DateTime.now(),
    );

    final success = await ref.read(goalsNotifierProvider.notifier).createGoal(goal);

    setState(() => _isLoading = false);

    if (mounted) {
      if (success) {
        Navigator.pop(context);
        widget.onGoalCreated();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error creating goal')),
        );
      }
    }
  }
}
