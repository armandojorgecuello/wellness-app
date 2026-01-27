import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wellness_app/l10n/app_localizations.dart';
import '../../../utils/responsive.dart';
import '../../providers/auth_provider.dart';
import '../../providers/chat_provider.dart';
import '../molecules/chat_empty_state.dart';
import '../organisms/chat_app_bar.dart';
import '../organisms/chat_input_area.dart';
import '../organisms/messages_list.dart';

class ChatScaffold extends ConsumerStatefulWidget {
  const ChatScaffold({super.key});

  @override
  ConsumerState<ChatScaffold> createState() => _ChatScaffoldState();
}

class _ChatScaffoldState extends ConsumerState<ChatScaffold> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isLoading = false;

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  Future<void> _sendMessage() async {
    if (_messageController.text.trim().isEmpty) return;

    final message = _messageController.text.trim();
    _messageController.clear();

    final authState = ref.read(authNotifierProvider);
    final authData = authState.valueOrNull;
    
    if (authData?.user == null) return;

    setState(() => _isLoading = true);

    await ref.read(chatNotifierProvider.notifier).sendMessage(
      message,
      authData!.user!.uid,
    );

    setState(() => _isLoading = false);
    
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authNotifierProvider);
    final messages = ref.watch(chatNotifierProvider);

    return authState.when(
      data: (state) {
        if (state.user == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        return Scaffold(
          appBar: const ChatAppBar(),
          body: ResponsiveContainer(
            maxWidth: context.isLargeScreen ? 800 : double.infinity,
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                Expanded(
                  child: messages.isEmpty
                      ? const ChatEmptyState()
                      : MessagesList(
                          scrollController: _scrollController,
                          messages: messages,
                        ),
                ),
                ChatInputArea(
                  controller: _messageController,
                  onSend: _sendMessage,
                  isLoading: _isLoading,
                ),
              ],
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
