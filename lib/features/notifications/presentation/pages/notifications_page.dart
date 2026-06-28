import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:volhub/core/navigation/app_navigation.dart';
import 'package:volhub/app/di.dart';
import 'package:volhub/core/constants/app_routes.dart';
import 'package:volhub/core/theme/app_colors.dart';
import 'package:volhub/core/theme/app_spacing.dart';
import 'package:volhub/core/widgets/app_back_button.dart';
import 'package:volhub/core/widgets/category_chip.dart';
import 'package:volhub/core/widgets/loading_view.dart';
import 'package:volhub/features/notifications/domain/entities/notification_item.dart';

final notificationSectionsProvider = FutureProvider(
  (ref) => ref.watch(notificationRepositoryProvider).getSections(),
);

final notificationFiltersProvider = FutureProvider(
  (ref) => ref.watch(notificationRepositoryProvider).getFilters(),
);

class NotificationsPage extends ConsumerStatefulWidget {
  const NotificationsPage({super.key});

  @override
  ConsumerState<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends ConsumerState<NotificationsPage> {
  String _filter = 'All';

  @override
  Widget build(BuildContext context) {
    final sectionsAsync = ref.watch(notificationSectionsProvider);
    final filtersAsync = ref.watch(notificationFiltersProvider);

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: const Text('Notifications'),
        actions: [
          TextButton(
            onPressed: () =>
                ref.read(notificationRepositoryProvider).markAllRead(),
            child: const Text('Mark all read'),
          ),
        ],
      ),
      body: sectionsAsync.when(
        loading: () => const LoadingView(),
        error: (e, _) => Center(child: Text('$e')),
        data: (sections) {
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.screenPadding),
            children: [
              filtersAsync.when(
                data: (filters) => SizedBox(
                  height: 40,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: filters.map((f) {
                      return CategoryChip(
                        label: f,
                        selected: _filter == f,
                        onTap: () => setState(() => _filter = f),
                      );
                    }).toList(),
                  ),
                ),
                loading: () => const SizedBox(),
                error: (_, __) => const SizedBox(),
              ),
              const SizedBox(height: AppSpacing.lg),
              ...sections.expand((section) {
                return [
                  Text(section.label,
                      style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w600)),
                  const SizedBox(height: AppSpacing.md),
                  ...section.items.map((n) => _NotificationTile(item: n)),
                  const SizedBox(height: AppSpacing.lg),
                ];
              }),
              OutlinedButton(
                onPressed: () {},
                child: const Text('Load older notifications'),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({required this.item});

  final NotificationItem item;

  IconData get _icon {
    switch (item.type) {
      case 'application':
        return Icons.check_circle_outline;
      case 'message':
        return Icons.chat_bubble_outline;
      case 'event':
        return Icons.event_outlined;
      case 'saved':
        return Icons.favorite_border;
      default:
        return Icons.notifications_outlined;
    }
  }

  void _onTap(BuildContext context) {
    switch (item.type) {
      case 'application':
        context.push('/applications/app-2/pass');
      case 'message':
        context.push('/messages/msg-1');
      case 'event':
      case 'proximity':
        context.pushEventDetails('evt-1');
      case 'saved':
        context.push(AppRoutes.saved);
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final unread = !item.isRead;
    return InkWell(
      onTap: () => _onTap(context),
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      child: Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: unread ? AppColors.primary : AppColors.iconBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(_icon,
                color: unread ? AppColors.onPrimary : AppColors.textSecondary,
                size: 20),
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(item.title,
                          style: TextStyle(
                              fontWeight:
                                  unread ? FontWeight.bold : FontWeight.w500)),
                    ),
                    Text(item.timestamp,
                        style: const TextStyle(
                            color: AppColors.textSecondary, fontSize: 12)),
                    if (unread) ...[
                      const SizedBox(width: 6),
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
                const SizedBox(height: 4),
                Text(item.body,
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 13)),
              ],
            ),
          ),
        ],
      ),
    ),
    );
  }
}
