import 'package:equatable/equatable.dart';

class NotificationItem extends Equatable {
  const NotificationItem({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.timestamp,
    required this.isRead,
  });

  final String id;
  final String type;
  final String title;
  final String body;
  final String timestamp;
  final bool isRead;

  @override
  List<Object?> get props => [id];
}

class NotificationSection extends Equatable {
  const NotificationSection({required this.label, required this.items});

  final String label;
  final List<NotificationItem> items;

  @override
  List<Object?> get props => [label];
}
