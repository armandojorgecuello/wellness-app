import 'package:flutter/material.dart';
import '../../../config/constants.dart';
import '../../../utils/responsive.dart';

class ErrorMessage extends StatelessWidget {
  final String message;
  
  const ErrorMessage({
    super.key,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    final padding = context.getResponsivePadding();
    
    return Padding(
      padding: EdgeInsets.only(top: padding),
      child: Container(
        padding: EdgeInsets.all(padding),
        decoration: BoxDecoration(
          color: Colors.red.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(AppConstants.radiusM),
        ),
        child: Text(
          message,
          style: TextStyle(
            color: Colors.red,
            fontSize: context.getResponsiveFontSize(
              mobile: 14,
              tablet: 15,
              desktop: 16,
            ),
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
