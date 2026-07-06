import '../../entities/ticket.dart';
import '../../repositories/ticket_repository.dart';
import '../../../core/usecases/usecase.dart';

class GetTickets implements UseCase<List<Ticket>, GetTicketsParams> {
  final TicketRepository repository;

  GetTickets(this.repository);

  @override
  Future<List<Ticket>> call(GetTicketsParams params) async {
    return await repository.getTickets(
      userId: params.userId,
      role: params.role,
    );
  }
}

class GetTicketsParams {
  final String? userId;
  final String? role;

  GetTicketsParams({this.userId, this.role});
}