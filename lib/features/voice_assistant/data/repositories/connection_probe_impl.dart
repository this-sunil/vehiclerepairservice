import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:vehicle_repair_service/core/config/firebase_options_resolver.dart';
import 'package:vehicle_repair_service/flavors.dart';

import '../../domain/entities/assistant_connection_snapshot.dart';
import '../../domain/entities/speech_capabilities.dart';
import '../../domain/repositories/connection_probe.dart';
import '../../domain/repositories/speech_service.dart';

class ConnectionProbeImpl implements ConnectionProbe {
  ConnectionProbeImpl({
    SpeechService? speech,
    Flavor? flavor,
    String? modelName,
  }) : _speech = speech,
       _flavor = flavor ?? F.appFlavor,
       _modelName = modelName;

  final SpeechService? _speech;
  final Flavor _flavor;
  final String? _modelName;

  @override
  Future<AssistantConnectionSnapshot> read() async {
    SpeechCapabilities? capabilities;
    if (_speech != null) {
      try {
        capabilities = await _speech!.diagnose();
      } catch (_) {
        capabilities = const SpeechCapabilities(
          microphoneGranted: false,
          speechAvailable: false,
          ttsAvailable: false,
        );
      }
    }

    String? configIssue;
    try {
      configIssue = FirebaseOptionsResolver.configurationIssue(_flavor);
    } catch (_) {
      configIssue = null;
    }

    final firebaseInitialized = Firebase.apps.isNotEmpty;
    final projectId = firebaseInitialized
        ? Firebase.app().options.projectId
        : 'unknown';

    return AssistantConnectionSnapshot(
      checkedAt: DateTime.now().toUtc(),
      firebaseInitialized: firebaseInitialized,
      firebaseProjectId: projectId,
      flavor: _flavor.name,
      modelName: _modelName ?? _safeModelName(),
      androidProvider: 'none',
      appleProvider: 'none',
      microphoneGranted: capabilities?.microphoneGranted ?? false,
      speechAvailable: capabilities?.speechAvailable ?? false,
      ttsAvailable: capabilities?.ttsAvailable ?? false,
      usesBaseFirebaseConfig:
          FirebaseOptionsResolver.usesFallback(_flavor),
      configurationIssue: configIssue,
    );
  }

  String _safeModelName() {
    try {
      final value = dotenv.env['FIREBASE_AI_MODEL'];
      return (value == null || value.isEmpty)
          ? 'gemini-flash-latest'
          : value;
    } catch (_) {
      return 'gemini-flash-latest';
    }
  }
}
