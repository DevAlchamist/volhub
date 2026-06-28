import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:volhub/core/navigation/app_navigation.dart';
import 'package:volhub/app/di.dart';
import 'package:volhub/core/theme/app_colors.dart';
import 'package:volhub/core/theme/app_spacing.dart';
import 'package:volhub/core/widgets/app_back_button.dart';
import 'package:volhub/core/widgets/loading_view.dart';
import 'package:volhub/core/widgets/primary_button.dart';
import 'package:volhub/features/events/domain/entities/event.dart';
import 'package:volhub/features/registration/domain/entities/registration_data.dart';
import 'package:cached_network_image/cached_network_image.dart';

final registrationDefaultsProvider = FutureProvider(
  (ref) => ref.watch(registrationRepositoryProvider).loadDefaults(),
);

class RegistrationPage extends ConsumerStatefulWidget {
  const RegistrationPage({super.key, required this.eventId});

  final String eventId;

  @override
  ConsumerState<RegistrationPage> createState() => _RegistrationPageState();
}

class _RegistrationPageState extends ConsumerState<RegistrationPage> {
  String? _ticketId;
  int _spots = 1;
  late TextEditingController _name;
  late TextEditingController _email;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController();
    _email = TextEditingController();
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final eventAsync = ref.watch(eventByIdProvider(widget.eventId));
    final defaultsAsync = ref.watch(registrationDefaultsProvider);

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: const Text('Register for Event'),
      ),
      body: eventAsync.when(
        loading: () => const LoadingView(),
        error: (e, _) => Center(child: Text('$e')),
        data: (event) {
          if (event == null) return const Center(child: Text('Event not found'));
          return defaultsAsync.when(
            loading: () => const LoadingView(),
            error: (e, _) => Center(child: Text('$e')),
            data: (defaults) {
              _ticketId ??= defaults.ticketTypes.first.id;
              if (_name.text.isEmpty) {
                _name.text = defaults.fullName;
                _email.text = defaults.email;
              }
              return ListView(
                padding: const EdgeInsets.all(AppSpacing.screenPadding),
                children: [
                  _EventSummary(event: event),
                  const SizedBox(height: AppSpacing.xxl),
                  const Text('Ticket Type', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: AppSpacing.lg),
                  ...defaults.ticketTypes.map((t) => _TicketCard(
                        ticket: t,
                        selected: _ticketId == t.id,
                        onTap: () => setState(() => _ticketId = t.id),
                      )),
                  const SizedBox(height: AppSpacing.xxl),
                  const Text('Attendee Details', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: AppSpacing.lg),
                  const Text('Full Name', style: TextStyle(color: AppColors.textSecondary)),
                  TextField(controller: _name),
                  const SizedBox(height: AppSpacing.lg),
                  const Text('Email Address', style: TextStyle(color: AppColors.textSecondary)),
                  TextField(controller: _email),
                  const SizedBox(height: AppSpacing.xxl),
                  const Text('Number of Spots', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: AppSpacing.lg),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton(
                          onPressed: _spots > 1
                              ? () => setState(() => _spots--)
                              : null,
                          icon: const Icon(Icons.remove_circle_outline),
                        ),
                        Text('$_spots',
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 20)),
                        IconButton(
                          onPressed: () => setState(() => _spots++),
                          style: IconButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                          ),
                          icon: const Icon(Icons.add),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 100),
                ],
              );
            },
          );
        },
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Row(
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Total', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                  Text('Free', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                ],
              ),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: PrimaryButton(
                  label: 'Confirm Registration',
                  icon: Icons.confirmation_number_outlined,
                  onPressed: () =>
                      context.pushOverlay(
                        '/events/${widget.eventId}/register/success',
                      ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TicketCard extends StatelessWidget {
  const _TicketCard({
    required this.ticket,
    required this.selected,
    required this.onTap,
  });

  final TicketType ticket;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Material(
        color: selected ? AppColors.primary : AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              border: Border.all(color: selected ? AppColors.primary : AppColors.border),
              borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ticket.title,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: selected ? Colors.white : AppColors.primary,
                        ),
                      ),
                      Text(
                        ticket.description,
                        style: TextStyle(
                          color: selected ? Colors.white70 : AppColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                if (selected) const Icon(Icons.check, color: Colors.white),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EventSummary extends StatelessWidget {
  const _EventSummary({required this.event});

  final Event event;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: CachedNetworkImage(
              imageUrl: event.imageUrl,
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
                Text(event.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                Text('${event.shortDate} · ${event.location}',
                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
