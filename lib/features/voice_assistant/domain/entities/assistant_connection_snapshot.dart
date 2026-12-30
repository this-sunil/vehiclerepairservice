import 'package:equatable/equatable.dart';

enum ConnectionHealth { healthy, degraded, failed, unknown }

extension ConnectionHealthX on ConnectionHealth {
  String get label => switch (this) {
    ConnectionHealth.healthy => 'Healthy',
    ConnectionHealth.degraded => 'Needs attention',
    ConnectionHealth.failed => 'Failed',
    ConnectionHealth.unknown => 'Not checked',
  };
}

/// Token-free, secret-free snapshot of the AI transport stack.
class AssistantConnectionSnapshot extends Equatable {
  const AssistantConnectionSnapshot({
    required this.checkedAt,
    this.firebaseInitialized = false,
    this.firebaseProjectId = 'unknown',
    this.flavor = 'unknown',
    this.aiBackend = 'Gemini Developer API via Firebase AI Logic',
    this.modelName = 'unknown',
    this.androidProvider = 'none',
    this.appleProvider = 'none',
    this.microphoneGranted = false,
    this.speechAvailable = false,
    this.ttsAvailable = false,
    this.usesBaseFirebaseConfig = false,
    this.configurationIssue,
  });

  final DateTime checkedAt;
  final bool firebaseInitialized;
  final String firebaseProjectId;
  final String flavor;
  final String aiBackend;
  final String modelName;
  final String androidProvider;
  final String appleProvider;
  final bool microphoneGranted;
  final bool speechAvailable;
  final bool ttsAvailable;
  final bool usesBaseFirebaseConfig;
  final String? configurationIssue;

  ConnectionHealth get health {
    if (!firebaseInitialized || configurationIssue != null) {
      return ConnectionHealth.failed;
    }
    if (!microphoneGranted || !speechAvailable || !ttsAvailable) {
      return ConnectionHealth.degraded;
    }
    return ConnectionHealth.healthy;
  }

  @override
  List<Object?> get props => [
    checkedAt,
    firebaseInitialized,
    firebaseProjectId,
    flavor,
    aiBackend,
    modelName,
    androidProvider,
    appleProvider,
    microphoneGranted,
    speechAvailable,
    ttsAvailable,
    usesBaseFirebaseConfig,
    configurationIssue,
  ];
}
