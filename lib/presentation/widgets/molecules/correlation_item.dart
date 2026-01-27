import 'package:flutter/material.dart';
import 'package:wellness_app/l10n/app_localizations.dart';
import '../../../config/theme.dart';
import '../../../config/constants.dart';

class CorrelationItem extends StatelessWidget {
  final dynamic correlation;
  
  const CorrelationItem({
    super.key,
    required this.correlation,
  });

  Color _getStrengthColor(BuildContext context, String strength) {
    final l10n = AppLocalizations.of(context)!;
    final strengthLower = strength.toLowerCase();
    if (strengthLower == l10n.high.toLowerCase() || strengthLower == 'alta' || strengthLower == 'high') {
      return Colors.red;
    } else if (strengthLower == l10n.medium.toLowerCase() || strengthLower == 'media' || strengthLower == 'medium') {
      return Colors.orange;
    } else if (strengthLower == l10n.low.toLowerCase() || strengthLower == 'baja' || strengthLower == 'low') {
      return Colors.green;
    }
    return AppTheme.primaryColor;
  }

  @override
  Widget build(BuildContext context) {
    final strengthColor = _getStrengthColor(context, correlation.strength);
    
    return Container(
      margin: const EdgeInsets.only(bottom: AppConstants.paddingM),
      padding: const EdgeInsets.all(AppConstants.paddingM),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: BorderRadius.circular(AppConstants.radiusM),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppConstants.paddingS,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: strengthColor.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(AppConstants.radiusS),
                ),
                child: Text(
                  correlation.strength.toUpperCase(),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: strengthColor,
                  ),
                ),
              ),
              const SizedBox(width: AppConstants.paddingS),
              Expanded(
                child: Text(
                  correlation.type,
                  style: Theme.of(context).textTheme.titleSmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.paddingS),
          Text(
            correlation.description,
            style: Theme.of(context).textTheme.bodyMedium,
            maxLines: 5,
            overflow: TextOverflow.ellipsis,
          ),
          if (correlation.impact.isNotEmpty) ...[
            const SizedBox(height: AppConstants.paddingS),
            Text(
              AppLocalizations.of(context)!.impact(correlation.impact),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
