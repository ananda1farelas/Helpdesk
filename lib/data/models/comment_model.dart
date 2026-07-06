import '../../domain/entities/comment.dart';

class CommentModel extends Comment {
  const CommentModel({
    required super.id,
    required super.ticketId,
    required super.senderId,
    required super.message,
    super.attachmentUrls,
    super.isInternal,
    super.createdAt,
    super.senderName,
    super.senderRole,
  });

  factory CommentModel.fromJson(Map<String, dynamic> json) {
    return CommentModel(
      id: json['id'] as String,
      ticketId: json['ticket_id'] as String,
      senderId: json['sender_id'] as String,
      message: json['message'] as String,
      attachmentUrls: (json['attachment_urls'] as List<dynamic>?)?.cast<String>(),
      isInternal: json['is_internal'] as bool? ?? false,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
      senderName: json['profiles']?['full_name'] as String?,
      senderRole: json['profiles']?['role'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'ticket_id': ticketId,
      'sender_id': senderId,
      'message': message,
      'attachment_urls': attachmentUrls,
      'is_internal': isInternal,
      'created_at': createdAt?.toIso8601String(),
    };
  }
}