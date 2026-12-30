import 'package:equatable/equatable.dart';

import '../../../voice_assistant/domain/entities/assistant_message.dart';

class ConversationHistoryState extends Equatable {
  const ConversationHistoryState({
    this.messages = const <AssistantMessage>[],
    this.query = '',
    this.isLoading = false,
    this.errorMessage,
  });

  final List<AssistantMessage> messages;
  final String query;
  final bool isLoading;
  final String? errorMessage;

  List<AssistantMessage> get filteredMessages {
    final needle = query.trim().toLowerCase();
    if (needle.isEmpty) return messages;
    return messages
        .where((message) => message.content.toLowerCase().contains(needle))
        .toList(growable: false);
  }

  ConversationHistoryState copyWith({
    List<AssistantMessage>? messages,
    String? query,
    bool? isLoading,
    Object? errorMessage = _sentinel,
  }) {
    return ConversationHistoryState(
      messages: messages ?? this.messages,
      query: query ?? this.query,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: identical(errorMessage, _sentinel)
          ? this.errorMessage
          : errorMessage as String?,
    );
  }

  static const Object _sentinel = Object();

  @override
  List<Object?> get props => [messages, query, isLoading, errorMessage];
}
