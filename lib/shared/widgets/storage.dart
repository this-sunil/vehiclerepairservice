import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class Storage {
  Storage._();
  static Storage get instance => Storage._();

  final FlutterSecureStorage secureStorage = const FlutterSecureStorage();

  /// Notifies listeners when the app language code changes (e.g. "en", "hi").
  final ValueNotifier<String?> languageNotifier = ValueNotifier<String?>(null);

  Future<void> setToken(String value) async {
    await secureStorage.write(key: 'token', value: value);
  }

  Future<String?> getToken() async {
    return secureStorage.read(key: 'token');
  }

  Future<void> setUId(String value) async {
    await secureStorage.write(key: 'key', value: value);
  }

  Future<String?> getUID() async {
    return secureStorage.read(key: 'key');
  }

  Future<void> setLanguage(String value) async {
    await secureStorage.write(key: 'language', value: value);
    languageNotifier.value = value;
  }

  Future<String?> getLanguage() async {
    final value = await secureStorage.read(key: 'language');
    languageNotifier.value = value;
    return value;
  }

  Future<void> resetToken() async {
    await secureStorage.deleteAll();
    languageNotifier.value = null;
  }
}
