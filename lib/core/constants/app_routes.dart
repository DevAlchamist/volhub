abstract final class AppRoutes {
  static const welcome = '/';
  static const login = '/login';
  static const onboarding = '/onboarding';
  static const onboardingStep = '/onboarding/:step';
  static const volunteerShell = '/app';
  static const home = '/app/home';
  static const explore = '/app/explore';
  static const saved = '/app/saved';
  static const messages = '/app/messages';
  static const profile = '/app/profile';
  static const organizerShell = '/organizer';
  static const organizerHome = '/organizer/home';
  static const eventDetails = '/events/:id';

  /// Nested under the home tab shell branch; displayed on the root navigator.
  static String shellEventDetails(String id) => '$home/events/$id';

  static String eventDetailsPath(String id) => '/events/$id';
  static const eventApply = '/events/:id/apply';
  static const eventApplySuccess = '/events/:id/apply/success';
  static const eventRegister = '/events/:id/register';
  static const eventRegisterSuccess = '/events/:id/register/success';
  static const notifications = '/notifications';
  static const settings = '/settings';
  static const impact = '/impact';
  static const applications = '/applications';
  static const createEvent = '/organizer/create';
  static const createEventStep = '/organizer/create/:step';
  static const signUp = '/signup';
  static const forgotPassword = '/forgot-password';
  static const editProfile = '/profile/edit';
  static const messageDetail = '/messages/:id';
  static const applicationPass = '/applications/:id/pass';
  static const applicationFeedback = '/applications/:id/feedback';
  static const helpFaq = '/help';
}
