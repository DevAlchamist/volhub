import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:volhub/core/navigation/app_navigation.dart';
import 'package:volhub/app/di.dart';
import 'package:volhub/core/theme/app_colors.dart';
import 'package:volhub/core/theme/app_spacing.dart';
import 'package:volhub/core/widgets/app_search_bar.dart';
import 'package:volhub/core/widgets/loading_view.dart';
import 'package:volhub/features/events/presentation/widgets/event_list_card.dart';

class ExplorePage extends ConsumerStatefulWidget {
  const ExplorePage({super.key});

  @override
  ConsumerState<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends ConsumerState<ExplorePage> {
  final _filters = ['Environment', 'Free', 'This Weekend'];

  @override
  Widget build(BuildContext context) {
    final eventsAsync = ref.watch(
      FutureProvider((ref) => ref.watch(eventRepositoryProvider).explore()),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Explore Events')),
      body: eventsAsync.when(
        loading: () => const LoadingView(),
        error: (e, _) => Center(child: Text('$e')),
        data: (events) => ListView(
          padding: const EdgeInsets.all(AppSpacing.screenPadding),
          children: [
            AppSearchBar(hint: 'Search events, causes, people...', showFilter: false),
            const SizedBox(height: AppSpacing.lg),
            SizedBox(
              height: 36,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: _filters.map((f) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Chip(
                      label: Text(f),
                      deleteIcon: const Icon(Icons.close, size: 16),
                      onDeleted: () {},
                      backgroundColor: AppColors.primary,
                      labelStyle: const TextStyle(color: AppColors.onPrimary),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                Text('Results (${events.length})',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                const Spacer(),
                const Text('Sort: Relevance',
                    style: TextStyle(color: AppColors.textSecondary)),
                const Icon(Icons.keyboard_arrow_down, size: 18),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            ...events.map(
              (e) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                child: EventListCard(
                  event: e,
                  onTap: () => context.pushEventDetails(e.id),
                ),
              ),
            ),
            OutlinedButton(
              onPressed: () {},
              child: const Text('Load More'),
            ),
            const SizedBox(height: 80),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {},
        label: const Text('Filters'),
        icon: const Icon(Icons.tune),
      ),
    );
  }
}
