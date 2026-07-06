import 'package:equatable/equatable.dart';

class Comment extends Equatable {
  final String id;
  final String ticketId;
  final String senderId;
  final String message;
  final List<String>? attachmentUrls;
  final bool? isInternal;
  final DateTime? createdAt;
  final String? senderName;
  final String? senderRole;

  const Comment({
    required this.id,
    required this.ticketId,
    required this.senderId,
    required this.message,
    this.attachmentUrls,
    this.isInternal,
    this.createdAt,
    this.senderName,
    this.senderRole,
  });

  @override
  List<Object?> get props => [id, ticketId, senderId, message];
}