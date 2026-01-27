import 'package:flutter/material.dart';
import 'package:wellness_app/l10n/app_localizations.dart';
import '../../../config/theme.dart';
import '../../../models/support_group.dart';

class SupportGroupCard extends StatelessWidget {
  final SupportGroup group;
  final String currentUserId;
  final VoidCallback? onTap;
  final VoidCallback? onJoin;
  final VoidCallback? onLeave;

  const SupportGroupCard({
    super.key,
    required this.group,
    required this.currentUserId,
    this.onTap,
    this.onJoin,
    this.onLeave,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isMember = group.isMember(currentUserId);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Group Image
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: _getCategoryColor(group.category).withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: group.imageUrl != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          group.imageUrl!,
                          fit: BoxFit.cover,
                        ),
                      )
                    : Icon(
                        _getCategoryIcon(group.category),
                        color: _getCategoryColor(group.category),
                        size: 28,
                      ),
              ),
              const SizedBox(width: 12),

              // Group Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      group.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      group.description,
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 13,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(
                          Icons.people,
                          size: 16,
                          color: AppTheme.textSecondary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${group.membersCount} ${l10n.members}',
                          style: const TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: _getCategoryColor(group.category).withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            _getCategoryName(group.category, l10n),
                            style: TextStyle(
                              color: _getCategoryColor(group.category),
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Join/Leave Button
              if (!isMember && onJoin != null)
                ElevatedButton(
                  onPressed: onJoin,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: Text(l10n.join),
                )
              else if (isMember)
                const Icon(
                  Icons.check_circle,
                  color: AppTheme.primaryColor,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getCategoryColor(GroupCategory category) {
    switch (category) {
      case GroupCategory.fitness:
        return Colors.orange;
      case GroupCategory.nutrition:
        return Colors.green;
      case GroupCategory.sleep:
        return Colors.indigo;
      case GroupCategory.stress:
        return Colors.purple;
      case GroupCategory.finance:
        return Colors.teal;
      case GroupCategory.mindfulness:
        return Colors.blue;
      case GroupCategory.general:
        return AppTheme.primaryColor;
    }
  }

  IconData _getCategoryIcon(GroupCategory category) {
    switch (category) {
      case GroupCategory.fitness:
        return Icons.fitness_center;
      case GroupCategory.nutrition:
        return Icons.restaurant;
      case GroupCategory.sleep:
        return Icons.bedtime;
      case GroupCategory.stress:
        return Icons.self_improvement;
      case GroupCategory.finance:
        return Icons.account_balance_wallet;
      case GroupCategory.mindfulness:
        return Icons.spa;
      case GroupCategory.general:
        return Icons.groups;
    }
  }

  String _getCategoryName(GroupCategory category, AppLocalizations l10n) {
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
}
