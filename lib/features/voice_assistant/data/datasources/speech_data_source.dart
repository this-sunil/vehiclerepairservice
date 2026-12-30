import 'dart:async';
// ignore_for_file: prefer_initializing_formals

import 'package:flutter_tts/flutter_tts.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:vehicle_repair_service/core/errors/assistant_exception.dart';
import 'package:vehicle_repair_service/features/voice_assistant/domain/entities/assistant_language.dart';
import 'package:vehicle_repair_service/features/voice_assistant/domain/entities/assistant_preferences.dart';
import 'package:vehicle_repair_service/features/voice_assistant/domain/entities/speech_capabilities.dart';
import 'package:vehicle_repair_service/features/voice_assistant/domain/entities/speech_result.dart';
import 'package:vehicle_repair_service/features/voice_assistant/domain/repositories/assistant_preferences_repository.dart';
import 'package:vehicle_repair_service/features/voice_assistant/domain/repositories/speech_service.dart';

class SpeechDataSource implements SpeechService {
  SpeechDataSource({
    SpeechToText? speechToText,
    FlutterTts? flutterTts,
    AssistantPreferencesRepository? preferences,
  }) : _speech = speechToText ?? SpeechToText(),
       _tts = flutterTts ?? FlutterTts(),
       _preferences = preferences;

  final SpeechToText _speech;
  final FlutterTts _tts;
  final AssistantPreferencesRepository? _preferences;
  final StreamController<String> _recognized =
      StreamController<String>.broadcast();
  final StreamController<SpeechResult> _results =
      StreamController<SpeechResult>.broadcast();
  final StreamController<double> _levels = StreamController<double>.broadcast();

  bool _initialized = false;
  bool _listening = false;
  bool _speaking = false;
  AssistantPreferences _preferencesCache = AssistantPreferences.defaults;

  @override
  Stream<String> get recognizedText => _recognized.stream;

  @override
  Stream<SpeechResult> get speechResults => _results.stream;

  @override
  Stream<double> get soundLevels => _levels.stream;

  @override
  Future<void> initialize() async {
    if (_initialized) return;

    final status = await Permission.microphone.request();
    if (status.isPermanentlyDenied) {
      throw const AssistantException(
        'Microphone access is permanently denied. Enable it in system '
        'settings to use voice input.',
        code: 'permission_denied',
      );
    }
    if (!status.isGranted) {
      throw const AssistantException(
        'Microphone access is required for voice input.',
        code: 'permission_denied',
      );
    }

    final available = await _speech.initialize(
      onError: (error) {
        if (error.permanent) {
          _listening = false;
          _levels.add(0);
        }
      },
      onStatus: (status) {
        if (status == 'done' || status == 'notListening') {
          _listening = false;
          _levels.add(0);
        }
      },
    );
    if (!available) {
      throw const AssistantException(
        'Speech recognition is not available on this device.',
        code: 'speech_unavailable',
      );
    }

    await _tts.awaitSpeakCompletion(true);
    _tts.setCompletionHandler(() => _speaking = false);
    await applyPreferences(await _readPreferences());
    _initialized = true;
  }

  @override
  Future<void> startListening(AssistantLanguage language) async {
    await stopSpeaking();
    await initialize();
    if (_listening) return;

    _listening = true;
    await _speech.listen(
      onResult: (result) {
        final text = result.recognizedWords.trim();
        final speechResult = SpeechResult(
          text: text,
          isFinal: result.finalResult,
        );
        if (!_results.isClosed) _results.add(speechResult);
        if (!result.finalResult || text.isEmpty) return;
        if (!_recognized.isClosed) _recognized.add(text);
      },
      onSoundLevelChange: _publishSoundLevel,
      listenOptions: SpeechListenOptions(
        localeId: language.localeId,
        partialResults: true,
        listenMode: ListenMode.dictation,
        cancelOnError: true,
      ),
    );
  }

  void _publishSoundLevel(double level) {
    if (!_listening) return;
    final normalized = level < 0 ? (level + 60) / 60 : level / 30;
    if (!_levels.isClosed) {
      _levels.add(normalized.clamp(0, 1).toDouble());
    }
  }

  @override
  Future<void> stopListening() async {
    if (!_listening) return;
    await _speech.stop();
    _listening = false;
    if (!_levels.isClosed) _levels.add(0);
  }

  @override
  Future<void> cancelListening() async {
    if (!_listening) return;
    await _speech.cancel();
    _listening = false;
    if (!_levels.isClosed) _levels.add(0);
  }

  @override
  Future<void> speak(String text, AssistantLanguage language) async {
    final value = text.trim();
    if (value.isEmpty) return;

    await cancelListening();
    await applyPreferences(await _readPreferences());
    await _tts.setLanguage(language.ttsLocale);
    _speaking = true;
    await _tts.speak(value);
  }

  @override
  Future<void> stopSpeaking() async {
    if (!_speaking) return;
    await _tts.stop();
    _speaking = false;
  }

  @override
  Future<void> applyPreferences(AssistantPreferences preferences) async {
    _preferencesCache = preferences;
    await _tts.setSpeechRate(preferences.normalizedRate);
    await _tts.setVolume(1.0);
    await _tts.setPitch(preferences.normalizedPitch);
  }

  @override
  Future<SpeechCapabilities> diagnose() async {
    final status = await Permission.microphone.status;
    final available = _initialized ? true : await _speech.initialize();
    final ttsAvailable = (await _tts.getLanguages).isNotEmpty;
    if (available && !_initialized) {
      await _tts.awaitSpeakCompletion(true);
      await applyPreferences(await _readPreferences());
      _initialized = true;
    }
    return SpeechCapabilities(
      microphoneGranted: status.isGranted,
      speechAvailable: available,
      ttsAvailable: ttsAvailable,
    );
  }

  Future<AssistantPreferences> _readPreferences() async {
    final preferences = _preferences;
    if (preferences == null) return _preferencesCache;
    try {
      return await preferences.load();
    } catch (_) {
      return _preferencesCache;
    }
  }

  @override
  Future<void> dispose() async {
    await _speech.cancel();
    await _tts.stop();
    await _recognized.close();
    await _results.close();
    await _levels.close();
  }
}
