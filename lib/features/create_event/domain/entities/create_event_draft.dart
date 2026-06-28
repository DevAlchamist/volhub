import 'package:equatable/equatable.dart';

class DraftRole extends Equatable {
  const DraftRole({
    required this.title,
    required this.description,
    required this.slots,
    required this.skills,
  });

  final String title;
  final String description;
  final int slots;
  final List<String> skills;

  @override
  List<Object?> get props => [title];
}

class CreateEventDraft extends Equatable {
  const CreateEventDraft({
    this.title = '',
    this.category = '',
    this.eventType = 'volunteer',
    this.startDate = '',
    this.startTime = '',
    this.endDate = '',
    this.endTime = '',
    this.location = '',
    this.description = '',
    this.roles = const [],
    this.requirements = const [],
    this.tags = const [],
    this.visibility = 'public',
  });

  final String title;
  final String category;
  final String eventType;
  final String startDate;
  final String startTime;
  final String endDate;
  final String endTime;
  final String location;
  final String description;
  final List<DraftRole> roles;
  final List<String> requirements;
  final List<String> tags;
  final String visibility;

  CreateEventDraft copyWith({
    String? title,
    String? category,
    String? eventType,
    String? startDate,
    String? startTime,
    String? endDate,
    String? endTime,
    String? location,
    String? description,
    List<DraftRole>? roles,
    List<String>? requirements,
    List<String>? tags,
    String? visibility,
  }) {
    return CreateEventDraft(
      title: title ?? this.title,
      category: category ?? this.category,
      eventType: eventType ?? this.eventType,
      startDate: startDate ?? this.startDate,
      startTime: startTime ?? this.startTime,
      endDate: endDate ?? this.endDate,
      endTime: endTime ?? this.endTime,
      location: location ?? this.location,
      description: description ?? this.description,
      roles: roles ?? this.roles,
      requirements: requirements ?? this.requirements,
      tags: tags ?? this.tags,
      visibility: visibility ?? this.visibility,
    );
  }

  @override
  List<Object?> get props => [title, category];
}
