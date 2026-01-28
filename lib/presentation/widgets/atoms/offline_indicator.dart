import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../config/theme.dart';
import '../../providers/connectivity_provider.dart';

/// Widget indicador de estado offline/sync.
/// Muestra una barra en la parte superior cuando está offline o sincronizando.
class OfflineIndicator extends ConsumerWidget {
  const OfflineIndicator({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final offlineState = ref.watch(connectivityNotifierProvider);

    if (offlineState.isOnline && !offlineState.hasPendingSync) {
      return const SizedBox.shrink();
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      height: offlineState.isOffline || offlineState.isSyncing ? 32 : 0,
      child: Material(
        color: _getBackgroundColor(offlineState),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildIcon(offlineState),
                const SizedBox(width: 8),
                Text(
                  _getMessage(offlineState),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (offlineState.hasPendingSync && offlineState.isOnline) ...[
                  const Spacer(),
                  _SyncButton(ref: ref),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _getBackgroundColor(OfflineState state) {
    if (state.isSyncing) return AppTheme.primaryColor;
    if (state.isOffline) return Colors.grey.shade700;
    return AppTheme.emotionColor; // Amber/warning color
  }

  Widget _buildIcon(OfflineState state) {
    if (state.isSyncing) {
      return const SizedBox(
        width: 16,
        height: 16,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
        ),
      );
    }

    return Icon(
      state.isOffline ? Icons.cloud_off : Icons.sync,
      color: Colors.white,
      size: 18,
    );
  }

  String _getMessage(OfflineState state) {
    if (state.isSyncing) return 'Sincronizando...';
    if (state.isOffline) return 'Sin conexion - Modo offline';
    if (state.hasPendingSync) {
      return '${state.pendingSyncCount} cambio(s) pendiente(s)';
    }
    return '';
  }
}

class _SyncButton extends StatelessWidget {
  final WidgetRef ref;

  const _SyncButton({required this.ref});

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: () {
        ref.read(connectivityNotifierProvider.notifier).syncNow();
      },
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: const Text(
        'Sincronizar',
        style: TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

/// Widget que envuelve el contenido de la app con el indicador offline.
class OfflineAwareScaffold extends ConsumerWidget {
  final Widget body;
  final PreferredSizeWidget? appBar;
  final Widget? floatingActionButton;
  final Widget? bottomNavigationBar;
  final Color? backgroundColor;

  const OfflineAwareScaffold({
    super.key,
    required this.body,
    this.appBar,
    this.floatingActionButton,
    this.bottomNavigationBar,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: appBar,
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: bottomNavigationBar,
      body: Column(
        children: [
          const OfflineIndicator(),
          Expanded(child: body),
        ],
      ),
    );
  }
}
