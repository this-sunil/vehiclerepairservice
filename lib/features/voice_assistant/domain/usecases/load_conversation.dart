import '../entities/assistant_message.dart';
import '../repositories/conversation_repository.dart';

class LoadConversation {
  const LoadConversation(this._repository);

  final ConversationRepository _repository;

  Future<List<AssistantMessage>> call() => _repository.loadMessages();
}
