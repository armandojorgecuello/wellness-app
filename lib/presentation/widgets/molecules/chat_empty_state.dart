import 'package:flutter/material.dart';
import 'package:wellness_app/l10n/app_localizations.dart';
import '../../../config/theme.dart';
import '../../../utils/responsive.dart';

class ChatEmptyState extends StatelessWidget {
  const ChatEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(context.getResponsivePadding() * 2),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(context.getResponsivePadding() * 2),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.smart_toy,
                size: context.isMobile ? 64 : 80,
                color: AppTheme.primaryColor,
              ),
            ),
            SizedBox(height: context.getResponsivePadding() * 2),
            Text(
              AppLocalizations.of(context)!.chatGreeting,
              style: Theme.of(context).textTheme.displaySmall?.copyWith(
                fontSize: context.getResponsiveFontSize(
                  mobile: 20,
                  tablet: 24,
                  desktop: 28,
                ),
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: context.getResponsivePadding()),
            Text(
              AppLocalizations.of(context)!.chatDescription,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: AppTheme.textSecondary,
                fontSize: context.getResponsiveFontSize(
                  mobile: 14,
                  tablet: 15,
                  desktop: 16,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
