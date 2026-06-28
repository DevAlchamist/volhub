import 'package:volhub/features/events/domain/entities/event.dart';

class EventDto {
  EventDto({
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

  factory EventDto.fromJson(Map<String, dynamic> json) {
    final roles = (json['volunteerRoles'] as List<dynamic>? ?? [])
        .map((e) => VolunteerRoleDto.fromJson(e as Map<String, dynamic>))
        .toList();
    return EventDto(
      id: json['id'] as String,
      title: json['title'] as String,
      category: json['category'] as String,
      categoryId: json['categoryId'] as String,
      location: json['location'] as String,
      dateLabel: json['dateLabel'] as String,
      shortDate: json['shortDate'] as String,
      time: json['time'] as String,
      imageUrl: json['imageUrl'] as String,
      isFree: json['isFree'] as bool? ?? true,
      isFeatured: json['isFeatured'] as bool? ?? false,
      isNearby: json['isNearby'] as bool? ?? false,
      isSaved: json['isSaved'] as bool? ?? false,
      distanceKm: (json['distanceKm'] as num?)?.toDouble(),
      organizerId: json['organizerId'] as String,
      organizerName: json['organizerName'] as String,
      attendeeCount: json['attendeeCount'] as int? ?? 0,
      description: json['description'] as String? ?? '',
      volunteerRoles: roles,
    );
  }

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
  final List<VolunteerRoleDto> volunteerRoles;

  Event toEntity() => Event(
        id: id,
        title: title,
        category: category,
        categoryId: categoryId,
        location: location,
        dateLabel: dateLabel,
        shortDate: shortDate,
        time: time,
        imageUrl: imageUrl,
        isFree: isFree,
        isFeatured: isFeatured,
        isNearby: isNearby,
        isSaved: isSaved,
        distanceKm: distanceKm,
        organizerId: organizerId,
        organizerName: organizerName,
        attendeeCount: attendeeCount,
        description: description,
        volunteerRoles: volunteerRoles.map((r) => r.toEntity()).toList(),
      );
}

class VolunteerRoleDto {
  VolunteerRoleDto({
    required this.id,
    required this.title,
    required this.description,
    required this.slotsLeft,
    required this.tags,
  });

  factory VolunteerRoleDto.fromJson(Map<String, dynamic> json) =>
      VolunteerRoleDto(
        id: json['id'] as String,
        title: json['title'] as String,
        description: json['description'] as String,
        slotsLeft: json['slotsLeft'] as int? ?? 0,
        tags: (json['tags'] as List<dynamic>?)
                ?.map((e) => e as String)
                .toList() ??
            [],
      );

  final String id;
  final String title;
  final String description;
  final int slotsLeft;
  final List<String> tags;

  VolunteerRole toEntity() => VolunteerRole(
        id: id,
        title: title,
        description: description,
        slotsLeft: slotsLeft,
        tags: tags,
      );
}
