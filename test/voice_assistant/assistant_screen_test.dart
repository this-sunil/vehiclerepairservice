import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:vehicle_repair_service/features/voice_assistant/domain/usecases/clear_conversation.dart';
import 'package:vehicle_repair_service/features/voice_assistant/domain/usecases/load_conversation.dart';
import 'package:vehicle_repair_service/features/voice_assistant/domain/usecases/save_assistant_message.dart';
import 'package:vehicle_repair_service/features/voice_assistant/domain/usecases/send_assistant_message.dart';
import 'package:vehicle_repair_service/features/voice_assistant/presentation/screens/assistant_screen.dart';
import 'package:vehicle_repair_service/features/voice_assistant/presentation/state/assistant_bloc.dart';

import 'fakes.dart';

void main() {
  testWidgets('sends typed text through BLoC and renders the orb status', (
    tester,
  ) async {
    final assistantRepository = FakeAssistantRepository();
    final conversationRepository = FakeConversationRepository();
    final speech = FakeSpeechService();

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider<AssistantBloc>(
          create: (_) => AssistantBloc(
            sendMessage: SendAssistantMessage(assistantRepository),
            loadConversation: LoadConversation(conversationRepository),
            saveMessage: SaveAssistantMessage(conversationRepository),
            clearConversation: ClearConversation(conversationRepository),
            speech: speech,
          ),
          child: const AssistantScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('AI Assistant'), findsOneWidget);
    expect(find.text('Ready'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Why is my tire worn?');
    await tester.tap(
      find.byWidgetPredicate(
        (widget) =>
            widget is FloatingActionButton &&
            widget.heroTag == 'assistant-send',
      ),
    );
    await tester.pumpAndSettle();

    expect(assistantRepository.lastPrompt, 'Why is my tire worn?');
    expect(find.textContaining('Mock-free reply'), findsOneWidget);
  });
}
