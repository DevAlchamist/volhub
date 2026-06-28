import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:volhub/app/di.dart';
import 'package:volhub/core/theme/app_colors.dart';
import 'package:volhub/core/theme/app_spacing.dart';
import 'package:volhub/core/widgets/app_back_button.dart';
import 'package:volhub/core/widgets/loading_view.dart';
import 'package:volhub/features/impact/domain/entities/impact_data.dart';

class ImpactPage extends ConsumerWidget {
  const ImpactPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final impactAsync = ref.watch(impactDataProvider);

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: const Text('My Impact'),
        actions: [
          IconButton(onPressed: () {}, icon: const Icon(Icons.share_outlined)),
        ],
      ),
      body: impactAsync.when(
        loading: () => const LoadingView(),
        error: (e, _) => Center(child: Text('$e')),
        data: (data) => ListView(
          padding: const EdgeInsets.all(AppSpacing.screenPadding),
          children: [
            _SummaryCard(summary: data.summary),
            const SizedBox(height: AppSpacing.xxl),
            const Text('Volunteer Hours by Month',
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: AppSpacing.lg),
            _BarChart(monthly: data.monthlyHours, total: data.summary.totalHours),
            const SizedBox(height: AppSpacing.xxl),
            const Text('Badges Earned', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: AppSpacing.lg),
            SizedBox(
              height: 100,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: data.badges.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (_, i) {
                  final b = data.badges[i];
                  return Container(
                    width: 140,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.eco, size: 24),
                        const Spacer(),
                        Text(b.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        Text(b.subtitle, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                      ],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),
            const Text('Recent Volunteer Log', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: AppSpacing.lg),
            ...data.volunteerLog.map((log) => _LogTile(entry: log)),
          ],
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.summary});

  final ImpactSummary summary;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xxl),
      decoration: BoxDecoration(
        color: AppColors.impactCard,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('TOTAL IMPACT',
              style: TextStyle(color: Colors.white54, fontSize: 11, letterSpacing: 1)),
          const SizedBox(height: 8),
          Text('${summary.totalHours} hrs',
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.bold, fontSize: 32)),
          Text(
            'across ${summary.eventCount} events · ${summary.applicationCount} applications',
            style: const TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: AppSpacing.lg),
          Wrap(
            spacing: 8,
            children: summary.categories.map((c) {
              return Chip(
                label: Text(c, style: const TextStyle(color: Colors.white, fontSize: 11)),
                backgroundColor: Colors.white24,
                side: BorderSide.none,
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _BarChart extends StatelessWidget {
  const _BarChart({required this.monthly, required this.total});

  final List<MonthlyHours> monthly;
  final int total;

  @override
  Widget build(BuildContext context) {
    final maxH = monthly.map((m) => m.hours).reduce((a, b) => a > b ? a : b);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Text('Last 6 months', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
              const Spacer(),
              Text('Total: $total hrs', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          SizedBox(
            height: 120,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: monthly.map((m) {
                final h = maxH == 0 ? 0.0 : m.hours / maxH * 100;
                return Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Container(
                        height: h,
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(m.month, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _LogTile extends StatelessWidget {
  const _LogTile({required this.entry});

  final VolunteerLogEntry entry;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.eco, color: Colors.white, size: 20),
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(entry.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                Text(entry.dateLabel,
                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text('${entry.hours} hrs',
                style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}
