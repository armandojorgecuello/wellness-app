import 'package:flutter/material.dart';
import '../../../config/theme.dart';
import '../../../config/constants.dart';

class PatternItem extends StatelessWidget {
  final String pattern;
  
  const PatternItem({
    super.key,
    required this.pattern,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppConstants.paddingS),
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.paddingM,
        vertical: AppConstants.paddingS,
      ),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: BorderRadius.circular(AppConstants.radiusM),
      ),
      child: Row(
        children: [
          const Icon(Icons.circle, size: 8, color: AppTheme.accentColor),
          const SizedBox(width: AppConstants.paddingS),
          Expanded(
            child: Text(
              pattern,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}
