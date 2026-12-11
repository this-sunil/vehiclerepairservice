# Repository Guidelines

## Project Structure & Modules

This repository is a Flutter application. App code lives in `lib/`: `core/` contains shared
services, routes, models, and BLoCs; `data/` contains entities; `domain/Repository/` defines
repository operations; and `layer/` contains screens, pages, widgets, and feature UI. Tests are in
`test/`, with shared test helpers in `test/helpers/`. Images and theme JSON files are under
`assets/`. Platform-specific runners and configuration are in `android/`, `ios/`, `web/`, `linux/`,
`macos/`, and `windows/`.

## Build, Test, and Development

- `flutter pub get` resolves Dart and Flutter dependencies.
- `flutter run` launches the app on a connected device or selected simulator.
- `flutter analyze` runs the configured Flutter lints and static checks.
- `flutter test` runs the default test suite; `flutter test test/auth_repository_test.dart` runs one
  test file.
- `dart format lib test` formats application code and tests.

Repository API smoke tests are disabled by default. To run them against a configured backend,
provide the required private `.env` values and use
`flutter test --dart-define=RUN_LIVE_API_TESTS=true`.

## Coding Style & Naming

Use Dart formatting (two-space indentation) and follow `flutter_lints` from `analysis_options.yaml`.
Keep existing PascalCase Dart filenames (for example, `AuthRepository.dart`) and class names; use
descriptive lowerCamelCase for methods, variables, and fields. Keep UI in `layer/`, state handling
in `core/Bloc/`, and API/data operations in repositories and entities rather than mixing these
responsibilities in widgets.

## Testing Guidelines

Tests use `flutter_test` and are named `*_test.dart`, generally grouped by repository or widget. Add
or update tests alongside behavior changes. Keep ordinary tests independent of a live backend; use
the explicit live API gate only for backend smoke checks. There is no stated coverage threshold.

## Commits and Pull Requests

Recent history has short subjects, but no consistent formal commit convention. Use a concise
imperative subject that names the change, such as `Fix booking slot validation`. Pull requests
should explain the user-visible or architectural change, list relevant checks run, link related
issues when available, and include screenshots for UI changes.

## Security and Configuration

Do not commit `.env` values, API credentials, signing keys, or private service configuration. Keep
secrets in local or managed CI configuration; review `SECURITY.md` before reporting security issues.
