# Phase 1 — On-device AI voice assistant (no custom backend)

Date: 2026-12-21  
Branch: `flutter-350-migration`  
Status: **green, ready for review before Phase 2**

## Scope delivered

- Real Gemini streaming through **Firebase AI Logic** + `genkit_firebase_ai`.
- **Firebase App Check activated before the first model call**.
- No Node.js/Express.js/Python/WebSocket proxy and no custom backend.
- No provider API key in Flutter. `genkit_google_genai` was removed.
- BLoC-only state management; Riverpod was deliberately not added.
- Text-only conversation history in on-device SQLite. No cloud conversation sync, no raw audio storage.
- English / Hindi / Marathi language selection for AI instructions, STT locale, and TTS locale.
- Streaming partial replies, retry, cancel, permissions, and local reset.
- Real GoRouter route, screen, and app-level provider wiring.
- Android/iOS permission declarations.
- Hermetic tests; ordinary tests never call live Gemini.

## Exact paths added or changed

### Assistant feature

- `lib/features/voice_assistant/domain/entities/assistant_role.dart`
- `lib/features/voice_assistant/domain/entities/assistant_language.dart`
- `lib/features/voice_assistant/domain/entities/assistant_message.dart`
- `lib/features/voice_assistant/domain/entities/assistant_status.dart`
- `lib/features/voice_assistant/domain/repositories/assistant_repository.dart`
- `lib/features/voice_assistant/domain/repositories/conversation_repository.dart`
- `lib/features/voice_assistant/domain/repositories/speech_service.dart`
- `lib/features/voice_assistant/domain/usecases/send_assistant_message.dart`
- `lib/features/voice_assistant/domain/usecases/load_conversation.dart`
- `lib/features/voice_assistant/domain/usecases/save_assistant_message.dart`
- `lib/features/voice_assistant/domain/usecases/clear_conversation.dart`
- `lib/features/voice_assistant/data/datasources/assistant_ai_data_source.dart`
- `lib/features/voice_assistant/data/datasources/conversation_local_data_source.dart`
- `lib/features/voice_assistant/data/datasources/speech_data_source.dart`
- `lib/features/voice_assistant/data/models/assistant_message_model.dart`
- `lib/features/voice_assistant/data/repositories/assistant_repository_impl.dart`
- `lib/features/voice_assistant/data/repositories/conversation_repository_impl.dart`
- `lib/features/voice_assistant/data/assistant_dependencies.dart`
- `lib/features/voice_assistant/presentation/state/assistant_event.dart`
- `lib/features/voice_assistant/presentation/state/assistant_state.dart`
- `lib/features/voice_assistant/presentation/state/assistant_bloc.dart`
- `lib/features/voice_assistant/presentation/screens/assistant_screen.dart`
- `lib/features/voice_assistant/presentation/widgets/assistant_orb.dart`
- `lib/features/voice_assistant/presentation/widgets/message_bubble.dart`
- `lib/features/voice_assistant/presentation/widgets/assistant_language_menu.dart`

### App wiring and compatibility paths

- `lib/core/errors/assistant_exception.dart`
- `lib/app/app.dart` — re-exports the real app widget for prompt-compatible imports.
- `lib/app/router.dart` — re-exports the real GoRouter configuration.
- `lib/app/theme/theme.dart` — re-exports the assistant theme.
- `lib/app/theme/assistant_theme.dart`
- `lib/core/routes/app_routes.dart` — registers `/ai-assistant`.
- `lib/features/app/presentation/pages/my_app.dart` — provides `AssistantBloc`.
- `lib/main.dart` — removes the insecure startup Gemini call; activates App Check first.
- `pubspec.yaml`, `pubspec.lock`
- `android/app/src/main/AndroidManifest.xml`
- `ios/Runner/Info.plist`
- `.env` — only `GEMINI_API_KEY` was blanked; all other lines were preserved.

### Tests

- `test/voice_assistant/fakes.dart`
- `test/voice_assistant/assistant_bloc_test.dart`
- `test/voice_assistant/assistant_repository_test.dart`
- `test/voice_assistant/assistant_message_model_test.dart`
- `test/voice_assistant/assistant_screen_test.dart`

## Install and validation commands

```bash
flutter pub get
flutter analyze --no-fatal-infos
flutter test --no-pub
dart format --output=none --set-exit-if-changed \
  lib/app lib/core/errors lib/features/voice_assistant test/voice_assistant \
  lib/main.dart lib/core/routes/app_routes.dart \
  lib/features/app/presentation/pages/my_app.dart
flutter run
```

Latest validation results:

- `flutter pub get`: succeeded. `path` became a direct dependency.
- `flutter analyze --no-fatal-infos`: **1 pre-existing unrelated info** in
  `lib/features/settings/presentation/pages/setting_screen.dart:2:8`
  (`unnecessary_import`). No assistant errors.
- `flutter test --no-pub`: **All tests passed** — 12 passed, 8 live API tests skipped by the
  existing `RUN_LIVE_API_TESTS` gate. A non-fatal Shorebird environment notice appears in the
  widget test and does not fail the suite.
- Targeted `dart format` check: 38 files checked, 0 changes needed.

## Verified dependency versions

Resolved in `pubspec.lock` at handoff:

| Package | Version | Why |
| --- | --- | --- |
| `genkit` | 1.0.3 | Cross-provider Genkit API: `generateStream`, `retry()`, `CancellationController`, `Message`, `FinishReason`. |
| `genkit_firebase_ai` | 1.0.1 | Firebase AI Logic model plugin; replaces the direct API-key Gemini plugin. |
| `firebase_ai` | 5.3.0 | Underlying Firebase AI Logic Dart client. |
| `firebase_app_check` | 0.5.3 | Enforces App Check before AI requests. |
| `firebase_core` | 5.3.0 | Firebase initialization. |
| `flutter_bloc` | 9.1.4 | Required BLoC state machine. |
| `equatable` | 3.0.0 | Value equality for events, states, and messages. |
| `go_router` | 18.2.1 | Existing app routing. |
| `speech_to_text` | 7.5.0 | Microphone recognition with locale IDs. |
| `flutter_tts` | 4.2.5 | Device text-to-speech. |
| `permission_handler` | 13.1.1 | Runtime microphone permission. |
| `sqflite` | 2.4.8 | Local text-only conversation history. |
| `path_provider` | 2.1.7 | Locates the app documents directory for SQLite. |
| `path` | 1.9.1 | Cross-platform SQLite path join. |
| `bloc_test` | 10.0.2 | Hermetic BLoC transition tests. |
| `mocktail` | 1.0.5 | Test doubles where needed. |

Removed: `genkit_google_genai`. It required a Gemini API key path and is not used anywhere.

## Firebase Console setup required before a device run

1. Enable **Firebase AI Logic / Gemini in Vertex AI** for the Firebase project and ensure the
   billing-enabled Google Cloud project has the AI platform API available.
2. Enable **App Check** for the Android and Apple apps.
   - Debug: `AndroidDebugProvider` / `AppleDebugProvider` are used only in `kDebugMode`. Register
     the Android debug signing certificate SHA-256 and the Apple debug token in the Firebase
     console.
   - Release: `AndroidPlayIntegrityProvider` and
     `AppleAppAttestWithDeviceCheckFallbackProvider` are used. The Apple target needs the
     App Attest capability and matching provisioning profile.
3. `lib/main.dart` calls `FirebaseAppCheck.instance.activate(...)` immediately after
   `Firebase.initializeApp(...)` and before `FirebaseSetup.instance.init()` and any AI call.
4. The model ID is read from optional `FIREBASE_AI_MODEL` in `.env`, defaulting to
   `gemini-flash-latest`. This is a non-secret identifier, not a credential.
   Production hardening should move it to Remote Config so models can be changed without an
   app release; that is deliberately deferred from Phase 1.

Security note: `.env` still exists as a tracked project file, but `GEMINI_API_KEY` is now blank.
Do not restore a provider API key into Flutter. No assistant code reads that variable.

## Data and privacy behavior

- SQLite database: `voice_assistant.db` in the app documents directory.
- Table: `assistant_messages` with `id`, `role`, `content`, `language_code`, `created_at`.
- Only text and metadata are stored. Raw audio, recognized-audio files, and generated audio are
  never written to disk.
- “Clear conversation” deletes all local rows and resets the visible transcript.
- There is no server, Firestore, Realtime Database, or cloud transcript persistence.

## Error handling

- `AssistantException` carries safe, displayable messages and stable codes:
  `permission_denied`, `speech_unavailable`, `quota_exhausted`, `unavailable`, `blocked`,
  `generation_failed`, `unexpected_error`.
- Genkit `retry(maxRetries: 2, ...)` handles transient generation failures.
- `CancellationController` cancels an in-flight generation; the BLoC also stops listening/TTS.
- Model errors reported through `FinishReason.failed` / `FinishReason.blocked` are mapped to user
  messages instead of exposing raw provider details.
- TTS failure does not lose the reply: the text remains in the transcript and a non-blocking
  error is shown.
- Tests use fake streams only. The string `Mock-free reply` is a hermetic test fixture, not a
  production fallback.

## Platform notes

### Android

- `android/app/src/main/AndroidManifest.xml` now declares `android.permission.RECORD_AUDIO`
  alongside `INTERNET` and `ACCESS_NETWORK_STATE`.
- Runtime permission is requested through `permission_handler` before `speech_to_text.initialize()`.
- Release App Check uses Play Integrity; register the release signing certificate in Firebase.
- `minSdk` is unchanged (`flutter.minSdkVersion`). Raise it only if a target device/plugin requires
  a higher value after on-device validation.

### iOS

- `ios/Runner/Info.plist` now declares:
  - `NSMicrophoneUsageDescription`
  - `NSSpeechRecognitionUsageDescription`
- Deployment target remains 16.0.
- Release App Check uses App Attest with Device Check fallback; debug builds use the debug
  provider and require a registered debug token.
- Speech recognition and TTS voice quality depend on device locale/voices installed by the user.

### Web/Desktop

- The route compiles, but microphone/TTS behavior on web and desktop is not part of Phase 1
  validation. Mobile is the supported target for this increment.

## Deferred to Phase 2

- Premium voice-first animation polish and richer status feedback.
- Optional on-device wake phrase / hands-free flow.
- Remote Config model selection.
- Live-device Firebase AI smoke test with App Check tokens.
- Any tool calling or app-data grounding (not added in Phase 1).

Stop here for validation feedback before starting Phase 2.
