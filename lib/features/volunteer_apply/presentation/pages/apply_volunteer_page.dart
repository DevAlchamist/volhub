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
import 'package:cached_network_image/cached_network_image.dart';

class ApplyVolunteerPage extends ConsumerStatefulWidget {
  const ApplyVolunteerPage({super.key, required this.eventId});

  final String eventId;

  @override
  ConsumerState<ApplyVolunteerPage> createState() => _ApplyVolunteerPageState();
}

class _ApplyVolunteerPageState extends ConsumerState<ApplyVolunteerPage> {
  String? _selectedRoleId;
  final _motivation = TextEditingController();
  final _availability = {'Morning'};
  final _skills = {'Leadership'};

  @override
  void dispose() {
    _motivation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final eventAsync = ref.watch(eventByIdProvider(widget.eventId));

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: const Text('Apply as Volunteer'),
      ),
      body: eventAsync.when(
        loading: () => const LoadingView(),
        error: (e, _) => Center(child: Text('$e')),
        data: (event) {
          if (event == null) return const Center(child: Text('Event not found'));
          if (_selectedRoleId == null && event.volunteerRoles.isNotEmpty) {
            _selectedRoleId = event.volunteerRoles.first.id;
          }
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.screenPadding),
            children: [
              _EventSummary(event: event),
              const SizedBox(height: AppSpacing.xxl),
              const Text('Select a Role', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: AppSpacing.lg),
              ...event.volunteerRoles.map((role) {
                final selected = _selectedRoleId == role.id;
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: Material(
                    color: selected ? AppColors.primary : AppColors.surface,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                    child: InkWell(
                      onTap: () => setState(() => _selectedRoleId = role.id),
                      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                      child: Container(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: selected ? AppColors.primary : AppColors.border,
                          ),
                          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    role.title,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: selected ? Colors.white : AppColors.primary,
                                    ),
                                  ),
                                ),
                                if (selected)
                                  const Icon(Icons.check_circle, color: Colors.white),
                              ],
                            ),
                            Text(
                              role.description,
                              style: TextStyle(
                                color: selected ? Colors.white70 : AppColors.textSecondary,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 6,
                              children: role.tags.map((t) {
                                return Chip(
                                  label: Text(t, style: TextStyle(fontSize: 11, color: selected ? Colors.white : null)),
                                  backgroundColor: selected ? Colors.white24 : AppColors.iconBg,
                                  padding: EdgeInsets.zero,
                                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: selected ? Colors.white24 : AppColors.primary,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                '${role.slotsLeft} slots left',
                                style: TextStyle(
                                  color: selected ? Colors.white : AppColors.onPrimary,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
              const SizedBox(height: AppSpacing.xxl),
              const Text('Why do you want to volunteer?',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: _motivation,
                maxLines: 4,
                maxLength: 300,
                decoration: const InputDecoration(
                  hintText: 'Share your motivation...',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              const Text('Availability', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: AppSpacing.md),
              _chipGroup(['Morning', 'Afternoon', 'Evening'], _availability, (v) {
                setState(() {
                  if (_availability.contains(v)) {
                    _availability.remove(v);
                  } else {
                    _availability.add(v);
                  }
                });
              }),
              const SizedBox(height: AppSpacing.lg),
              const Text('Your Skills', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: AppSpacing.md),
              _chipGroup(['Leadership', 'Communication', 'Teamwork'], _skills, (v) {
                setState(() {
                  if (_skills.contains(v)) {
                    _skills.remove(v);
                  } else {
                    _skills.add(v);
                  }
                });
              }),
              const SizedBox(height: 100),
            ],
          );
        },
      ),
      bottomNavigationBar: eventAsync.maybeWhen(
        data: (event) => event == null
            ? null
            : SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: PrimaryButton(
                    label: 'Submit Application',
                    icon: Icons.send_outlined,
                    onPressed: () async {
                      final role = event.volunteerRoles
                          .firstWhere((r) => r.id == _selectedRoleId);
                      await ref.read(applicationRepositoryProvider).submitApplication(
                            eventId: event.id,
                            eventTitle: event.title,
                            role: role.title,
                            imageUrl: event.imageUrl,
                            location: event.location,
                            dateLabel: event.shortDate,
                          );
                      if (context.mounted) {
                        context.pushOverlay(
                          '/events/${widget.eventId}/apply/success',
                        );
                      }
                    },
                  ),
                ),
              ),
        orElse: () => null,
      ),
    );
  }

  Widget _chipGroup(
    List<String> options,
    Set<String> selected,
    ValueChanged<String> onTap,
  ) {
    return Wrap(
      spacing: 8,
      children: options.map((o) {
        final isSelected = selected.contains(o);
        return FilterChip(
          label: Text(o),
          selected: isSelected,
          onSelected: (_) => onTap(o),
          selectedColor: AppColors.primary,
          labelStyle: TextStyle(
            color: isSelected ? AppColors.onPrimary : AppColors.primary,
          ),
          showCheckmark: false,
        );
      }).toList(),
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
