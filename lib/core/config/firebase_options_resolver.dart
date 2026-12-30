import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:vehicle_repair_service/firebase_options.dart';
import 'package:vehicle_repair_service/flavors.dart';

extension FlavorIdentityX on Flavor {
  String get expectedAndroidApplicationId => switch (this) {
    Flavor.development => 'com.brand.vehiclerepairservice.dev',
    Flavor.staging => 'com.brand.vehiclerepairservice.staging',
    Flavor.production => 'com.brand.vehiclerepairservice',
  };

  String get expectedIosBundleId => switch (this) {
    Flavor.development => 'com.brand.vehiclerepairservice.dev',
    Flavor.staging => 'com.brand.vehiclerepairservice.staging',
    Flavor.production => 'com.brand.vehiclerepairservice',
  };
}

/// Resolves flavor-specific Firebase options without embedding secrets.
///
/// Dev/staging values come from `--dart-define` or `.env` keys. The checked-in
/// FlutterFire file only covers production/package-base IDs, so falling back to
/// it for other flavors is reported by [usesFallback].
class FirebaseOptionsResolver {
  const FirebaseOptionsResolver._();

  static FirebaseOptions resolve(Flavor flavor) {
    final base = _baseFor(defaultTargetPlatform);
    if (flavor == Flavor.production) return base;

    final suffix = flavor.name.toUpperCase();
    final apiKey = _value('FIREBASE_API_KEY_$suffix') ?? base.apiKey;
    final projectId = _value('FIREBASE_PROJECT_ID_$suffix') ?? base.projectId;
    final senderId =
        _value('FIREBASE_MESSAGING_SENDER_ID_$suffix') ??
        base.messagingSenderId;
    final appId = _platformAppId(flavor, base);
    final bundleId =
        _value('FIREBASE_IOS_BUNDLE_ID_$suffix') ?? base.iosBundleId;

    return FirebaseOptions(
      apiKey: apiKey,
      appId: appId,
      messagingSenderId: senderId,
      projectId: projectId,
      authDomain: base.authDomain,
      databaseURL: base.databaseURL,
      storageBucket: base.storageBucket,
      iosClientId: base.iosClientId,
      iosBundleId: defaultTargetPlatform == TargetPlatform.iOS
          ? bundleId
          : base.iosBundleId,
      androidClientId: base.androidClientId,
    );
  }

  static bool usesFallback(Flavor flavor) {
    if (flavor == Flavor.production) return false;
    final suffix = flavor.name.toUpperCase();
    return _value('FIREBASE_APP_ID_ANDROID_$suffix') == null &&
        _value('FIREBASE_APP_ID_IOS_$suffix') == null;
  }

  /// Returns an actionable configuration error for non-production flavors.
  ///
  /// The checked-in FlutterFire config only registers the base application and
  /// bundle IDs. Sending an App Check token minted for those IDs from a
  /// `.dev`/`.staging` binary is a real cause of `PERMISSION_DENIED`, so the
  /// app must fail closed until a matching Firebase app ID is configured.
  static String? configurationIssue(Flavor flavor) {
    if (flavor == Flavor.production) return null;

    if (defaultTargetPlatform == TargetPlatform.android) {
      final value = _value(
        'FIREBASE_APP_ID_ANDROID_${flavor.name.toUpperCase()}',
      );
      if (value == null || value.isEmpty) {
        return 'Register ${flavor.expectedAndroidApplicationId} in Firebase, '
            'then set FIREBASE_APP_ID_ANDROID_${flavor.name.toUpperCase()} '
            'in .env or --dart-define.';
      }
    } else if (defaultTargetPlatform == TargetPlatform.iOS) {
      final value = _value('FIREBASE_APP_ID_IOS_${flavor.name.toUpperCase()}');
      if (value == null || value.isEmpty) {
        return 'Register ${flavor.expectedIosBundleId} in Firebase, then set '
            'FIREBASE_APP_ID_IOS_${flavor.name.toUpperCase()} in .env or '
            '--dart-define.';
      }
    }
    return null;
  }

  static Map<String, Object?> diagnosticFields(Flavor flavor) {
    return <String, Object?>{
      'flavor': flavor.name,
      'expected_android_application_id': flavor.expectedAndroidApplicationId,
      'expected_ios_bundle_id': flavor.expectedIosBundleId,
      'uses_base_firebase_config': usesFallback(flavor),
      'configuration_issue': configurationIssue(flavor),
    };
  }

  static FirebaseOptions _baseFor(TargetPlatform platform) {
    return switch (platform) {
      TargetPlatform.android => DefaultFirebaseOptions.android,
      TargetPlatform.iOS => DefaultFirebaseOptions.ios,
      TargetPlatform.macOS => DefaultFirebaseOptions.macos,
      TargetPlatform.windows => DefaultFirebaseOptions.windows,
      _ => DefaultFirebaseOptions.web,
    };
  }

  static String _platformAppId(Flavor flavor, FirebaseOptions base) {
    final suffix = flavor.name.toUpperCase();
    if (defaultTargetPlatform == TargetPlatform.android) {
      return _value('FIREBASE_APP_ID_ANDROID_$suffix') ?? base.appId;
    }
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      return _value('FIREBASE_APP_ID_IOS_$suffix') ?? base.appId;
    }
    return base.appId;
  }

  static String? _value(String key) {
    final fromEnvironment = String.fromEnvironment(key);
    if (fromEnvironment.isNotEmpty) return fromEnvironment;
    try {
      final fromDotEnv = dotenv.env[key];
      if (fromDotEnv != null && fromDotEnv.isNotEmpty) return fromDotEnv;
    } catch (_) {
      // dotenv may not be loaded in unit tests.
    }
    return null;
  }
}
