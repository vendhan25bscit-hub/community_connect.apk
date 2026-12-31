import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_constants.dart';
import '../models/chat_message.dart';
import '../providers/auth_provider.dart';
import '../providers/community_provider.dart';
import '../widgets/responsive_body.dart';

/// Lists conversations between volunteers and authorized NGO organizers.
class ChatThreadsScreen extends StatelessWidget {
  const ChatThreadsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final threads = context.watch<CommunityProvider>().chatThreads;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Icon(Icons.forum_rounded, color: colorScheme.primary),
            const SizedBox(width: 10),
            Text('Messages', style: theme.textTheme.titleLarge),
          ],
        ),
      ),
      body: ResponsiveBody(
        child: ListView.builder(
          padding: const EdgeInsets.all(AppConstants.pagePadding),
          itemCount: threads.length,
          itemBuilder: (context, index) {
            final thread = threads[index];
            final lastMsg = thread.messages.isNotEmpty ? thread.messages.last : null;

            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => ChatDetailScreen(threadId: thread.id),
                  ),
                ),
                leading: CircleAvatar(
                  backgroundColor: colorScheme.primary.withValues(alpha: 0.12),
                  child: Icon(Icons.apartment_rounded, color: colorScheme.primary),
                ),
                title: Row(
                  children: [
                    Expanded(
                      child: Text(thread.organizerName, style: theme.textTheme.titleSmall),
                    ),
                    if (thread.isAuthorizedNgo)
                      Icon(Icons.verified_rounded, size: 16, color: colorScheme.primary),
                  ],
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${thread.organization} • ${thread.opportunityTitle}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (lastMsg != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        lastMsg.text,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
                trailing: lastMsg != null
                    ? Text(lastMsg.timestampLabel, style: theme.textTheme.labelSmall)
                    : null,
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Clean chat interface displaying message history, timestamps, and message composer.
class ChatDetailScreen extends StatefulWidget {
  const ChatDetailScreen({
    super.key,
    required this.threadId,
  });

  final String threadId;

  @override
  State<ChatDetailScreen> createState() => _ChatDetailScreenState();
}

class _ChatDetailScreenState extends State<ChatDetailScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _send() {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    final auth = context.read<AuthProvider>();
    final community = context.read<CommunityProvider>();
    final senderName = (auth.userName != null && auth.userName!.isNotEmpty)
        ? auth.userName!
        : community.member.name;

    community.sendChatMessage(
      threadId: widget.threadId,
      text: text,
      senderName: senderName,
      senderRole: auth.role,
    );
    _messageController.clear();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: AppConstants.animDuration,
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final thread = context.watch<CommunityProvider>().chatThreadById(widget.threadId);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    if (thread == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Chat')),
        body: const Center(child: Text('Conversation not found.')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(thread.organizerName, style: theme.textTheme.titleMedium),
                if (thread.isAuthorizedNgo) ...[
                  const SizedBox(width: 6),
                  Icon(Icons.verified_rounded, size: 16, color: colorScheme.primary),
                ],
              ],
            ),
            Text(
              '${thread.organization} • Authorized NGO',
              style: theme.textTheme.labelSmall?.copyWith(color: colorScheme.primary),
            ),
          ],
        ),
      ),
      body: ResponsiveBody(
        child: Column(
          children: [
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.all(16),
                itemCount: thread.messages.length,
                itemBuilder: (context, index) {
                  return _ChatBubble(message: thread.messages[index]);
                },
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              decoration: BoxDecoration(
                color: colorScheme.surface,
                border: Border(
                  top: BorderSide(
                    color: colorScheme.outlineVariant.withValues(alpha: 0.5),
                  ),
                ),
              ),
              child: SafeArea(
                top: false,
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _messageController,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _send(),
                        decoration: const InputDecoration(
                          hintText: 'Write a message to the organizer...',
                          contentPadding:
                              EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: _send,
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.all(14),
                        shape: const CircleBorder(),
                      ),
                      child: const Icon(Icons.send_rounded, size: 20),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChatBubble extends StatelessWidget {
  const _ChatBubble({required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isMe = message.isFromCurrentUser;

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 300),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isMe ? colorScheme.primary : colorScheme.surface,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(isMe ? 18 : 4),
            bottomRight: Radius.circular(isMe ? 4 : 18),
          ),
          border: isMe
              ? null
              : Border.all(
                  color: colorScheme.outlineVariant.withValues(alpha: 0.6),
                ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${message.senderName} • ${message.senderRole.label}',
              style: theme.textTheme.labelSmall?.copyWith(
                color: isMe ? Colors.white70 : colorScheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              message.text,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: isMe ? Colors.white : colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 4),
            Align(
              alignment: Alignment.bottomRight,
              child: Text(
                message.timestampLabel,
                style: theme.textTheme.labelSmall?.copyWith(
                  fontSize: 10,
                  color: isMe ? Colors.white70 : colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
