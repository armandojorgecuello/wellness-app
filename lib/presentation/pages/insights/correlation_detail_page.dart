import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../config/theme.dart';
import '../../../config/constants.dart';
import '../../../domain/entities/correlation_data_entity.dart';
import '../../../utils/statistics_utils.dart';
import '../../widgets/molecules/correlation_scatter_plot.dart';
import '../../widgets/molecules/correlation_strength_indicator.dart';

class CorrelationDetailPage extends ConsumerWidget {
  final CorrelationDataEntity correlation;

  const CorrelationDetailPage({
    super.key,
    required this.correlation,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${correlation.labelX} vs ${correlation.labelY}'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.paddingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSummaryCard(context),
            const SizedBox(height: AppConstants.paddingL),
            CorrelationScatterPlot(correlation: correlation),
            const SizedBox(height: AppConstants.paddingL),
            _buildStrengthCard(context),
            const SizedBox(height: AppConstants.paddingL),
            _buildInsightsCard(context),
            const SizedBox(height: AppConstants.paddingL),
            _buildDataSummaryCard(context),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.paddingL),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _buildMetricBadge(
                    context, correlation.labelX, correlation.metricX),
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: AppConstants.paddingM),
                  child: Icon(
                    _getDirectionIcon(),
                    color: _getDirectionColor(),
                    size: 28,
                  ),
                ),
                _buildMetricBadge(
                    context, correlation.labelY, correlation.metricY),
              ],
            ),
            const SizedBox(height: AppConstants.paddingL),
            Text(
              correlation.descriptionEs,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricBadge(BuildContext context, String label, String metric) {
    final color = _getColorForMetric(metric);

    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(AppConstants.paddingM),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Column(
          children: [
            Icon(
              _getIconForMetric(metric),
              color: color,
              size: 32,
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStrengthCard(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.paddingL),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Análisis Estadístico',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: AppConstants.paddingL),
            CorrelationStrengthIndicator(
              coefficient: correlation.coefficient,
              strength: correlation.strength,
              direction: correlation.direction,
            ),
            const SizedBox(height: AppConstants.paddingL),
            const Divider(),
            const SizedBox(height: AppConstants.paddingM),
            _buildStatRow(
              context,
              'Coeficiente de Pearson',
              correlation.coefficient.toStringAsFixed(4),
            ),
            _buildStatRow(
              context,
              'Tamaño de muestra',
              '${correlation.sampleSize} días',
            ),
            _buildStatRow(
              context,
              'Significancia estadística',
              correlation.isSignificant ? 'Sí' : 'No',
              valueColor:
                  correlation.isSignificant ? AppTheme.healthColor : AppTheme.stressColor,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatRow(BuildContext context, String label, String value,
      {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: valueColor,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildInsightsCard(BuildContext context) {
    final recommendations = _getRecommendations();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.paddingL),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.lightbulb,
                  color: AppTheme.emotionColor,
                ),
                const SizedBox(width: 8),
                Text(
                  'Insights Accionables',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.paddingL),
            ...recommendations.map((rec) => _buildRecommendationItem(context, rec)),
          ],
        ),
      ),
    );
  }

  Widget _buildRecommendationItem(
      BuildContext context, Map<String, dynamic> recommendation) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppConstants.paddingM),
      child: Container(
        padding: const EdgeInsets.all(AppConstants.paddingM),
        decoration: BoxDecoration(
          color: (recommendation['color'] as Color).withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: (recommendation['color'] as Color).withValues(alpha: 0.3),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              recommendation['icon'] as IconData,
              color: recommendation['color'] as Color,
              size: 24,
            ),
            const SizedBox(width: AppConstants.paddingM),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    recommendation['title'] as String,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    recommendation['description'] as String,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDataSummaryCard(BuildContext context) {
    if (correlation.dataPoints.isEmpty) return const SizedBox.shrink();

    final xValues = correlation.dataPoints.map((p) => p.valueX).toList();
    final yValues = correlation.dataPoints.map((p) => p.valueY).toList();

    final avgX = StatisticsUtils.mean(xValues);
    final avgY = StatisticsUtils.mean(yValues);
    final stdX = StatisticsUtils.standardDeviation(xValues);
    final stdY = StatisticsUtils.standardDeviation(yValues);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.paddingL),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Resumen de Datos',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: AppConstants.paddingL),
            Row(
              children: [
                Expanded(
                  child: _buildDataColumn(
                    context,
                    correlation.labelX,
                    _getColorForMetric(correlation.metricX),
                    avgX,
                    stdX,
                  ),
                ),
                const SizedBox(width: AppConstants.paddingM),
                Expanded(
                  child: _buildDataColumn(
                    context,
                    correlation.labelY,
                    _getColorForMetric(correlation.metricY),
                    avgY,
                    stdY,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDataColumn(
    BuildContext context,
    String label,
    Color color,
    double avg,
    double std,
  ) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.paddingM),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Promedio: ${avg.toStringAsFixed(2)}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          Text(
            'Desv. Est.: ${std.toStringAsFixed(2)}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  List<Map<String, dynamic>> _getRecommendations() {
    final recommendations = <Map<String, dynamic>>[];
    final isPositive = correlation.direction == CorrelationDirection.positive;
    final isStrong = correlation.strength == CorrelationStrength.strong;

    // Based on metric combination
    if (_involvesMetrics('sleepHours', 'moodLevel')) {
      if (isPositive) {
        recommendations.add({
          'icon': Icons.bedtime,
          'color': AppTheme.healthColor,
          'title': 'Prioriza el sueño',
          'description':
              'Mantener un horario de sueño consistente mejora significativamente tu estado de ánimo.',
        });
      }
    }

    if (_involvesMetrics('exerciseMinutes', 'stressLevel')) {
      recommendations.add({
        'icon': Icons.fitness_center,
        'color': AppTheme.healthColor,
        'title': isPositive ? 'Ajusta la intensidad' : 'Continúa ejercitándote',
        'description': isPositive
            ? 'Considera actividades de menor intensidad como yoga o caminatas.'
            : 'El ejercicio regular está ayudando a manejar tu estrés.',
      });
    }

    if (_involvesMetrics('totalSpent', 'stressLevel')) {
      recommendations.add({
        'icon': Icons.account_balance_wallet,
        'color': AppTheme.financeColor,
        'title': 'Gestión financiera',
        'description': isPositive
            ? 'Considera crear un presupuesto para reducir el estrés financiero.'
            : 'Tu manejo de finanzas está contribuyendo a tu bienestar.',
      });
    }

    // General recommendations based on strength
    if (isStrong) {
      recommendations.add({
        'icon': Icons.trending_up,
        'color': AppTheme.primaryColor,
        'title': 'Correlación fuerte detectada',
        'description':
            'Esta relación es significativa. Pequeños cambios en ${correlation.labelX} pueden tener un impacto notable en ${correlation.labelY}.',
      });
    }

    if (recommendations.isEmpty) {
      recommendations.add({
        'icon': Icons.analytics,
        'color': AppTheme.secondaryColor,
        'title': 'Sigue monitoreando',
        'description':
            'Continúa registrando datos para obtener insights más precisos sobre esta relación.',
      });
    }

    return recommendations;
  }

  bool _involvesMetrics(String metric1, String metric2) {
    return (correlation.metricX == metric1 && correlation.metricY == metric2) ||
        (correlation.metricX == metric2 && correlation.metricY == metric1);
  }

  IconData _getDirectionIcon() {
    switch (correlation.direction) {
      case CorrelationDirection.positive:
        return Icons.trending_up;
      case CorrelationDirection.negative:
        return Icons.trending_down;
      case CorrelationDirection.none:
        return Icons.trending_flat;
    }
  }

  Color _getDirectionColor() {
    switch (correlation.direction) {
      case CorrelationDirection.positive:
        return AppTheme.healthColor;
      case CorrelationDirection.negative:
        return AppTheme.stressColor;
      case CorrelationDirection.none:
        return AppTheme.textSecondary;
    }
  }

  Color _getColorForMetric(String metric) {
    switch (metric) {
      case 'moodLevel':
        return AppTheme.emotionColor;
      case 'sleepHours':
      case 'exerciseMinutes':
        return AppTheme.healthColor;
      case 'stressLevel':
        return AppTheme.stressColor;
      case 'totalSpent':
        return AppTheme.financeColor;
      default:
        return AppTheme.primaryColor;
    }
  }

  IconData _getIconForMetric(String metric) {
    switch (metric) {
      case 'moodLevel':
        return Icons.mood;
      case 'sleepHours':
        return Icons.bedtime;
      case 'exerciseMinutes':
        return Icons.fitness_center;
      case 'stressLevel':
        return Icons.psychology;
      case 'totalSpent':
        return Icons.account_balance_wallet;
      default:
        return Icons.analytics;
    }
  }
}
