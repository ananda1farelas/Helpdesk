import '../../domain/entities/ticket.dart';
import '../../domain/repositories/ticket_repository.dart';
import '../datasources/ticket_remote_datasource.dart';

class TicketRepositoryImpl implements TicketRepository {
  final TicketRemoteDataSource _dataSource;

  TicketRepositoryImpl(this._dataSource);

  @override
  Future<List<Ticket>> getTickets({String? userId, String? role}) async {
    return await _dataSource.getTickets(userId: userId, role: role);
  }

  @override
  Future<Ticket?> getTicketById(String id) async {
    return await _dataSource.getTicketById(id);
  }

  @override
  Future<Ticket> createTicket({
    required String title,
    required String description,
    required String category,
    required String priority,
    required String createdBy,
    List<String>? attachments,
    String? location,
  }) async {
    return await _dataSource.createTicket({
      'title': title,
      'description': description,
      'category': category,
      'priority': priority,
      'created_by': createdBy,
      'attachment_urls': attachments,
      'location': location,
    });
  }

  @override
  Future<Ticket> updateTicket(String id, Map<String, dynamic> data) async {
    return await _dataSource.updateTicket(id, data);
  }

  @override
  Stream<List<Map<String, dynamic>>> streamTickets({String? userId, String? role}) {
    return _dataSource.streamTickets(userId: userId, role: role);
  }
}