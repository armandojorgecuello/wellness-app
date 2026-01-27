import 'package:flutter/material.dart';
import '../../../config/theme.dart';
import '../../../config/constants.dart';

class CorrelationHeatmap extends StatelessWidget {
  final List<List<double>> correlationMatrix;
  final List<String> labels;
  final Function(int row, int col)? onCellTap;

  const CorrelationHeatmap({
    super.key,
    required this.correlationMatrix,
    required this.labels,
    this.onCellTap,
  });

  @override
  Widget build(BuildContext context) {
    if (correlationMatrix.isEmpty || labels.isEmpty) {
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
            Text(
              'Matriz de Correlaciones',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: AppConstants.paddingS),
            Text(
              'Toca una celda para ver detalles',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: AppConstants.paddingM),
            _buildMatrix(context),
            const SizedBox(height: AppConstants.paddingM),
            _buildLegend(context),
          ],
        ),
      ),
    );
  }

  Widget _buildMatrix(BuildContext context) {
    final size = labels.length;
    final cellSize = (MediaQuery.of(context).size.width - 120) / size;
    final clampedCellSize = cellSize.clamp(40.0, 60.0);

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row with labels
          Row(
            children: [
              const SizedBox(width: 60), // Empty corner
              ...labels.map((label) => SizedBox(
                    width: clampedCellSize,
                    child: RotatedBox(
                      quarterTurns: -1,
                      child: Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: Text(
                          label,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.w500,
                              ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  )),
            ],
          ),
          const SizedBox(height: 8),
          // Matrix rows
          ...List.generate(size, (row) {
            return Row(
              children: [
                // Row label
                SizedBox(
                  width: 60,
                  child: Text(
                    labels[row],
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                // Matrix cells
                ...List.generate(size, (col) {
                  final value = correlationMatrix[row][col];
                  final isDiagonal = row == col;

                  return GestureDetector(
                    onTap: isDiagonal
                        ? null
                        : () => onCellTap?.call(row, col),
                    child: Container(
                      width: clampedCellSize,
                      height: clampedCellSize,
                      margin: const EdgeInsets.all(1),
                      decoration: BoxDecoration(
                        color: _getCellColor(value, isDiagonal),
                        borderRadius: BorderRadius.circular(4),
                        border: isDiagonal
                            ? Border.all(
                                color: AppTheme.textSecondary.withValues(alpha: 0.3),
                                width: 1,
                              )
                            : null,
                      ),
                      child: Center(
                        child: Text(
                          isDiagonal ? '-' : value.toStringAsFixed(2),
                          style: TextStyle(
                            color: _getTextColor(value, isDiagonal),
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ],
            );
          }),
        ],
      ),
    );
  }

  Color _getCellColor(double value, bool isDiagonal) {
    if (isDiagonal) {
      return AppTheme.textSecondary.withValues(alpha: 0.1);
    }

    // Map -1 to 1 range to color
    // Negative: red, Zero: white, Positive: green
    if (value > 0) {
      return AppTheme.healthColor.withValues(alpha: value.abs() * 0.7 + 0.1);
    } else if (value < 0) {
      return AppTheme.stressColor.withValues(alpha: value.abs() * 0.7 + 0.1);
    } else {
      return Colors.grey.withValues(alpha: 0.1);
    }
  }

  Color _getTextColor(double value, bool isDiagonal) {
    if (isDiagonal) {
      return AppTheme.textSecondary;
    }

    final absValue = value.abs();
    if (absValue > 0.5) {
      return Colors.white;
    }
    return AppTheme.textPrimary;
  }

  Widget _buildLegend(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: AppConstants.paddingM,
      runSpacing: AppConstants.paddingS,
      children: [
        _buildLegendItem(context, AppTheme.stressColor, '-1 (Negativa)'),
        _buildLegendItem(context, Colors.grey.shade300, '0'),
        _buildLegendItem(context, AppTheme.healthColor, '+1 (Positiva)'),
      ],
    );
  }

  Widget _buildLegendItem(BuildContext context, Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}
