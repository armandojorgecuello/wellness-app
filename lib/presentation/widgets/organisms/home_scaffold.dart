import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wellness_app/l10n/app_localizations.dart';
import '../../providers/auth_provider.dart';
import '../atoms/offline_indicator.dart';
import '../organisms/bottom_navigation.dart';
import '../organisms/dashboard_content.dart';
import '../molecules/check_in_floating_button.dart';
import '../../pages/insights/insights_page.dart';
import '../../pages/profile/profile_page.dart';
import '../../pages/goals/goals_page.dart';
import '../../pages/community/community_page.dart';

class HomeScaffold extends ConsumerStatefulWidget {
  const HomeScaffold({super.key});

  @override
  ConsumerState<HomeScaffold> createState() => _HomeScaffoldState();
}

class _HomeScaffoldState extends ConsumerState<HomeScaffold> {
  int _selectedIndex = 0;
  
  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authNotifierProvider);
    
    return authState.when(
      data: (state) {
        if (state.user == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        
        return Scaffold(
          body: Column(
            children: [
              const OfflineIndicator(),
              Expanded(
                child: IndexedStack(
                  index: _selectedIndex,
                  children: [
                    DashboardContent(
                      userId: state.user!.uid,
                      onViewAllInsights: () => setState(() => _selectedIndex = 2),
                      onViewGoals: () => setState(() => _selectedIndex = 1),
                    ),
                    const GoalsPage(),
                    const InsightsPage(),
                    const CommunityPage(),
                    const ProfilePage(),
                  ],
                ),
              ),
            ],
          ),
          bottomNavigationBar: AppBottomNavigation(
            currentIndex: _selectedIndex,
            onTap: (index) => setState(() => _selectedIndex = index),
          ),
          floatingActionButton: _selectedIndex == 0 
            ? const CheckInFloatingButton()
            : null,
        );
      },
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (error, stack) => Scaffold(
        body: Center(child: Text(AppLocalizations.of(context)!.errorLoadingData)),
      ),
    );
  }
}
