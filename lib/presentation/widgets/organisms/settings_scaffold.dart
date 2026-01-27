import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../utils/responsive.dart';
import 'package:wellness_app/l10n/app_localizations.dart';
import '../../providers/auth_provider.dart';
import '../organisms/appearance_section.dart';
import '../organisms/notification_settings_section.dart';
import '../organisms/smart_reminders_section.dart';
import '../organisms/account_section.dart';

class SettingsScaffold extends ConsumerWidget {
  const SettingsScaffold({super.key});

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
            title: Text(AppLocalizations.of(context)!.settings),
          ),
          body: ResponsiveContainer(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  SizedBox(height: context.getResponsivePadding()),
                  const AppearanceSection(),
                  SizedBox(height: context.getResponsivePadding() * 2),
                  const NotificationSettingsSection(),
                  SizedBox(height: context.getResponsivePadding() * 2),
                  const SmartRemindersSection(),
                  SizedBox(height: context.getResponsivePadding() * 2),
                  AccountSection(userEntity: state.userEntity),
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
