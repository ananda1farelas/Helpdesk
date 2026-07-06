import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../data/models/ticket_model.dart';
import 'auth_provider.dart';

final supabase = Supabase.instance.client;

// Stream untuk realtime tickets
final ticketsStreamProvider = StreamProvider<List<TicketModel>>((ref) {
  final user = ref.watch(currentUserProvider);
  final role = user.value?['role'] as String?;
  final userId = supabase.auth.currentUser?.id;
  
  if (userId == null) return Stream.value([]);

  // Langsung return berdasarkan role untuk menghindari error type mismatch pada query builder
  if (role == 'user') {
    return supabase
        .from('tickets')
        .stream(primaryKey: ['id'])
        .eq('created_by', userId)
        .order('created_at', ascending: false)
        .map((data) => data.map((json) => TicketModel.fromJson(json)).toList());
  } else if (role == 'helpdesk') {
    return supabase
        .from('tickets')
        .stream(primaryKey: ['id'])
        .eq('assigned_to', userId)
        .order('created_at', ascending: false)
        .map((data) => data.map((json) => TicketModel.fromJson(json)).toList());
  } 
  
  // Admin lihat semua (Kondisi default/terakhir jika role bukan user atau helpdesk)
  return supabase
      .from('tickets')
      .stream(primaryKey: ['id'])
      .order('created_at', ascending: false)
      .map((data) => data.map((json) => TicketModel.fromJson(json)).toList());
});

// Ticket detail
final ticketDetailProvider = StreamProvider.family<TicketModel?, String>((ref, ticketId) {
  return supabase
      .from('tickets')
      .stream(primaryKey: ['id'])
      .eq('id', ticketId)
      .map((data) => data.isNotEmpty ? TicketModel.fromJson(data.first) : null);
});

// Ticket statistics
final ticketStatsProvider = StreamProvider<Map<String, int>>((ref) {
  return supabase
      .from('tickets')
      .stream(primaryKey: ['id'])
      .map((tickets) {
        // Hitung stats dari data terbaru
        final total = tickets.length;
        final open = tickets.where((t) => t['status'] == 'open').length;
        final inProgress = tickets.where((t) => t['status'] == 'in_progress').length;
        final closed = tickets.where((t) => t['status'] == 'closed').length;

        return {
          'total': total,
          'open': open,
          'in_progress': inProgress,
          'closed': closed,
        };
      });
});

class TicketNotifier extends StateNotifier<AsyncValue<void>> {
  TicketNotifier() : super(const AsyncValue.data(null));

  Future<void> createTicket({
    required String title,
    required String description,
    required String category,
    required String priority,
    List<String>? attachments,
    String? location,
  }) async {
    state = const AsyncValue.loading();
    try {
      final userId = supabase.auth.currentUser!.id;
      
      await supabase.from('tickets').insert({
        'title': title,
        'description': description,
        'category': category,
        'priority': priority,
        'created_by': userId,
        'attachment_urls': attachments,
        'location': location,
      });
      
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> assignTicket(String ticketId, String helpdeskId) async {
    state = const AsyncValue.loading();
    try {
      await supabase.from('tickets').update({
        'assigned_to': helpdeskId,
        'admin_id': supabase.auth.currentUser!.id,
        'status': 'in_progress',
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', ticketId);
      
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> updateStatus(String ticketId, String newStatus) async {
    state = const AsyncValue.loading();
    try {
      final updates = <String, dynamic>{
        'status': newStatus,
        'updated_at': DateTime.now().toIso8601String(),
      };
      
      if (newStatus == 'resolved') {
        updates['resolved_at'] = DateTime.now().toIso8601String();
      } else if (newStatus == 'closed') {
        updates['closed_at'] = DateTime.now().toIso8601String();
      }
      
      await supabase.from('tickets').update(updates).eq('id', ticketId);
      
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> addComment(String ticketId, String message, {List<String>? attachments}) async {
    try {
      await supabase.from('comments').insert({
        'ticket_id': ticketId,
        'sender_id': supabase.auth.currentUser!.id,
        'message': message,
        'attachment_urls': attachments,
      });
    } catch (e) {
      rethrow;
    }
  }
}

final ticketNotifierProvider = StateNotifierProvider<TicketNotifier, AsyncValue<void>>((ref) {
  return TicketNotifier();
});