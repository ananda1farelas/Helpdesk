import 'package:supabase_flutter/supabase_flutter.dart';

class RealtimeService {
  static final RealtimeService _instance = RealtimeService._internal();
  factory RealtimeService() => _instance;
  RealtimeService._internal();

  final _client = Supabase.instance.client;

  RealtimeChannel subscribeToTicket(String ticketId, void Function(PostgresChangePayload) callback) {
    return _client
        .channel('ticket:$ticketId')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'tickets',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'id',
            value: ticketId,
          ),
          callback: callback,
        )
        .subscribe();
  }

  RealtimeChannel subscribeToComments(String ticketId, void Function(PostgresChangePayload) callback) {
    return _client
        .channel('comments:$ticketId')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'comments',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'ticket_id',
            value: ticketId,
          ),
          callback: callback,
        )
        .subscribe();
  }

  void unsubscribe(String channelName) {
    _client.removeChannel(_client.channel(channelName));
  }
}