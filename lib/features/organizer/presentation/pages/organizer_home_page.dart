import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:volhub/app/di.dart';
import 'package:volhub/core/constants/app_routes.dart';
import 'package:volhub/core/theme/app_colors.dart';
import 'package:volhub/core/theme/app_spacing.dart';
import 'package:volhub/core/widgets/app_logo.dart';
import 'package:volhub/core/widgets/loading_view.dart';
import 'package:volhub/core/widgets/status_badge.dart';
import 'package:volhub/features/organizer/domain/entities/organizer_dashboard.dart';
import 'package:cached_network_image/cached_network_image.dart';

class OrganizerHomePage extends ConsumerWidget {
  const OrganizerHomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashAsync = ref.watch(organizerDashboardProvider);
    final user = ref.watch(currentUserProvider);

    return Scaffold(
      body: SafeArea(
        child: dashAsync.when(
          loading: () => const LoadingView(),
          error: (e, _) => Center(child: Text('$e')),
          data: (dash) => ListView(
            padding: const EdgeInsets.all(AppSpacing.screenPadding),
            children: [
              Row(
                children: [
                  const AppLogo(size: 40),
                  const SizedBox(width: 10),
                  const Text('Dashboard',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                  const Spacer(),
                  IconButton(
                    onPressed: () => context.push(AppRoutes.notifications),
                    icon: const Icon(Icons.notifications_outlined),
                  ),
                  user.when(
                    data: (u) => CircleAvatar(
                      backgroundImage: NetworkImage(u.avatarUrl),
                      radius: 18,
                    ),
                    loading: () => const CircleAvatar(radius: 18),
                    error: (_, __) => const CircleAvatar(radius: 18),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xxl),
              Text(dash.greeting,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 22)),
              const SizedBox(height: 4),
              Text(dash.pendingApplicationsText,
                  style: const TextStyle(color: AppColors.textSecondary)),
              const SizedBox(height: AppSpacing.xxl),
              _StatsGrid(stats: dash.stats),
              const SizedBox(height: AppSpacing.xxl),
              Row(
                children: [
                  const Text('My Events',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const Spacer(),
                  FilledButton.icon(
                    onPressed: () => context.push('/organizer/create/1'),
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Create Event'),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              ...dash.myEvents.map((e) => _OrganizerEventTile(event: e)),
            ],
          ),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: 0,
        onDestinationSelected: (i) {
          if (i == 1) context.go(AppRoutes.explore);
          if (i == 2) context.go(AppRoutes.saved);
          if (i == 4) context.go(AppRoutes.profile);
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.search), label: 'Search'),
          NavigationDestination(icon: Icon(Icons.favorite_border), label: 'Saved'),
          NavigationDestination(icon: Icon(Icons.chat_bubble_outline), label: 'Messages'),
          NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      ),
    );
  }
}

class _StatsGrid extends StatelessWidget {
  const _StatsGrid({required this.stats});

  final DashboardStats stats;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      ),
      child: Column(
        children: [
          Row(
            children: [
              _stat(Icons.event, '${stats.activeEvents}', 'Active Events'),
              _stat(Icons.groups, '${stats.totalVolunteers}', 'Total Volunteers'),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          Row(
            children: [
              _stat(Icons.assignment, '${stats.pendingApps}', 'Pending Apps', dot: true),
              _stat(Icons.confirmation_number, '${stats.attendees}', 'Attendees'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _stat(IconData icon, String value, String label, {bool dot = false}) {
    return Expanded(
      child: Row(
        children: [
          Stack(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: Colors.white, size: 18),
              ),
              if (dot)
                Positioned(
                  right: 0,
                  top: 0,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: Colors.orange,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
            ],
          ),
        ],
      ),
    );
  }
}

class _OrganizerEventTile extends StatelessWidget {
  const _OrganizerEventTile({required this.event});

  final OrganizerEvent event;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: CachedNetworkImage(
                  imageUrl: event.imageUrl,
                  width: 48,
                  height: 48,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(event.title,
                              style: const TextStyle(fontWeight: FontWeight.bold)),
                        ),
                        StatusBadge(status: event.status),
                      ],
                    ),
                    Text('${event.dateLabel} · ${event.location}',
                        style: const TextStyle(
                            color: AppColors.textSecondary, fontSize: 12)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _miniStat(Icons.volunteer_activism, '${event.volunteerCount}', 'Volunteers'),
              _miniStat(Icons.people, '${event.attendeeCount}', 'Attendees'),
              _miniStat(Icons.assignment, '${event.applicationCount}', 'Applications',
                  dot: event.hasPendingApps),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Align(
            alignment: Alignment.centerRight,
            child: OutlinedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.tune, size: 18),
              label: const Text('Manage'),
            ),
          ),
          const Divider(),
        ],
      ),
    );
  }

  Widget _miniStat(IconData icon, String value, String label, {bool dot = false}) {
    return Column(
      children: [
        Stack(
          children: [
            Icon(icon, size: 20, color: AppColors.textSecondary),
            if (dot)
              Positioned(
                right: -2,
                top: -2,
                child: Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: Colors.orange,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 10)),
      ],
    );
  }
}
