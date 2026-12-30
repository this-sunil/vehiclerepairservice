import 'dart:convert';
import 'dart:developer';

import 'package:flutter/foundation.dart';

/// Emits structured diagnostic events without tokens, prompts, or credentials.
class DiagnosticLogger {
  const DiagnosticLogger._();

  static const _name = 'assistant.diagnostic';

  static void event(
    String event, {
    Map<String, Object?> fields = const <String, Object?>{},
  }) {
    if (!kDebugMode) return;
    log(
      jsonEncode(<String, Object?>{'event': event, ...fields}),
      name: _name,
    );
  }

  static void warning(
    String event, {
    Map<String, Object?> fields = const <String, Object?>{},
  }) {
    log(
      jsonEncode(<String, Object?>{
        'event': event,
        'severity': 'warning',
        ...fields,
      }),
      name: _name,
    );
  }
}
