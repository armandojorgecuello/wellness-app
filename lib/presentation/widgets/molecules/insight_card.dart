import 'package:flutter/material.dart';
import '../../../config/theme.dart';
import '../../../config/constants.dart';
import '../../../utils/responsive.dart';
import '../../../utils/formatters.dart';
import '../../../utils/haptic_feedback_helper.dart';
import '../../../domain/entities/insight_entity.dart';

class InsightCard extends StatelessWidget {
  final InsightEntity insight;
  final VoidCallback? onTap;
  
  const InsightCard({
    super.key,
    required this.insight,
    this.onTap,
  });

  Color _getCategoryColor() {
    // Determinar color según el contenido del insight
    final mainInsight = insight.mainInsight.toLowerCase();
    
    if (mainInsight.contains('emocion') || 
        mainInsight.contains('ánimo') || 
        mainInsight.contains('mood') ||
        mainInsight.contains('sentimiento')) {
      return AppTheme.emotionColor; // Ámbar suave
    } else if (mainInsight.contains('salud') || 
               mainInsight.contains('sueño') || 
               mainInsight.contains('ejercicio') ||
               mainInsight.contains('health') ||
               mainInsight.contains('sleep') ||
               mainInsight.contains('exercise')) {
      return AppTheme.healthColor; // Verde suave
    } else if (mainInsight.contains('finanza') || 
               mainInsight.contains('gasto') || 
               mainInsight.contains('dinero') ||
               mainInsight.contains('finance') ||
               mainInsight.contains('expense') ||
               mainInsight.contains('money')) {
      return AppTheme.financeColor; // Azul suave
    } else if (mainInsight.contains('estrés') || 
               mainInsight.contains('stress') ||
               mainInsight.contains('ansiedad') ||
               mainInsight.contains('anxiety')) {
      return AppTheme.stressColor; // Rosa suave
    }
    
    // Color por defecto (accent)
    return AppTheme.accentColor;
  }

  @override
  Widget build(BuildContext context) {
    final padding = context.getResponsivePadding();
    final categoryColor = _getCategoryColor();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final backgroundColor = AppTheme.getCategoryBackgroundColor(
      insight.mainInsight,
      isDark: isDark,
    );
    
    return Hero(
      tag: 'insight_${insight.id ?? insight.timestamp.millisecondsSinceEpoch}',
      child: Card(
        margin: EdgeInsets.only(bottom: padding),
        color: backgroundColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusL),
          side: BorderSide(
            color: categoryColor.withValues(alpha: isDark ? 0.3 : 0.2),
            width: 1,
          ),
        ),
        child: InkWell(
          onTap: () {
            if (onTap != null) {
              HapticFeedbackHelper.lightImpact();
              onTap!();
            }
          },
          borderRadius: BorderRadius.circular(AppConstants.radiusL),
          child: Padding(
          padding: EdgeInsets.all(padding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: categoryColor.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.auto_awesome,
                      color: categoryColor,
                      size: context.isMobile ? 18 : 20,
                    ),
                  ),
                  const SizedBox(width: AppConstants.paddingS),
                  Text(
                    Formatters.formatRelativeDate(insight.timestamp),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontSize: context.getResponsiveFontSize(
                        mobile: 12,
                        tablet: 13,
                        desktop: 14,
                      ),
                      color: AppTheme.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              SizedBox(height: padding / 2),
              Text(
                insight.mainInsight,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: context.getResponsiveFontSize(
                    mobile: 14,
                    tablet: 15,
                    desktop: 16,
                  ),
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
      ),
    );
  }
}
