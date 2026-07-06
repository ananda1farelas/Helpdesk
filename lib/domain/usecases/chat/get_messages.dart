import '../../entities/comment.dart';
import '../../repositories/chat_repository.dart';
import '../../../core/usecases/usecase.dart';

class GetMessages implements UseCase<List<Comment>, GetMessagesParams> {
  final ChatRepository repository;

  GetMessages(this.repository);

  @override
  Future<List<Comment>> call(GetMessagesParams params) async {
    return await repository.getComments(params.ticketId);
  }
}

class GetMessagesParams {
  final String ticketId;

  GetMessagesParams({required this.ticketId});
}