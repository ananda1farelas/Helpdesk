import '../entities/comment.dart';

abstract class ChatRepository {
  Stream<List<Map<String, dynamic>>> streamComments(String ticketId);
  Future<void> sendComment(String ticketId, String message, {List<String>? attachments});
  Future<List<Comment>> getComments(String ticketId);
}