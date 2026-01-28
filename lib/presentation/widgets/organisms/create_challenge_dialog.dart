import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wellness_app/l10n/app_localizations.dart';
import '../../../config/theme.dart';
import '../../../models/weekly_challenge.dart';
import '../../../services/challenge_validator.dart';
import '../../../utils/error_dialog.dart';
import '../../providers/auth_provider.dart';
import '../../providers/community_provider.dart';

class CreateChallengeDialog extends ConsumerStatefulWidget {
  final VoidCallback onChallengeCreated;

  const CreateChallengeDialog({
    super.key,
    required this.onChallengeCreated,
  });

  @override
  ConsumerState<CreateChallengeDialog> createState() => _CreateChallengeDialogState();
}

class _CreateChallengeDialogState extends ConsumerState<CreateChallengeDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _targetValueController = TextEditingController();
  final _unitController = TextEditingController();
  
  ChallengeType _selectedType = ChallengeType.custom;
  DateTime _startDate = DateTime.now();
  DateTime _endDate = DateTime.now().add(const Duration(days: 7));
  bool _isLoading = false;
  String? _validationError;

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
    final authState = ref.watch(authNotifierProvider);

    return authState.when(
      data: (state) {
        if (state.user == null) {
          return const Dialog(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: CircularProgressIndicator(),
            ),
          );
        }

        final userId = state.user!.uid;
        final suggestions = ChallengeValidator.getHealthySuggestions(_selectedType);

        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 500, maxHeight: 700),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.createChallenge,
                          style: theme.textTheme.titleLarge,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                ),
                const Divider(),

                // Tipo de desafío (siempre visible)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerHighest.withAlpha((0.3 * 255).round()),
                    border: Border(
                      bottom: BorderSide(
                        color: Theme.of(context).dividerColor,
                        width: 1,
                      ),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.category,
                            size: 18,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            l10n.type,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: ChallengeType.values.map((type) {
                            final isSelected = _selectedType == type;
                            return FilterChip(
                              label: Text(
                                _getTypeLabel(type, l10n),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: isSelected
                                      ? AppTheme.primaryColor
                                      : Theme.of(context).colorScheme.onSurface,
                                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                                ),
                              ),
                              selected: isSelected,
                              onSelected: (selected) {
                                if (selected) {
                                  setState(() {
                                    _selectedType = type;
                                    final newSuggestions = ChallengeValidator.getHealthySuggestions(type);
                                    _targetValueController.text = newSuggestions['suggested_daily'].toString();
                                    _unitController.text = newSuggestions['unit'] as String;
                                  });
                                }
                              },
                              selectedColor: AppTheme.primaryColor.withValues(alpha: 0.2),
                              checkmarkColor: AppTheme.primaryColor,
                              backgroundColor: Theme.of(context).colorScheme.surface,
                              side: BorderSide(
                                color: isSelected
                                    ? AppTheme.primaryColor
                                    : Theme.of(context).colorScheme.outline.withValues(alpha: 0.5),
                                width: isSelected ? 2 : 1,
                              ),
                              avatar: isSelected
                                  ? const Icon(
                                      Icons.check_circle,
                                      size: 18,
                                      color: AppTheme.primaryColor,
                                    )
                                  : null,
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ),
                ),

                // Form (scrollable)
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Validation Error
                          if (_validationError != null) ...[
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.red.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.red),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.error_outline, color: Colors.red, size: 20),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      _validationError!,
                                      style: const TextStyle(color: Colors.red, fontSize: 12),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                          ],

                          // Healthy Suggestions
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppTheme.accentColor.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: AppTheme.accentColor.withValues(alpha: 0.3),
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(Icons.lightbulb_outline, color: AppTheme.accentColor, size: 20),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    suggestions['description'] as String,
                                    style: const TextStyle(fontSize: 12),
                                    maxLines: 3,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),

                          // Título
                          TextFormField(
                            controller: _titleController,
                            decoration: InputDecoration(
                              labelText: l10n.goalTitle,
                              hintText: 'Ej: Caminar 10,000 pasos diarios',
                              prefixIcon: const Icon(Icons.title),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              filled: true,
                              fillColor: Theme.of(context).colorScheme.surface,
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return l10n.pleaseEnter(l10n.goalTitle);
                              }
                              if (value.trim().length < 5) {
                                return 'El título debe tener al menos 5 caracteres';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),

                          // Descripción
                          TextFormField(
                            controller: _descriptionController,
                            decoration: InputDecoration(
                              labelText: l10n.description,
                              hintText: 'Describe el desafío y sus objetivos...',
                              prefixIcon: const Icon(Icons.description),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              filled: true,
                              fillColor: Theme.of(context).colorScheme.surface,
                            ),
                            maxLines: 3,
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return l10n.pleaseEnter(l10n.description);
                              }
                              if (value.trim().length < 10) {
                                return 'La descripción debe tener al menos 10 caracteres';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 20),

                          // Valor objetivo y unidad
                          Row(
                            children: [
                              Expanded(
                                flex: 2,
                                child: TextFormField(
                                  controller: _targetValueController,
                                  decoration: InputDecoration(
                                    labelText: l10n.targetValue,
                                    hintText: 'Ej: 10000',
                                    prefixIcon: const Icon(Icons.track_changes),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    filled: true,
                                    fillColor: Theme.of(context).colorScheme.surface,
                                  ),
                                  keyboardType: TextInputType.number,
                                  validator: (value) {
                                    if (value == null || value.trim().isEmpty) {
                                      return l10n.pleaseEnter(l10n.targetValue);
                                    }
                                    if (double.tryParse(value) == null || double.parse(value) <= 0) {
                                      return 'Ingresa un valor válido mayor que cero';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                flex: 1,
                                child: TextFormField(
                                  controller: _unitController,
                                  decoration: InputDecoration(
                                    labelText: l10n.unit,
                                    hintText: 'Ej: pasos',
                                    prefixIcon: const Icon(Icons.straighten),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    filled: true,
                                    fillColor: Theme.of(context).colorScheme.surface,
                                  ),
                                  validator: (value) {
                                    if (value == null || value.trim().isEmpty) {
                                      return l10n.pleaseEnter(l10n.unit);
                                    }
                                    return null;
                                  },
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),

                          // Fechas
                          Container(
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.surface,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
                              ),
                            ),
                            child: Column(
                              children: [
                                ListTile(
                                  leading: const Icon(Icons.calendar_today, size: 20),
                                  title: const Text(
                                    'Fecha de inicio',
                                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                                  ),
                                  subtitle: Text(
                                    _formatDate(_startDate),
                                    style: theme.textTheme.bodyLarge,
                                  ),
                                  trailing: const Icon(Icons.chevron_right),
                                  onTap: () => _selectStartDate(context),
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                ),
                                const Divider(height: 1),
                                ListTile(
                                  leading: const Icon(Icons.event, size: 20),
                                  title: const Text(
                                    'Fecha de fin',
                                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                                  ),
                                  subtitle: Text(
                                    _formatDate(_endDate),
                                    style: theme.textTheme.bodyLarge,
                                  ),
                                  trailing: const Icon(Icons.chevron_right),
                                  onTap: () => _selectEndDate(context),
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Actions
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    border: Border(
                      top: BorderSide(
                        color: Theme.of(context).dividerColor,
                        width: 1,
                      ),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: Text(
                            l10n.cancel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : () => _createChallenge(userId),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : Text(
                                  l10n.save,
                                  maxLines: 1,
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
      },
      loading: () => const Dialog(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: CircularProgressIndicator(),
        ),
      ),
      error: (_, __) => Dialog(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error, color: Colors.red, size: 48),
              const SizedBox(height: 16),
              Text(l10n.errorLoadingData),
            ],
          ),
        ),
      ),
    );
  }

  String _getTypeLabel(ChallengeType type, AppLocalizations l10n) {
    switch (type) {
      case ChallengeType.steps:
        return l10n.steps;
      case ChallengeType.sleep:
        return l10n.sleep;
      case ChallengeType.meditation:
        return l10n.meditation;
      case ChallengeType.checkIn:
        return l10n.checkIn;
      case ChallengeType.savings:
        return l10n.savings;
      case ChallengeType.hydration:
        return l10n.hydration;
      case ChallengeType.custom:
        return l10n.custom;
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  Future<void> _selectStartDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        _startDate = picked;
        if (_endDate.isBefore(_startDate) || _endDate.isAtSameMomentAs(_startDate)) {
          _endDate = _startDate.add(const Duration(days: 1));
        }
      });
    }
  }

  Future<void> _selectEndDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _endDate,
      firstDate: _startDate.add(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() => _endDate = picked);
    }
  }

  Future<void> _createChallenge(String userId) async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _validationError = null;
    });

    final challenge = WeeklyChallenge(
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      type: _selectedType,
      targetValue: double.parse(_targetValueController.text),
      unit: _unitController.text.trim(),
      startDate: _startDate,
      endDate: _endDate,
      isActive: true,
      creatorId: userId,
    );

    // Validar el desafío
    final validation = ChallengeValidator.validate(challenge);
    if (!validation.isValid) {
      setState(() {
        _isLoading = false;
        _validationError = validation.errorMessage;
      });
      return;
    }

    try {
      await ref.read(challengeActionsProvider.notifier).createChallenge(challenge);

      if (mounted) {
        Navigator.pop(context);
        widget.onChallengeCreated();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.challengeCreated),
            backgroundColor: AppTheme.accentColor,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _validationError = e.toString().replaceAll('Exception: ', '');
        });
        ErrorDialog.show(
          context,
          title: AppLocalizations.of(context)!.error,
          message: AppLocalizations.of(context)!.errorCreatingChallenge,
          details: e.toString().replaceAll('Exception: ', ''),
          onRetry: () => _createChallenge(userId),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }
}
