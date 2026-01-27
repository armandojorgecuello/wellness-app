import 'package:flutter/material.dart';
import '../../../config/theme.dart';
import '../../../utils/responsive.dart';

class AppHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? avatar;
  final List<Widget>? actions;
  
  const AppHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.avatar,
    this.actions,
  });

  @override
  Widget build(BuildContext context) {
    final spacing = context.getResponsivePadding();
    
    return Row(
      children: [
        if (avatar != null) ...[
          avatar!,
          SizedBox(width: spacing),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                  fontSize: context.getResponsiveFontSize(
                    mobile: 20,
                    tablet: 22,
                    desktop: 24,
                  ),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              if (subtitle != null) ...[
                SizedBox(height: spacing / 4),
                Text(
                  subtitle!,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppTheme.textSecondary,
                    fontSize: context.getResponsiveFontSize(
                      mobile: 14,
                      tablet: 15,
                      desktop: 16,
                    ),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ],
          ),
        ),
        if (actions != null) ...actions!,
      ],
    );
  }
}
