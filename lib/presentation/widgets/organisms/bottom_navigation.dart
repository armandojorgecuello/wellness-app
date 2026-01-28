import 'package:flutter/material.dart';
import '../../../config/theme.dart';
import 'package:wellness_app/l10n/app_localizations.dart';

class AppBottomNavigation extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;
  
  const AppBottomNavigation({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: BottomNavigationBar(
        currentIndex: currentIndex,
        onTap: onTap,
        selectedItemColor: AppTheme.primaryColor,
        unselectedItemColor: AppTheme.textSecondary,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
        selectedFontSize: 12,
        unselectedFontSize: 12,
        selectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.w600,
        ),
        items: [
          BottomNavigationBarItem(
            icon: _buildIconWithIndicator(
              context,
              isSelected: currentIndex == 0,
              icon: Icons.home_outlined,
              activeIcon: Icons.home,
            ),
            label: AppLocalizations.of(context)!.home,
          ),
          BottomNavigationBarItem(
            icon: _buildIconWithIndicator(
              context,
              isSelected: currentIndex == 1,
              icon: Icons.track_changes_outlined,
              activeIcon: Icons.track_changes,
            ),
            label: AppLocalizations.of(context)!.goals,
          ),
          BottomNavigationBarItem(
            icon: _buildIconWithIndicator(
              context,
              isSelected: currentIndex == 2,
              icon: Icons.insights_outlined,
              activeIcon: Icons.insights,
            ),
            label: AppLocalizations.of(context)!.insights,
          ),
          BottomNavigationBarItem(
            icon: _buildIconWithIndicator(
              context,
              isSelected: currentIndex == 3,
              icon: Icons.people_outline,
              activeIcon: Icons.people,
            ),
            label: AppLocalizations.of(context)!.community,
          ),
          BottomNavigationBarItem(
            icon: _buildIconWithIndicator(
              context,
              isSelected: currentIndex == 4,
              icon: Icons.person_outline,
              activeIcon: Icons.person,
            ),
            label: AppLocalizations.of(context)!.profile,
          ),
        ],
      ),
    );
  }

  Widget _buildIconWithIndicator(
    BuildContext context, {
    required bool isSelected,
    required IconData icon,
    required IconData activeIcon,
  }) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          padding: const EdgeInsets.only(bottom: 4),
          child: Icon(
            isSelected ? activeIcon : icon,
            size: 24,
          ),
        ),
        if (isSelected)
          Positioned(
            left: 0,
            right: 0,
            top: -2,
            child: Container(
              height: 3,
              decoration: const BoxDecoration(
                color: AppTheme.primaryColor,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(2),
                  bottomRight: Radius.circular(2),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
