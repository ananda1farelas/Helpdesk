import '../../domain/entities/comment.dart';
import '../../domain/repositories/chat_repository.dart';
import '../datasources/chat_remote_datasource.dart';

class ChatRepositoryImpl implements ChatRepository {
  final ChatRemoteDataSource _dataSource;

  ChatRepositoryImpl(this._dataSource);

  @override
  Stream<List<Map<String, dynamic>>> streamComments(String ticketId) {
    return _dataSource.streamComments(ticketId);
  }

  @override
  Future<void> sendComment(String ticketId, String message, {List<String>? attachments}) async {
    return await _dataSource.sendComment(ticketId, message, attachments: attachments);
  }

  @override
  Future<List<Comment>> getComments(String ticketId) async {
    return await _dataSource.getComments(ticketId);
  }
}