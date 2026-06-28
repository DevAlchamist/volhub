import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:volhub/app/di.dart';
import 'package:volhub/app/session/mock_session.dart';
import 'package:volhub/core/constants/app_routes.dart';
import 'package:volhub/core/constants/user_role.dart';
import 'package:volhub/core/theme/app_colors.dart';
import 'package:volhub/core/theme/app_spacing.dart';
import 'package:volhub/core/widgets/loading_view.dart';
import 'package:volhub/features/onboarding/presentation/widgets/onboarding_shell.dart';

class OnboardingProfilePage extends ConsumerStatefulWidget {
  const OnboardingProfilePage({super.key});

  @override
  ConsumerState<OnboardingProfilePage> createState() =>
      _OnboardingProfilePageState();
}

class _OnboardingProfilePageState extends ConsumerState<OnboardingProfilePage> {
  final _nameController = TextEditingController();
  final _cityController = TextEditingController();
  final _bioController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _cityController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  void _finish({bool skipProfile = false}) {
    if (!skipProfile) {
      ref.read(sessionProvider.notifier).updateProfile(
            name: _nameController.text,
            city: _cityController.text,
            bio: _bioController.text,
          );
      ref.read(userRepositoryProvider).updateProfile(
            name: _nameController.text.isNotEmpty ? _nameController.text : null,
            location: _cityController.text.isNotEmpty ? _cityController.text : null,
            bio: _bioController.text.isNotEmpty ? _bioController.text : null,
            interests: ref.read(sessionProvider).selectedInterests,
          );
    }
    ref.read(sessionProvider.notifier).completeOnboarding();
    final role = ref.read(sessionProvider).role;
    if (role == UserRole.organizer) {
      context.go(AppRoutes.organizerHome);
    } else {
      context.go(AppRoutes.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dataAsync = ref.watch(onboardingDataProvider);
    final session = ref.watch(sessionProvider);

    return dataAsync.when(
      loading: () => const Scaffold(body: LoadingView()),
      error: (e, _) => Scaffold(body: Center(child: Text('$e'))),
      data: (data) => OnboardingShell(
        step: 3,
        continueLabel: 'Finish & Explore',
        onBack: () {
          ref.read(sessionProvider.notifier).prevOnboardingStep();
          context.go('/onboarding/2');
        },
        onContinue: () => _finish(),
        secondaryAction: TextButton(
          onPressed: () => _finish(skipProfile: true),
          child: const Text('Skip for now'),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              data.profileTitle,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              data.profileSubtitle,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: AppSpacing.xxl),
            Center(
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: 48,
                    backgroundColor: AppColors.iconBg,
                    child: Icon(
                      Icons.person,
                      size: 48,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.camera_alt,
                        color: Colors.white,
                        size: 16,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Center(
              child: Text(
                'Add Photo',
                style: TextStyle(fontWeight: FontWeight.w500),
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),
            const Text('Full Name', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                hintText: 'Enter your full name',
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            const Text('City / Location',
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            TextField(
              controller: _cityController,
              decoration: const InputDecoration(
                hintText: 'Enter your city',
                prefixIcon: Icon(Icons.location_on_outlined),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            const Text('Bio', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            TextField(
              controller: _bioController,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'Tell us a little about yourself...',
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            const Text('Your Interests',
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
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
