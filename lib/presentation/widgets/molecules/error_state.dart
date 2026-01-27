import 'package:flutter/material.dart';
import 'package:wellness_app/l10n/app_localizations.dart';
import '../../../utils/responsive.dart';

class ErrorState extends StatelessWidget {
  final String message;
  final IconData icon;
  
  const ErrorState({
    super.key,
    required this.message,
    this.icon = Icons.error_outline,
  });

  @override
  Widget build(BuildContext context) {
    final padding = context.getResponsivePadding();
    
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: context.isMobile ? 64 : 80,
            color: Colors.red,
          ),
          SizedBox(height: padding),
          Text(
            '${AppLocalizations.of(context)!.error}: $message',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontSize: context.getResponsiveFontSize(
                mobile: 14,
                tablet: 15,
                desktop: 16,
              ),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
