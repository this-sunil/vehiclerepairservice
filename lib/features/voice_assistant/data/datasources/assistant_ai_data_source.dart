import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:genkit/genkit.dart';
import 'package:genkit_firebase_ai/genkit_firebase_ai.dart';
import 'package:vehicle_repair_service/core/errors/assistant_exception.dart';
import 'package:vehicle_repair_service/core/errors/firebase_error_mapper.dart';
import 'package:vehicle_repair_service/features/voice_assistant/domain/entities/assistant_language.dart';
import 'package:vehicle_repair_service/features/voice_assistant/domain/entities/assistant_message.dart';
import 'package:vehicle_repair_service/features/voice_assistant/domain/entities/assistant_preferences.dart';
import 'package:vehicle_repair_service/features/voice_assistant/domain/entities/assistant_role.dart';
import 'package:vehicle_repair_service/features/voice_assistant/domain/repositories/assistant_preferences_repository.dart';

/// Calls Gemini through Firebase AI Logic from the device.
///
/// There is no custom backend and no provider API key in this app.
class AssistantAiDataSource {
  const AssistantAiDataSource({
    required this.ai,
    this.modelName = 'gemini-flash-latest',
    this.preferences,
  });

  final Genkit ai;
  final String modelName;
  final AssistantPreferencesRepository? preferences;

  Stream<String> generate({
    required List<AssistantMessage> history,
    required String prompt,
    required AssistantLanguage language,
    required CancellationToken cancellationToken,
  }) async* {
    try {
      final personality = await _readPersonality();

      final messages = <Message>[
        for (final message in history)
          Message(
            role: message.role == AssistantRole.user ? Role.user : Role.model,
            content: [TextPart(text: message.content)],
          ),
        Message(
          role: Role.user,
          content: [TextPart(text: prompt)],
        ),
      ];

      final stream = ai.generateStream<String, GeminiOptions>(
        model: firebaseAI.gemini(modelName),
        system: '${language.systemInstruction}\n\n${personality.instruction}',
        messages: messages,
        config: GeminiOptions(maxOutputTokens: 1024),
        use: [
          retry(
            maxRetries: 2,
            initialDelay: const Duration(milliseconds: 400),
            maxDelay: const Duration(seconds: 4),
          ),
        ],
        cancel: cancellationToken,
      );

      await for (final chunk in stream) {
        final text = chunk.text;
        if (text.isNotEmpty) yield text;
      }

      final result = await stream.onResult;
      if (result.finishReason == FinishReason.failed) {
        final status = StatusCode.fromWireName(result.error?.status ?? '');
        throw FirebaseErrorMapper.fromGenkitStatus(status);
      }
      if (result.finishReason == FinishReason.blocked) {
        throw const AssistantException(
          'This response was blocked by safety filters.',
          code: 'blocked',
        );
      }
    } on CancelledException {
      return;
    } on AssistantException {
      rethrow;
    } on FirebaseException catch (error) {
      throw FirebaseErrorMapper.fromFirebase(error);
    } catch (_) {
      throw const AssistantException(
        'The AI request failed. Check your connection and try again.',
        code: 'unexpected_error',
      );
    }
  }

  Future<AssistantPersonality> _readPersonality() async {
    final repository = preferences;
    if (repository == null) return AssistantPersonality.concise;
    try {
      return (await repository.load()).personality;
    } catch (_) {
      return AssistantPersonality.concise;
    }
  }
}
