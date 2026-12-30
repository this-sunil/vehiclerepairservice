import 'package:genkit/genkit.dart';

import '../entities/assistant_language.dart';
import '../entities/assistant_message.dart';
import '../repositories/assistant_repository.dart';

class SendAssistantMessage {
  const SendAssistantMessage(this._repository);

  final AssistantRepository _repository;

  Stream<String> call({
    required List<AssistantMessage> history,
    required String text,
    required AssistantLanguage language,
    required CancellationToken cancellationToken,
  }) {
    final prompt = text.trim();
    if (prompt.isEmpty) return const Stream<String>.empty();

    return _repository.generate(
      history: history,
      prompt: prompt,
      language: language,
      cancellationToken: cancellationToken,
    );
  }
}
