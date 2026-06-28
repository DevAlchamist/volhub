import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:volhub/core/theme/app_colors.dart';
import 'package:volhub/core/theme/app_spacing.dart';
import 'package:volhub/core/widgets/app_back_button.dart';
import 'package:volhub/core/widgets/loading_view.dart';
import 'package:volhub/core/widgets/primary_button.dart';
import 'package:volhub/core/widgets/step_progress_bar.dart';
import 'package:volhub/features/create_event/domain/entities/create_event_draft.dart';
import 'package:volhub/features/create_event/presentation/providers/create_event_draft_notifier.dart';

class CreateEventStepPage extends ConsumerWidget {
  const CreateEventStepPage({super.key, required this.step});

  final int step;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final draftAsync = ref.watch(createEventDraftProvider);

    return Scaffold(
      appBar: AppBar(
        leading: AppBackButton(
          onPressed: () {
            if (step > 1) {
              context.go('/organizer/create/${step - 1}');
            } else {
              context.pop();
            }
          },
        ),
        title: const Text('Create Event'),
        actions: [
          TextButton(onPressed: () {}, child: const Text('Save Draft')),
        ],
      ),
      body: draftAsync.when(
        loading: () => const LoadingView(),
        error: (e, _) => Center(child: Text('$e')),
        data: (draft) => Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenPadding),
              child: Column(
                children: [
                  StepProgressBar(currentStep: step),
                  const SizedBox(height: 8),
                  Text(
                    'Step $step of 3 — ${_stepLabel(step)}',
                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.screenPadding),
                child: _buildStep(context, ref, draft),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.screenPadding),
              child: PrimaryButton(
                label: step == 3 ? 'Publish Event' : _nextLabel(step),
                icon: step == 3 ? Icons.rocket_launch_outlined : Icons.arrow_forward,
                onPressed: () {
                  if (step < 3) {
                    context.go('/organizer/create/${step + 1}');
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Event published (mock)')),
                    );
                    context.go('/organizer/home');
                  }
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: 0,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.search), label: 'Search'),
          NavigationDestination(icon: Icon(Icons.favorite_border), label: 'Saved'),
          NavigationDestination(icon: Icon(Icons.chat_bubble_outline), label: 'Messages'),
          NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
      ),
    );
  }

  String _stepLabel(int s) {
    switch (s) {
      case 1:
        return 'Event Details';
      case 2:
        return 'Roles & Details';
      default:
        return 'Review & Publish';
    }
  }

  String _nextLabel(int s) => s == 1 ? 'Next: Roles & Details' : 'Next: Review & Publish';

  Widget _buildStep(BuildContext context, WidgetRef ref, CreateEventDraft draft) {
    final notifier = ref.read(createEventDraftProvider.notifier);

    switch (step) {
      case 1:
        return _Step1(draft: draft, onUpdate: notifier.setDraft);
      case 2:
        return _Step2(draft: draft);
      default:
        return _Step3(draft: draft);
    }
  }
}

class _Step1 extends StatelessWidget {
  const _Step1({required this.draft, required this.onUpdate});

  final CreateEventDraft draft;
  final void Function(CreateEventDraft) onUpdate;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Basic Information', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: AppSpacing.lg),
        const Text('Event Title', style: TextStyle(fontWeight: FontWeight.w600)),
        TextField(
          decoration: const InputDecoration(hintText: 'e.g. Beach Cleanup Drive'),
          controller: TextEditingController(text: draft.title),
          onChanged: (v) => onUpdate(draft.copyWith(title: v)),
        ),
        const SizedBox(height: AppSpacing.lg),
        const Text('Category', style: TextStyle(fontWeight: FontWeight.w600)),
        TextField(
          decoration: const InputDecoration(
            hintText: 'Select category',
            prefixIcon: Icon(Icons.label_outline),
            suffixIcon: Icon(Icons.keyboard_arrow_down),
          ),
          controller: TextEditingController(text: draft.category),
          onChanged: (v) => onUpdate(draft.copyWith(category: v)),
        ),
        const SizedBox(height: AppSpacing.lg),
        const Text('Event Type', style: TextStyle(fontWeight: FontWeight.w600)),
        Row(
          children: [
            Expanded(
              child: _typeChip('Volunteer', draft.eventType == 'volunteer', () {
                onUpdate(draft.copyWith(eventType: 'volunteer'));
              }),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _typeChip('Attendee', draft.eventType == 'attendee', () {
                onUpdate(draft.copyWith(eventType: 'attendee'));
              }),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xxl),
        const Text('Date & Time', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: AppSpacing.lg),
        Row(
          children: [
            Expanded(child: _dateField('Start Date', draft.startDate)),
            const SizedBox(width: 8),
            Expanded(child: _dateField('Start Time', draft.startTime)),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(child: _dateField('End Date', draft.endDate)),
            const SizedBox(width: 8),
            Expanded(child: _dateField('End Time', draft.endTime)),
          ],
        ),
        const SizedBox(height: AppSpacing.xxl),
        const Text('Location', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: AppSpacing.lg),
        TextField(
          decoration: const InputDecoration(
            hintText: 'Search location or enter address',
            prefixIcon: Icon(Icons.location_on_outlined),
          ),
          controller: TextEditingController(text: draft.location),
          onChanged: (v) => onUpdate(draft.copyWith(location: v)),
        ),
      ],
    );
  }

  Widget _typeChip(String label, bool selected, VoidCallback onTap) {
    return Material(
      color: selected ? AppColors.primary : AppColors.surfaceVariant,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: selected ? Colors.white : AppColors.primary,
            ),
          ),
        ),
      ),
    );
  }

  Widget _dateField(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
        const SizedBox(height: 4),
        TextField(
          decoration: InputDecoration(
            hintText: value,
            prefixIcon: Icon(
              label.contains('Time') ? Icons.access_time : Icons.calendar_today,
              size: 20,
            ),
          ),
        ),
      ],
    );
  }
}

class _Step2 extends StatelessWidget {
  const _Step2({required this.draft});

  final CreateEventDraft draft;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text('Volunteer Roles', style: TextStyle(fontWeight: FontWeight.bold)),
            const Spacer(),
            OutlinedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add Role'),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        ...draft.roles.map((role) {
          return Container(
            margin: const EdgeInsets.only(bottom: AppSpacing.md),
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.border),
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(role.title,
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                    ),
                    Icon(Icons.delete_outline, color: Colors.red.shade300, size: 20),
                  ],
                ),
                Text(role.description,
                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  children: role.skills
                      .map((s) => Chip(label: Text(s, style: const TextStyle(fontSize: 11))))
                      .toList(),
                ),
                const SizedBox(height: 8),
                Text('${role.slots} slots available',
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
              ],
            ),
          );
        }),
        const SizedBox(height: AppSpacing.xxl),
        const Text('Event Description', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: AppSpacing.lg),
        TextField(
          maxLines: 5,
          decoration: InputDecoration(
            hintText: 'Describe your event...',
            alignLabelWithHint: true,
            suffix: Text(
              '${draft.description.length}/500',
              style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
            ),
          ),
          controller: TextEditingController(text: draft.description),
        ),
        const SizedBox(height: AppSpacing.xxl),
        const Text('Requirements & Tags', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: AppSpacing.lg),
        const Text('Requirements', style: TextStyle(color: AppColors.textSecondary)),
        const TextField(decoration: InputDecoration(hintText: 'List any requirements...')),
        const SizedBox(height: AppSpacing.md),
        Wrap(
          spacing: 8,
          children: ['Outdoor', 'Indoor', 'Physical', 'Remote'].map((t) {
            final selected = draft.tags.contains(t);
            return FilterChip(
              label: Text(t),
              selected: selected,
              onSelected: (_) {},
              selectedColor: AppColors.primary,
              labelStyle: TextStyle(
                color: selected ? AppColors.onPrimary : AppColors.primary,
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: AppSpacing.xxl),
        const Text('Visibility', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: AppSpacing.lg),
        _visibilityTile(
          selected: draft.visibility == 'public',
          icon: Icons.public,
          title: 'Public',
          subtitle: 'Anyone can find and join this event',
        ),
        const SizedBox(height: AppSpacing.md),
        _visibilityTile(
          selected: draft.visibility == 'private',
          icon: Icons.lock_outline,
          title: 'Private',
          subtitle: 'Only people with the link can join',
        ),
      ],
    );
  }

  Widget _visibilityTile({
    required bool selected,
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: selected ? AppColors.primary : AppColors.surface,
        border: Border.all(color: selected ? AppColors.primary : AppColors.border),
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      child: Row(
        children: [
          Icon(icon, color: selected ? Colors.white : AppColors.textSecondary),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: selected ? Colors.white : AppColors.primary,
                    )),
                Text(subtitle,
                    style: TextStyle(
                      color: selected ? Colors.white70 : AppColors.textSecondary,
                      fontSize: 12,
                    )),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Step3 extends StatelessWidget {
  const _Step3({required this.draft});

  final CreateEventDraft draft;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
            color: AppColors.surfaceVariant,
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                height: 140,
                alignment: Alignment.center,
                child: const Icon(Icons.image_outlined, size: 48, color: AppColors.textSecondary),
              ),
              Container(
                padding: const EdgeInsets.all(AppSpacing.lg),
                color: Colors.black54,
                child: Text(draft.title,
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  children: [
                    _info(Icons.location_on_outlined, draft.location),
                    _info(Icons.calendar_today, draft.startDate),
                    _info(Icons.access_time, '${draft.startTime} — ${draft.endTime}'),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text('FREE',
                            style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xxl),
        const Text('Event Details', style: TextStyle(fontWeight: FontWeight.bold)),
        ...[
          ('Title', draft.title),
          ('Category', draft.category),
          ('Type', draft.eventType),
          ('Date', draft.startDate),
        ].map((e) => _editRow(e.$1, e.$2)),
        const SizedBox(height: AppSpacing.lg),
        const Text('Volunteer Roles', style: TextStyle(fontWeight: FontWeight.bold)),
        ...draft.roles.map((r) => _editRow(r.title, '${r.slots} slots')),
        const SizedBox(height: AppSpacing.lg),
        _editRow('Visibility', 'Public Event'),
        const SizedBox(height: AppSpacing.lg),
        Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: AppColors.surfaceVariant,
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          ),
          child: const Row(
            children: [
              Icon(Icons.info_outline, size: 20),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Once published, volunteers can discover and apply to your event.',
                  style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.visibility_outlined),
                label: const Text('Preview'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _info(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppColors.textSecondary),
          const SizedBox(width: 8),
          Text(text, style: const TextStyle(fontSize: 13)),
        ],
      ),
    );
  }

  Widget _editRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          const Text('Edit', style: TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
