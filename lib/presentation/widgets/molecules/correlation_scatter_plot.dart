import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../config/theme.dart';
import '../../../config/constants.dart';
import '../../../domain/entities/correlation_data_entity.dart';
import '../../../utils/statistics_utils.dart';

class CorrelationScatterPlot extends StatelessWidget {
  final CorrelationDataEntity correlation;
  final Color? colorX;
  final Color? colorY;
  final bool showTrendLine;
  final bool isInteractive;
  final Function(CorrelationDataPoint)? onPointTap;

  const CorrelationScatterPlot({
    super.key,
    required this.correlation,
    this.colorX,
    this.colorY,
    this.showTrendLine = true,
    this.isInteractive = true,
    this.onPointTap,
  });

  Color get _primaryColor => colorX ?? _getColorForMetric(correlation.metricX);
  Color get _secondaryColor =>
      colorY ?? _getColorForMetric(correlation.metricY);

  @override
  Widget build(BuildContext context) {
    if (correlation.dataPoints.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.paddingL),
          child: Center(
            child: Text(
              'No hay datos para mostrar',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.paddingL),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context),
            const SizedBox(height: AppConstants.paddingM),
            SizedBox(
              height: 250,
              child: _buildChart(context),
            ),
            const SizedBox(height: AppConstants.paddingS),
            _buildLegend(context),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${correlation.labelX} vs ${correlation.labelY}',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                'r = ${correlation.coefficient.toStringAsFixed(2)} • ${correlation.strength.label}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: _getStrengthColor(correlation.strength),
                    ),
              ),
            ],
          ),
        ),
        _buildDirectionIndicator(context),
      ],
    );
  }

  Widget _buildDirectionIndicator(BuildContext context) {
    IconData icon;
    Color color;

    switch (correlation.direction) {
      case CorrelationDirection.positive:
        icon = Icons.trending_up;
        color = AppTheme.healthColor;
        break;
      case CorrelationDirection.negative:
        icon = Icons.trending_down;
        color = AppTheme.stressColor;
        break;
      case CorrelationDirection.none:
        icon = Icons.trending_flat;
        color = AppTheme.textSecondary;
        break;
    }

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(icon, color: color, size: 24),
    );
  }

  Widget _buildChart(BuildContext context) {
    final xValues =
        correlation.dataPoints.map((p) => p.valueX).toList();
    final yValues =
        correlation.dataPoints.map((p) => p.valueY).toList();

    final minX = xValues.reduce((a, b) => a < b ? a : b);
    final maxX = xValues.reduce((a, b) => a > b ? a : b);
    final minY = yValues.reduce((a, b) => a < b ? a : b);
    final maxY = yValues.reduce((a, b) => a > b ? a : b);

    final paddingX = (maxX - minX) * 0.1;
    final paddingY = (maxY - minY) * 0.1;
    
    // Calcular intervalos, asegurando que nunca sean 0
    final rangeX = maxX - minX;
    final rangeY = maxY - minY;
    final horizontalInterval = rangeY > 0 ? rangeY / 4 : 1.0;
    final verticalInterval = rangeX > 0 ? rangeX / 4 : 1.0;

    return ScatterChart(
      ScatterChartData(
        minX: minX - paddingX,
        maxX: maxX + paddingX,
        minY: minY - paddingY,
        maxY: maxY + paddingY,
        scatterSpots: _buildScatterSpots(),
        gridData: FlGridData(
          show: true,
          drawHorizontalLine: true,
          drawVerticalLine: true,
          horizontalInterval: horizontalInterval,
          verticalInterval: verticalInterval,
          getDrawingHorizontalLine: (value) => FlLine(
            color: AppTheme.textSecondary.withValues(alpha: 0.1),
            strokeWidth: 1,
          ),
          getDrawingVerticalLine: (value) => FlLine(
            color: AppTheme.textSecondary.withValues(alpha: 0.1),
            strokeWidth: 1,
          ),
        ),
        titlesData: FlTitlesData(
          show: true,
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          bottomTitles: AxisTitles(
            axisNameWidget: Text(
              correlation.labelX,
              style: TextStyle(
                color: _primaryColor,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
            axisNameSize: 24,
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 30,
              getTitlesWidget: (value, meta) {
                return Text(
                  value.toStringAsFixed(1),
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 10,
                  ),
                );
              },
            ),
          ),
          leftTitles: AxisTitles(
            axisNameWidget: RotatedBox(
              quarterTurns: -1,
              child: Text(
                correlation.labelY,
                style: TextStyle(
                  color: _secondaryColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            axisNameSize: 24,
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              getTitlesWidget: (value, meta) {
                return Text(
                  value.toStringAsFixed(1),
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 10,
                  ),
                );
              },
            ),
          ),
        ),
        borderData: FlBorderData(
          show: true,
          border: Border(
            bottom: BorderSide(
                color: AppTheme.textSecondary.withValues(alpha: 0.2)),
            left: BorderSide(
                color: AppTheme.textSecondary.withValues(alpha: 0.2)),
          ),
        ),
        scatterTouchData: ScatterTouchData(
          enabled: isInteractive,
          touchTooltipData: ScatterTouchTooltipData(
            tooltipBgColor: AppTheme.primaryColor,
          ),
          handleBuiltInTouches: true,
        ),
        showingTooltipIndicators: const [],
      ),
    );
  }

  List<ScatterSpot> _buildScatterSpots() {
    final spots = <ScatterSpot>[];

    for (int i = 0; i < correlation.dataPoints.length; i++) {
      final point = correlation.dataPoints[i];
      spots.add(
        ScatterSpot(
          point.valueX,
          point.valueY,
          dotPainter: FlDotCirclePainter(
            radius: 6,
            color: _getGradientColor(i / correlation.dataPoints.length),
            strokeWidth: 2,
            strokeColor: Colors.white,
          ),
        ),
      );
    }

    return spots;
  }

  Color _getGradientColor(double position) {
    return Color.lerp(_primaryColor, _secondaryColor, position) ??
        _primaryColor;
  }

  Widget _buildLegend(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildLegendItem(context, _primaryColor, correlation.labelX),
        const SizedBox(width: AppConstants.paddingL),
        _buildLegendItem(context, _secondaryColor, correlation.labelY),
      ],
    );
  }

  Widget _buildLegendItem(BuildContext context, Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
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

  Color _getStrengthColor(CorrelationStrength strength) {
    switch (strength) {
      case CorrelationStrength.strong:
        return AppTheme.healthColor;
      case CorrelationStrength.moderate:
        return AppTheme.emotionColor;
      case CorrelationStrength.weak:
        return AppTheme.textSecondary;
    }
  }
}
