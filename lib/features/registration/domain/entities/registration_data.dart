import 'package:equatable/equatable.dart';

class TicketType extends Equatable {
  const TicketType({
    required this.id,
    required this.title,
    required this.description,
    required this.priceLabel,
    required this.isFree,
  });

  final String id;
  final String title;
  final String description;
  final String priceLabel;
  final bool isFree;

  @override
  List<Object?> get props => [id];
}

class RegistrationDefaults extends Equatable {
  const RegistrationDefaults({
    required this.ticketTypes,
    required this.fullName,
    required this.email,
  });

  final List<TicketType> ticketTypes;
  final String fullName;
  final String email;

  @override
  List<Object?> get props => [fullName];
}
