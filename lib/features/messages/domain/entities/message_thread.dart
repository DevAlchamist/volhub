import 'package:equatable/equatable.dart';

class MessageThread extends Equatable {
  const MessageThread({
    required this.id,
    required this.senderName,
    required this.preview,
    required this.timestamp,
    required this.unread,
    this.avatarUrl,
  });

  final String id;
  final String senderName;
  final String preview;
  final String timestamp;
  final bool unread;
  final String? avatarUrl;

  @override
  List<Object?> get props => [id];
}
