import 'package:equatable/equatable.dart';

import '../../domain/entities/assistant_language.dart';
import '../../domain/entities/assistant_message.dart';
import '../../domain/entities/assistant_preferences.dart';
import '../../domain/entities/assistant_status.dart';

class AssistantState extends Equatable {
  const AssistantState({
    this.status = AssistantStatus.idle,
    this.messages = const <AssistantMessage>[],
    this.partialResponse = '',
    this.language = AssistantLanguage.english,
    this.preferences = AssistantPreferences.defaults,
    this.liveTranscript = '',
    this.soundLevel = 0,
    this.errorMessage,
    this.isListening = false,
    this.isSpeaking = false,
  });

  final AssistantStatus status;
  final List<AssistantMessage> messages;
  final String partialResponse;
  final AssistantLanguage language;
  final AssistantPreferences preferences;
  final String liveTranscript;
  final double soundLevel;
  final String? errorMessage;
  final bool isListening;
  final bool isSpeaking;

  bool get isBusy =>
      status == AssistantStatus.processing || status == AssistantStatus.speaking;

  AssistantState copyWith({
    AssistantStatus? status,
    List<AssistantMessage>? messages,
    String? partialResponse,
    AssistantLanguage? language,
    AssistantPreferences? preferences,
    String? liveTranscript,
    double? soundLevel,
    Object? errorMessage = _sentinel,
    bool? isListening,
    bool? isSpeaking,
  }) {
    return AssistantState(
      status: status ?? this.status,
      messages: messages ?? this.messages,
      partialResponse: partialResponse ?? this.partialResponse,
      language: language ?? this.language,
      preferences: preferences ?? this.preferences,
      liveTranscript: liveTranscript ?? this.liveTranscript,
      soundLevel: soundLevel ?? this.soundLevel,
      errorMessage: identical(errorMessage, _sentinel)
          ? this.errorMessage
          : errorMessage as String?,
      isListening: isListening ?? this.isListening,
      isSpeaking: isSpeaking ?? this.isSpeaking,
    );
  }

  static const Object _sentinel = Object();

  @override
  List<Object?> get props => [
    status,
    messages,
    partialResponse,
    language,
    preferences,
    liveTranscript,
    soundLevel,
    errorMessage,
    isListening,
    isSpeaking,
  ];
}
