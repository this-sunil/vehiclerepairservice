import '../entities/assistant_preferences.dart';

/// Local persistence for assistant voice and personality preferences.
abstract class AssistantPreferencesRepository {
  Future<AssistantPreferences> load();

  Future<void> save(AssistantPreferences preferences);
}
