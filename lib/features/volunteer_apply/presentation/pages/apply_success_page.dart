import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:volhub/app/di.dart';
import 'package:volhub/core/constants/app_routes.dart';
import 'package:volhub/core/theme/app_colors.dart';
import 'package:volhub/core/theme/app_spacing.dart';
import 'package:volhub/core/widgets/loading_view.dart';
import 'package:volhub/core/widgets/primary_button.dart';
import 'package:volhub/core/widgets/secondary_button.dart';

class ApplySuccessPage extends ConsumerWidget {
  const ApplySuccessPage({super.key, required this.eventId});

  final String eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final eventAsync = ref.watch(eventByIdProvider(eventId));

    return Scaffold(
      body: SafeArea(
        child: eventAsync.when(
          loading: () => const LoadingView(),
          error: (e, _) => Center(child: Text('$e')),
          data: (event) {
            if (event == null) return const Center(child: Text('Event not found'));
            final role = event.volunteerRoles.isNotEmpty
                ? event.volunteerRoles.first.title
                : 'Volunteer';
            return Padding(
              padding: const EdgeInsets.all(AppSpacing.screenPadding),
              child: Column(
                children: [
                  const SizedBox(height: AppSpacing.xxxl),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(Icons.check, color: Colors.white, size: 40),
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  const Text('Application Submitted!',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22),
                      textAlign: TextAlign.center),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'Your application for $role at ${event.title} has been sent to ${event.organizerName}.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.textSecondary, height: 1.5),
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    ),
                    child: Column(
                      children: [
                        _row(Icons.assignment_outlined, 'Role', role),
                        const Divider(),
                        _row(Icons.calendar_today_outlined, 'Event Date', event.dateLabel),
                        const Divider(),
                        _row(Icons.schedule, 'Response by', 'Within 3 days'),
                        const Divider(),
                        _row(Icons.notifications_outlined, 'Notification', "You'll be notified via app"),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  const Text(
                    'You can track your application status in My Applications under your Profile.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                  ),
                  const Spacer(),
                  PrimaryButton(
                    label: 'View My Applications',
                    icon: Icons.list_alt,
                    onPressed: () => context.push(AppRoutes.applications),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  SecondaryButton(
                    label: 'Back to Event',
                    icon: Icons.arrow_back,
                    onPressed: () => context.pop(),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _row(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.textSecondary),
          const SizedBox(width: 12),
          Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
          const Spacer(),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
