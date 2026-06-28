import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:volhub/core/navigation/app_navigation.dart';
import 'package:volhub/app/di.dart';
import 'package:volhub/core/theme/app_colors.dart';
import 'package:volhub/core/theme/app_spacing.dart';
import 'package:volhub/core/widgets/category_chip.dart';
import 'package:volhub/core/widgets/loading_view.dart';
import 'package:volhub/features/events/domain/entities/event.dart';
import 'package:cached_network_image/cached_network_image.dart';

class SavedPage extends ConsumerStatefulWidget {
  const SavedPage({super.key});

  @override
  ConsumerState<SavedPage> createState() => _SavedPageState();
}

class _SavedPageState extends ConsumerState<SavedPage> {
  String _category = 'all';

  @override
  Widget build(BuildContext context) {
    final saved = ref.watch(savedEventsProvider);
    final categories = ref.watch(categoriesProvider);

    return Scaffold(
      body: SafeArea(
        child: saved.when(
          loading: () => const LoadingView(),
          error: (e, _) => Center(child: Text('$e')),
          data: (events) {
            final filtered = _category == 'all'
                ? events
                : events.where((e) => e.categoryId == _category).toList();
            return ListView(
              padding: const EdgeInsets.all(AppSpacing.screenPadding),
              children: [
                Row(
                  children: [
                    const Icon(Icons.favorite, size: 28),
                    const SizedBox(width: 8),
                    Text('Saved',
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold)),
                    const Spacer(),
                    const Icon(Icons.search),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                categories.when(
                  data: (cats) => SizedBox(
                    height: 40,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: cats.map((c) {
                        return CategoryChip(
                          label: c.name,
                          selected: _category == c.id,
                          onTap: () => setState(() => _category = c.id),
                        );
                      }).toList(),
                    ),
                  ),
                  loading: () => const SizedBox(),
                  error: (_, __) => const SizedBox(),
                ),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  children: [
                    Text('Saved Events (${filtered.length})',
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    const Spacer(),
                    const Text('Sort by: Date',
                        style: TextStyle(color: AppColors.textSecondary)),
                    const Icon(Icons.keyboard_arrow_down, size: 16),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                ...filtered.map(
                  (e) => Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                    child: _SavedEventCard(
                      event: e,
                      onTap: () => context.pushEventDetails(e.id),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _SavedEventCard extends StatelessWidget {
  const _SavedEventCard({required this.event, required this.onTap});

  final Event event;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(AppSpacing.radiusLg),
                  ),
                  child: CachedNetworkImage(
                    imageUrl: event.imageUrl,
                    height: 160,
                    fit: BoxFit.cover,
                  ),
                ),
                Positioned(
                  top: 12,
                  left: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(event.category, style: const TextStyle(fontSize: 11)),
                  ),
                ),
                const Positioned(
                  top: 12,
                  right: 12,
                  child: CircleAvatar(
                    radius: 18,
                    backgroundColor: Colors.white,
                    child: Icon(Icons.favorite, size: 18),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(event.title,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined,
                          size: 14, color: AppColors.textSecondary),
                      const SizedBox(width: 4),
                      Expanded(child: Text(event.location, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary))),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.calendar_today_outlined,
                          size: 14, color: AppColors.textSecondary),
                      Text(' ${event.shortDate} · ${event.time.split(' ').first}',
                          style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text('FREE',
                            style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                      ),
                      const Spacer(),
                      OutlinedButton(
                        onPressed: onTap,
                        child: const Text('Register'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
