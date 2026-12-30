import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:genkit/genkit.dart';
import 'package:vehicle_repair_service/core/errors/assistant_exception.dart';
import 'package:vehicle_repair_service/features/voice_assistant/domain/entities/assistant_message.dart';
import 'package:vehicle_repair_service/features/voice_assistant/domain/entities/assistant_preferences.dart';
import 'package:vehicle_repair_service/features/voice_assistant/domain/entities/assistant_status.dart';
import 'package:vehicle_repair_service/features/voice_assistant/domain/entities/speech_result.dart';
import 'package:vehicle_repair_service/features/voice_assistant/domain/repositories/assistant_preferences_repository.dart';
import 'package:vehicle_repair_service/features/voice_assistant/domain/repositories/speech_service.dart';
import 'package:vehicle_repair_service/features/voice_assistant/domain/usecases/clear_conversation.dart';
import 'package:vehicle_repair_service/features/voice_assistant/domain/usecases/load_conversation.dart';
import 'package:vehicle_repair_service/features/voice_assistant/domain/usecases/save_assistant_message.dart';
import 'package:vehicle_repair_service/features/voice_assistant/domain/usecases/send_assistant_message.dart';

import 'assistant_event.dart';
import 'assistant_state.dart';

class AssistantBloc extends Bloc<AssistantEvent, AssistantState> {
  AssistantBloc({
    required this.sendMessage,
    required this.loadConversation,
    required this.saveMessage,
    required this.clearConversation,
    required this.speech,
    this.preferencesRepository,
  }) : super(const AssistantState()) {
    on<AssistantStarted>(_onStarted);
    on<AssistantResumeRequested>(_onResumeRequested);
    on<AssistantTextSubmitted>(_onTextSubmitted);
    on<AssistantSpeechRecognized>(_onSpeechRecognized);
    on<AssistantLiveTranscriptChanged>(_onLiveTranscriptChanged);
    on<AssistantSoundLevelChanged>(_onSoundLevelChanged);
    on<AssistantStartListening>(_onStartListening);
    on<AssistantStopListening>(_onStopListening);
    on<AssistantStopRequested>(_onStopRequested);
    on<AssistantLanguageChanged>(_onLanguageChanged);
    on<AssistantPreferencesUpdated>(_onPreferencesUpdated);
    on<AssistantConversationCleared>(_onConversationCleared);
    on<AssistantRetryRequested>(_onRetryRequested);
    on<AssistantErrorOccurred>(_onErrorOccurred);
  }

  final SendAssistantMessage sendMessage;
  final LoadConversation loadConversation;
  final SaveAssistantMessage saveMessage;
  final ClearConversation clearConversation;
  final SpeechService speech;
  final AssistantPreferencesRepository? preferencesRepository;

  StreamSubscription<String>? _speechSubscription;
  StreamSubscription<SpeechResult>? _resultsSubscription;
  StreamSubscription<double>? _levelSubscription;
  CancellationController? _generationController;
  String? _lastPrompt;

  Future<void> _onStarted(
    AssistantStarted event,
    Emitter<AssistantState> emit,
  ) async {
    AssistantPreferences preferences = state.preferences;
    try {
      preferences = await _loadPreferences();
    } catch (_) {
      // Defaults remain usable when local preferences are unavailable.
    }

    try {
      final messages = await loadConversation();
      emit(
        state.copyWith(
          messages: messages,
          language: preferences.language,
          preferences: preferences,
          status: AssistantStatus.idle,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: AssistantStatus.error,
          errorMessage: 'Local conversation history could not be loaded.',
        ),
      );
    }

    await _speechSubscription?.cancel();
    await _resultsSubscription?.cancel();
    await _levelSubscription?.cancel();

    _speechSubscription = speech.recognizedText.listen(
      (text) => add(AssistantSpeechRecognized(text)),
      onError: (_) => add(
        const AssistantErrorOccurred('Speech recognition failed. Try again.'),
      ),
    );
    _resultsSubscription = speech.speechResults.listen(
      (result) => add(
        AssistantLiveTranscriptChanged(result.isFinal ? '' : result.text),
      ),
    );
    _levelSubscription = speech.soundLevels.listen(
      (level) => add(AssistantSoundLevelChanged(level)),
    );
  }

  void _onLiveTranscriptChanged(
    AssistantLiveTranscriptChanged event,
    Emitter<AssistantState> emit,
  ) {
    if (event.text == state.liveTranscript) return;
    emit(state.copyWith(liveTranscript: event.text));
  }

  void _onSoundLevelChanged(
    AssistantSoundLevelChanged event,
    Emitter<AssistantState> emit,
  ) {
    if (!state.isListening) return;
    final normalized = _normalizeLevel(event.level);
    if (normalized == state.soundLevel) return;
    emit(state.copyWith(soundLevel: normalized));
  }

  double _normalizeLevel(double level) {
    if (!level.isFinite) return 0;
    final normalized = level < 0 ? (level + 60) / 60 : level / 30;
    return normalized.clamp(0, 1).toDouble();
  }

  Future<void> _onResumeRequested(
    AssistantResumeRequested event,
    Emitter<AssistantState> emit,
  ) async {
    await _submit(event.text, emit: emit);
  }

  Future<void> _onTextSubmitted(
    AssistantTextSubmitted event,
    Emitter<AssistantState> emit,
  ) async {
    await _submit(event.text, emit: emit);
  }

  Future<void> _onSpeechRecognized(
    AssistantSpeechRecognized event,
    Emitter<AssistantState> emit,
  ) async {
    await _submit(event.text, emit: emit);
  }

  Future<void> _onStartListening(
    AssistantStartListening event,
    Emitter<AssistantState> emit,
  ) async {
    await _cancelGeneration();
    await speech.stopSpeaking();
    emit(
      state.copyWith(
        status: AssistantStatus.listening,
        isListening: true,
        isSpeaking: false,
        liveTranscript: '',
        soundLevel: 0,
        errorMessage: null,
      ),
    );

    try {
      await speech.startListening(state.language);
    } on AssistantException catch (error) {
      emit(
        state.copyWith(
          status: AssistantStatus.error,
          isListening: false,
          soundLevel: 0,
          errorMessage: error.message,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: AssistantStatus.error,
          isListening: false,
          soundLevel: 0,
          errorMessage: 'Voice input could not be started.',
        ),
      );
    }
  }

  Future<void> _onStopListening(
    AssistantStopListening event,
    Emitter<AssistantState> emit,
  ) async {
    await speech.stopListening();
    emit(
      state.copyWith(
        isListening: false,
        soundLevel: 0,
        liveTranscript: '',
        status: state.status == AssistantStatus.listening
            ? AssistantStatus.idle
            : state.status,
      ),
    );
  }

  Future<void> _onStopRequested(
    AssistantStopRequested event,
    Emitter<AssistantState> emit,
  ) async {
    await _cancelGeneration();
    await speech.cancelListening();
    await speech.stopSpeaking();
    emit(
      state.copyWith(
        status: AssistantStatus.idle,
        partialResponse: '',
        liveTranscript: '',
        soundLevel: 0,
        isListening: false,
        isSpeaking: false,
      ),
    );
  }

  Future<void> _onLanguageChanged(
    AssistantLanguageChanged event,
    Emitter<AssistantState> emit,
  ) async {
    await _cancelGeneration();
    await speech.cancelListening();
    await speech.stopSpeaking();

    final preferences = state.preferences.copyWith(language: event.language);
    await _applyPreferences(preferences);
    emit(
      state.copyWith(
        language: event.language,
        preferences: preferences,
        status: AssistantStatus.idle,
        partialResponse: '',
        liveTranscript: '',
        soundLevel: 0,
        isListening: false,
        isSpeaking: false,
        errorMessage: null,
      ),
    );
  }

  Future<void> _onPreferencesUpdated(
    AssistantPreferencesUpdated event,
    Emitter<AssistantState> emit,
  ) async {
    final languageChanged = event.preferences.language != state.language;
    if (languageChanged) {
      await _cancelGeneration();
      await speech.cancelListening();
      await speech.stopSpeaking();
    }
    await _applyPreferences(event.preferences);
    emit(
      state.copyWith(
        language: event.preferences.language,
        preferences: event.preferences,
        status: languageChanged ? AssistantStatus.idle : state.status,
        liveTranscript: languageChanged ? '' : state.liveTranscript,
        soundLevel: languageChanged ? 0 : state.soundLevel,
        isListening: languageChanged ? false : state.isListening,
        isSpeaking: languageChanged ? false : state.isSpeaking,
      ),
    );
  }

  Future<void> _applyPreferences(AssistantPreferences preferences) async {
    try {
      await speech.applyPreferences(preferences);
      await preferencesRepository?.save(preferences);
    } on AssistantException {
      // Voice settings are optional; AI text answers still work.
    } catch (_) {
      // Ignore storage failures; defaults remain in memory.
    }
  }

  Future<AssistantPreferences> _loadPreferences() async {
    final repository = preferencesRepository;
    if (repository == null) return state.preferences;
    return repository.load();
  }

  Future<void> _onConversationCleared(
    AssistantConversationCleared event,
    Emitter<AssistantState> emit,
  ) async {
    await _cancelGeneration();
    await speech.cancelListening();
    await speech.stopSpeaking();
    await clearConversation();
    emit(
      state.copyWith(
        messages: const <AssistantMessage>[],
        partialResponse: '',
        liveTranscript: '',
        soundLevel: 0,
        status: AssistantStatus.idle,
        errorMessage: null,
        isListening: false,
        isSpeaking: false,
      ),
    );
  }

  Future<void> _onRetryRequested(
    AssistantRetryRequested event,
    Emitter<AssistantState> emit,
  ) async {
    final prompt = _lastPrompt;
    if (prompt == null || prompt.isEmpty) return;
    await _submit(prompt, emit: emit);
  }

  void _onErrorOccurred(
    AssistantErrorOccurred event,
    Emitter<AssistantState> emit,
  ) {
    emit(
      state.copyWith(
        status: AssistantStatus.error,
        isListening: false,
        soundLevel: 0,
        errorMessage: event.message,
      ),
    );
  }

  Future<void> _submit(
    String text, {
    required Emitter<AssistantState> emit,
  }) async {
    final prompt = text.trim();
    if (prompt.isEmpty) return;

    _lastPrompt = prompt;
    await _cancelGeneration();
    await speech.stopSpeaking();
    await speech.stopListening();

    final history = List<AssistantMessage>.from(state.messages);
    final userMessage = AssistantMessage.user(
      content: prompt,
      language: state.language,
    );
    try {
      await saveMessage(userMessage);
    } catch (_) {
      // History persistence is best-effort; the live conversation continues.
    }

    emit(
      state.copyWith(
        status: AssistantStatus.processing,
        messages: [...history, userMessage],
        partialResponse: '',
        liveTranscript: '',
        soundLevel: 0,
        errorMessage: null,
        isListening: false,
        isSpeaking: false,
      ),
    );

    final controller = CancellationController();
    _generationController = controller;
    final buffer = StringBuffer();

    try {
      await for (final chunk in sendMessage(
        history: history,
        text: prompt,
        language: state.language,
        cancellationToken: controller.token,
      )) {
        buffer.write(chunk);
        emit(state.copyWith(partialResponse: buffer.toString()));
      }
    } on AssistantException catch (error) {
      emit(
        state.copyWith(
          status: AssistantStatus.error,
          errorMessage: error.message,
          partialResponse: '',
        ),
      );
      return;
    } catch (_) {
      emit(
        state.copyWith(
          status: AssistantStatus.error,
          errorMessage: 'The assistant could not complete this request.',
          partialResponse: '',
        ),
      );
      return;
    }

    final reply = buffer.toString().trim();
    if (controller.isCancelled || reply.isEmpty) {
      emit(state.copyWith(status: AssistantStatus.idle, partialResponse: ''));
      return;
    }

    final assistantMessage = AssistantMessage.assistant(
      content: reply,
      language: state.language,
    );
    try {
      await saveMessage(assistantMessage);
    } catch (_) {
      // A failed write must not hide the response that was generated.
    }
    emit(
      state.copyWith(
        messages: [...state.messages, assistantMessage],
        partialResponse: '',
        status: AssistantStatus.speaking,
        isSpeaking: true,
      ),
    );

    try {
      await speech.speak(reply, state.language);
    } catch (_) {
      emit(
        state.copyWith(
          errorMessage:
              'Speech playback was unavailable. The reply is shown '
              'in the transcript.',
        ),
      );
    }
    emit(state.copyWith(status: AssistantStatus.idle, isSpeaking: false));
  }

  Future<void> _cancelGeneration() async {
    final controller = _generationController;
    if (controller == null) return;
    if (!controller.isCancelled) controller.cancel('Assistant stopped');
    _generationController = null;
  }

  @override
  Future<void> close() async {
    await _speechSubscription?.cancel();
    await _resultsSubscription?.cancel();
    await _levelSubscription?.cancel();
    await _cancelGeneration();
    await speech.dispose();
    return super.close();
  }
}
