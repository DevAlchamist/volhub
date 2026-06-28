import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:volhub/app/di.dart';
import 'package:volhub/core/constants/app_routes.dart';
import 'package:volhub/core/navigation/app_navigation.dart';
import 'package:volhub/core/theme/app_colors.dart';
import 'package:volhub/core/theme/app_spacing.dart';
import 'package:volhub/core/widgets/app_logo.dart';
import 'package:volhub/core/widgets/app_search_bar.dart';
import 'package:volhub/core/widgets/category_chip.dart';
import 'package:volhub/core/widgets/loading_view.dart';
import 'package:volhub/core/widgets/section_header.dart';
import 'package:volhub/features/events/presentation/widgets/featured_event_card.dart';
import 'package:volhub/features/home/domain/entities/opportunity.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  String _selectedCategory = 'all';

  @override
  Widget build(BuildContext context) {
    final config = ref.watch(appConfigProvider);
    final categories = ref.watch(categoriesProvider);
    final featured = ref.watch(featuredEventsProvider);
    final nearby = ref.watch(nearbyEventsProvider);
    final opportunities = ref.watch(opportunitiesProvider);
    final user = ref.watch(currentUserProvider);

    return Scaffold(
      body: SafeArea(
        child: config.when(
          loading: () => const LoadingView(),
          error: (e, _) => Center(child: Text('$e')),
          data: (appConfig) => CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.screenPadding),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const AppLogo(size: 40),
                          const SizedBox(width: 10),
                          Text(
                            appConfig.appName,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                          const Spacer(),
                          IconButton(
                            onPressed: () => context.push(AppRoutes.notifications),
                            icon: Stack(
                              children: [
                                const Icon(Icons.notifications_outlined),
                                Positioned(
                                  right: 0,
                                  top: 0,
                                  child: Container(
                                    width: 8,
                                    height: 8,
                                    decoration: const BoxDecoration(
                                      color: AppColors.notificationDot,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          user.when(
                            data: (u) => GestureDetector(
                              onTap: () => context.go(AppRoutes.profile),
                              child: CircleAvatar(
                                backgroundImage: NetworkImage(u.avatarUrl),
                                radius: 18,
                              ),
                            ),
                            loading: () => const CircleAvatar(radius: 18),
                            error: (_, __) => const CircleAvatar(radius: 18),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      AppSearchBar(
                        hint: 'Search events, causes, people...',
                        onFilterTap: () => context.go(AppRoutes.explore),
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
                                selected: _selectedCategory == c.id,
                                onTap: () =>
                                    setState(() => _selectedCategory = c.id),
                              );
                            }).toList(),
                          ),
                        ),
                        loading: () => const SizedBox(height: 40),
                        error: (_, __) => const SizedBox.shrink(),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.screenPadding,
                  ),
                  child: SectionHeader(
                    title: 'Featured Events',
                    actionLabel: 'See all',
                    onAction: () => context.go(AppRoutes.explore),
                  ),
                ),
              ),
              featured.when(
                data: (events) => SliverToBoxAdapter(
                  child: SizedBox(
                    height: 220,
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.screenPadding,
                      ),
                      scrollDirection: Axis.horizontal,
                      itemCount: events.length,
                      separatorBuilder: (_, __) =>
                          const SizedBox(width: AppSpacing.md),
                      itemBuilder: (_, i) => FeaturedEventCard(
                        event: events[i],
                        onTap: () => context.pushEventDetails(events[i].id),
                      ),
                    ),
                  ),
                ),
                loading: () => const SliverToBoxAdapter(child: LoadingView()),
                error: (e, _) => SliverToBoxAdapter(child: Text('$e')),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.screenPadding,
                  ),
                  child: SectionHeader(
                    title: 'Volunteer Opportunities',
                    actionLabel: 'See all',
                    onAction: () => context.go(AppRoutes.explore),
                  ),
                ),
              ),
              opportunities.when(
                data: (list) => SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, i) => _OpportunityTile(
                      opportunity: list[i],
                      onTap: () => context.pushEventDetails(list[i].eventId),
                    ),
                    childCount: list.length,
                  ),
                ),
                loading: () => const SliverToBoxAdapter(child: LoadingView()),
                error: (e, _) => SliverToBoxAdapter(child: Text('$e')),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.screenPadding,
                  ),
                  child: SectionHeader(
                    title: 'Nearby Events',
                    actionLabel: 'See all',
                    onAction: () => context.go(AppRoutes.explore),
                  ),
                ),
              ),
              nearby.when(
                data: (events) => SliverToBoxAdapter(
                  child: SizedBox(
                    height: 200,
                    child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.screenPadding,
                        0,
                        AppSpacing.screenPadding,
                        AppSpacing.xxl,
                      ),
                      scrollDirection: Axis.horizontal,
                      itemCount: events.length,
                      itemBuilder: (_, i) {
                        final e = events[i];
                        return GestureDetector(
                          onTap: () => context.pushEventDetails(e.id),
                          child: SizedBox(
                            width: MediaQuery.sizeOf(context).width * 0.45,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: Image.network(
                                      e.imageUrl,
                                      width: double.infinity,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(e.title,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis),
                                Text(e.dateLabel,
                                    style: const TextStyle(
                                        color: AppColors.textSecondary,
                                        fontSize: 12)),
                                if (e.distanceKm != null)
                                  Container(
                                    margin: const EdgeInsets.only(top: 4),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: AppColors.surfaceVariant,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      '${e.distanceKm} km away',
                                      style: const TextStyle(fontSize: 11),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                      separatorBuilder: (_, __) =>
                          const SizedBox(width: AppSpacing.md),
                    ),
                  ),
                ),
                loading: () => const SliverToBoxAdapter(child: SizedBox()),
                error: (_, __) => const SliverToBoxAdapter(child: SizedBox()),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OpportunityTile extends StatelessWidget {
  const _OpportunityTile({required this.opportunity, required this.onTap});

  final Opportunity opportunity;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.screenPadding,
        vertical: 6,
      ),
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.border),
              borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.iconBg,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.volunteer_activism_outlined),
                ),
                const SizedBox(width: AppSpacing.lg),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(opportunity.title,
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      Text(opportunity.description,
                          style: const TextStyle(
                              color: AppColors.textSecondary, fontSize: 13)),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    opportunity.slotsLabel,
                    style: const TextStyle(
                      color: AppColors.onPrimary,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
