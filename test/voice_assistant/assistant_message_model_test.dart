import 'package:flutter_test/flutter_test.dart';
import 'package:vehicle_repair_service/features/voice_assistant/data/models/assistant_message_model.dart';
import 'package:vehicle_repair_service/features/voice_assistant/domain/entities/assistant_language.dart';
import 'package:vehicle_repair_service/features/voice_assistant/domain/entities/assistant_message.dart';
import 'package:vehicle_repair_service/features/voice_assistant/domain/entities/assistant_role.dart';

void main() {
  test('round-trips a text-only message without storing audio', () {
    final createdAt = DateTime.utc(2026, 12, 21, 10, 30);
    final message = AssistantMessage(
      id: 'message-1',
      role: AssistantRole.assistant,
      content: 'Replace the brake pads.',
      language: AssistantLanguage.marathi,
      createdAt: createdAt,
    );

    final map = AssistantMessageModel(message).toMap();
    final restored = AssistantMessageModel.fromMap(map).entity;

    expect(restored, message);
    expect(map.keys, <String>{
      'id',
      'role',
      'content',
      'language_code',
      'created_at',
    });
    expect(map.containsKey('audio'), isFalse);
  });

  test('defaults unknown language codes to English', () {
    final restored = AssistantMessageModel.fromMap(<String, Object?>{
      'id': 'message-2',
      'role': 'user',
      'content': 'Hello',
      'language_code': 'unknown',
      'created_at': DateTime.utc(2026).microsecondsSinceEpoch,
    }).entity;

    expect(restored.language, AssistantLanguage.english);
  });
}
