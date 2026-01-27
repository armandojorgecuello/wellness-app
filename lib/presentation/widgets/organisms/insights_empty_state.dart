import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wellness_app/l10n/app_localizations.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../config/theme.dart';
import '../../../utils/responsive.dart';
import '../../providers/data_provider.dart';

class InsightsEmptyState extends ConsumerWidget {
  final String userId;
  
  const InsightsEmptyState({
    super.key,
    required this.userId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dataState = ref.watch(dataNotifierProvider);
    final padding = context.getResponsivePadding();
    
    return Center(
      child: Padding(
        padding: EdgeInsets.all(padding * 2),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(
              'assets/icons/empty_insights.svg',
              width: context.isMobile ? 120 : 150,
              height: context.isMobile ? 120 : 150,
              colorFilter: ColorFilter.mode(
                AppTheme.primaryColor.withValues(alpha: 0.6),
                BlendMode.srcIn,
              ),
            ),
            SizedBox(height: padding * 2),
            Text(
              AppLocalizations.of(context)!.noInsightsYet,
              style: Theme.of(context).textTheme.displaySmall?.copyWith(
                fontSize: context.getResponsiveFontSize(
                  mobile: 20,
                  tablet: 24,
                  desktop: 28,
                ),
              ),
            ),
            SizedBox(height: padding),
            Text(
              AppLocalizations.of(context)!.noInsightsMessage,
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
            SizedBox(height: padding * 2),
            ElevatedButton.icon(
              onPressed: dataState.isLoading ? null : () {
                ref.read(dataNotifierProvider.notifier).generateInsights(userId);
              },
              icon: const Icon(Icons.auto_awesome),
              label: Text(
                dataState.isLoading 
                    ? AppLocalizations.of(context)!.generating 
                    : AppLocalizations.of(context)!.generateInsights,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
