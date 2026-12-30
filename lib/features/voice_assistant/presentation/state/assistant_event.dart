import 'package:equatable/equatable.dart';

import '../../domain/entities/assistant_language.dart';
import '../../domain/entities/assistant_preferences.dart';

abstract class AssistantEvent extends Equatable {
  const AssistantEvent();

  @override
  List<Object?> get props => [];
}

class AssistantStarted extends AssistantEvent {
  const AssistantStarted();
}

class AssistantResumeRequested extends AssistantEvent {
  const AssistantResumeRequested(this.text);

  final String text;

  @override
  List<Object?> get props => [text];
}

class AssistantTextSubmitted extends AssistantEvent {
  const AssistantTextSubmitted(this.text);

  final String text;

  @override
  List<Object?> get props => [text];
}

class AssistantStartListening extends AssistantEvent {
  const AssistantStartListening();
}

class AssistantStopListening extends AssistantEvent {
  const AssistantStopListening();
}

class AssistantSpeechRecognized extends AssistantEvent {
  const AssistantSpeechRecognized(this.text);

  final String text;

  @override
  List<Object?> get props => [text];
}

class AssistantLiveTranscriptChanged extends AssistantEvent {
  const AssistantLiveTranscriptChanged(this.text);

  final String text;

  @override
  List<Object?> get props => [text];
}

class AssistantSoundLevelChanged extends AssistantEvent {
  const AssistantSoundLevelChanged(this.level);

  final double level;

  @override
  List<Object?> get props => [level];
}

class AssistantStopRequested extends AssistantEvent {
  const AssistantStopRequested();
}

class AssistantLanguageChanged extends AssistantEvent {
  const AssistantLanguageChanged(this.language);

  final AssistantLanguage language;

  @override
  List<Object?> get props => [language];
}

class AssistantPreferencesUpdated extends AssistantEvent {
  const AssistantPreferencesUpdated(this.preferences);

  final AssistantPreferences preferences;

  @override
  List<Object?> get props => [preferences];
}

class AssistantConversationCleared extends AssistantEvent {
  const AssistantConversationCleared();
}

class AssistantRetryRequested extends AssistantEvent {
  const AssistantRetryRequested();
}

class AssistantErrorOccurred extends AssistantEvent {
  const AssistantErrorOccurred(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
