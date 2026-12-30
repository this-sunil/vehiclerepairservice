import 'package:firebase_core/firebase_core.dart';
import 'package:genkit/genkit.dart';
import 'package:vehicle_repair_service/core/errors/assistant_exception.dart';
import 'package:vehicle_repair_service/core/errors/firebase_error_mapper.dart';
import 'package:vehicle_repair_service/features/voice_assistant/data/datasources/assistant_ai_data_source.dart';
import 'package:vehicle_repair_service/features/voice_assistant/domain/entities/assistant_language.dart';
import 'package:vehicle_repair_service/features/voice_assistant/domain/entities/assistant_message.dart';
import 'package:vehicle_repair_service/features/voice_assistant/domain/repositories/assistant_repository.dart';

class AssistantRepositoryImpl implements AssistantRepository {
  const AssistantRepositoryImpl(this._dataSource);

  final AssistantAiDataSource _dataSource;

  @override
  Stream<String> generate({
    required List<AssistantMessage> history,
    required String prompt,
    required AssistantLanguage language,
    required CancellationToken cancellationToken,
  }) async* {
    try {
      await for (final chunk in _dataSource.generate(
        history: history,
        prompt: prompt,
        language: language,
        cancellationToken: cancellationToken,
      )) {
        yield chunk;
      }
    } on AssistantException {
      rethrow;
    } on FirebaseException catch (error) {
      throw FirebaseErrorMapper.fromFirebase(error);
    } catch (_) {
      throw const AssistantException(
        'The assistant could not complete this request.',
        code: 'unexpected_error',
      );
    }
  }
}
