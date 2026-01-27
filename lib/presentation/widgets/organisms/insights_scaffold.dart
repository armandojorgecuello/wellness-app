import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wellness_app/l10n/app_localizations.dart';
import '../../../utils/responsive.dart';
import '../../providers/auth_provider.dart';
import '../organisms/insights_app_bar.dart';
import '../organisms/insights_body.dart';

class InsightsScaffold extends ConsumerWidget {
  const InsightsScaffold({super.key});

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
          appBar: InsightsAppBar(userId: state.user!.uid),
          body: ResponsiveContainer(
            child: InsightsBody(userId: state.user!.uid),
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
