import 'package:flutter/material.dart';
import 'package:volhub/core/theme/app_colors.dart';
import 'package:volhub/core/theme/app_spacing.dart';
import 'package:volhub/core/widgets/app_back_button.dart';

class HelpFaqPage extends StatelessWidget {
  const HelpFaqPage({super.key});

  static const _faqs = [
    (
      'How do I apply to volunteer?',
      'Open an event, tap Apply as Volunteer, choose a role, and submit your application.',
    ),
    (
      'How do I register as an attendee?',
      'From event details, tap Register Now and complete the registration form.',
    ),
    (
      'Where can I track my applications?',
      'Go to Profile → My Applications to see pending, approved, and rejected requests.',
    ),
    (
      'Can I change my role?',
      'Yes. You can update your role anytime in Settings.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: const Text('Help & FAQ'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        children: _faqs
            .map(
              (faq) => ExpansionTile(
                title: Text(faq.$1,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: Text(
                      faq.$2,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            )
            .toList(),
      ),
    );
  }
}
