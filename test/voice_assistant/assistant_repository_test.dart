import 'package:flutter_test/flutter_test.dart';
import 'package:genkit/genkit.dart';
import 'package:vehicle_repair_service/core/errors/assistant_exception.dart';
import 'package:vehicle_repair_service/features/voice_assistant/data/repositories/assistant_repository_impl.dart';
import 'package:vehicle_repair_service/features/voice_assistant/domain/entities/assistant_language.dart';
import 'package:vehicle_repair_service/features/voice_assistant/domain/entities/assistant_message.dart';

import 'fakes.dart';

void main() {
  const language = AssistantLanguage.english;
  const history = <AssistantMessage>[];

  Future<List<String>> generate(AssistantRepositoryImpl repository) async {
    final controller = CancellationController();
    return repository
        .generate(
          history: history,
          prompt: 'Check the engine light',
          language: language,
          cancellationToken: controller.token,
        )
        .toList();
  }

  test(
    'forwards real streamed chunks from the Firebase AI data source',
    () async {
      final repository = AssistantRepositoryImpl(
        FakeAiDataSource(const <String>['The light ', 'means a sensor fault.']),
      );

      expect(await generate(repository), <String>[
        'The light ',
        'means a sensor fault.',
      ]);
    },
  );

  test('preserves typed assistant exceptions', () async {
    final repository = AssistantRepositoryImpl(
      FakeAiDataSource(const <String>[], quotaError),
    );

    expect(
      generate(repository),
      throwsA(
        isA<AssistantException>().having(
          (error) => error.code,
          'code',
          'quota_exhausted',
        ),
      ),
    );
  });

  test('maps unexpected data source failures to a safe exception', () async {
    final repository = AssistantRepositoryImpl(
      FakeAiDataSource(const <String>[], StateError('provider detail')),
    );

    expect(
      generate(repository),
      throwsA(
        isA<AssistantException>().having(
          (error) => error.code,
          'code',
          'unexpected_error',
        ),
      ),
    );
  });
}
