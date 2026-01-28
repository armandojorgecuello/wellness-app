import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../config/theme.dart';
import '../../../config/constants.dart';
import '../../../domain/entities/correlation_data_entity.dart';
import '../../../utils/statistics_utils.dart';
import '../../providers/correlation_provider.dart';
import '../molecules/correlation_scatter_plot.dart';
import '../molecules/correlation_strength_indicator.dart';

class CorrelationExplorer extends ConsumerStatefulWidget {
  final String userId;

  const CorrelationExplorer({
    super.key,
    required this.userId,
  });

  @override
  ConsumerState<CorrelationExplorer> createState() =>
      _CorrelationExplorerState();
}

class _CorrelationExplorerState extends ConsumerState<CorrelationExplorer> {
  String? _selectedMetricX;
  String? _selectedMetricY;

  @override
  void initState() {
    super.initState();
    _selectedMetricX = CorrelationMetric.availableMetrics[0].id;
    _selectedMetricY = CorrelationMetric.availableMetrics[1].id;
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(correlationNotifierProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(context),
        const SizedBox(height: AppConstants.paddingL),
        _buildMetricSelectors(context),
        const SizedBox(height: AppConstants.paddingL),
        if (state.isLoading)
          const Center(child: CircularProgressIndicator())
        else
          _buildCorrelationView(context, state),
      ],
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppTheme.secondaryColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(
            Icons.compare_arrows,
            color: AppTheme.secondaryColor,
            size: 24,
          ),
        ),
        const SizedBox(width: AppConstants.paddingM),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Explorador de Correlaciones',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                'Compara dos métricas para ver su relación',
                style: Theme.of(context).textTheme.bodySmall,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMetricSelectors(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.paddingM),
        child: Row(
          children: [
            Expanded(
              child: _buildMetricDropdown(
                context,
                'Métrica X',
                _selectedMetricX,
                (value) => setState(() => _selectedMetricX = value),
                excludeMetric: _selectedMetricY,
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: AppConstants.paddingM),
              child: Icon(
                Icons.sync_alt,
                color: AppTheme.textSecondary,
              ),
            ),
            Expanded(
              child: _buildMetricDropdown(
                context,
                'Métrica Y',
                _selectedMetricY,
                (value) => setState(() => _selectedMetricY = value),
                excludeMetric: _selectedMetricX,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricDropdown(
    BuildContext context,
    String label,
    String? selectedValue,
    Function(String?) onChanged, {
    String? excludeMetric,
  }) {
    final availableMetrics = CorrelationMetric.availableMetrics
        .where((m) => m.id != excludeMetric)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w500,
              ),
        ),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          initialValue: selectedValue,
          isExpanded: true,
          decoration: InputDecoration(
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          selectedItemBuilder: (BuildContext context) {
            return availableMetrics.map((metric) {
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _getColorForMetric(metric.id),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      metric.labelEs,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              );
            }).toList();
          },
          items: availableMetrics.map((metric) {
            return DropdownMenuItem(
              value: metric.id,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _getColorForMetric(metric.id),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      metric.labelEs,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _buildCorrelationView(
      BuildContext context, CorrelationAnalysisState state) {
    if (_selectedMetricX == null || _selectedMetricY == null) {
      return const SizedBox.shrink();
    }

    final correlation = ref
        .read(correlationNotifierProvider.notifier)
        .getCorrelation(_selectedMetricX!, _selectedMetricY!);

    if (correlation == null) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.paddingL),
          child: Column(
            children: [
              const Icon(
                Icons.info_outline,
                color: AppTheme.textSecondary,
                size: 48,
              ),
              const SizedBox(height: AppConstants.paddingM),
              Text(
                'No hay datos suficientes para esta combinación',
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: [
        CorrelationScatterPlot(correlation: correlation),
        const SizedBox(height: AppConstants.paddingM),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppConstants.paddingL),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CorrelationStrengthIndicator(
                  coefficient: correlation.coefficient,
                  strength: correlation.strength,
                  direction: correlation.direction,
                ),
                const SizedBox(height: AppConstants.paddingL),
                const Divider(),
                const SizedBox(height: AppConstants.paddingM),
                _buildInsightSection(context, correlation),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInsightSection(
      BuildContext context, CorrelationDataEntity correlation) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(
              Icons.lightbulb_outline,
              color: AppTheme.emotionColor,
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              'Insight',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
        ),
        const SizedBox(height: AppConstants.paddingS),
        Text(
          correlation.descriptionEs,
          style: Theme.of(context).textTheme.bodyMedium,
          maxLines: 5,
          overflow: TextOverflow.ellipsis,
        ),
        if (correlation.isSignificant) ...[
          const SizedBox(height: AppConstants.paddingM),
          _buildActionableInsight(context, correlation),
        ],
      ],
    );
  }

  Widget _buildActionableInsight(
      BuildContext context, CorrelationDataEntity correlation) {
    final recommendation = _getRecommendation(correlation);

    return Container(
      padding: const EdgeInsets.all(AppConstants.paddingM),
      decoration: BoxDecoration(
        color: AppTheme.accentColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.accentColor.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.tips_and_updates,
            color: AppTheme.accentColor,
            size: 24,
          ),
          const SizedBox(width: AppConstants.paddingM),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Recomendación',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppTheme.accentColor,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  recommendation,
                  style: Theme.of(context).textTheme.bodySmall,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _getRecommendation(CorrelationDataEntity correlation) {
    final metrics = '${correlation.metricX}_${correlation.metricY}';
    final isPositive = correlation.direction == CorrelationDirection.positive;

    switch (metrics) {
      case 'sleepHours_moodLevel':
      case 'moodLevel_sleepHours':
        return isPositive
            ? 'Mantén un horario de sueño consistente para mejorar tu ánimo.'
            : 'Considera revisar tus hábitos de sueño.';

      case 'exerciseMinutes_moodLevel':
      case 'moodLevel_exerciseMinutes':
        return isPositive
            ? 'El ejercicio está mejorando tu estado de ánimo. ¡Sigue así!'
            : 'Intenta incorporar actividad física moderada.';

      case 'stressLevel_sleepHours':
      case 'sleepHours_stressLevel':
        return isPositive
            ? 'Practica técnicas de relajación antes de dormir.'
            : 'Tu sueño está ayudando a manejar el estrés.';

      case 'exerciseMinutes_stressLevel':
      case 'stressLevel_exerciseMinutes':
        return isPositive
            ? 'Considera actividades de menor intensidad como yoga.'
            : 'El ejercicio te está ayudando a reducir el estrés.';

      case 'totalSpent_stressLevel':
      case 'stressLevel_totalSpent':
        return isPositive
            ? 'Revisa tu presupuesto para reducir el estrés financiero.'
            : 'Tu manejo financiero está contribuyendo a tu bienestar.';

      default:
        return 'Continúa monitoreando estas métricas para obtener más insights.';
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
}
