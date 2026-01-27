import 'package:flutter/material.dart';
import '../../../config/theme.dart';
import '../../../config/constants.dart';
import '../../../utils/statistics_utils.dart';

class CorrelationStrengthIndicator extends StatelessWidget {
  final double coefficient;
  final CorrelationStrength strength;
  final CorrelationDirection direction;
  final bool showLabel;
  final bool compact;

  const CorrelationStrengthIndicator({
    super.key,
    required this.coefficient,
    required this.strength,
    required this.direction,
    this.showLabel = true,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    if (compact) {
      return _buildCompact(context);
    }
    return _buildFull(context);
  }

  Widget _buildCompact(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: _getStrengthColor().withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _getStrengthColor().withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _getDirectionIcon(),
            size: 14,
            color: _getStrengthColor(),
          ),
          const SizedBox(width: 4),
          Text(
            coefficient.toStringAsFixed(2),
            style: TextStyle(
              color: _getStrengthColor(),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFull(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            _buildDirectionIcon(context),
            const SizedBox(width: AppConstants.paddingS),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Correlación ${strength.label}',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  Text(
                    direction.label,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: _getStrengthColor(),
                        ),
                  ),
                ],
              ),
            ),
            Text(
              'r = ${coefficient.toStringAsFixed(2)}',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: _getStrengthColor(),
                  ),
            ),
          ],
        ),
        if (showLabel) ...[
          const SizedBox(height: AppConstants.paddingM),
          _buildStrengthBar(context),
        ],
      ],
    );
  }

  Widget _buildDirectionIcon(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: _getStrengthColor().withValues(alpha: 0.1),
        shape: BoxShape.circle,
      ),
      child: Icon(
        _getDirectionIcon(),
        color: _getStrengthColor(),
        size: 24,
      ),
    );
  }

  Widget _buildStrengthBar(BuildContext context) {
    final absCoefficient = coefficient.abs();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Fuerza de correlación',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            Text(
              '${(absCoefficient * 100).toInt()}%',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: absCoefficient,
            backgroundColor: AppTheme.textSecondary.withValues(alpha: 0.1),
            valueColor: AlwaysStoppedAnimation<Color>(_getStrengthColor()),
            minHeight: 8,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildStrengthLabel(context, 'Débil', CorrelationStrength.weak),
            _buildStrengthLabel(
                context, 'Moderada', CorrelationStrength.moderate),
            _buildStrengthLabel(context, 'Fuerte', CorrelationStrength.strong),
          ],
        ),
      ],
    );
  }

  Widget _buildStrengthLabel(
      BuildContext context, String label, CorrelationStrength targetStrength) {
    final isActive = strength == targetStrength;

    return Text(
      label,
      style: Theme.of(context).textTheme.bodySmall?.copyWith(
            fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
            color: isActive ? _getStrengthColor() : AppTheme.textSecondary,
          ),
    );
  }

  IconData _getDirectionIcon() {
    switch (direction) {
      case CorrelationDirection.positive:
        return Icons.trending_up;
      case CorrelationDirection.negative:
        return Icons.trending_down;
      case CorrelationDirection.none:
        return Icons.trending_flat;
    }
  }

  Color _getStrengthColor() {
    switch (strength) {
      case CorrelationStrength.strong:
        if (direction == CorrelationDirection.positive) {
          return AppTheme.healthColor;
        } else if (direction == CorrelationDirection.negative) {
          return AppTheme.stressColor;
        }
        return AppTheme.primaryColor;
      case CorrelationStrength.moderate:
        return AppTheme.emotionColor;
      case CorrelationStrength.weak:
        return AppTheme.textSecondary;
    }
  }
}

/// A simple badge showing correlation strength
class CorrelationBadge extends StatelessWidget {
  final CorrelationStrength strength;
  final CorrelationDirection direction;

  const CorrelationBadge({
    super.key,
    required this.strength,
    required this.direction,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: _getColor().withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _getIcon(),
            size: 12,
            color: _getColor(),
          ),
          const SizedBox(width: 4),
          Text(
            strength.label,
            style: TextStyle(
              color: _getColor(),
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  IconData _getIcon() {
    switch (direction) {
      case CorrelationDirection.positive:
        return Icons.arrow_upward;
      case CorrelationDirection.negative:
        return Icons.arrow_downward;
      case CorrelationDirection.none:
        return Icons.remove;
    }
  }

  Color _getColor() {
    switch (strength) {
      case CorrelationStrength.strong:
        return direction == CorrelationDirection.positive
            ? AppTheme.healthColor
            : AppTheme.stressColor;
      case CorrelationStrength.moderate:
        return AppTheme.emotionColor;
      case CorrelationStrength.weak:
        return AppTheme.textSecondary;
    }
  }
}
