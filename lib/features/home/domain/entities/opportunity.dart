import 'package:equatable/equatable.dart';

class Opportunity extends Equatable {
  const Opportunity({
    required this.id,
    required this.title,
    required this.description,
    required this.slotsLabel,
    required this.eventId,
  });

  final String id;
  final String title;
  final String description;
  final String slotsLabel;
  final String eventId;

  @override
  List<Object?> get props => [id];
}

class Category extends Equatable {
  const Category({required this.id, required this.name});

  final String id;
  final String name;

  @override
  List<Object?> get props => [id];
}
