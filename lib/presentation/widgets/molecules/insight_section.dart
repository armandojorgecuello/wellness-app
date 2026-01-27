import 'package:flutter/material.dart';
import '../../../config/theme.dart';
import '../../../config/constants.dart';

class InsightSection extends StatelessWidget {
  final String title;
  final String? content;
  final IconData icon;
  final List<Widget>? children;
  
  const InsightSection({
    super.key,
    required this.title,
    this.content,
    required this.icon,
    this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 20, color: AppTheme.primaryColor),
            const SizedBox(width: AppConstants.paddingS),
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppConstants.paddingM),
        if (content != null)
          Text(
            content!,
            style: Theme.of(context).textTheme.bodyMedium,
            maxLines: 10,
            overflow: TextOverflow.ellipsis,
          ),
        if (children != null) ...children!,
      ],
    );
  }
}
