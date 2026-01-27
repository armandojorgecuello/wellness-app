import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wellness_app/l10n/app_localizations.dart';
import '../../../config/theme.dart';
import '../../../config/routes.dart';
import '../../../utils/responsive.dart';
import '../../providers/auth_provider.dart';
import '../organisms/app_header.dart';

class DashboardHeader extends ConsumerWidget {
  const DashboardHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authNotifierProvider);
    final avatarSize = context.isMobile ? 24.0 : context.isTablet ? 32.0 : 40.0;
    
    return authState.when(
      data: (state) {
        final l10n = AppLocalizations.of(context)!;
        return AppHeader(
          title: '${l10n.hello}, ${state.userEntity?.name ?? l10n.user}',
          subtitle: l10n.howDoYouFeelToday,
          avatar: CircleAvatar(
            radius: avatarSize,
            backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.2),
            child: Icon(
              Icons.person,
              color: AppTheme.primaryColor,
              size: avatarSize,
            ),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.notifications_outlined),
              onPressed: () {
                Navigator.pushNamed(context, AppRoutes.notifications);
              },
              tooltip: l10n.notifications,
            ),
          ],
        );
      },
      loading: () => const SizedBox(),
      error: (_, __) => const SizedBox(),
    );
  }
}
