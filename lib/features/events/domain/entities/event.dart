import 'package:equatable/equatable.dart';

class VolunteerRole extends Equatable {
  const VolunteerRole({
    required this.id,
    required this.title,
    required this.description,
    required this.slotsLeft,
    required this.tags,
  });

  final String id;
  final String title;
  final String description;
  final int slotsLeft;
  final List<String> tags;

  @override
  List<Object?> get props => [id, title, description, slotsLeft, tags];
}

class Event extends Equatable {
  const Event({
    required this.id,
    required this.title,
    required this.category,
    required this.categoryId,
    required this.location,
    required this.dateLabel,
    required this.shortDate,
    required this.time,
    required this.imageUrl,
    required this.isFree,
    required this.isFeatured,
    required this.isNearby,
    required this.isSaved,
    required this.organizerId,
    required this.organizerName,
    required this.attendeeCount,
    required this.description,
    required this.volunteerRoles,
    this.distanceKm,
  });

  final String id;
  final String title;
  final String category;
  final String categoryId;
  final String location;
  final String dateLabel;
  final String shortDate;
  final String time;
  final String imageUrl;
  final bool isFree;
  final bool isFeatured;
  final bool isNearby;
  final bool isSaved;
  final double? distanceKm;
  final String organizerId;
  final String organizerName;
  final int attendeeCount;
  final String description;
  final List<VolunteerRole> volunteerRoles;

  @override
  List<Object?> get props => [id];
}
