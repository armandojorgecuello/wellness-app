import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../utils/responsive.dart';
import 'package:wellness_app/l10n/app_localizations.dart';
import '../../providers/smart_reminders_provider.dart';
import '../../../services/smart_reminders_service.dart';
import '../../../services/risk_detection_service.dart';
import '../../../services/notification_service.dart';
import '../molecules/section_title.dart';

class SmartRemindersSection extends ConsumerWidget {
  const SmartRemindersSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final padding = context.getResponsivePadding();
    final smartRemindersEnabled = ref.watch(smartRemindersEnabledProvider);
    final hydrationEnabled = ref.watch(hydrationRemindersEnabledProvider);
    final restEnabled = ref.watch(restRemindersEnabledProvider);
    final contextualEnabled = ref.watch(contextualRemindersEnabledProvider);
    final patternEnabled = ref.watch(patternRemindersEnabledProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(title: AppLocalizations.of(context)!.smartReminders),
        SizedBox(height: padding),
        Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
            ),
          ),
          child: smartRemindersEnabled.when(
            data: (enabled) => Column(
              children: [
                SwitchListTile(
                  title: Text(AppLocalizations.of(context)!.enableSmartReminders),
                  subtitle: Text(
                    AppLocalizations.of(context)!.smartRemindersDescription,
                  ),
                  value: enabled,
                  onChanged: (value) {
                    ref
                        .read(smartRemindersNotifierProvider.notifier)
                        .toggleSmartReminders(value);
                  },
                ),
                if (enabled) ...[
                  const Divider(height: 1),
                  _buildReminderTypeTile(
                    context,
                    ref,
                    SmartReminderType.contextual,
                    AppLocalizations.of(context)!.contextualReminders,
                    AppLocalizations.of(context)!.contextualRemindersDescription,
                    contextualEnabled,
                  ),
                  const Divider(height: 1),
                  _buildReminderTypeTile(
                    context,
                    ref,
                    SmartReminderType.hydration,
                    AppLocalizations.of(context)!.hydrationReminders,
                    AppLocalizations.of(context)!.hydrationRemindersDescription,
                    hydrationEnabled,
                  ),
                  const Divider(height: 1),
                  _buildReminderTypeTile(
                    context,
                    ref,
                    SmartReminderType.rest,
                    AppLocalizations.of(context)!.restReminders,
                    AppLocalizations.of(context)!.restRemindersDescription,
                    restEnabled,
                  ),
                  const Divider(height: 1),
                  _buildReminderTypeTile(
                    context,
                    ref,
                    SmartReminderType.pattern,
                    AppLocalizations.of(context)!.patternBasedReminders,
                    AppLocalizations.of(context)!.patternBasedRemindersDescription,
                    patternEnabled,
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
        // Sección de permisos de background (solo Android)
        if (Platform.isAndroid) ...[
          SizedBox(height: padding),
          _buildBackgroundPermissionsSection(context),
        ],
        SizedBox(height: padding),
        Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
            ),
          ),
          child: FutureBuilder<bool>(
            future: RiskDetectionService().areRiskAlertsEnabled(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(child: CircularProgressIndicator()),
                );
              }

              final isEnabled = snapshot.data ?? true;

              return SwitchListTile(
                title: Text(AppLocalizations.of(context)!.enableRiskAlerts),
                subtitle: Text(
                  AppLocalizations.of(context)!.riskAlertsDescription,
                ),
                value: isEnabled,
                onChanged: (value) async {
                  final service = RiskDetectionService();
                  await service.setRiskAlertsEnabled(value);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          value
                              ? AppLocalizations.of(context)!.remindersEnabled
                              : AppLocalizations.of(context)!.remindersDisabled,
                        ),
                      ),
                    );
                  }
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildReminderTypeTile(
    BuildContext context,
    WidgetRef ref,
    SmartReminderType type,
    String title,
    String description,
    AsyncValue<bool> enabledState,
  ) {
    return enabledState.when(
      data: (enabled) => SwitchListTile(
        title: Text(title),
        subtitle: Text(description),
        value: enabled,
        onChanged: (value) {
          ref
              .read(smartRemindersNotifierProvider.notifier)
              .toggleReminderType(type, value);
        },
      ),
      loading: () => const ListTile(
        title: Text('...'),
        trailing: SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
      error: (_, __) => const ListTile(
        title: Text('Error'),
      ),
    );
  }

  Widget _buildBackgroundPermissionsSection(BuildContext context) {
    final notificationService = NotificationService();

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(
                  Icons.notifications_active,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppLocalizations.of(context)!.backgroundNotifications,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        AppLocalizations.of(context)!.backgroundNotificationsDescription,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          FutureBuilder<Map<String, bool>>(
            future: notificationService.checkAllBackgroundPermissions(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(child: CircularProgressIndicator()),
                );
              }

              final permissions = snapshot.data ??
                  {
                    'notifications': false,
                    'exactAlarm': false,
                    'batteryOptimization': false,
                  };

              final allGranted = permissions.values.every((v) => v);

              if (allGranted) {
                return ListTile(
                  leading: const Icon(Icons.check_circle, color: Colors.green),
                  title: Text(AppLocalizations.of(context)!.allPermissionsGranted),
                  subtitle: Text(
                    AppLocalizations.of(context)!.notificationsWillWorkInBackground,
                  ),
                );
              }

              return Column(
                children: [
                  if (!permissions['exactAlarm']!)
                    ListTile(
                      leading: const Icon(Icons.warning, color: Colors.orange),
                      title: Text(AppLocalizations.of(context)!.exactAlarmPermission),
                      subtitle: Text(
                        AppLocalizations.of(context)!.exactAlarmPermissionDescription,
                      ),
                      trailing: TextButton(
                        onPressed: () async {
                          await notificationService.requestExactAlarmPermission();
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  AppLocalizations.of(context)!.permissionRequested,
                                ),
                              ),
                            );
                          }
                        },
                        child: Text(AppLocalizations.of(context)!.enable),
                      ),
                    ),
                  if (!permissions['batteryOptimization']!)
                    ListTile(
                      leading: const Icon(Icons.battery_alert, color: Colors.orange),
                      title: Text(AppLocalizations.of(context)!.batteryOptimization),
                      subtitle: Text(
                        AppLocalizations.of(context)!.batteryOptimizationDescription,
                      ),
                      trailing: TextButton(
                        onPressed: () async {
                          await notificationService.requestDisableBatteryOptimization();
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  AppLocalizations.of(context)!.permissionRequested,
                                ),
                              ),
                            );
                          }
                        },
                        child: Text(AppLocalizations.of(context)!.configure),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
