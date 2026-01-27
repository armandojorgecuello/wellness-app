import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wellness_app/l10n/app_localizations.dart';
import '../../../config/constants.dart';
import '../../../domain/entities/habit_entity.dart';
import '../../../services/notification_service.dart';
import '../../providers/goals_provider.dart';
import '../../providers/auth_provider.dart';

class CreateHabitDialog extends ConsumerStatefulWidget {
  final VoidCallback onHabitCreated;
  final HabitEntity? habit;

  const CreateHabitDialog({
    super.key,
    required this.onHabitCreated,
    this.habit,
  });

  @override
  ConsumerState<CreateHabitDialog> createState() => _CreateHabitDialogState();
}

class _CreateHabitDialogState extends ConsumerState<CreateHabitDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  
  HabitType _selectedType = HabitType.custom;
  TimeOfDay? _reminderTime;
  bool _isLoading = false;
  bool _hasReminder = false;

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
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
                      widget.habit != null ? l10n.editHabit : l10n.createHabit,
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
                        controller: _nameController,
                        decoration: InputDecoration(
                          labelText: l10n.habitName,
                          prefixIcon: const Icon(Icons.label),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return l10n.pleaseEnter(l10n.habitName);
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
                      // Tags con mejor manejo de espacio y colores visibles
                      Wrap(
                        spacing: AppConstants.paddingS,
                        runSpacing: AppConstants.paddingS,
                        alignment: WrapAlignment.start,
                        children: HabitType.values.map((type) {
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
                      SwitchListTile(
                        title: Text(
                          l10n.setReminder,
                          overflow: TextOverflow.ellipsis,
                        ),
                        value: _hasReminder,
                        onChanged: (value) {
                          setState(() {
                            _hasReminder = value;
                            if (!value) _reminderTime = null;
                          });
                        },
                        contentPadding: EdgeInsets.zero,
                      ),
                      if (_hasReminder) ...[
                        const SizedBox(height: AppConstants.paddingS),
                        ListTile(
                          title: Text(
                            l10n.reminderTime,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: Text(
                            _reminderTime != null
                                ? '${_reminderTime!.hour.toString().padLeft(2, '0')}:${_reminderTime!.minute.toString().padLeft(2, '0')}'
                                : l10n.reminderTime,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: const Icon(Icons.access_time),
                          onTap: () async {
                            final time = await showTimePicker(
                              context: context,
                              initialTime: _reminderTime ?? TimeOfDay.now(),
                            );
                            if (time != null) {
                              setState(() => _reminderTime = time);
                            }
                          },
                          contentPadding: EdgeInsets.zero,
                        ),
                      ],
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
                      onPressed: _isLoading ? null : _createHabit,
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

  String _getTypeLabel(HabitType type, AppLocalizations l10n) {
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

  Future<void> _createHabit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final authState = ref.read(authNotifierProvider);
    final userId = authState.value?.user?.uid;
    
    if (userId == null) {
      setState(() => _isLoading = false);
      return;
    }

    if (widget.habit != null) {
      // Editar hábito existente
      final updatedHabit = widget.habit!.copyWith(
        name: _nameController.text,
        description: _descriptionController.text.isEmpty 
            ? null 
            : _descriptionController.text,
        type: _selectedType,
        reminderHour: _hasReminder && _reminderTime != null 
            ? _reminderTime!.hour 
            : null,
        reminderMinute: _hasReminder && _reminderTime != null 
            ? _reminderTime!.minute 
            : null,
      );
      final success = await ref.read(habitsNotifierProvider.notifier).updateHabit(updatedHabit);
      
      setState(() => _isLoading = false);
      
      if (mounted) {
        if (success) {
          Navigator.pop(context);
          widget.onHabitCreated();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Error updating habit')),
          );
        }
      }
      return;
    }

    // Crear nuevo hábito
    final habit = HabitEntity(
      userId: userId,
      name: _nameController.text,
      description: _descriptionController.text.isEmpty 
          ? null 
          : _descriptionController.text,
      type: _selectedType,
      createdAt: DateTime.now(),
      reminderHour: _hasReminder && _reminderTime != null 
          ? _reminderTime!.hour 
          : null,
      reminderMinute: _hasReminder && _reminderTime != null 
          ? _reminderTime!.minute 
          : null,
    );

    final success = await ref.read(habitsNotifierProvider.notifier).createHabit(habit);

    setState(() => _isLoading = false);

    if (mounted) {
      if (success) {
        Navigator.pop(context);
        widget.onHabitCreated();
        
        // Programar recordatorio si está configurado
        if (_hasReminder && _reminderTime != null) {
          await _scheduleReminder(habit.id!, habit.name);
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error creating habit')),
        );
      }
    }
  }

  Future<void> _scheduleReminder(String habitId, String habitName) async {
    if (_reminderTime == null) return;
    
    try {
      final notificationService = NotificationService();
      await notificationService.initialize();
      
      // Usar el ID del hábito como ID de notificación
      final notificationId = habitId.hashCode;
      
      await notificationService.scheduleDailyNotification(
        id: notificationId,
        title: 'Recordatorio de hábito',
        body: 'Es hora de: $habitName',
        hour: _reminderTime!.hour,
        minute: _reminderTime!.minute,
        payload: habitId,
      );
    } catch (e) {
      debugPrint('Error scheduling reminder: $e');
    }
  }
}
