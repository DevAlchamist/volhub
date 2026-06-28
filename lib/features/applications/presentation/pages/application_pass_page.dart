import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:volhub/core/navigation/app_navigation.dart';
import 'package:volhub/app/di.dart';
import 'package:volhub/core/theme/app_spacing.dart';
import 'package:volhub/core/widgets/app_back_button.dart';
import 'package:volhub/core/widgets/event_pass_card.dart';
import 'package:volhub/core/widgets/loading_view.dart';
import 'package:volhub/core/widgets/primary_button.dart';
import 'package:volhub/core/widgets/secondary_button.dart';

class ApplicationPassPage extends ConsumerWidget {
  const ApplicationPassPage({super.key, required this.applicationId});

  final String applicationId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appAsync = ref.watch(applicationByIdProvider(applicationId));
    final eventAsync = appAsync.when(
      data: (app) => app == null
          ? const AsyncValue.data(null)
          : ref.watch(eventByIdProvider(app.eventId)),
      loading: () => const AsyncValue.loading(),
      error: (e, s) => AsyncValue.error(e, s),
    );

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: const Text('Volunteer Pass'),
      ),
      body: appAsync.when(
        loading: () => const LoadingView(),
        error: (e, _) => Center(child: Text('$e')),
        data: (app) {
          if (app == null) {
            return const Center(child: Text('Application not found'));
          }
          return eventAsync.when(
            loading: () => const LoadingView(),
            error: (e, _) => Center(child: Text('$e')),
            data: (event) {
              if (event == null) {
                return const Center(child: Text('Event not found'));
              }
              return ListView(
                padding: const EdgeInsets.all(AppSpacing.screenPadding),
                children: [
                  const SizedBox(height: AppSpacing.lg),
                  const Text('Application Approved',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Your volunteer pass for ${event.title}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  EventPassCard(
                    eventTitle: event.title,
                    attendeeName: 'Arjun Mehta',
                    dateLabel: event.dateLabel,
                    time: event.time,
                    location: event.location,
                    passId: '#VH-${applicationId.toUpperCase()}',
                    roleLabel: app.role,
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
                      onPressed: () => context.pushEventDetails(event.id),
                      child: const Text('View Event Details'),
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
