import '../models/ticket_model.dart';
import 'supabase_client.dart';

class TicketRemoteDataSource {
  Future<List<TicketModel>> getTickets({String? userId, String? role}) async {
    var query = SupabaseClientWrapper.from('tickets').select('*, profiles(full_name), assigned_profile:profiles!assigned_to(full_name)');

    if (role == 'user' && userId != null) {
      query = query.eq('created_by', userId);
    } else if (role == 'helpdesk' && userId != null) {
      query = query.eq('assigned_to', userId);
    }

    final response = await query.order('created_at', ascending: false);
    return (response as List).map((json) => TicketModel.fromJson(json)).toList();
  }

  Future<TicketModel?> getTicketById(String id) async {
    final response = await SupabaseClientWrapper.from('tickets')
        .select('*, profiles(full_name), assigned_profile:profiles!assigned_to(full_name)')
        .eq('id', id)
        .maybeSingle();

    if (response == null) return null;
    return TicketModel.fromJson(response);
  }

  Future<TicketModel> createTicket(Map<String, dynamic> data) async {
    final response = await SupabaseClientWrapper.from('tickets')
        .insert(data)
        .select('*, profiles(full_name), assigned_profile:profiles!assigned_to(full_name)')
        .single();

    return TicketModel.fromJson(response);
  }

  Future<TicketModel> updateTicket(String id, Map<String, dynamic> data) async {
    final response = await SupabaseClientWrapper.from('tickets')
        .update(data)
        .eq('id', id)
        .select('*, profiles(full_name), assigned_profile:profiles!assigned_to(full_name)')
        .single();

    return TicketModel.fromJson(response);
  }

  Stream<List<Map<String, dynamic>>> streamTickets({String? userId, String? role}) {
      // 1. Jika role adalah 'user'
      if (role == 'user' && userId != null) {
        return SupabaseClientWrapper.from('tickets')
            .stream(primaryKey: ['id'])
            .eq('created_by', userId)
            .order('created_at', ascending: false);
      } 
      
      // 2. Jika role adalah 'helpdesk'
      else if (role == 'helpdesk' && userId != null) {
        return SupabaseClientWrapper.from('tickets')
            .stream(primaryKey: ['id'])
            .eq('assigned_to', userId)
            .order('created_at', ascending: false);
      }

      // 3. Default: Jika role admin atau tidak ada filter
      return SupabaseClientWrapper.from('tickets')
          .stream(primaryKey: ['id'])
          .order('created_at', ascending: false);
    }
}