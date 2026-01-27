import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../utils/responsive.dart';
import '../../../config/routes.dart';
import 'package:wellness_app/l10n/app_localizations.dart';
import '../../providers/auth_provider.dart';
import '../molecules/profile_header.dart';
import '../organisms/profile_stats_section.dart';

class ProfileScaffold extends ConsumerWidget {
  const ProfileScaffold({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authNotifierProvider);

    return authState.when(
      data: (state) {
        if (state.user == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(AppLocalizations.of(context)!.profile),
            actions: [
              IconButton(
                icon: const Icon(Icons.settings),
                onPressed: () {
                  Navigator.pushNamed(context, AppRoutes.settings);
                },
                tooltip: AppLocalizations.of(context)!.settings,
              ),
            ],
          ),
          body: ResponsiveContainer(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  ProfileHeader(userEntity: state.userEntity),
                  SizedBox(height: context.getResponsivePadding() * 2),
                  ProfileStatsSection(userId: state.user!.uid),
                  SizedBox(height: context.getResponsivePadding() * 2),
                  // Botón para ir a Settings
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: context.getResponsivePadding(),
                    ),
                    child: Card(
                      child: ListTile(
                        leading: const Icon(Icons.settings),
                        title: Text(AppLocalizations.of(context)!.settings),
                        subtitle: Text(AppLocalizations.of(context)!.settingsDescription),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          Navigator.pushNamed(context, AppRoutes.settings);
                        },
                      ),
                    ),
                  ),
                  SizedBox(height: context.getResponsivePadding() * 2),
                ],
              ),
            ),
          ),
        );
      },
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (_, __) => Scaffold(
        body: Center(child: Text(AppLocalizations.of(context)!.errorLoadingData)),
      ),
    );
  }
}
