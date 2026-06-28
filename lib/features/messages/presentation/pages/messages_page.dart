import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:volhub/app/di.dart';
import 'package:volhub/core/theme/app_colors.dart';
import 'package:volhub/core/theme/app_spacing.dart';
import 'package:volhub/core/widgets/loading_view.dart';
import 'package:volhub/features/messages/domain/entities/message_thread.dart';

final messageThreadsProvider = FutureProvider(
  (ref) => ref.watch(messagesRepositoryProvider).getThreads(),
);

class MessagesPage extends ConsumerWidget {
  const MessagesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final threadsAsync = ref.watch(messageThreadsProvider);

    return Scaffold(
      body: SafeArea(
        child: threadsAsync.when(
          loading: () => const LoadingView(),
          error: (e, _) => Center(child: Text('$e')),
          data: (threads) => ListView(
            padding: const EdgeInsets.all(AppSpacing.screenPadding),
            children: [
              Text('Messages',
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall
                      ?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: AppSpacing.lg),
              ...threads.map((t) => _ThreadTile(thread: t)),
            ],
          ),
        ),
      ),
    );
  }
}

class _ThreadTile extends StatelessWidget {
  const _ThreadTile({required this.thread});

  final MessageThread thread;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(vertical: 8),
      leading: CircleAvatar(
        backgroundImage: thread.avatarUrl != null
            ? NetworkImage(thread.avatarUrl!)
            : null,
        child: thread.avatarUrl == null
            ? const Icon(Icons.groups_outlined)
            : null,
      ),
      title: Text(
        thread.senderName,
        style: TextStyle(
          fontWeight: thread.unread ? FontWeight.bold : FontWeight.w500,
        ),
      ),
      subtitle: Text(
        thread.preview,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(color: AppColors.textSecondary),
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(thread.timestamp,
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
          if (thread.unread) ...[
            const SizedBox(height: 4),
            Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
            ),
          ],
        ],
      ),
      onTap: () => context.push('/messages/${thread.id}'),
    );
  }
}
