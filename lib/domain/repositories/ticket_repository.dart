import '../entities/ticket.dart';

abstract class TicketRepository {
  Future<List<Ticket>> getTickets({String? userId, String? role});
  Future<Ticket?> getTicketById(String id);
  Future<Ticket> createTicket({
    required String title,
    required String description,
    required String category,
    required String priority,
    required String createdBy,
    List<String>? attachments,
    String? location,
  });
  Future<Ticket> updateTicket(String id, Map<String, dynamic> data);
  Stream<List<Map<String, dynamic>>> streamTickets({String? userId, String? role});
}