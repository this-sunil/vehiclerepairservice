import 'package:equatable/equatable.dart';

class SpeechCapabilities extends Equatable {
  const SpeechCapabilities({
    required this.microphoneGranted,
    required this.speechAvailable,
    required this.ttsAvailable,
  });

  final bool microphoneGranted;
  final bool speechAvailable;
  final bool ttsAvailable;

  bool get voiceReady => microphoneGranted && speechAvailable && ttsAvailable;

  @override
  List<Object?> get props => [microphoneGranted, speechAvailable, ttsAvailable];
}
