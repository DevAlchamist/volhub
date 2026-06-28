import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:volhub/app/di.dart';
import 'package:volhub/app/session/mock_session.dart';
import 'package:volhub/core/constants/app_routes.dart';
import 'package:volhub/core/theme/app_colors.dart';
import 'package:volhub/core/theme/app_spacing.dart';
import 'package:volhub/core/widgets/loading_view.dart';
import 'package:volhub/features/onboarding/presentation/widgets/onboarding_shell.dart';
import 'package:volhub/features/onboarding/presentation/widgets/role_selection_card.dart';

class OnboardingRolePage extends ConsumerStatefulWidget {
  const OnboardingRolePage({super.key});

  @override
  ConsumerState<OnboardingRolePage> createState() => _OnboardingRolePageState();
}

class _OnboardingRolePageState extends ConsumerState<OnboardingRolePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final session = ref.read(sessionProvider);
      if (session.selectedRoleId == null) {
        ref.read(onboardingDataProvider.future).then((data) {
          if (data.roles.isNotEmpty && mounted) {
            ref.read(sessionProvider.notifier).setRole(data.roles.first.id);
          }
        });
      }
    });
  }

  void _continue() {
    final session = ref.read(sessionProvider);
    if (session.selectedRoleId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a role to continue')),
      );
      return;
    }
    ref.read(sessionProvider.notifier).nextOnboardingStep();
    context.go('/onboarding/2');
  }

  @override
  Widget build(BuildContext context) {
    final dataAsync = ref.watch(onboardingDataProvider);
    final session = ref.watch(sessionProvider);

    return dataAsync.when(
      loading: () => const Scaffold(body: LoadingView()),
      error: (e, _) => Scaffold(body: Center(child: Text('$e'))),
      data: (data) => OnboardingShell(
        step: 1,
        onBack: () => context.go(AppRoutes.welcome),
        onContinue: _continue,
        footer: const Text(
          'You can change your role anytime in Settings',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'How will you use VolunteerHub?',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: AppSpacing.sm),
            const Text(
              'Choose your primary role. You can switch anytime.',
              style: TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: AppSpacing.xxl),
            ...data.roles.map(
              (role) => RoleSelectionCard(
                role: role,
                selected: session.selectedRoleId == role.id,
                onTap: () =>
                    ref.read(sessionProvider.notifier).setRole(role.id),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
