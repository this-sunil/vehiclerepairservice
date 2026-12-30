import 'package:firebase_core/firebase_core.dart';
import 'package:genkit/genkit.dart';

import 'assistant_exception.dart';

/// Converts low-level Firebase/Genkit failures into safe user messages.
class FirebaseErrorMapper {
  const FirebaseErrorMapper._();

  static AssistantException fromFirebase(FirebaseException error) {
    return switch (error.code.toLowerCase()) {
      'permission-denied' || 'permission_denied' => const AssistantException(
        'Firebase rejected this request. Check Gemini API permissions for this app build.',
        code: 'firebase_permission_denied',
      ),
      'unauthenticated' || 'unauthorized' => const AssistantException(
        'Authentication was rejected. Verify the registered debug token or '
        'attestation provider.',
        code: 'auth_failed',
      ),
      'unavailable' => const AssistantException(
        'Firebase is temporarily unavailable. Check your connection and try '
        'again.',
        code: 'unavailable',
      ),
      'deadline-exceeded' || 'deadline_exceeded' => const AssistantException(
        'The request timed out. Check your connection and try again.',
        code: 'unavailable',
      ),
      'resource-exhausted' || 'resource_exhausted' => const AssistantException(
        'The AI quota is exhausted. Please try again in a moment.',
        code: 'quota_exhausted',
      ),
      'failed-precondition' || 'failed_precondition' => const AssistantException(
        'The Firebase project is not configured for Firebase AI Logic. Enable '
        'the Gemini API and check the API key restrictions.',
        code: 'api_key_configuration',
      ),
      'not-found' || 'not_found' => const AssistantException(
        'The configured Gemini model is not available for this project.',
        code: 'model_unavailable',
      ),
      _ => const AssistantException(
        'Firebase could not complete this request.',
        code: 'unexpected_error',
      ),
    };
  }

  static AssistantException fromGenkitStatus(StatusCode status) {
    return switch (status) {
      StatusCode.permissionDenied => const AssistantException(
        'Firebase AI Logic denied this request. Verify the API key restrictions, '
        'and Firebase AI Logic enablement.',
        code: 'firebase_permission_denied',
      ),
      StatusCode.unauthenticated => const AssistantException(
        'The request was rejected. Verify this build is registered '
        'with the correct debug token or attestation provider.',
        code: 'auth_failed',
      ),
      StatusCode.resourceExhausted => const AssistantException(
        'The AI quota is exhausted. Please try again in a moment.',
        code: 'quota_exhausted',
      ),
      StatusCode.unavailable || StatusCode.deadlineExceeded =>
        const AssistantException(
          'The AI service is temporarily unavailable. Please try again.',
          code: 'unavailable',
        ),
      StatusCode.notFound => const AssistantException(
        'The configured Gemini model is not available for this project.',
        code: 'model_unavailable',
      ),
      StatusCode.invalidArgument || StatusCode.failedPrecondition =>
        const AssistantException(
          'Firebase AI Logic configuration is invalid. Check the model ID and '
          'Gemini API enablement.',
          code: 'api_key_configuration',
        ),
      StatusCode.cancelled => const AssistantException(
        'The request was cancelled.',
        code: 'cancelled',
      ),
      _ => const AssistantException(
        'The AI could not complete this response.',
        code: 'generation_failed',
      ),
    };
  }
}
