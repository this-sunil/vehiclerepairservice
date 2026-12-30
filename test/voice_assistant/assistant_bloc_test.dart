import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:vehicle_repair_service/features/voice_assistant/domain/entities/assistant_language.dart';
import 'package:vehicle_repair_service/features/voice_assistant/domain/entities/assistant_message.dart';
import 'package:vehicle_repair_service/features/voice_assistant/domain/entities/assistant_role.dart';
import 'package:vehicle_repair_service/features/voice_assistant/domain/entities/assistant_status.dart';
import 'package:vehicle_repair_service/features/voice_assistant/domain/usecases/clear_conversation.dart';
import 'package:vehicle_repair_service/features/voice_assistant/domain/usecases/load_conversation.dart';
import 'package:vehicle_repair_service/features/voice_assistant/domain/usecases/save_assistant_message.dart';
import 'package:vehicle_repair_service/features/voice_assistant/domain/usecases/send_assistant_message.dart';
import 'package:vehicle_repair_service/features/voice_assistant/presentation/state/assistant_bloc.dart';
import 'package:vehicle_repair_service/features/voice_assistant/presentation/state/assistant_event.dart';
import 'package:vehicle_repair_service/features/voice_assistant/presentation/state/assistant_state.dart';

import 'fakes.dart';

void main() {
  late FakeAssistantRepository assistantRepository;
  late FakeConversationRepository conversationRepository;
  late FakeSpeechService speech;

  setUp(() {
    assistantRepository = FakeAssistantRepository();
    conversationRepository = FakeConversationRepository();
    speech = FakeSpeechService();
  });

  AssistantBloc buildBloc() => AssistantBloc(
    sendMessage: SendAssistantMessage(assistantRepository),
    loadConversation: LoadConversation(conversationRepository),
    saveMessage: SaveAssistantMessage(conversationRepository),
    clearConversation: ClearConversation(conversationRepository),
    speech: speech,
  );

  blocTest<AssistantBloc, AssistantState>(
    'streams a reply, speaks it, and persists both messages',
    build: () {
      assistantRepository = FakeAssistantRepository(
        chunks: const <String>['Brake ', 'pads are worn.'],
      );
      return buildBloc();
    },
    act: (bloc) => bloc.add(const AssistantTextSubmitted('My brakes squeak')),
    wait: const Duration(milliseconds: 100),
    expect: () => [
      isA<AssistantState>().having(
        (state) => state.status,
        'status',
        AssistantStatus.processing,
      ),
      isA<AssistantState>().having(
        (state) => state.partialResponse,
        'partial response',
        'Brake ',
      ),
      isA<AssistantState>().having(
        (state) => state.partialResponse,
        'partial response',
        'Brake pads are worn.',
      ),
      isA<AssistantState>().having(
        (state) => state.status,
        'status',
        AssistantStatus.speaking,
      ),
      isA<AssistantState>().having(
        (state) => state.status,
        'status',
        AssistantStatus.idle,
      ),
    ],
    verify: (_) async {
      expect(assistantRepository.lastPrompt, 'My brakes squeak');
      expect(assistantRepository.lastHistory, isEmpty);
      expect(
        conversationRepository.messages.map((message) => message.role),
        <AssistantRole>[AssistantRole.user, AssistantRole.assistant],
      );
      expect(speech.spoken, <String>['Brake pads are worn.']);
    },
  );

  blocTest<AssistantBloc, AssistantState>(
    'surfaces AI errors without persisting an assistant reply',
    build: () {
      assistantRepository = FakeAssistantRepository()..error = quotaError;
      return buildBloc();
    },
    act: (bloc) => bloc.add(const AssistantTextSubmitted('Why is my car hot?')),
    wait: const Duration(milliseconds: 100),
    expect: () => [
      isA<AssistantState>().having(
        (state) => state.status,
        'status',
        AssistantStatus.processing,
      ),
      isA<AssistantState>().having(
        (state) => state.errorMessage,
        'error message',
        'Quota exhausted',
      ),
    ],
    verify: (_) async {
      expect(conversationRepository.messages.length, 1);
      expect(speech.spoken, isEmpty);
    },
  );

  blocTest<AssistantBloc, AssistantState>(
    'sends recognized speech through the same state machine',
    build: () {
      assistantRepository = FakeAssistantRepository(
        chunks: const <String>['Okay'],
      );
      return buildBloc();
    },
    act: (bloc) => bloc.add(const AssistantSpeechRecognized('Check my oil')),
    wait: const Duration(milliseconds: 100),
    verify: (_) async {
      expect(assistantRepository.lastPrompt, 'Check my oil');
      expect(speech.spoken, <String>['Okay']);
    },
  );

  blocTest<AssistantBloc, AssistantState>(
    'changing language updates the locale and stops active audio',
    build: buildBloc,
    act: (bloc) =>
        bloc.add(const AssistantLanguageChanged(AssistantLanguage.hindi)),
    wait: const Duration(milliseconds: 100),
    expect: () => [
      isA<AssistantState>().having(
        (state) => state.language,
        'language',
        AssistantLanguage.hindi,
      ),
    ],
    verify: (_) async {
      expect(speech.cancelCount, greaterThanOrEqualTo(1));
      expect(speech.stopSpeakingCount, greaterThanOrEqualTo(1));
    },
  );

  blocTest<AssistantBloc, AssistantState>(
    'clearing the conversation removes local text history',
    seed: () => AssistantState(
      messages: <AssistantMessage>[
        AssistantMessage.user(
          content: 'Hello',
          language: AssistantLanguage.english,
        ),
      ],
    ),
    build: () {
      conversationRepository.messages.add(
        AssistantMessage.user(
          content: 'Hello',
          language: AssistantLanguage.english,
        ),
      );
      return buildBloc();
    },
    act: (bloc) => bloc.add(const AssistantConversationCleared()),
    verify: (_) async {
      expect(conversationRepository.messages, isEmpty);
    },
  );
}
