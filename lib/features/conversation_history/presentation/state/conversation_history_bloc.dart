import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../voice_assistant/domain/entities/assistant_message.dart';
import '../../../voice_assistant/domain/usecases/clear_conversation.dart';
import '../../../voice_assistant/domain/usecases/delete_assistant_message.dart';
import '../../../voice_assistant/domain/usecases/load_conversation.dart';
import 'conversation_history_event.dart';
import 'conversation_history_state.dart';

class ConversationHistoryBloc
    extends Bloc<ConversationHistoryEvent, ConversationHistoryState> {
  ConversationHistoryBloc({
    required this.loadConversation,
    required this.deleteMessage,
    required this.clearConversation,
  }) : super(const ConversationHistoryState(isLoading: true)) {
    on<ConversationHistoryStarted>(_onStarted);
    on<ConversationHistoryQueryChanged>(_onQueryChanged);
    on<ConversationHistoryMessageDeleted>(_onMessageDeleted);
    on<ConversationHistoryCleared>(_onCleared);
  }

  final LoadConversation loadConversation;
  final DeleteAssistantMessage deleteMessage;
  final ClearConversation clearConversation;

  Future<void> _onStarted(
    ConversationHistoryStarted event,
    Emitter<ConversationHistoryState> emit,
  ) async {
    await _load(emit);
  }

  void _onQueryChanged(
    ConversationHistoryQueryChanged event,
    Emitter<ConversationHistoryState> emit,
  ) {
    emit(state.copyWith(query: event.query));
  }

  Future<void> _onMessageDeleted(
    ConversationHistoryMessageDeleted event,
    Emitter<ConversationHistoryState> emit,
  ) async {
    try {
      await deleteMessage(event.message);
      emit(
        state.copyWith(
          messages: state.messages
              .where((message) => message.id != event.message.id)
              .toList(growable: false),
          errorMessage: null,
        ),
      );
    } catch (_) {
      emit(state.copyWith(errorMessage: 'This message could not be deleted.'));
    }
  }

  Future<void> _onCleared(
    ConversationHistoryCleared event,
    Emitter<ConversationHistoryState> emit,
  ) async {
    try {
      await clearConversation();
      emit(state.copyWith(messages: const <AssistantMessage>[], errorMessage: null));
    } catch (_) {
      emit(
        state.copyWith(
          errorMessage: 'Conversation history could not be cleared.',
        ),
      );
    }
  }

  Future<void> _load(Emitter<ConversationHistoryState> emit) async {
    emit(state.copyWith(isLoading: true, errorMessage: null));
    try {
      final messages = await loadConversation();
      emit(state.copyWith(messages: messages, isLoading: false));
    } catch (_) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: 'Conversation history could not be loaded.',
        ),
      );
    }
  }
}
