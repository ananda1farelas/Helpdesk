import '../../repositories/chat_repository.dart';
import '../../../core/usecases/usecase.dart';

class SendMessage implements UseCase<void, SendMessageParams> {
  final ChatRepository repository;

  SendMessage(this.repository);

  @override
  Future<void> call(SendMessageParams params) async {
    return await repository.sendComment(
      params.ticketId,
      params.message,
      attachments: params.attachments,
    );
  }
}

class SendMessageParams {
  final String ticketId;
  final String message;
  final List<String>? attachments;

  SendMessageParams({
    required this.ticketId,
    required this.message,
    this.attachments,
  });
}