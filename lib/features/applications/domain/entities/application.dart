import 'package:equatable/equatable.dart';

class VolunteerApplication extends Equatable {
  const VolunteerApplication({
    required this.id,
    required this.eventId,
    required this.eventTitle,
    required this.imageUrl,
    required this.status,
    required this.location,
    required this.dateLabel,
    required this.role,
    required this.appliedDate,
    required this.hasPass,
    required this.hasFeedback,
    this.feedback,
  });

  final String id;
  final String eventId;
  final String eventTitle;
  final String imageUrl;
  final String status;
  final String location;
  final String dateLabel;
  final String role;
  final String appliedDate;
  final bool hasPass;
  final bool hasFeedback;
  final String? feedback;

  @override
  List<Object?> get props => [id];
}
