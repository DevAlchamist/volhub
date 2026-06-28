import 'package:equatable/equatable.dart';

class AppConfig extends Equatable {
  const AppConfig({
    required this.appName,
    required this.tagline,
    required this.welcome,
    required this.login,
    required this.signUp,
    required this.forgotPassword,
  });

  final String appName;
  final String tagline;
  final WelcomeConfig welcome;
  final LoginConfig login;
  final LoginConfig signUp;
  final LoginConfig forgotPassword;

  @override
  List<Object?> get props => [appName];
}

class WelcomeConfig extends Equatable {
  const WelcomeConfig({
    required this.heroTitle,
    required this.heroSubtitle,
    required this.getStartedLabel,
    required this.loginLabel,
    required this.guestLabel,
  });

  final String heroTitle;
  final String heroSubtitle;
  final String getStartedLabel;
  final String loginLabel;
  final String guestLabel;

  @override
  List<Object?> get props => [heroTitle];
}

class LoginConfig extends Equatable {
  const LoginConfig({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  List<Object?> get props => [title];
}
