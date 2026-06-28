import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:volhub/app/di.dart';
import 'package:volhub/core/theme/app_colors.dart';
import 'package:volhub/core/theme/app_spacing.dart';
import 'package:volhub/core/widgets/app_back_button.dart';
import 'package:volhub/core/widgets/loading_view.dart';
import 'package:volhub/features/messages/domain/entities/message_thread.dart';

final messageThreadProvider = FutureProvider.family<MessageThread?, String>(
  (ref, id) async {
    final threads = await ref.watch(messagesRepositoryProvider).getThreads();
    try {
      return threads.firstWhere((t) => t.id == id);
    } catch (_) {
      return null;
    }
  },
);

class MessageDetailPage extends ConsumerWidget {
  const MessageDetailPage({super.key, required this.threadId});

  final String threadId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final threadAsync = ref.watch(messageThreadProvider(threadId));

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: threadAsync.when(
          data: (t) => Text(t?.senderName ?? 'Message'),
          loading: () => const Text('Message'),
          error: (_, __) => const Text('Message'),
        ),
      ),
      body: threadAsync.when(
        loading: () => const LoadingView(),
        error: (e, _) => Center(child: Text('$e')),
        data: (thread) {
          if (thread == null) {
            return const Center(child: Text('Conversation not found'));
          }
          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(AppSpacing.screenPadding),
                  children: [
                    _bubble(
                      thread.preview,
                      isMe: false,
                      time: thread.timestamp,
                    ),
                    _bubble(
                      'Thanks for reaching out! Looking forward to seeing you at the event.',
                      isMe: true,
                      time: 'Just now',
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        decoration: InputDecoration(
                          hintText: 'Type a message...',
                          filled: true,
                          fillColor: AppColors.surfaceVariant,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    IconButton.filled(
                      onPressed: () {},
                      icon: const Icon(Icons.send),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _bubble(String text, {required bool isMe, required String time}) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.md),
        padding: const EdgeInsets.all(AppSpacing.lg),
        constraints: const BoxConstraints(maxWidth: 280),
        decoration: BoxDecoration(
          color: isMe ? AppColors.primary : AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              text,
              style: TextStyle(
                color: isMe ? AppColors.onPrimary : AppColors.primary,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              time,
              style: TextStyle(
                fontSize: 11,
                color: isMe ? Colors.white70 : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
