import '../entities/assistant_language.dart';
import '../entities/assistant_preferences.dart';
import '../entities/speech_capabilities.dart';
import '../entities/speech_result.dart';

/// Abstraction over microphone recognition and device text-to-speech.
abstract class SpeechService {
  /// Final recognized utterances submitted to the assistant.
  Stream<String> get recognizedText;

  /// Partial and final recognition events for the live transcript UI.
  Stream<SpeechResult> get speechResults;

  /// Normalized microphone levels in the range 0..1 for the waveform.
  Stream<double> get soundLevels;

  Future<void> initialize();

  Future<void> startListening(AssistantLanguage language);

  Future<void> stopListening();

  Future<void> cancelListening();

  Future<void> speak(String text, AssistantLanguage language);

  Future<void> stopSpeaking();

  Future<void> applyPreferences(AssistantPreferences preferences);

  Future<SpeechCapabilities> diagnose();

  Future<void> dispose();
}
