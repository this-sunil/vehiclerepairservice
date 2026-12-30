import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:genkit/genkit.dart';
import 'package:genkit_firebase_ai/genkit_firebase_ai.dart';


import 'datasources/assistant_ai_data_source.dart';
import 'datasources/conversation_local_data_source.dart';
import 'datasources/speech_data_source.dart';
import 'repositories/assistant_preferences_repository_impl.dart';
import 'repositories/assistant_repository_impl.dart';
import 'repositories/conversation_repository_impl.dart';

/// Composition root for the on-device assistant.
///
/// App Check must be activated in `main()` before the first model call.
class AssistantDependencies {
  AssistantDependencies._();

  static final AssistantDependencies instance = AssistantDependencies._();

  late final Genkit ai = Genkit(plugins: [firebaseAI()]);

  late final String modelName =
      dotenv.env['FIREBASE_AI_MODEL'] ?? 'gemini-flash-latest';

  late final AssistantPreferencesRepositoryImpl preferencesRepository =
      AssistantPreferencesRepositoryImpl();

  late final AssistantAiDataSource aiDataSource = AssistantAiDataSource(
    ai: ai,
    modelName: modelName,
    preferences: preferencesRepository,
  );

  late final ConversationLocalDataSource conversationLocalDataSource =
      ConversationLocalDataSource();

  late final SpeechDataSource speechDataSource = SpeechDataSource(
    preferences: preferencesRepository,
  );

  late final AssistantRepositoryImpl assistantRepository =
      AssistantRepositoryImpl(aiDataSource);

  late final ConversationRepositoryImpl conversationRepository =
      ConversationRepositoryImpl(conversationLocalDataSource);
}
