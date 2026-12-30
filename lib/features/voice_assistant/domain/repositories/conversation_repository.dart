import '../entities/assistant_message.dart';

abstract class ConversationRepository {
  Future<List<AssistantMessage>> loadMessages();

  Future<void> saveMessage(AssistantMessage message);

  Future<void> deleteMessage(String id);

  Future<void> clearConversation();
}
