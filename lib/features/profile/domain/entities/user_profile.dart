import 'package:equatable/equatable.dart';

class UserStats extends Equatable {
  const UserStats({
    required this.eventsAttended,
    required this.hoursVolunteered,
    required this.applicationsCount,
  });

  final int eventsAttended;
  final int hoursVolunteered;
  final int applicationsCount;

  @override
  List<Object?> get props =>
      [eventsAttended, hoursVolunteered, applicationsCount];
}

class UserProfile extends Equatable {
  const UserProfile({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.location,
    required this.bio,
    required this.avatarUrl,
    required this.interests,
    required this.stats,
  });

  final String id;
  final String name;
  final String email;
  final String role;
  final String location;
  final String bio;
  final String avatarUrl;
  final List<String> interests;
  final UserStats stats;

  @override
  List<Object?> get props => [id];
}

class ProfileActivity extends Equatable {
  const ProfileActivity({
    required this.id,
    required this.title,
    required this.dateLabel,
    required this.status,
    required this.icon,
  });

  final String id;
  final String title;
  final String dateLabel;
  final String status;
  final String icon;

  @override
  List<Object?> get props => [id];
}
