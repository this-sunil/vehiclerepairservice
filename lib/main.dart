import 'dart:developer';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vehicle_repair_service/core/config/app_bootstrap.dart';
import 'package:vehicle_repair_service/core/errors/assistant_exception.dart';
import 'package:vehicle_repair_service/core/services/app_bloc_observer.dart';
import 'package:vehicle_repair_service/core/services/dio_service.dart';
import 'package:vehicle_repair_service/core/services/firebase_setup.dart';
import 'package:vehicle_repair_service/features/app/presentation/pages/my_app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('en', '');

  FlutterError.onError = (details) {
    log('Flutter error: ${details.exceptionAsString()}');
    FlutterError.dumpErrorToConsole(details);
  };

  try {
    await AppBootstrap.instance.initialize();
    await FirebaseSetup.instance.init();
    await DioService.init();
  } on AssistantException catch (error) {
    runApp(StartupErrorApp(message: error.message));
    return;
  }

  log('Base Url configured: ${dotenv.env['BASE_URL'] != null}');
  Bloc.observer = AppBlocObserver();
  runApp(
    SensitiveContent(
      sensitivity: ContentSensitivity.autoSensitive,
      child: const MyApp(),
    ),
  );
}

class StartupErrorApp extends StatelessWidget {
  const StartupErrorApp({required this.message, super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('Startup issue')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              message,
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}
