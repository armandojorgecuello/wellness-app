import 'package:flutter/material.dart';
import 'package:wellness_app/l10n/app_localizations.dart';
import '../../../config/theme.dart';
import '../../../config/constants.dart';
import '../../../utils/responsive.dart';

class MessageBubble extends StatelessWidget {
  final String content;
  final DateTime timestamp;
  final bool isUser;
  
  const MessageBubble({
    super.key,
    required this.content,
    required this.timestamp,
    required this.isUser,
  });

  String _formatTime(BuildContext context, DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);
    final l10n = AppLocalizations.of(context)!;

    if (difference.inMinutes < 1) {
      return l10n.now;
    } else if (difference.inHours < 1) {
      return l10n.minutesAgo(difference.inMinutes);
    } else if (difference.inDays < 1) {
      return l10n.hoursAgo(difference.inHours);
    } else {
      return '${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}';
    }
  }

  @override
  Widget build(BuildContext context) {
    final maxWidth = context.isMobile 
        ? context.screenWidth * 0.75 
        : context.isTablet 
            ? context.screenWidth * 0.6 
            : 500.0;
    final padding = context.getResponsivePadding();
    
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Container(
          margin: EdgeInsets.only(bottom: padding),
          padding: EdgeInsets.all(padding),
          decoration: BoxDecoration(
            color: isUser
                ? AppTheme.primaryColor
                : AppTheme.surfaceColor,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(AppConstants.radiusL),
              topRight: const Radius.circular(AppConstants.radiusL),
              bottomLeft: Radius.circular(isUser ? AppConstants.radiusL : 0),
              bottomRight: Radius.circular(isUser ? 0 : AppConstants.radiusL),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                content,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: isUser ? Colors.white : AppTheme.textPrimary,
                ),
                softWrap: true,
              ),
              const SizedBox(height: AppConstants.paddingXS),
              Text(
                _formatTime(context, timestamp),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: isUser
                      ? Colors.white.withValues(alpha: 0.7)
                      : AppTheme.textSecondary,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
