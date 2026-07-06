import '../../entities/ticket.dart';
import '../../repositories/ticket_repository.dart';
import '../../../core/usecases/usecase.dart';

class CreateTicket implements UseCase<Ticket, CreateTicketParams> {
  final TicketRepository repository;

  CreateTicket(this.repository);

  @override
  Future<Ticket> call(CreateTicketParams params) async {
    return await repository.createTicket(
      title: params.title,
      description: params.description,
      category: params.category,
      priority: params.priority,
      createdBy: params.createdBy,
      attachments: params.attachments,
      location: params.location,
    );
  }
}

class CreateTicketParams {
  final String title;
  final String description;
  final String category;
  final String priority;
  final String createdBy;
  final List<String>? attachments;
  final String? location;

  CreateTicketParams({
    required this.title,
    required this.description,
    required this.category,
    required this.priority,
    required this.createdBy,
    this.attachments,
    this.location,
  });
}