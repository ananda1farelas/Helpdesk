import 'package:equatable/equatable.dart';

class Notification extends Equatable {
  final String id;
  final String userId;
  final String? ticketId;
  final String title;
  final String body;
  final String type;
  final bool? isRead;
  final DateTime? createdAt;

  const Notification({
    required this.id,
    required this.userId,
    this.ticketId,
    required this.title,
    required this.body,
    required this.type,
    this.isRead,
    this.createdAt,
  });

  @override
  List<Object?> get props => [id, userId, title];
}