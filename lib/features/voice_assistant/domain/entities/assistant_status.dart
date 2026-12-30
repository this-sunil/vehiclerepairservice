enum AssistantStatus { idle, listening, processing, speaking, error }

extension AssistantStatusX on AssistantStatus {
  String get label => switch (this) {
    AssistantStatus.idle => 'Ready',
    AssistantStatus.listening => 'Listening…',
    AssistantStatus.processing => 'Thinking…',
    AssistantStatus.speaking => 'Speaking…',
    AssistantStatus.error => 'Something went wrong',
  };
}
