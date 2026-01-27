import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wellness_app/l10n/app_localizations.dart';
import '../../../utils/responsive.dart';
import '../../providers/data_provider.dart';
import '../molecules/empty_state.dart';
import '../molecules/insight_card.dart';
import '../molecules/section_title.dart';
import '../molecules/shimmer_skeleton.dart';

class RecentInsightsSection extends ConsumerWidget {
  final String userId;
  final VoidCallback? onViewAllPressed;
  final int maxItems;
  final bool showTitle;
  
  const RecentInsightsSection({
    super.key,
    required this.userId,
    this.onViewAllPressed,
    this.maxItems = 2,
    this.showTitle = true,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final insightsAsync = ref.watch(insightsProvider(userId));
    final padding = context.getResponsivePadding();
    
    return insightsAsync.when(
      data: (insights) {
        if (insights.isEmpty) {
          return EmptyState(
            type: EmptyStateType.insights,
            title: AppLocalizations.of(context)!.noInsightsYet,
            message: AppLocalizations.of(context)!.noInsightsMessage,
          );
        }
        
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (showTitle) ...[
              SectionTitle(
                title: AppLocalizations.of(context)!.recentInsights,
                actionLabel: AppLocalizations.of(context)!.viewAll,
                onActionPressed: onViewAllPressed,
              ),
              SizedBox(height: padding),
            ],
            Padding(
              padding: EdgeInsets.symmetric(horizontal: showTitle ? 0 : 16),
              child: Column(
                children: insights.take(maxItems).map((insight) => InsightCard(
                  insight: insight,
                )).toList(),
              ),
            ),
          ],
        );
      },
      loading: () => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          children: List.generate(
            2,
            (index) => const ShimmerCard(),
          ),
        ),
      ),
      error: (error, stack) => const SizedBox(),
    );
  }
}
