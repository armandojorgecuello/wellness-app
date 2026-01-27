import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../utils/responsive.dart';
import 'package:wellness_app/l10n/app_localizations.dart';
import '../../providers/daily_tips_provider.dart';
import '../molecules/section_title.dart';

class NotificationSettingsSection extends ConsumerWidget {
  const NotificationSettingsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final padding = context.getResponsivePadding();
    final dailyTipsState = ref.watch(dailyTipsNotifierProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(title: AppLocalizations.of(context)!.notifications),
        SizedBox(height: padding),
        Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
            ),
          ),
          child: dailyTipsState.when(
            data: (state) => Column(
              children: [
                SwitchListTile(
                  title: Text(AppLocalizations.of(context)!.dailyTips),
                  subtitle: Text(
                    AppLocalizations.of(context)!.dailyTipsDescription,
                  ),
                  value: state.isEnabled,
                  onChanged: (value) {
                    ref
                        .read(dailyTipsNotifierProvider.notifier)
                        .toggleNotifications(value);
                  },
                ),
                if (state.isEnabled) ...[
                  const Divider(height: 1),
                  ListTile(
                    title: Text(AppLocalizations.of(context)!.notificationTime),
                    subtitle: Text(state.formattedTime),
                    trailing: const Icon(Icons.access_time),
                    onTap: () => _showTimePicker(context, ref, state),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    title: Text(AppLocalizations.of(context)!.sendTestNotification),
                    leading: const Icon(Icons.notifications_active),
                    onTap: () {
                      ref
                          .read(dailyTipsNotifierProvider.notifier)
                          .sendTestNotification();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(AppLocalizations.of(context)!.testNotificationSent),
                        ),
                      );
                    },
                  ),
                ],
              ],
            ),
            loading: () => const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (error, _) => Padding(
              padding: const EdgeInsets.all(16),
              child: Text('${AppLocalizations.of(context)!.error}: $error'),
            ),
          ),
        ),
      ],
    );
  }

  void _showTimePicker(
    BuildContext context,
    WidgetRef ref,
    DailyTipsState state,
  ) async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: state.hour, minute: state.minute),
      helpText: AppLocalizations.of(context)!.selectTimeForTips,
    );

    if (time != null) {
      ref
          .read(dailyTipsNotifierProvider.notifier)
          .setNotificationTime(time.hour, time.minute);
    }
  }
}
