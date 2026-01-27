import 'package:flutter/material.dart';
import '../../../utils/responsive.dart';

class SliderField extends StatelessWidget {
  final String label;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final Color activeColor;
  final ValueChanged<double> onChanged;
  final String Function(double) formatValue;
  final String Function(double)? getEmoji; // Función opcional para obtener emoji
  
  const SliderField({
    super.key,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.activeColor,
    required this.onChanged,
    required this.formatValue,
    this.getEmoji,
  });

  @override
  Widget build(BuildContext context) {
    final emoji = getEmoji != null ? getEmoji!(value) : null;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontSize: context.getResponsiveFontSize(
              mobile: 14,
              tablet: 15,
              desktop: 16,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            if (emoji != null) ...[
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                child: Text(
                  emoji,
                  style: const TextStyle(fontSize: 32),
                ),
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Slider(
                value: value,
                min: min,
                max: max,
                divisions: divisions,
                label: formatValue(value),
                activeColor: activeColor,
                onChanged: onChanged,
              ),
            ),
            if (emoji == null) ...[
              const SizedBox(width: 12),
              Container(
                width: 40,
                alignment: Alignment.center,
                child: Text(
                  formatValue(value),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: activeColor,
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}
