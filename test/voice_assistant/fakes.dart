import 'dart:async';

import 'package:genkit/genkit.dart';
import 'package:vehicle_repair_service/core/errors/assistant_exception.dart';
import 'package:vehicle_repair_service/features/voice_assistant/data/datasources/assistant_ai_data_source.dart';
import 'package:vehicle_repair_service/features/voice_assistant/domain/entities/assistant_connection_snapshot.dart';
import 'package:vehicle_repair_service/features/voice_assistant/domain/entities/assistant_language.dart';
import 'package:vehicle_repair_service/features/voice_assistant/domain/entities/assistant_message.dart';
import 'package:vehicle_repair_service/features/voice_assistant/domain/entities/assistant_preferences.dart';
import 'package:vehicle_repair_service/features/voice_assistant/domain/entities/speech_capabilities.dart';
import 'package:vehicle_repair_service/features/voice_assistant/domain/entities/speech_result.dart';
import 'package:vehicle_repair_service/features/voice_assistant/domain/repositories/assistant_preferences_repository.dart';
import 'package:vehicle_repair_service/features/voice_assistant/domain/repositories/assistant_repository.dart';
import 'package:vehicle_repair_service/features/voice_assistant/domain/repositories/connection_probe.dart';
import 'package:vehicle_repair_service/features/voice_assistant/domain/repositories/conversation_repository.dart';
import 'package:vehicle_repair_service/features/voice_assistant/domain/repositories/speech_service.dart';

class FakeAssistantRepository implements AssistantRepository {
  FakeAssistantRepository({this.chunks = const <String>['Mock-free reply']});

  final List<String> chunks;
  final List<AssistantMessage> savedMessages = <AssistantMessage>[];
  List<AssistantMessage>? lastHistory;
  String? lastPrompt;
  AssistantLanguage? lastLanguage;
  Object? error;

  @override
  Stream<String> generate({
    required List<AssistantMessage> history,
    required String prompt,
    required AssistantLanguage language,
    required CancellationToken cancellationToken,
  }) async* {
    lastHistory = history;
    lastPrompt = prompt;
    lastLanguage = language;

    final failure = error;
    if (failure != null) throw failure;

    for (final chunk in chunks) {
      if (cancellationToken.isCancelled) return;
      yield chunk;
      await Future<void>.delayed(Duration.zero);
    }
  }
}

class FakeConversationRepository implements ConversationRepository {
  final List<AssistantMessage> messages = <AssistantMessage>[];

  @override
  Future<List<AssistantMessage>> loadMessages() async =>
      List<AssistantMessage>.from(messages);

  @override
  Future<void> saveMessage(AssistantMessage message) async {
    messages.add(message);
  }

  @override
  Future<void> deleteMessage(String id) async {
    messages.removeWhere((message) => message.id == id);
  }

  @override
  Future<void> clearConversation() async {
    messages.clear();
  }
}

class FakeSpeechService implements SpeechService {
  final StreamController<String> _recognized =
      StreamController<String>.broadcast();
  final StreamController<SpeechResult> _results =
      StreamController<SpeechResult>.broadcast();
  final StreamController<double> _levels =
      StreamController<double>.broadcast();
  final List<String> spoken = <String>[];
  int startCount = 0;
  int stopCount = 0;
  int cancelCount = 0;
  int stopSpeakingCount = 0;
  AssistantPreferences? appliedPreferences;

  @override
  Stream<String> get recognizedText => _recognized.stream;

  @override
  Stream<SpeechResult> get speechResults => _results.stream;

  @override
  Stream<double> get soundLevels => _levels.stream;

  @override
  Future<void> initialize() async {}

  @override
  Future<void> startListening(AssistantLanguage language) async {
    startCount++;
  }

  @override
  Future<void> stopListening() async {
    stopCount++;
  }

  @override
  Future<void> cancelListening() async {
    cancelCount++;
  }

  @override
  Future<void> speak(String text, AssistantLanguage language) async {
    spoken.add(text);
  }

  @override
  Future<void> stopSpeaking() async {
    stopSpeakingCount++;
  }

  @override
  Future<void> applyPreferences(AssistantPreferences preferences) async {
    appliedPreferences = preferences;
  }

  @override
  Future<SpeechCapabilities> diagnose() async {
    return const SpeechCapabilities(
      microphoneGranted: true,
      speechAvailable: true,
      ttsAvailable: true,
    );
  }

  void emitRecognized(String text) => _recognized.add(text);

  void emitPartial(String text) =>
      _results.add(SpeechResult(text: text, isFinal: false));

  void emitSoundLevel(double level) => _levels.add(level);

  @override
  Future<void> dispose() async {
    await _recognized.close();
    await _results.close();
    await _levels.close();
  }
}

class FakePreferencesRepository implements AssistantPreferencesRepository {
  FakePreferencesRepository([this._preferences = AssistantPreferences.defaults]);

  AssistantPreferences _preferences;
  int saveCount = 0;

  @override
  Future<AssistantPreferences> load() async => _preferences;

  @override
  Future<void> save(AssistantPreferences preferences) async {
    saveCount++;
    _preferences = preferences;
  }
}

class FakeConnectionProbe implements ConnectionProbe {
  FakeConnectionProbe({this.snapshot, this.error});

  final AssistantConnectionSnapshot? snapshot;
  final Object? error;

  @override
  Future<AssistantConnectionSnapshot> read() async {
    final failure = error;
    if (failure != null) throw failure;
    return snapshot ??
        AssistantConnectionSnapshot(
          checkedAt: DateTime.utc(2026, 12, 21),
          firebaseInitialized: true,
          microphoneGranted: true,
          speechAvailable: true,
          ttsAvailable: true,
        );
  }
}

class FakeAiDataSource extends AssistantAiDataSource {
  FakeAiDataSource(this._chunks, [this._error])
    : super(
        ai: Genkit(plugins: const []),
      );

  final List<String> _chunks;
  final Object? _error;

  @override
  Stream<String> generate({
    required List<AssistantMessage> history,
    required String prompt,
    required AssistantLanguage language,
    required CancellationToken cancellationToken,
  }) async* {
    final failure = _error;
    if (failure != null) throw failure;
    for (final chunk in _chunks) {
      if (cancellationToken.isCancelled) return;
      yield chunk;
      await Future<void>.delayed(Duration.zero);
    }
  }
}

const quotaError = AssistantException(
  'Quota exhausted',
  code: 'quota_exhausted',
);

const permissionDeniedError = AssistantException(
  'Firebase AI Logic denied this request.',
  code: 'firebase_permission_denied',
);
