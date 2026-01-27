import 'package:flutter/material.dart';
import '../../../config/constants.dart';

class IconBadge extends StatelessWidget {
  final IconData icon;
  final Color color;
  final double size;
  
  const IconBadge({
    super.key,
    required this.icon,
    required this.color,
    this.size = AppConstants.iconSize,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.paddingS),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(AppConstants.radiusM),
      ),
      child: Icon(icon, color: color, size: size),
    );
  }
}
