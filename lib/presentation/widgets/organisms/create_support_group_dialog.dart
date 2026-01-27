import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wellness_app/l10n/app_localizations.dart';
import '../../../config/theme.dart';
import '../../../models/support_group.dart';
import '../../providers/auth_provider.dart';
import '../../providers/community_provider.dart';

class CreateSupportGroupDialog extends ConsumerStatefulWidget {
  final VoidCallback onGroupCreated;

  const CreateSupportGroupDialog({
    super.key,
    required this.onGroupCreated,
  });

  @override
  ConsumerState<CreateSupportGroupDialog> createState() => _CreateSupportGroupDialogState();
}

class _CreateSupportGroupDialogState extends ConsumerState<CreateSupportGroupDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  GroupCategory _selectedCategory = GroupCategory.general;
  bool _isPublic = true;
  bool _isLoading = false;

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

        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 500, maxHeight: 600),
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
                          l10n.createGroup,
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

                // Form
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TextFormField(
                            controller: _nameController,
                            decoration: InputDecoration(
                              labelText: l10n.groupName,
                              prefixIcon: const Icon(Icons.group),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return l10n.pleaseEnter(l10n.groupName);
                              }
                              if (value.trim().length < 3) {
                                return 'El nombre debe tener al menos 3 caracteres';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _descriptionController,
                            decoration: InputDecoration(
                              labelText: l10n.description,
                              prefixIcon: const Icon(Icons.description),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            maxLines: 4,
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
                          const SizedBox(height: 16),
                          Text(
                            l10n.category,
                            style: theme.textTheme.titleSmall,
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            alignment: WrapAlignment.start,
                            children: GroupCategory.values.map((category) {
                              final isSelected = _selectedCategory == category;
                              return FilterChip(
                                label: Text(
                                  _getCategoryLabel(category, l10n),
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 1,
                                  style: TextStyle(
                                    color: isSelected
                                        ? Colors.white
                                        : AppTheme.textPrimary,
                                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                                    fontSize: 14,
                                  ),
                                ),
                                selected: isSelected,
                                onSelected: (selected) {
                                  if (selected) {
                                    setState(() => _selectedCategory = category);
                                  }
                                },
                                backgroundColor: AppTheme.surfaceColor,
                                selectedColor: AppTheme.primaryColor,
                                checkmarkColor: Colors.white,
                                side: BorderSide(
                                  color: isSelected
                                      ? AppTheme.primaryColor
                                      : AppTheme.textSecondary.withValues(alpha: 0.3),
                                  width: 1,
                                ),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 16),
                          SwitchListTile(
                            title: Text(l10n.publicGroup),
                            subtitle: Text(l10n.publicGroupDescription),
                            value: _isPublic,
                            onChanged: (value) {
                              setState(() => _isPublic = value);
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Actions
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text(l10n.cancel),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: _isLoading ? null : () => _createGroup(userId),
                        child: _isLoading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : Text(l10n.save),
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

  String _getCategoryLabel(GroupCategory category, AppLocalizations l10n) {
    switch (category) {
      case GroupCategory.fitness:
        return l10n.fitness;
      case GroupCategory.nutrition:
        return l10n.nutrition;
      case GroupCategory.sleep:
        return l10n.sleep;
      case GroupCategory.stress:
        return l10n.stress;
      case GroupCategory.finance:
        return l10n.finance;
      case GroupCategory.mindfulness:
        return l10n.mindfulness;
      case GroupCategory.general:
        return l10n.general;
    }
  }

  Future<void> _createGroup(String userId) async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final group = SupportGroup(
      name: _nameController.text.trim(),
      description: _descriptionController.text.trim(),
      category: _selectedCategory,
      creatorId: userId,
      createdAt: DateTime.now(),
      isPublic: _isPublic,
      memberIds: [userId], // El creador se agrega automáticamente
      membersCount: 1,
    );

    try {
      await ref.read(groupActionsProvider.notifier).createGroup(group);

      if (mounted) {
        Navigator.pop(context);
        widget.onGroupCreated();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.groupCreated),
            backgroundColor: AppTheme.accentColor,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.errorCreatingGroup),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }
}
