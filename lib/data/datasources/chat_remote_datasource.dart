import '../models/comment_model.dart';
import 'supabase_client.dart';

class ChatRemoteDataSource {
  Stream<List<Map<String, dynamic>>> streamComments(String ticketId) {
    return SupabaseClientWrapper.from('comments')
        .stream(primaryKey: ['id'])
        .eq('ticket_id', ticketId)
        .order('created_at', ascending: true);
  }

  Future<void> sendComment(String ticketId, String message, {List<String>? attachments}) async {
    await SupabaseClientWrapper.from('comments').insert({
      'ticket_id': ticketId,
      'sender_id': SupabaseClientWrapper.auth.currentUser!.id,
      'message': message,
      'attachment_urls': attachments,
    });
  }

  Future<List<CommentModel>> getComments(String ticketId) async {
    final response = await SupabaseClientWrapper.from('comments')
        .select('*, profiles(full_name, role)')
        .eq('ticket_id', ticketId)
        .order('created_at', ascending: true);

    return (response as List).map((json) => CommentModel.fromJson(json)).toList();
  }
}