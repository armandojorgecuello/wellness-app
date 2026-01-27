import 'package:flutter/material.dart';
import '../../../config/constants.dart';
import '../../../config/theme.dart';

class ChipSelector extends StatefulWidget {
  final String title;
  final List<String> options;
  final List<String> selectedOptions;
  final Color selectedColor;
  final ValueChanged<String> onSelectionChanged;
  
  const ChipSelector({
    super.key,
    required this.title,
    required this.options,
    required this.selectedOptions,
    required this.selectedColor,
    required this.onSelectionChanged,
  });

  @override
  State<ChipSelector> createState() => _ChipSelectorState();
}

class _ChipSelectorState extends State<ChipSelector>
    with SingleTickerProviderStateMixin {
  String? _lastTappedOption;
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeOut,
      ),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          _animationController.reverse();
        }
      });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _handleChipTap(String option) {
    setState(() => _lastTappedOption = option);
    _animationController.forward(from: 0.0);
    widget.onSelectionChanged(option);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.title,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppConstants.paddingS),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: widget.options.map((option) {
            final isSelected = widget.selectedOptions.contains(option);
            final isAnimating = _lastTappedOption == option;
            
            return AnimatedBuilder(
              animation: _scaleAnimation,
              builder: (context, child) {
                final scale = isAnimating ? _scaleAnimation.value : 1.0;
                return Transform.scale(
                  scale: scale,
                  child: FilterChip(
                    label: Text(option),
                    selected: isSelected,
                    selectedColor: widget.selectedColor.withValues(alpha: 0.3),
                    labelStyle: TextStyle(
                      color: isSelected ? widget.selectedColor : AppTheme.textPrimary,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                    ),
                    onSelected: (_) => _handleChipTap(option),
                  ),
                );
              },
            );
          }).toList(),
        ),
      ],
    );
  }
}
