import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wellness_app/l10n/app_localizations.dart';
import '../../providers/chat_provider.dart';

class ChatAppBar extends ConsumerWidget implements PreferredSizeWidget {
  const ChatAppBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final messages = ref.watch(chatNotifierProvider);
    
    return AppBar(
      title: Text(AppLocalizations.of(context)!.chatWithAI),
      actions: [
        if (messages.isNotEmpty)
          IconButton(
            icon: const Icon(Icons.clear_all),
            onPressed: () {
              ref.read(chatNotifierProvider.notifier).clearChat();
            },
            tooltip: AppLocalizations.of(context)!.clearChat,
          ),
      ],
    );
  }
}
