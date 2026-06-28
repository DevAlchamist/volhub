import 'package:equatable/equatable.dart';

class DashboardStats extends Equatable {
  const DashboardStats({
    required this.activeEvents,
    required this.totalVolunteers,
    required this.pendingApps,
    required this.attendees,
  });

  final int activeEvents;
  final int totalVolunteers;
  final int pendingApps;
  final int attendees;

  @override
  List<Object?> get props =>
      [activeEvents, totalVolunteers, pendingApps, attendees];
}

class OrganizerEvent extends Equatable {
  const OrganizerEvent({
    required this.id,
    required this.title,
    required this.status,
    required this.dateLabel,
    required this.location,
    required this.imageUrl,
    required this.volunteerCount,
    required this.attendeeCount,
    required this.applicationCount,
    required this.hasPendingApps,
  });

  final String id;
  final String title;
  final String status;
  final String dateLabel;
  final String location;
  final String imageUrl;
  final int volunteerCount;
  final int attendeeCount;
  final int applicationCount;
  final bool hasPendingApps;

  @override
  List<Object?> get props => [id];
}

class OrganizerDashboard extends Equatable {
  const OrganizerDashboard({
    required this.greeting,
    required this.pendingApplicationsText,
    required this.stats,
    required this.myEvents,
  });

  final String greeting;
  final String pendingApplicationsText;
  final DashboardStats stats;
  final List<OrganizerEvent> myEvents;

  @override
  List<Object?> get props => [greeting];
}
