import '../../entities/ticket.dart';
import '../../repositories/ticket_repository.dart';
import '../../../core/usecases/usecase.dart';

class AssignTicket implements UseCase<Ticket, AssignTicketParams> {
  final TicketRepository repository;

  AssignTicket(this.repository);

  @override
  Future<Ticket> call(AssignTicketParams params) async {
    return await repository.updateTicket(params.ticketId, {
      'assigned_to': params.helpdeskId,
      'admin_id': params.adminId,
      'status': 'in_progress',
      'updated_at': DateTime.now().toIso8601String(),
    });
  }
}

class AssignTicketParams {
  final String ticketId;
  final String helpdeskId;
  final String adminId;

  AssignTicketParams({
    required this.ticketId,
    required this.helpdeskId,
    required this.adminId,
  });
}