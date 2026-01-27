import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../config/theme.dart';
import '../../../config/constants.dart';
import '../../../domain/entities/correlation_data_entity.dart';
import '../../providers/correlation_provider.dart';
import '../molecules/correlation_heatmap.dart';
import '../molecules/correlation_strength_indicator.dart';

class AdvancedCorrelationSection extends ConsumerStatefulWidget {
  final String userId;
  final Function(CorrelationDataEntity)? onCorrelationTap;

  const AdvancedCorrelationSection({
    super.key,
    required this.userId,
    this.onCorrelationTap,
  });

  @override
  ConsumerState<AdvancedCorrelationSection> createState() =>
      _AdvancedCorrelationSectionState();
}

class _AdvancedCorrelationSectionState
    extends ConsumerState<AdvancedCorrelationSection> {
  int _selectedPeriod = 30;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadCorrelations();
    });
  }

  void _loadCorrelations() {
    ref
        .read(correlationNotifierProvider.notifier)
        .calculateCorrelations(widget.userId, days: _selectedPeriod);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(correlationNotifierProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(context),
        const SizedBox(height: AppConstants.paddingM),
        _buildPeriodSelector(context),
        const SizedBox(height: AppConstants.paddingL),
        if (state.isLoading)
          _buildLoading(context)
        else if (state.errorMessage != null)
          _buildError(context, state.errorMessage!)
        else if (state.correlations.isEmpty)
          _buildEmpty(context)
        else ...[
          CorrelationHeatmap(
            correlationMatrix: state.correlationMatrix,
            labels: state.matrixLabels,
            onCellTap: (row, col) => _onHeatmapCellTap(state, row, col),
          ),
          const SizedBox(height: AppConstants.paddingL),
          _buildSignificantCorrelations(context, state),
        ],
      ],
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppTheme.primaryColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(
            Icons.insights,
            color: AppTheme.primaryColor,
            size: 24,
          ),
        ),
        const SizedBox(width: AppConstants.paddingM),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Análisis de Correlaciones',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                'Descubre cómo se relacionan tus métricas',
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

  Widget _buildPeriodSelector(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          Text(
            'Período:',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(width: AppConstants.paddingM),
          _buildPeriodChip(context, 7, '7 días'),
          const SizedBox(width: AppConstants.paddingS),
          _buildPeriodChip(context, 14, '14 días'),
          const SizedBox(width: AppConstants.paddingS),
          _buildPeriodChip(context, 30, '30 días'),
        ],
      ),
    );
  }

  Widget _buildPeriodChip(BuildContext context, int days, String label) {
    final isSelected = _selectedPeriod == days;

    return ChoiceChip(
      label: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      selected: isSelected,
      onSelected: (selected) {
        if (selected) {
          setState(() {
            _selectedPeriod = days;
          });
          _loadCorrelations();
        }
      },
      selectedColor: AppTheme.primaryColor.withValues(alpha: 0.2),
      labelStyle: TextStyle(
        color: isSelected ? AppTheme.primaryColor : AppTheme.textSecondary,
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
      ),
    );
  }

  Widget _buildLoading(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(AppConstants.paddingXL),
        child: Column(
          children: [
            CircularProgressIndicator(),
            SizedBox(height: AppConstants.paddingM),
            Text(
              'Calculando correlaciones...',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildError(BuildContext context, String message) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.paddingL),
        child: Column(
          children: [
            const Icon(
              Icons.error_outline,
              color: AppTheme.stressColor,
              size: 48,
            ),
            const SizedBox(height: AppConstants.paddingM),
            Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppConstants.paddingM),
            ElevatedButton.icon(
              onPressed: _loadCorrelations,
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.paddingL),
        child: Column(
          children: [
            const Icon(
              Icons.analytics_outlined,
              color: AppTheme.textSecondary,
              size: 48,
            ),
            const SizedBox(height: AppConstants.paddingM),
            Text(
              'No hay suficientes datos',
              style: Theme.of(context).textTheme.titleMedium,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppConstants.paddingS),
            Text(
              'Continúa registrando tu bienestar diario para ver correlaciones entre tus métricas.',
              style: Theme.of(context).textTheme.bodySmall,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSignificantCorrelations(
      BuildContext context, CorrelationAnalysisState state) {
    final significantCorrelations = state.significantCorrelations;

    if (significantCorrelations.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.paddingL),
          child: Row(
            children: [
              const Icon(
                Icons.info_outline,
                color: AppTheme.textSecondary,
              ),
              const SizedBox(width: AppConstants.paddingM),
              Expanded(
                child: Text(
                  'No se encontraron correlaciones significativas en este período.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Correlaciones Significativas',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: AppConstants.paddingS),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${significantCorrelations.length}',
                style: const TextStyle(
                  color: AppTheme.primaryColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppConstants.paddingM),
        ...significantCorrelations.take(5).map((correlation) {
          return Padding(
            padding: const EdgeInsets.only(bottom: AppConstants.paddingS),
            child: _buildCorrelationCard(context, correlation),
          );
        }),
      ],
    );
  }

  Widget _buildCorrelationCard(
      BuildContext context, CorrelationDataEntity correlation) {
    return Card(
      child: InkWell(
        onTap: () => widget.onCorrelationTap?.call(correlation),
        borderRadius: BorderRadius.circular(AppConstants.radiusL),
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.paddingM),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Flexible(
                          child: Text(
                            correlation.labelX,
                            style:
                                Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: _getColorForMetric(correlation.metricX),
                                    ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const Icon(Icons.sync_alt, size: 16),
                        Flexible(
                          child: Text(
                            correlation.labelY,
                            style:
                                Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: _getColorForMetric(correlation.metricY),
                                    ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      correlation.descriptionEs,
                      style: Theme.of(context).textTheme.bodySmall,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppConstants.paddingM),
              CorrelationStrengthIndicator(
                coefficient: correlation.coefficient,
                strength: correlation.strength,
                direction: correlation.direction,
                compact: true,
              ),
              const SizedBox(width: AppConstants.paddingS),
              const Icon(
                Icons.chevron_right,
                color: AppTheme.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _onHeatmapCellTap(CorrelationAnalysisState state, int row, int col) {
    if (row == col) return;

    const metrics = CorrelationMetric.availableMetrics;
    final metricX = metrics[row].id;
    final metricY = metrics[col].id;

    final correlation = ref
        .read(correlationNotifierProvider.notifier)
        .getCorrelation(metricX, metricY);

    if (correlation != null) {
      widget.onCorrelationTap?.call(correlation);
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
