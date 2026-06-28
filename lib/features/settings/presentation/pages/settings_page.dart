import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:volhub/app/di.dart';
import 'package:volhub/app/session/mock_session.dart';
import 'package:volhub/core/constants/app_routes.dart';
import 'package:volhub/core/theme/app_colors.dart';
import 'package:volhub/core/theme/app_spacing.dart';
import 'package:volhub/core/widgets/app_back_button.dart';
import 'package:volhub/core/widgets/loading_view.dart';
import 'package:volhub/features/settings/domain/entities/settings_section.dart';

final settingsSectionsProvider = FutureProvider(
  (ref) => ref.watch(settingsRepositoryProvider).load(),
);

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sectionsAsync = ref.watch(settingsSectionsProvider);
    final repo = ref.watch(settingsRepositoryProvider);

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: const Text('Settings'),
      ),
      body: sectionsAsync.when(
        loading: () => const LoadingView(),
        error: (e, _) => Center(child: Text('$e')),
        data: (sections) => ListView(
          padding: const EdgeInsets.all(AppSpacing.screenPadding),
          children: [
            ...sections.map((section) => _SectionBlock(
                  section: section,
                  repo: repo,
                )),
            const SizedBox(height: AppSpacing.xxl),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.dangerBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.logout, color: AppColors.danger),
              ),
              title: const Text('Log Out',
                  style: TextStyle(
                      color: AppColors.danger, fontWeight: FontWeight.bold)),
              onTap: () {
                ref.read(sessionProvider.notifier).logout();
                context.go(AppRoutes.welcome);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionBlock extends ConsumerWidget {
  const _SectionBlock({required this.section, required this.repo});

  final SettingsSection section;
  final dynamic repo;

  void _onItemTap(BuildContext context, String id) {
    switch (id) {
      case 'edit_profile':
        context.push(AppRoutes.editProfile);
      case 'help':
        context.push(AppRoutes.helpFaq);
      case 'notif_prefs':
        context.push(AppRoutes.notifications);
      default:
        break;
    }
  }

  IconData _icon(String? name) {
    switch (name) {
      case 'shield':
        return Icons.shield_outlined;
      case 'language':
        return Icons.language;
      case 'location':
        return Icons.location_on_outlined;
      case 'dark_mode':
        return Icons.dark_mode_outlined;
      case 'chat':
        return Icons.chat_bubble_outline;
      case 'calendar':
        return Icons.calendar_today_outlined;
      case 'help':
        return Icons.help_outline;
      case 'description':
        return Icons.description_outlined;
      default:
        return Icons.person_outline;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 16, bottom: 8),
          child: Text(
            section.title,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
        ),
        ...section.items.map((item) {
          if (item.type == 'toggle') {
            return SwitchListTile(
              secondary: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.iconBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(_icon(item.icon), size: 20),
              ),
              title: Text(item.title, style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: item.subtitle != null ? Text(item.subtitle!) : null,
              value: repo.getToggle(item.id),
              onChanged: (v) {
                repo.setToggle(item.id, v);
                ref.invalidate(settingsSectionsProvider);
              },
            );
          }
          return ListTile(
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.iconBg,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(_icon(item.icon), size: 20),
            ),
            title: Text(item.title, style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: item.subtitle != null ? Text(item.subtitle!) : null,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (item.trailing != null)
                  Text(item.trailing!,
                      style: const TextStyle(color: AppColors.textSecondary)),
                const Icon(Icons.chevron_right),
              ],
            ),
            onTap: () => _onItemTap(context, item.id),
          );
        }),
      ],
    );
  }
}
