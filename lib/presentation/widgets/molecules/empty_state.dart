import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../config/theme.dart';
import '../../../utils/responsive.dart';

enum EmptyStateType {
  insights,
  goals,
  habits,
  challenges,
  community,
  generic,
}

class EmptyState extends StatelessWidget {
  final IconData? icon;
  final String title;
  final String message;
  final Widget? action;
  final EmptyStateType type;
  
  const EmptyState({
    super.key,
    this.icon,
    required this.title,
    required this.message,
    this.action,
    this.type = EmptyStateType.generic,
  });

  String _getSvgPath() {
    switch (type) {
      case EmptyStateType.insights:
        return 'assets/icons/empty_insights.svg';
      case EmptyStateType.goals:
        return 'assets/icons/empty_goals.svg';
      case EmptyStateType.habits:
        return 'assets/icons/empty_habits.svg';
      case EmptyStateType.challenges:
        return 'assets/icons/empty_challenges.svg';
      case EmptyStateType.community:
        return 'assets/icons/empty_community.svg';
      case EmptyStateType.generic:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final padding = context.getResponsivePadding();
    final iconSize = context.isMobile ? 120.0 : 150.0;
    final svgPath = _getSvgPath();
    
    return Card(
      child: Padding(
        padding: EdgeInsets.all(padding * 1.5),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (svgPath.isNotEmpty)
              SvgPicture.asset(
                svgPath,
                width: iconSize,
                height: iconSize,
                colorFilter: ColorFilter.mode(
                  AppTheme.primaryColor.withValues(alpha: 0.6),
                  BlendMode.srcIn,
                ),
              )
            else if (icon != null)
              Icon(
                icon,
                size: iconSize * 0.4,
                color: AppTheme.textSecondary,
              ),
            SizedBox(height: padding),
            Text(
              title,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontSize: context.getResponsiveFontSize(
                  mobile: 16,
                  tablet: 18,
                  desktop: 20,
                ),
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: padding / 2),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppTheme.textSecondary,
                fontSize: context.getResponsiveFontSize(
                  mobile: 14,
                  tablet: 15,
                  desktop: 16,
                ),
              ),
            ),
            if (action != null) ...[
              SizedBox(height: padding),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}
