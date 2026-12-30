import '../entities/assistant_message.dart';
import '../repositories/conversation_repository.dart';

class DeleteAssistantMessage {
  const DeleteAssistantMessage(this._repository);

  final ConversationRepository _repository;

  Future<void> call(AssistantMessage message) =>
      _repository.deleteMessage(message.id);
}
