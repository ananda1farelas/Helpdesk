import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final supabase = Supabase.instance.client;

final notificationsStreamProvider = StreamProvider<List<Map<String, dynamic>>>((ref) {
  return Stream.periodic(const Duration(seconds: 3)).asyncMap((_) async {
    final response = await supabase
        .from('notifications')
        .select()
        .order('created_at', ascending: false);
    
    return response;
  });
});

final unreadNotificationsCountProvider = StreamProvider<int>((ref) {
  final user = supabase.auth.currentUser;
  if (user == null) return Stream.value(0);

  return Stream.periodic(const Duration(seconds: 3)).asyncMap((_) async {
    final response = await supabase
        .from('notifications')
        .select()
        .eq('user_id', user.id)
        .eq('is_read', false);
    
    return response.length;
  });
});