import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../utils/responsive.dart';
import '../../providers/data_provider.dart';
import '../organisms/insight_expansion_card.dart';

class InsightsList extends ConsumerWidget {
  final String userId;
  final List<dynamic> insights;
  
  const InsightsList({
    super.key,
    required this.userId,
    required this.insights,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return RefreshIndicator(
      onRefresh: () async {
        await ref.read(dataNotifierProvider.notifier).generateInsights(userId);
      },
      child: ListView.builder(
        padding: EdgeInsets.all(context.getResponsivePadding()),
        itemCount: insights.length,
        itemBuilder: (context, index) {
          return InsightExpansionCard(insight: insights[index]);
        },
      ),
    );
  }
}
