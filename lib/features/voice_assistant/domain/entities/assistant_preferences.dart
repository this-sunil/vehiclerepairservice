import 'package:equatable/equatable.dart';

import 'assistant_language.dart';

enum AssistantPersonality {
  concise(
    label: 'Concise',
    instruction:
        'Keep answers under 120 words. Lead with the most likely fix and '
        'include only essential safety warnings.',
  ),
  technician(
    label: 'Technician',
    instruction:
        'Answer like a senior automotive technician. Give ordered diagnostic '
        'steps, tools, and safety checks.',
  ),
  coach(
    label: 'Coach',
    instruction:
        'Answer in a calm, encouraging tone. Explain the reasoning behind '
        'each step and ask one follow-up question.',
  );

  const AssistantPersonality({
    required this.label,
    required this.instruction,
  });

  final String label;
  final String instruction;
}

class AssistantPreferences extends Equatable {
  const AssistantPreferences({
    this.language = AssistantLanguage.english,
    this.speechRate = 0.95,
    this.speechPitch = 1.0,
    this.personality = AssistantPersonality.concise,
  });

  final AssistantLanguage language;
  final double speechRate;
  final double speechPitch;
  final AssistantPersonality personality;

  static const defaults = AssistantPreferences();

  static const minSpeechRate = 0.5;
  static const maxSpeechRate = 1.5;
  static const minSpeechPitch = 0.5;
  static const maxSpeechPitch = 1.5;

  AssistantPreferences copyWith({
    AssistantLanguage? language,
    double? speechRate,
    double? speechPitch,
    AssistantPersonality? personality,
  }) {
    return AssistantPreferences(
      language: language ?? this.language,
      speechRate: speechRate ?? this.speechRate,
      speechPitch: speechPitch ?? this.speechPitch,
      personality: personality ?? this.personality,
    );
  }

  double get normalizedRate =>
      speechRate.clamp(minSpeechRate, maxSpeechRate).toDouble();

  double get normalizedPitch =>
      speechPitch.clamp(minSpeechPitch, maxSpeechPitch).toDouble();

  @override
  List<Object?> get props => [language, speechRate, speechPitch, personality];
}
