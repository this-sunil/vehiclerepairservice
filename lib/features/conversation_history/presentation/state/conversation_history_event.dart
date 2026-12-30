import 'package:equatable/equatable.dart';

import '../../../voice_assistant/domain/entities/assistant_message.dart';

abstract class ConversationHistoryEvent extends Equatable {
  const ConversationHistoryEvent();

  @override
  List<Object?> get props => [];
}

class ConversationHistoryStarted extends ConversationHistoryEvent {
  const ConversationHistoryStarted();
}

class ConversationHistoryQueryChanged extends ConversationHistoryEvent {
  const ConversationHistoryQueryChanged(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

class ConversationHistoryMessageDeleted extends ConversationHistoryEvent {
  const ConversationHistoryMessageDeleted(this.message);

  final AssistantMessage message;

  @override
  List<Object?> get props => [message];
}

class ConversationHistoryCleared extends ConversationHistoryEvent {
  const ConversationHistoryCleared();
}
