import 'package:flutter/material.dart';
import '../../../utils/responsive.dart';

class SectionTitle extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onActionPressed;
  
  const SectionTitle({
    super.key,
    required this.title,
    this.actionLabel,
    this.onActionPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.displayMedium?.copyWith(
              fontSize: context.getResponsiveFontSize(
                mobile: 24,
                tablet: 28,
                desktop: 32,
              ),
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (actionLabel != null && onActionPressed != null)
          TextButton(
            onPressed: onActionPressed,
            child: Text(
              actionLabel!,
              style: TextStyle(
                fontSize: context.getResponsiveFontSize(
                  mobile: 14,
                  tablet: 15,
                  desktop: 16,
                ),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
      ],
    );
  }
}
