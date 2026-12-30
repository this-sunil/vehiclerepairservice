import 'package:genkit/genkit.dart';

import '../entities/assistant_language.dart';
import '../entities/assistant_message.dart';

abstract class AssistantRepository {
  /// Streams model text chunks for a context-aware turn.
  ///
  /// The backend is Firebase AI Logic; no API key is held by the app.
  Stream<String> generate({
    required List<AssistantMessage> history,
    required String prompt,
    required AssistantLanguage language,
    required CancellationToken cancellationToken,
  });
}
