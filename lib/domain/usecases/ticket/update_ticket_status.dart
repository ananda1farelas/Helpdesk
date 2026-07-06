import '../../entities/ticket.dart';
import '../../repositories/ticket_repository.dart';
import '../../../core/usecases/usecase.dart';

class UpdateTicketStatus implements UseCase<Ticket, UpdateTicketStatusParams> {
  final TicketRepository repository;

  UpdateTicketStatus(this.repository);

  @override
  Future<Ticket> call(UpdateTicketStatusParams params) async {
    final updates = <String, dynamic>{
      'status': params.status,
      'updated_at': DateTime.now().toIso8601String(),
    };

    if (params.status == 'resolved') {
      updates['resolved_at'] = DateTime.now().toIso8601String();
    } else if (params.status == 'closed') {
      updates['closed_at'] = DateTime.now().toIso8601String();
    }

    return await repository.updateTicket(params.ticketId, updates);
  }
}

class UpdateTicketStatusParams {
  final String ticketId;
  final String status;

  UpdateTicketStatusParams({required this.ticketId, required this.status});
}