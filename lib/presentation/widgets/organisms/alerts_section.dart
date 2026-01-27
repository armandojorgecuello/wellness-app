import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../config/constants.dart';
import '../../providers/alerts_provider.dart';
import '../molecules/alert_card.dart';

class AlertsSection extends ConsumerWidget {
  final String userId;
  final int maxAlerts;
  final bool showTitle;

  const AlertsSection({
    super.key,
    required this.userId,
    this.maxAlerts = 5,
    this.showTitle = true,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    final alertsAsync = ref.watch(alertsProvider(userId));
    final alertsNotifier = ref.read(alertsNotifierProvider.notifier);

    return alertsAsync.when(
      data: (alerts) {
        if (alerts.isEmpty) {
          return const SizedBox.shrink();
        }

        final activeAlerts = alerts
            .where((a) => a.isActive)
            .take(maxAlerts)
            .toList();

        if (activeAlerts.isEmpty) {
          return const SizedBox.shrink();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (showTitle) ...[
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppConstants.paddingM,
                  vertical: AppConstants.paddingS,
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.notifications_active,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: AppConstants.paddingS),
                    Expanded(
                      child: Text(
                        'Alertas y Recomendaciones',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (alerts.length > maxAlerts)
                      TextButton(
                        onPressed: () {
                          // TODO: Navegar a página completa de alertas
                        },
                        child: Text(
                          'Ver todas (${alerts.length})',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: AppConstants.paddingS),
            ],
            ...activeAlerts.map((alert) => AlertCard(
                  alert: alert,
                  onAcknowledge: () async {
                    await alertsNotifier.acknowledgeAlert(userId, alert.id!);
                  },
                  onDismiss: () async {
                    await alertsNotifier.deleteAlert(userId, alert.id!);
                  },
                )),
          ],
        );
      },
      loading: () => const Center(
        child: Padding(
          padding: EdgeInsets.all(AppConstants.paddingL),
          child: CircularProgressIndicator(),
        ),
      ),
      error: (error, stack) => const SizedBox.shrink(),
    );
  }
}
