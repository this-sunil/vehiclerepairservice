import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:vehicle_repair_service/core/config/firebase_options_resolver.dart';
import 'package:vehicle_repair_service/core/diagnostics/diagnostic_logger.dart';
import 'package:vehicle_repair_service/core/errors/assistant_exception.dart';
import 'package:vehicle_repair_service/core/errors/firebase_error_mapper.dart';
import 'package:vehicle_repair_service/flavors.dart';

const String _flavorFromEnvironment = String.fromEnvironment(
  'flavor',
  defaultValue: 'development',
);

class AppBootstrapResult {
  const AppBootstrapResult({
    required this.app,
    required this.flavor,
  });

  final FirebaseApp app;
  final Flavor flavor;
}

/// Bootstrap the application.
class AppBootstrap {
  AppBootstrap._();

  static final AppBootstrap instance = AppBootstrap._();

  Future<AppBootstrapResult> initialize() async {
    final flavor = Flavor.values.firstWhere(
      (value) => value.name == _flavorFromEnvironment,
      orElse: () => Flavor.development,
    );
    F.appFlavor = flavor;

    await _loadDotEnv();
    DiagnosticLogger.event(
      'app_bootstrap_started',
      fields: FirebaseOptionsResolver.diagnosticFields(flavor),
    );

    final configurationIssue =
        FirebaseOptionsResolver.configurationIssue(flavor);
    if (configurationIssue != null) {
      DiagnosticLogger.warning(
        'firebase_configuration_rejected',
        fields: <String, Object?>{
          'flavor': flavor.name,
          'reason': 'flavor_app_id_not_registered',
        },
      );
      throw AssistantException(configurationIssue, code: 'firebase_configuration');
    }

    FirebaseApp app;
    try {
      app = Firebase.apps.isEmpty
          ? await Firebase.initializeApp(
              options: FirebaseOptionsResolver.resolve(flavor),
            )
          : Firebase.apps.first;
    } on FirebaseException catch (error) {
      final mapped = FirebaseErrorMapper.fromFirebase(error);
      DiagnosticLogger.warning(
        'firebase_initialization_failed',
        fields: <String, Object?>{
          'error_code': mapped.code,
          'flavor': flavor.name,
        },
      );
      throw mapped;
    }

    return AppBootstrapResult(
      app: app,
      flavor: flavor,
    );
  }

  Future<void> _loadDotEnv() async {
    try {
      await dotenv.load(fileName: '.env');
      DiagnosticLogger.event('dotenv_loaded');
    } catch (_) {
      DiagnosticLogger.warning('dotenv_load_skipped');
    }
  }
}

/// Re-exported for startup error handling without importing firebase_core twice.
typedef AppBootstrapFirebaseException = FirebaseException;
