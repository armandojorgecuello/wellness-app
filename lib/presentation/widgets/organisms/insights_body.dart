import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../config/theme.dart';
import '../../../config/constants.dart';
import '../../../domain/entities/correlation_data_entity.dart';
import '../../providers/data_provider.dart';
import '../../pages/insights/correlation_detail_page.dart';
import '../organisms/insights_empty_state.dart';
import '../organisms/insights_list.dart';
import '../organisms/advanced_correlation_section.dart';
import '../organisms/correlation_explorer.dart';
import '../molecules/error_state.dart';

class InsightsBody extends ConsumerStatefulWidget {
  final String userId;

  const InsightsBody({
    super.key,
    required this.userId,
  });

  @override
  ConsumerState<InsightsBody> createState() => _InsightsBodyState();
}

class _InsightsBodyState extends ConsumerState<InsightsBody>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildTabBar(context),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildInsightsTab(),
              _buildCorrelationsTab(),
              _buildExplorerTab(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTabBar(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: AppConstants.paddingM,
        vertical: AppConstants.paddingS,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.textSecondary.withValues(alpha: 0.1),
        ),
      ),
      child: TabBar(
        controller: _tabController,
        indicatorSize: TabBarIndicatorSize.tab,
        indicator: BoxDecoration(
          color: AppTheme.primaryColor,
          borderRadius: BorderRadius.circular(10),
        ),
        labelColor: Colors.white,
        unselectedLabelColor: AppTheme.textSecondary,
        labelStyle: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
        unselectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.normal,
          fontSize: 13,
        ),
        dividerColor: Colors.transparent,
        padding: const EdgeInsets.all(4),
        tabs: [
          Tab(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.lightbulb_outline, size: 18),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    'Insights',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          Tab(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.insights, size: 18),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    'Correlaciones',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          Tab(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.compare_arrows, size: 18),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    'Explorar',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInsightsTab() {
    final insightsAsync = ref.watch(insightsProvider(widget.userId));

    return insightsAsync.when(
      data: (insights) {
        if (insights.isEmpty) {
          return InsightsEmptyState(userId: widget.userId);
        }
        return InsightsList(userId: widget.userId, insights: insights);
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => ErrorState(message: error.toString()),
    );
  }

  Widget _buildCorrelationsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppConstants.paddingM),
      child: AdvancedCorrelationSection(
        userId: widget.userId,
        onCorrelationTap: _navigateToCorrelationDetail,
      ),
    );
  }

  Widget _buildExplorerTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppConstants.paddingM),
      child: CorrelationExplorer(userId: widget.userId),
    );
  }

  void _navigateToCorrelationDetail(CorrelationDataEntity correlation) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => CorrelationDetailPage(correlation: correlation),
      ),
    );
  }
}
