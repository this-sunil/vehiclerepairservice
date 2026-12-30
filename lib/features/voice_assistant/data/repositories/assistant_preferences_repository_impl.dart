import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/assistant_language.dart';
import '../../domain/entities/assistant_preferences.dart';
import '../../domain/repositories/assistant_preferences_repository.dart';

/// Stores non-sensitive voice preferences on the device.
class AssistantPreferencesRepositoryImpl
    implements AssistantPreferencesRepository {
  AssistantPreferencesRepositoryImpl({SharedPreferences? preferences})
    : _storeCache = preferences;

  SharedPreferences? _storeCache;

  static const _languageKey = 'assistant.language';
  static const _rateKey = 'assistant.speechRate';
  static const _pitchKey = 'assistant.speechPitch';
  static const _personalityKey = 'assistant.personality';

  Future<SharedPreferences> get _store async =>
      _storeCache ??= await SharedPreferences.getInstance();

  @override
  Future<AssistantPreferences> load() async {
    final store = await _store;
    final rate = store.getDouble(_rateKey);
    final pitch = store.getDouble(_pitchKey);
    return AssistantPreferences(
      language: AssistantLanguage.fromCode(store.getString(_languageKey)),
      speechRate: _safeNumber(rate, AssistantPreferences.defaults.speechRate),
      speechPitch: _safeNumber(
        pitch,
        AssistantPreferences.defaults.speechPitch,
      ),
      personality: _personalityFromCode(store.getString(_personalityKey)),
    );
  }

  @override
  Future<void> save(AssistantPreferences preferences) async {
    final store = await _store;
    await Future.wait<void>(<Future<bool>>[
      store.setString(_languageKey, preferences.language.name),
      store.setDouble(_rateKey, preferences.normalizedRate),
      store.setDouble(_pitchKey, preferences.normalizedPitch),
      store.setString(_personalityKey, preferences.personality.name),
    ]);
  }

  double _safeNumber(double? value, double fallback) {
    if (value == null || !value.isFinite || value <= 0) return fallback;
    return value
        .clamp(
          AssistantPreferences.minSpeechRate,
          AssistantPreferences.maxSpeechRate,
        )
        .toDouble();
  }

  AssistantPersonality _personalityFromCode(String? code) {
    return AssistantPersonality.values.firstWhere(
      (value) => value.name == code,
      orElse: () => AssistantPersonality.concise,
    );
  }
}
