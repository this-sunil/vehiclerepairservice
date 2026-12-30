import 'package:equatable/equatable.dart';

import 'assistant_language.dart';
import 'assistant_role.dart';

class AssistantMessage extends Equatable {
  const AssistantMessage({
    required this.id,
    required this.role,
    required this.content,
    required this.createdAt,
    required this.language,
  });

  final String id;
  final AssistantRole role;
  final String content;
  final DateTime createdAt;
  final AssistantLanguage language;

  factory AssistantMessage.user({
    required String content,
    required AssistantLanguage language,
    String? id,
    DateTime? createdAt,
  }) {
    return AssistantMessage(
      id: id ?? _newId(),
      role: AssistantRole.user,
      content: content.trim(),
      createdAt: createdAt ?? DateTime.now().toUtc(),
      language: language,
    );
  }

  factory AssistantMessage.assistant({
    required String content,
    required AssistantLanguage language,
    String? id,
    DateTime? createdAt,
  }) {
    return AssistantMessage(
      id: id ?? _newId(),
      role: AssistantRole.assistant,
      content: content.trim(),
      createdAt: createdAt ?? DateTime.now().toUtc(),
      language: language,
    );
  }

  static String _newId() => DateTime.now().microsecondsSinceEpoch.toString();

  @override
  List<Object?> get props => [id, role, content, createdAt, language];
}
