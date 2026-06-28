import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:volhub/app/di.dart';
import 'package:volhub/core/theme/app_colors.dart';
import 'package:volhub/core/theme/app_spacing.dart';
import 'package:volhub/core/widgets/app_back_button.dart';
import 'package:volhub/core/widgets/event_pass_card.dart';
import 'package:volhub/core/widgets/loading_view.dart';
import 'package:volhub/core/widgets/primary_button.dart';
import 'package:volhub/core/widgets/secondary_button.dart';
class RegistrationConfirmedPage extends ConsumerWidget {
  const RegistrationConfirmedPage({super.key, required this.eventId});

  final String eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final eventAsync = ref.watch(eventByIdProvider(eventId));
    final userAsync = ref.watch(currentUserProvider);

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: const Text('Registration Confirmed'),
      ),
      body: eventAsync.when(
        loading: () => const LoadingView(),
        error: (e, _) => Center(child: Text('$e')),
        data: (event) {
          if (event == null) return const Center(child: Text('Event not found'));
          return userAsync.when(
            loading: () => const LoadingView(),
            error: (e, _) => Center(child: Text('$e')),
            data: (user) => ListView(
              padding: const EdgeInsets.all(AppSpacing.screenPadding),
              children: [
                const SizedBox(height: AppSpacing.xxl),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.check, color: Colors.white, size: 32),
                ),
                const SizedBox(height: AppSpacing.lg),
                const Text("You're Registered!",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22),
                    textAlign: TextAlign.center),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Your spot is confirmed for ${event.title}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
                const SizedBox(height: AppSpacing.xxl),
                EventPassCard(
                  eventTitle: event.title,
                  attendeeName: user.name,
                  dateLabel: event.dateLabel,
                  time: event.time,
                  location: event.location,
                  passId: '#VH-2025-08472',
                ),
                const SizedBox(height: AppSpacing.xxl),
                PrimaryButton(
                  label: 'Add to Calendar',
                  icon: Icons.calendar_month_outlined,
                  onPressed: () {},
                ),
                const SizedBox(height: AppSpacing.md),
                SecondaryButton(
                  label: 'Share Pass',
                  icon: Icons.share_outlined,
                  onPressed: () {},
                ),
                const SizedBox(height: AppSpacing.lg),
                Center(
                  child: TextButton(
                    onPressed: () => context.pop(),
                    child: const Text('View Event Details'),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

}
