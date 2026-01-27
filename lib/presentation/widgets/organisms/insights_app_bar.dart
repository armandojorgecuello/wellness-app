import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wellness_app/l10n/app_localizations.dart';
import '../../providers/data_provider.dart';

class InsightsAppBar extends ConsumerWidget implements PreferredSizeWidget {
  final String userId;
  
  const InsightsAppBar({
    super.key,
    required this.userId,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppBar(
      title: Text(AppLocalizations.of(context)!.insights),
      actions: [
        IconButton(
          icon: const Icon(Icons.refresh),
          onPressed: () {
            ref.read(dataNotifierProvider.notifier).generateInsights(userId);
          },
          tooltip: AppLocalizations.of(context)!.generateNewInsights,
        ),
      ],
    );
  }
}
