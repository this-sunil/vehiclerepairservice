import '../../domain/entities/assistant_language.dart';
import '../../domain/entities/assistant_message.dart';
import '../../domain/entities/assistant_role.dart';

class AssistantMessageModel {
  const AssistantMessageModel(this.entity);

  final AssistantMessage entity;

  Map<String, Object?> toMap() => <String, Object?>{
    'id': entity.id,
    'role': entity.role.name,
    'content': entity.content,
    'language_code': entity.language.name,
    'created_at': entity.createdAt.microsecondsSinceEpoch,
  };

  factory AssistantMessageModel.fromMap(Map<String, Object?> map) {
    final role = switch (map['role']) {
      'assistant' => AssistantRole.assistant,
      _ => AssistantRole.user,
    };

    return AssistantMessageModel(
      AssistantMessage(
        id: map['id']! as String,
        role: role,
        content: map['content']! as String,
        language: AssistantLanguage.fromCode(map['language_code'] as String?),
        createdAt: DateTime.fromMicrosecondsSinceEpoch(
          map['created_at']! as int,
        ).toUtc(),
      ),
    );
  }
}
