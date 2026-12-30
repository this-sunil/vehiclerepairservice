import '../repositories/conversation_repository.dart';

class ClearConversation {
  const ClearConversation(this._repository);

  final ConversationRepository _repository;

  Future<void> call() => _repository.clearConversation();
}
