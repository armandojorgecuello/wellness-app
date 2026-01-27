import 'package:flutter/material.dart';
import 'package:wellness_app/l10n/app_localizations.dart';

import '../../../config/constants.dart';
import '../../../config/routes.dart';
import '../../../config/theme.dart';
import '../../../utils/responsive.dart';
import '../atoms/outlined_button.dart';

class RecommendationCard extends StatelessWidget {
  final VoidCallback? onCheckInPressed;

  const RecommendationCard({
    super.key,
    this.onCheckInPressed,
  });

  @override
  Widget build(BuildContext context) {
    final padding = context.getResponsivePadding();

    return Container(
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        gradient: AppTheme.primaryGradient,
        borderRadius: BorderRadius.circular(AppConstants.radiusL),
        boxShadow: AppTheme.mediumShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.lightbulb,
                color: Colors.white,
                size: context.isMobile ? 24 : 28,
              ),
              const SizedBox(width: AppConstants.paddingS),
              Expanded(
                child: Text(
                  AppLocalizations.of(context)!.dailyRecommendation,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: context.getResponsiveFontSize(
                          mobile: 16,
                          tablet: 18,
                          desktop: 20,
                        ),
                      ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          SizedBox(height: padding),
          Text(
            AppLocalizations.of(context)!.recordYourCurrentState,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.white.withValues(alpha: 0.9),
                  fontSize: context.getResponsiveFontSize(
                    mobile: 14,
                    tablet: 15,
                    desktop: 16,
                  ),
                ),
            maxLines: context.isMobile ? 2 : 3,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: padding),
          OutlinedButtonAtom(
            text: AppLocalizations.of(context)!.doCheckIn,
            onPressed: onCheckInPressed ??
                () {
                  Navigator.pushNamed(context, AppRoutes.checkIn);
                },
            borderColor: Colors.white,
          ),
        ],
      ),
    );
  }
}
