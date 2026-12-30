/// Data-layer exception for the on-device voice assistant.
///
/// Messages are safe to display; raw model errors, provider
/// details, and conversation content are never logged.
class AssistantException implements Exception {
  const AssistantException(this.message, {this.code = 'assistant_error'});

  final String message;
  final String code;

  bool get isMicrophonePermissionError => code == 'permission_denied';

  bool get isConfigError =>
      code == 'api_key_configuration';

  bool get isQuotaError => code == 'quota_exhausted';

  bool get isUnavailable =>
      code == 'unavailable' || code == 'network_unavailable';

  bool get isModelUnavailable => code == 'model_unavailable';

  @override
  String toString() => 'AssistantException($code): $message';
}
