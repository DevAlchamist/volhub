import 'package:equatable/equatable.dart';

class RoleOption extends Equatable {
  const RoleOption({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
  });

  final String id;
  final String title;
  final String description;
  final String icon;

  @override
  List<Object?> get props => [id];
}

class OnboardingData extends Equatable {
  const OnboardingData({
    required this.roles,
    required this.interests,
    required this.step2Title,
    required this.step2Subtitle,
    required this.profileTitle,
    required this.profileSubtitle,
  });

  final List<RoleOption> roles;
  final List<String> interests;
  final String step2Title;
  final String step2Subtitle;
  final String profileTitle;
  final String profileSubtitle;

  @override
  List<Object?> get props => [roles];
}
