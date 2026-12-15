import 'dart:async';
import 'dart:developer';

import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:vehicle_repair_service/core/services/dio_service.dart';
import 'package:vehicle_repair_service/core/services/firebase_setup.dart';
import 'package:vehicle_repair_service/firebase_options.dart';
import 'package:vehicle_repair_service/features/app/presentation/pages/my_app.dart';

import 'core/services/app_bloc_observer.dart';
import 'flavors.dart';

import "package:intl/date_symbol_data_local.dart";

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('en', '');
  try {
    await dotenv.load(fileName: ".env");
    log("dotenv loaded");
  } catch (e) {
    log("dotenv load skipped: $e");
  }
  FlutterError.onError = (details) {
    log("message $details");
    FlutterError.dumpErrorToConsole(details);
  };
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform)
      .then((v) {
        log("Firebase Connected Successfully ${v.options.androidClientId} !!!");
      });

  await FirebaseSetup.instance.init();
  await DioService.init();
  F.appFlavor = Flavor.values.firstWhere(
    (element) => element.name == appFlavor,
    orElse: () => Flavor.development, // fallback
  );
  log("Base Url=>${dotenv.env["BASE_URL"]}");
  Bloc.observer = AppBlocObserver();

  runApp(
    SensitiveContent(
      sensitivity: ContentSensitivity.autoSensitive,
      child: const MyApp(),
    ),
  );
}
