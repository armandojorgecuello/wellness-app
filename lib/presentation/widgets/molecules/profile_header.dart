import 'package:flutter/material.dart';
import 'package:wellness_app/l10n/app_localizations.dart';
import '../../../config/theme.dart';
import '../../../config/constants.dart';
import '../../../utils/responsive.dart';
import '../../../utils/formatters.dart';
import '../../../domain/entities/user_entity.dart';

class ProfileHeader extends StatelessWidget {
  final UserEntity? userEntity;
  
  const ProfileHeader({
    super.key,
    this.userEntity,
  });

  @override
  Widget build(BuildContext context) {
    final padding = context.getResponsivePadding();
    final avatarRadius = context.isMobile ? 50.0 : context.isTablet ? 60.0 : 70.0;
    final iconSize = context.isMobile ? 50.0 : context.isTablet ? 60.0 : 70.0;
    
    return Card(
      child: Padding(
        padding: EdgeInsets.all(padding * 2),
        child: Column(
          children: [
            CircleAvatar(
              radius: avatarRadius,
              backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.2),
              child: Icon(
                Icons.person,
                size: iconSize,
                color: AppTheme.primaryColor,
              ),
            ),
            SizedBox(height: padding),
            Text(
              userEntity?.name ?? AppLocalizations.of(context)!.user,
              style: Theme.of(context).textTheme.displayMedium?.copyWith(
                fontSize: context.getResponsiveFontSize(
                  mobile: 24,
                  tablet: 28,
                  desktop: 32,
                ),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            SizedBox(height: padding / 2),
            Text(
              userEntity?.email ?? '',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: AppTheme.textSecondary,
                fontSize: context.getResponsiveFontSize(
                  mobile: 16,
                  tablet: 17,
                  desktop: 18,
                ),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            SizedBox(height: padding),
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: padding,
                vertical: padding / 2,
              ),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppConstants.radiusM),
              ),
              child: Text(
                AppLocalizations.of(context)!.memberSince(
                  Formatters.formatDate(userEntity?.createdAt ?? DateTime.now()),
                ),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppTheme.primaryColor,
                  fontSize: context.getResponsiveFontSize(
                    mobile: 12,
                    tablet: 13,
                    desktop: 14,
                  ),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
