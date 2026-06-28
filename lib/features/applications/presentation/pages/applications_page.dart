import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:volhub/core/navigation/app_navigation.dart';
import 'package:volhub/app/di.dart';
import 'package:volhub/core/theme/app_colors.dart';
import 'package:volhub/core/theme/app_spacing.dart';
import 'package:volhub/core/widgets/app_back_button.dart';
import 'package:volhub/core/widgets/category_chip.dart';
import 'package:volhub/core/widgets/loading_view.dart';
import 'package:volhub/core/widgets/status_badge.dart';
import 'package:volhub/features/applications/domain/entities/application.dart';
import 'package:cached_network_image/cached_network_image.dart';

final applicationsListProvider = FutureProvider.family<List<VolunteerApplication>, String>(
  (ref, filter) => ref.watch(applicationRepositoryProvider).getAll(statusFilter: filter),
);

class ApplicationsPage extends ConsumerStatefulWidget {
  const ApplicationsPage({super.key});

  @override
  ConsumerState<ApplicationsPage> createState() => _ApplicationsPageState();
}

class _ApplicationsPageState extends ConsumerState<ApplicationsPage> {
  String _filter = 'All';
  final _filters = ['All', 'Pending', 'Approved', 'Rejected'];

  @override
  Widget build(BuildContext context) {
    final appsAsync = ref.watch(applicationsListProvider(_filter));

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: const Text('My Applications'),
        actions: [IconButton(onPressed: () {}, icon: const Icon(Icons.tune))],
      ),
      body: appsAsync.when(
        loading: () => const LoadingView(),
        error: (e, _) => Center(child: Text('$e')),
        data: (apps) => ListView(
          padding: const EdgeInsets.all(AppSpacing.screenPadding),
          children: [
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: _filters.map((f) {
                  return CategoryChip(
                    label: f,
                    selected: _filter == f,
                    onTap: () => setState(() => _filter = f),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text('Applications (${apps.length})',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            const Text('Track the status of your volunteer requests',
                style: TextStyle(color: AppColors.textSecondary)),
            const SizedBox(height: AppSpacing.lg),
            ...apps.map((a) => _ApplicationCard(app: a, onOpenEvent: () {
                  context.pushEventDetails(a.eventId);
                })),
          ],
        ),
      ),
    );
  }
}

class _ApplicationCard extends StatelessWidget {
  const _ApplicationCard({required this.app, required this.onOpenEvent});

  final VolunteerApplication app;
  final VoidCallback onOpenEvent;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onOpenEvent,
      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      child: Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.lg),
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: CachedNetworkImage(
                  imageUrl: app.imageUrl,
                  width: 56,
                  height: 56,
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
                          child: Text(app.eventTitle,
                              style: const TextStyle(fontWeight: FontWeight.bold)),
                        ),
                        StatusBadge(status: app.status),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.location_on_outlined,
                            size: 14, color: AppColors.textSecondary),
                        Text(' ${app.dateLabel} · ${app.location}',
                            style: const TextStyle(
                                color: AppColors.textSecondary, fontSize: 12)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Role', style: TextStyle(color: AppColors.textSecondary, fontSize: 11)),
                    Text(app.role, style: const TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Applied', style: TextStyle(color: AppColors.textSecondary, fontSize: 11)),
                    Text(app.appliedDate, style: const TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ],
          ),
          if (app.hasPass) ...[
            const SizedBox(height: AppSpacing.lg),
            OutlinedButton.icon(
              onPressed: () => context.push('/applications/${app.id}/pass'),
              icon: const Icon(Icons.confirmation_number_outlined),
              label: const Text('View Pass'),
            ),
          ],
          if (app.hasFeedback) ...[
            const SizedBox(height: AppSpacing.sm),
            TextButton.icon(
              onPressed: () => context.push('/applications/${app.id}/feedback'),
              icon: const Icon(Icons.chat_bubble_outline, size: 18),
              label: const Text('See feedback'),
            ),
          ],
        ],
      ),
    ),
    );
  }
}
