import 'package:vehicle_repair_service/features/voice_assistant/data/datasources/conversation_local_data_source.dart';
import 'package:vehicle_repair_service/features/voice_assistant/data/models/assistant_message_model.dart';
import 'package:vehicle_repair_service/features/voice_assistant/domain/entities/assistant_message.dart';
import 'package:vehicle_repair_service/features/voice_assistant/domain/repositories/conversation_repository.dart';

class ConversationRepositoryImpl implements ConversationRepository {
  const ConversationRepositoryImpl(this._dataSource);

  final ConversationLocalDataSource _dataSource;

  @override
  Future<List<AssistantMessage>> loadMessages() async {
    final models = await _dataSource.loadMessages();
    return models.map((model) => model.entity).toList();
  }

  @override
  Future<void> saveMessage(AssistantMessage message) =>
      _dataSource.saveMessage(AssistantMessageModel(message));

  @override
  Future<void> deleteMessage(String id) => _dataSource.deleteMessage(id);

  @override
  Future<void> clearConversation() => _dataSource.clearMessages();
}
