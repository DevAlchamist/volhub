import 'package:flutter/material.dart';
import 'package:volhub/core/theme/app_colors.dart';
import 'package:volhub/core/theme/app_spacing.dart';
import 'package:volhub/core/widgets/app_back_button.dart';
import 'package:volhub/core/widgets/primary_button.dart';
import 'package:volhub/core/widgets/step_progress_bar.dart';

class OnboardingShell extends StatelessWidget {
  const OnboardingShell({
    super.key,
    required this.step,
    required this.onBack,
    required this.onContinue,
    required this.child,
    this.continueLabel = 'Continue',
    this.footer,
    this.secondaryAction,
  });

  final int step;
  final VoidCallback onBack;
  final VoidCallback onContinue;
  final Widget child;
  final String continueLabel;
  final Widget? footer;
  final Widget? secondaryAction;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.screenPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  AppBackButton(onPressed: onBack),
                  const Spacer(),
                  Text(
                    '$step of 3',
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              StepProgressBar(currentStep: step),
              const SizedBox(height: AppSpacing.xxxl),
              Expanded(
                child: SingleChildScrollView(child: child),
              ),
              PrimaryButton(
                label: continueLabel,
                icon: Icons.arrow_forward,
                onPressed: onContinue,
              ),
              if (secondaryAction != null) ...[
                const SizedBox(height: AppSpacing.md),
                secondaryAction!,
              ],
              if (footer != null) ...[
                const SizedBox(height: AppSpacing.md),
                footer!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}
