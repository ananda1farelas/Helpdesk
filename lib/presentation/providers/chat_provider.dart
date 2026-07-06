import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final supabase = Supabase.instance.client;

final chatMessagesProvider = StreamProvider.family<List<Map<String, dynamic>>, String>((ref, ticketId) {
  return supabase
      .from('comments')
      .stream(primaryKey: ['id'])
      .eq('ticket_id', ticketId)
      .order('created_at', ascending: true)
      .asyncExpand((data) async* {  // ⭐ GANTI asyncMap → asyncExpand + yield
        final enriched = <Map<String, dynamic>>[];
        for (final msg in data) {
          final profile = await supabase
              .from('profiles')
              .select('full_name, role, avatar_url')
              .eq('id', msg['sender_id'])
              .maybeSingle();
          
          enriched.add({
            ...msg,
            'profiles': profile ?? {'full_name': 'User', 'role': 'user', 'avatar_url': null},
          });
        }
        yield enriched;  // ⭐ YIELD bukan return
      });
});

final chatNotifierProvider = StateNotifierProvider<ChatNotifier, AsyncValue<void>>((ref) {
  return ChatNotifier();
});

class ChatNotifier extends StateNotifier<AsyncValue<void>> {
  ChatNotifier() : super(const AsyncValue.data(null));

  Future<void> sendMessage(String ticketId, String message) async {
    state = const AsyncValue.loading();
    try {
      await supabase.from('comments').insert({
        'ticket_id': ticketId,
        'sender_id': supabase.auth.currentUser!.id,
        'message': message,
      });
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}