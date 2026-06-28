import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:volhub/app/session/mock_session.dart';
import 'package:volhub/core/constants/app_routes.dart';
import 'package:volhub/core/constants/user_role.dart';
import 'package:volhub/features/applications/presentation/pages/application_feedback_page.dart';
import 'package:volhub/features/applications/presentation/pages/application_pass_page.dart';
import 'package:volhub/features/applications/presentation/pages/applications_page.dart';
import 'package:volhub/features/auth/presentation/pages/forgot_password_page.dart';
import 'package:volhub/features/auth/presentation/pages/login_page.dart';
import 'package:volhub/features/auth/presentation/pages/sign_up_page.dart';
import 'package:volhub/features/create_event/presentation/pages/create_event_step_page.dart';
import 'package:volhub/features/events/presentation/pages/event_details_page.dart';
import 'package:volhub/features/explore/presentation/pages/explore_page.dart';
import 'package:volhub/features/home/presentation/pages/home_page.dart';
import 'package:volhub/features/impact/presentation/pages/impact_page.dart';
import 'package:volhub/features/messages/presentation/pages/message_detail_page.dart';
import 'package:volhub/features/messages/presentation/pages/messages_page.dart';
import 'package:volhub/features/notifications/presentation/pages/notifications_page.dart';
import 'package:volhub/features/onboarding/presentation/pages/onboarding_interests_page.dart';
import 'package:volhub/features/onboarding/presentation/pages/onboarding_profile_page.dart';
import 'package:volhub/features/onboarding/presentation/pages/onboarding_role_page.dart';
import 'package:volhub/features/organizer/presentation/pages/organizer_home_page.dart';
import 'package:volhub/features/profile/presentation/pages/edit_profile_page.dart';
import 'package:volhub/features/profile/presentation/pages/profile_page.dart';
import 'package:volhub/features/registration/presentation/pages/registration_confirmed_page.dart';
import 'package:volhub/features/registration/presentation/pages/registration_page.dart';
import 'package:volhub/features/saved/presentation/pages/saved_page.dart';
import 'package:volhub/features/settings/presentation/pages/help_faq_page.dart';
import 'package:volhub/features/settings/presentation/pages/settings_page.dart';
import 'package:volhub/features/shell/presentation/volunteer_shell.dart';
import 'package:volhub/features/volunteer_apply/presentation/pages/apply_success_page.dart';
import 'package:volhub/features/volunteer_apply/presentation/pages/apply_volunteer_page.dart';
import 'package:volhub/features/welcome/presentation/pages/welcome_page.dart';

final GlobalKey<NavigatorState> rootNavigatorKey =
    GlobalKey<NavigatorState>(debugLabel: 'root');

/// Event flows nested under the volunteer shell so [parentNavigatorKey] applies correctly.
List<RouteBase> _shellEventRoutes() => [
  GoRoute(
    parentNavigatorKey: rootNavigatorKey,
    path: 'events/:id/apply/success',
    builder: (_, state) {
      final id = state.pathParameters['id']!;
      return ApplySuccessPage(eventId: id);
    },
  ),
  GoRoute(
    parentNavigatorKey: rootNavigatorKey,
    path: 'events/:id/apply',
    builder: (_, state) {
      final id = state.pathParameters['id']!;
      return ApplyVolunteerPage(eventId: id);
    },
  ),
  GoRoute(
    parentNavigatorKey: rootNavigatorKey,
    path: 'events/:id/register/success',
    builder: (_, state) {
      final id = state.pathParameters['id']!;
      return RegistrationConfirmedPage(eventId: id);
    },
  ),
  GoRoute(
    parentNavigatorKey: rootNavigatorKey,
    path: 'events/:id/register',
    builder: (_, state) {
      final id = state.pathParameters['id']!;
      return RegistrationPage(eventId: id);
    },
  ),
  GoRoute(
    parentNavigatorKey: rootNavigatorKey,
    path: 'events/:id',
    builder: (_, state) {
      final id = state.pathParameters['id']!;
      return EventDetailsPage(eventId: id);
    },
  ),
];

String _redirectEventPath(GoRouterState state, String suffix) {
  final id = state.pathParameters['id']!;
  return '${AppRoutes.shellEventDetails(id)}$suffix';
}

bool _isAuthRoute(String loc) {
  return loc == AppRoutes.welcome ||
      loc == AppRoutes.login ||
      loc == AppRoutes.signUp ||
      loc == AppRoutes.forgotPassword ||
      loc.startsWith('/onboarding');
}

final routerProvider = Provider<GoRouter>((ref) {
  // Rebuild GoRouter only once; session changes refresh redirects via listenable.
  final refresh = ValueNotifier(0);
  ref.listen(sessionProvider, (_, __) => refresh.value++);
  ref.onDispose(refresh.dispose);

  final router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: AppRoutes.welcome,
    refreshListenable: refresh,
    redirect: (context, state) {
      final session = ref.read(sessionProvider);
      final loc = state.matchedLocation;

      if (!session.hasCompletedOnboarding &&
          !session.isGuest &&
          !_isAuthRoute(loc)) {
        return AppRoutes.welcome;
      }

      if (session.hasCompletedOnboarding && _isAuthRoute(loc)) {
        if (session.role == UserRole.organizer) {
          return AppRoutes.organizerHome;
        }
        return AppRoutes.home;
      }

      if (session.hasCompletedOnboarding && loc.startsWith('/onboarding')) {
        return session.role == UserRole.organizer
            ? AppRoutes.organizerHome
            : AppRoutes.home;
      }

      if (loc == AppRoutes.volunteerShell) {
        return AppRoutes.home;
      }
      if (loc == AppRoutes.organizerShell) {
        return AppRoutes.organizerHome;
      }

      return null;
    },
    routes: <RouteBase>[
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.welcome,
        builder: (_, __) => const WelcomePage(),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.login,
        builder: (_, __) => const LoginPage(),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.signUp,
        builder: (_, __) => const SignUpPage(),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.forgotPassword,
        builder: (_, __) => const ForgotPasswordPage(),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.onboarding,
        redirect: (_, __) => '/onboarding/1',
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/onboarding/1',
        builder: (_, __) => const OnboardingRolePage(),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/onboarding/2',
        builder: (_, __) => const OnboardingInterestsPage(),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/onboarding/3',
        builder: (_, __) => const OnboardingProfilePage(),
      ),
      GoRoute(
        path: AppRoutes.volunteerShell,
        redirect: (_, __) => AppRoutes.home,
      ),
      StatefulShellRoute.indexedStack(
        builder: (_, __, navigationShell) =>
            VolunteerShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (_, __) => const HomePage(),
                routes: _shellEventRoutes(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.explore,
                builder: (_, __) => const ExplorePage(),
                routes: _shellEventRoutes(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.saved,
                builder: (_, __) => const SavedPage(),
                routes: _shellEventRoutes(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.messages,
                builder: (_, __) => const MessagesPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                builder: (_, __) => const ProfilePage(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.organizerShell,
        redirect: (_, __) => AppRoutes.organizerHome,
      ),
      GoRoute(
        path: AppRoutes.organizerHome,
        builder: (_, __) => const OrganizerHomePage(),
      ),
      // Full-screen routes must use root navigator so they appear above the tab shell.
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.notifications,
        builder: (_, __) => const NotificationsPage(),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.settings,
        builder: (_, __) => const SettingsPage(),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.editProfile,
        builder: (_, __) => const EditProfilePage(),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.helpFaq,
        builder: (_, __) => const HelpFaqPage(),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.impact,
        builder: (_, __) => const ImpactPage(),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: AppRoutes.applications,
        builder: (_, __) => const ApplicationsPage(),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/applications/:id/pass',
        builder: (_, state) {
          final id = state.pathParameters['id']!;
          return ApplicationPassPage(applicationId: id);
        },
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/applications/:id/feedback',
        builder: (_, state) {
          final id = state.pathParameters['id']!;
          return ApplicationFeedbackPage(applicationId: id);
        },
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/messages/:id',
        builder: (_, state) {
          final id = state.pathParameters['id']!;
          return MessageDetailPage(threadId: id);
        },
      ),
      GoRoute(
        path: '/events/:id/apply/success',
        redirect: (context, state) => _redirectEventPath(state, '/apply/success'),
      ),
      GoRoute(
        path: '/events/:id/apply',
        redirect: (context, state) => _redirectEventPath(state, '/apply'),
      ),
      GoRoute(
        path: '/events/:id/register/success',
        redirect: (context, state) =>
            _redirectEventPath(state, '/register/success'),
      ),
      GoRoute(
        path: '/events/:id/register',
        redirect: (context, state) => _redirectEventPath(state, '/register'),
      ),
      GoRoute(
        path: '/events/:id',
        redirect: (context, state) => AppRoutes.shellEventDetails(
          state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/organizer/create/:step',
        builder: (_, state) {
          final step = int.tryParse(state.pathParameters['step'] ?? '1') ?? 1;
          return CreateEventStepPage(step: step);
        },
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
