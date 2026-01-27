import 'package:flutter/material.dart';
import '../../../utils/responsive.dart';
import '../molecules/message_bubble.dart';

class MessagesList extends StatelessWidget {
  final ScrollController scrollController;
  final List<dynamic> messages;
  
  const MessagesList({
    super.key,
    required this.scrollController,
    required this.messages,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      controller: scrollController,
      padding: EdgeInsets.all(context.getResponsivePadding()),
      itemCount: messages.length,
      itemBuilder: (context, index) {
        final message = messages[index];
        return MessageBubble(
          content: message.content,
          timestamp: message.timestamp,
          isUser: message.role == 'user',
        );
      },
    );
  }
}
