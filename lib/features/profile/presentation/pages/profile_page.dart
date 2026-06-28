import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:volhub/app/di.dart';
import 'package:volhub/core/constants/app_routes.dart';
import 'package:volhub/core/theme/app_colors.dart';
import 'package:volhub/core/theme/app_spacing.dart';
import 'package:volhub/core/widgets/loading_view.dart';
import 'package:volhub/core/widgets/status_badge.dart';
import 'package:volhub/features/profile/domain/entities/user_profile.dart';

final profileActivitiesProvider = FutureProvider(
  (ref) => ref.watch(userRepositoryProvider).getActivities(),
);

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(currentUserProvider);
    final activitiesAsync = ref.watch(profileActivitiesProvider);

    return Scaffold(
      body: SafeArea(
        child: userAsync.when(
          loading: () => const LoadingView(),
          error: (e, _) => Center(child: Text('$e')),
          data: (user) => ListView(
            padding: const EdgeInsets.all(AppSpacing.screenPadding),
            children: [
              Row(
                children: [
                  const Spacer(),
                  IconButton(
                    onPressed: () => context.push(AppRoutes.settings),
                    icon: const Icon(Icons.settings_outlined),
                  ),
                ],
              ),
              Center(child: Text('Profile', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold))),
              const SizedBox(height: AppSpacing.xxl),
              Stack(
                alignment: Alignment.center,
                children: [
                  CircleAvatar(
                    radius: 52,
                    backgroundImage: NetworkImage(user.avatarUrl),
                  ),
                  Positioned(
                    right: MediaQuery.sizeOf(context).width * 0.32,
                    bottom: 0,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.camera_alt, color: Colors.white, size: 16),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              Center(
                child: Text(user.name,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 22)),
              ),
              const SizedBox(height: 8),
              Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${user.role[0].toUpperCase()}${user.role.substring(1)} · ${user.location}',
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(user.bio, textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.textSecondary, height: 1.5)),
              const SizedBox(height: AppSpacing.xxl),
              _StatsCard(stats: user.stats),
              const SizedBox(height: AppSpacing.lg),
              OutlinedButton.icon(
                onPressed: () => context.push(AppRoutes.editProfile),
                icon: const Icon(Icons.edit_outlined),
                label: const Text('Edit Profile'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text('Interests', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: 8,
                children: user.interests.map((i) {
                  return Chip(
                    label: Text(i),
                    backgroundColor: AppColors.primary,
                    labelStyle: const TextStyle(color: AppColors.onPrimary),
                  );
                }).toList(),
              ),
              const SizedBox(height: AppSpacing.xxl),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Recent Activity', style: TextStyle(fontWeight: FontWeight.bold)),
                  TextButton(
                    onPressed: () => context.push(AppRoutes.impact),
                    child: const Text('My Impact'),
                  ),
                ],
              ),
              activitiesAsync.when(
                data: (activities) => Column(
                  children: activities.map((a) {
                    return Container(
                      margin: const EdgeInsets.only(bottom: AppSpacing.md),
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceVariant,
                        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.eco, color: Colors.white, size: 20),
                          ),
                          const SizedBox(width: AppSpacing.lg),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(a.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                                Text(a.dateLabel,
                                    style: const TextStyle(
                                        color: AppColors.textSecondary, fontSize: 12)),
                              ],
                            ),
                          ),
                          StatusBadge(status: a.status),
                        ],
                      ),
                    );
                  }).toList(),
                ),
                loading: () => const LoadingView(),
                error: (_, __) => const SizedBox(),
              ),
              const SizedBox(height: AppSpacing.lg),
              ListTile(
                leading: const Icon(Icons.assignment_outlined),
                title: const Text('My Applications'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push(AppRoutes.applications),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatsCard extends StatelessWidget {
  const _StatsCard({required this.stats});

  final UserStats stats;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      ),
      child: Row(
        children: [
          _stat('${stats.eventsAttended}', 'Events Attended'),
          _divider(),
          _stat('${stats.hoursVolunteered}', 'Hours Volunteered'),
          _divider(),
          _stat('${stats.applicationsCount}', 'Applications'),
        ],
      ),
    );
  }

  Widget _divider() => Container(width: 1, height: 40, color: AppColors.border);

  Widget _stat(String value, String label) {
    return Expanded(
      child: Column(
        children: [
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
          const SizedBox(height: 4),
          Text(label,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
        ],
      ),
    );
  }
}
