import 'package:flutter/material.dart';
import '../../../config/theme.dart';
import 'package:wellness_app/l10n/app_localizations.dart';
import '../../../utils/responsive.dart';

class LoginHeader extends StatelessWidget {
  const LoginHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final padding = context.getResponsivePadding();
    final logoSize = context.isMobile ? 80.0 : context.isTablet ? 100.0 : 120.0;
    final iconSize = context.isMobile ? 40.0 : context.isTablet ? 50.0 : 60.0;
    
    return Column(
      children: [
        SizedBox(height: context.isMobile ? padding * 2 : padding * 3),
        
        Center(
          child: Container(
            height: logoSize,
            width: logoSize,
            decoration: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(Icons.spa, color: Colors.white, size: iconSize),
          ),
        ),
        
        SizedBox(height: padding * 1.5),
        
        Text(
          AppLocalizations.of(context)!.welcome,
          style: Theme.of(context).textTheme.displayLarge?.copyWith(
            fontSize: context.getResponsiveFontSize(
              mobile: 32,
              tablet: 36,
              desktop: 40,
            ),
          ),
          textAlign: TextAlign.center,
        ),
        
        SizedBox(height: padding / 2),
        
        Text(
          AppLocalizations.of(context)!.appTagline,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: AppTheme.textSecondary,
            fontSize: context.getResponsiveFontSize(
              mobile: 16,
              tablet: 18,
              desktop: 20,
            ),
          ),
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}
