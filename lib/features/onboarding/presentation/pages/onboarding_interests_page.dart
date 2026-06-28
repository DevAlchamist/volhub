import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:volhub/app/di.dart';
import 'package:volhub/app/session/mock_session.dart';
import 'package:volhub/core/theme/app_colors.dart';
import 'package:volhub/core/theme/app_spacing.dart';
import 'package:volhub/core/widgets/loading_view.dart';
import 'package:volhub/features/onboarding/presentation/widgets/onboarding_shell.dart';

class OnboardingInterestsPage extends ConsumerWidget {
  const OnboardingInterestsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dataAsync = ref.watch(onboardingDataProvider);
    final session = ref.watch(sessionProvider);

    return dataAsync.when(
      loading: () => const Scaffold(body: LoadingView()),
      error: (e, _) => Scaffold(body: Center(child: Text('$e'))),
      data: (data) => OnboardingShell(
        step: 2,
        onBack: () {
          ref.read(sessionProvider.notifier).prevOnboardingStep();
          context.go('/onboarding/1');
        },
        onContinue: () {
          ref.read(sessionProvider.notifier).nextOnboardingStep();
          context.go('/onboarding/3');
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              data.step2Title,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              data.step2Subtitle,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: AppSpacing.xxl),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: data.interests.map((interest) {
                final selected = session.selectedInterests.contains(interest);
                return FilterChip(
                  label: Text(interest),
                  selected: selected,
                  onSelected: (_) => ref
                      .read(sessionProvider.notifier)
                      .toggleInterest(interest),
                  selectedColor: AppColors.primary,
                  labelStyle: TextStyle(
                    color: selected ? AppColors.onPrimary : AppColors.primary,
                  ),
                  showCheckmark: false,
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}
