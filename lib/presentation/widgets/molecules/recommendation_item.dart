import 'package:flutter/material.dart';
import 'package:wellness_app/l10n/app_localizations.dart';
import '../../../config/theme.dart';
import '../../../config/constants.dart';

class RecommendationItem extends StatelessWidget {
  final dynamic recommendation;
  
  const RecommendationItem({
    super.key,
    required this.recommendation,
  });

  Color _getPriorityColor(BuildContext context, String priority) {
    final l10n = AppLocalizations.of(context)!;
    final priorityLower = priority.toLowerCase();
    if (priorityLower == l10n.high.toLowerCase() || priorityLower == 'alta' || priorityLower == 'high') {
      return Colors.red;
    } else if (priorityLower == l10n.medium.toLowerCase() || priorityLower == 'media' || priorityLower == 'medium') {
      return Colors.orange;
    } else if (priorityLower == l10n.low.toLowerCase() || priorityLower == 'baja' || priorityLower == 'low') {
      return Colors.green;
    }
    return AppTheme.primaryColor;
  }

  @override
  Widget build(BuildContext context) {
    final priorityColor = _getPriorityColor(context, recommendation.priority);
    
    return Container(
      margin: const EdgeInsets.only(bottom: AppConstants.paddingM),
      padding: const EdgeInsets.all(AppConstants.paddingM),
      decoration: BoxDecoration(
        color: priorityColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppConstants.radiusM),
        border: Border.all(
          color: priorityColor.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.check_circle_outline,
                size: 20,
                color: priorityColor,
              ),
              const SizedBox(width: AppConstants.paddingS),
              Expanded(
                child: Text(
                  recommendation.area.toUpperCase(),
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: priorityColor,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppConstants.paddingS,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: priorityColor.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(AppConstants.radiusS),
                ),
                child: Text(
                  recommendation.priority.toUpperCase(),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: priorityColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.paddingS),
          Text(
            recommendation.action,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
          if (recommendation.reason.isNotEmpty) ...[
            const SizedBox(height: AppConstants.paddingS),
            Text(
              recommendation.reason,
              style: Theme.of(context).textTheme.bodySmall,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }
}
