import '../entities/assistant_message.dart';
import '../repositories/conversation_repository.dart';

class SaveAssistantMessage {
  const SaveAssistantMessage(this._repository);

  final ConversationRepository _repository;

  Future<void> call(AssistantMessage message) =>
      _repository.saveMessage(message);
}
