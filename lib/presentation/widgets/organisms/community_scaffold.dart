import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wellness_app/l10n/app_localizations.dart';
import '../../../config/theme.dart';
import '../../providers/auth_provider.dart';
import 'community_feed.dart';
import 'support_groups_list.dart';
import 'challenges_list.dart';

class CommunityScaffold extends ConsumerStatefulWidget {
  const CommunityScaffold({super.key});

  @override
  ConsumerState<CommunityScaffold> createState() => _CommunityScaffoldState();
}

class _CommunityScaffoldState extends ConsumerState<CommunityScaffold>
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
    final l10n = AppLocalizations.of(context)!;
    final authState = ref.watch(authNotifierProvider);

    return authState.when(
      data: (state) {
        if (state.user == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final userId = state.user!.uid;

        return Scaffold(
          appBar: AppBar(
            title: Text(l10n.community),
            bottom: TabBar(
              controller: _tabController,
              tabs: [
                Tab(text: l10n.feed),
                Tab(text: l10n.groups),
                Tab(text: l10n.challenges),
              ],
              labelColor: AppTheme.primaryColor,
              unselectedLabelColor: AppTheme.textSecondary,
              indicatorColor: AppTheme.primaryColor,
            ),
          ),
          body: TabBarView(
            controller: _tabController,
            children: [
              CommunityFeed(userId: userId),
              SupportGroupsList(userId: userId),
              ChallengesList(userId: userId),
            ],
          ),
        );
      },
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (_, __) => Scaffold(
        body: Center(child: Text(l10n.errorLoadingData)),
      ),
    );
  }
}
