import 'package:flutter/material.dart';
import 'package:wellness_app/l10n/app_localizations.dart';
import '../../../config/theme.dart';
import '../../../config/constants.dart';
import '../../../utils/responsive.dart';
import '../../../utils/formatters.dart';
import '../../../domain/entities/insight_entity.dart';
import '../molecules/insight_section.dart';
import '../molecules/correlation_item.dart';
import '../molecules/pattern_item.dart';
import '../molecules/recommendation_item.dart';

class InsightExpansionCard extends StatelessWidget {
  final InsightEntity insight;
  
  const InsightExpansionCard({
    super.key,
    required this.insight,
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
    final categoryColor = _getCategoryColor();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final backgroundColor = AppTheme.getCategoryBackgroundColor(
      insight.mainInsight,
      isDark: isDark,
    );
    
    return Card(
      margin: EdgeInsets.only(bottom: context.getResponsivePadding() * 1.5),
      elevation: 2,
      color: backgroundColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.radiusL),
        side: BorderSide(
          color: categoryColor.withValues(alpha: isDark ? 0.3 : 0.2),
          width: 1,
        ),
      ),
      child: ExpansionTile(
        leading: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: categoryColor.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(Icons.auto_awesome, color: categoryColor, size: 20),
        ),
        title: Text(
          Formatters.formatRelativeDate(insight.timestamp),
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          insight.mainInsight,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w500,
          ),
        ),
        childrenPadding: const EdgeInsets.symmetric(
          horizontal: AppConstants.paddingL,
          vertical: AppConstants.paddingM,
        ),
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(AppConstants.paddingL),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 300),
                  child: SingleChildScrollView(
                    child: InsightSection(
                      title: AppLocalizations.of(context)!.mainInsight,
                      content: insight.mainInsight,
                      icon: Icons.lightbulb,
                    ),
                  ),
                ),
                if (insight.correlations.isNotEmpty) ...[
                  const SizedBox(height: AppConstants.paddingL),
                  InsightSection(
                    title: AppLocalizations.of(context)!.correlations,
                    icon: Icons.trending_up,
                    children: insight.correlations.map((correlation) => 
                      CorrelationItem(correlation: correlation)
                    ).toList(),
                  ),
                ],
                if (insight.patterns.isNotEmpty) ...[
                  const SizedBox(height: AppConstants.paddingL),
                  InsightSection(
                    title: AppLocalizations.of(context)!.identifiedPatterns,
                    icon: Icons.pattern,
                    children: insight.patterns.map((pattern) => 
                      PatternItem(pattern: pattern)
                    ).toList(),
                  ),
                ],
                if (insight.recommendations.isNotEmpty) ...[
                  const SizedBox(height: AppConstants.paddingL),
                  InsightSection(
                    title: AppLocalizations.of(context)!.recommendations,
                    icon: Icons.recommend,
                    children: insight.recommendations.map((rec) => 
                      RecommendationItem(recommendation: rec)
                    ).toList(),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
