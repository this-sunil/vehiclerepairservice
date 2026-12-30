# CI/CD Setup for Vehicle Repair Service

## Local Development Builds

### Debug Build
```bash
flutter clean
flutter pub get
flutter build apk --debug
```

or for iOS:
```bash
flutter clean
flutter pub get
flutter build ios --debug
```

### Release Build (local testing without production credentials)
```bash
flutter clean
flutter pub get
flutter build apk --release --flavor production
```

**Note:** Local release builds without proper signing will fallback to debug signing when no keystore is configured.

## GitHub Actions CI/CD

### Required GitHub Secrets

| Secret | Description |
|--------|-------------|
| `ANDROID_KEYSTORE_BASE64` | Base64-encoded release `.jks` keystore file |
| `ANDROID_KEYSTORE_PASSWORD` | Keystore password |
| `ANDROID_KEY_PASSWORD` | Key password |
| `ANDROID_KEY_ALIAS` | Key alias |
| `APP_ENV_FILE` | `.env` file contents for API endpoints |
| `FIREBASE_SERVICE_CREDENTIALS` | Firebase service account JSON |
| `GOOGLE_PLAY_SERVICE_ACCOUNT_JSON` | Google Play Console service account |
| `IOS_BUILD_CERTIFICATE_BASE64` | Apple Distribution `.p12` certificate (macOS runner) |
| `IOS_P12_PASSWORD` | iOS certificate password |
| `IOS_PROVISION_PROFILE_BASE64` | App Store provisioning profile |
| `APPLE_TEAM_ID` | 10-char Apple Developer Team ID |
| `MACOS_BUILD_CERTIFICATE_BASE64` | macOS signing certificate |
| `MACOS_P12_PASSWORD` | macOS certificate password |
| `MACOS_INSTALLER_SIGNING_IDENTITY` | Mac Installer identity |
| `APP_STORE_CONNECT_API_KEY_ID` | App Store Connect API Key ID |
| `APP_STORE_CONNECT_ISSUER_ID` | App Store Connect Issuer ID |
| `APP_STORE_CONNECT_API_KEY_BASE64` | App Store Connect AuthKey |
| `KEYCHAIN_PASSWORD` | Temporary CI keychain password |

### Workflow Phases

#### Phase 1: Analyze & Test
- Checkout repository
- Setup Flutter SDK
- Install dependencies (`flutter pub get`)
- Run `flutter analyze` (static analysis)
- Run `flutter test --coverage` (unit + widget tests)
- Output: build name/number

#### Phase 2: Build Android
- Checkout repository
- Setup Java and Flutter
- Install dependencies
- **Check signing secrets** - if all 4 Android signing secrets are present, enable release signing
- **Configure signing** - decode keystore and generate `android/key.properties` dynamically
- Build release APK and AAB when signing is available
- Build debug APK when signing is unavailable (for CI verification)
- Upload Android artifacts (APK/AAB)
- Deploy to Firebase App Distribution or Google Play when configured

#### Phase 3: Build iOS (macOS runner only)
- Checkout repository
- Setup Flutter SDK
- Install dependencies
- **Check iOS signing secrets** - if all required Apple credentials are present, configure signing
- Build iOS release artifacts (`--no-codesign` in CI, full signing when credentials available)
- Package signed IPA or unsigned app ZIP
- Upload iOS artifacts
- Deploy to Firebase App Distribution or TestFlight/App Store Connect when configured

#### Phase 4: Build macOS (macOS runner only)
- Checkout repository
- Setup Flutter SDK
- Install dependencies
- Check macOS signing secrets
- Build macOS release app
- Sign app bundle with codesign
- Package DMG
- Notarize and staple DMG
- Deploy to App Store Connect when configured

#### Phase 5: Create GitHub Release
- Verify all upstream jobs succeeded
- Download Android artifacts (APK/AAB)
- Download iOS artifacts (ipa or app.zip)
- Download macOS artifacts (dmg)
- Collect release files
- Publish GitHub Release with version tag

## Android Production Signing

### Generating the Keystore

```bash
keytool -genkeypair \
  -alias upload \
  -keyalg RSA \
  -keysize 2048 \
  -validity 9125 \
  -keystore upload-keystore.jks \
  -dname "CN=Vehicle Repair Service, O=Brand, C=US" \
  -storetype JKS
```

### Configuring GitHub Secrets

1. Encode the keystore to base64 (single line, no quotes):
```bash
base64 -i upload-keystore.jks | tr -d '\n' | pbcopy
# Then paste into GitHub: ANDROID_KEYSTORE_BASE64
```

2. Set the other secrets:
- `ANDROID_KEYSTORE_PASSWORD` - password from keystore generation
- `ANDROID_KEY_PASSWORD` - same as keystore password (or different key password)
- `ANDROID_KEY_ALIAS` - `upload`

### `.gitignore` Rules

Ensure these are in `.gitignore`:
```
android/key.properties
android/keystore.properties
*.jks
*.keystore
```

**Already added:** `.env` file is excluded. `key.properties` exclusion added in this update.

### CI Signing Workflow Logic

The GitHub Actions workflow checks for signing secrets at the start:

```bash
if [[ -n "$ANDROID_KEYSTORE_BASE64" && -n "$ANDROID_KEYSTORE_PASSWORD" && -n "$ANDROID_KEY_PASSWORD" && -n "$ANDROID_KEY_ALIAS" ]]; then
  echo "android_signing=true" >> "$GITHUB_OUTPUT"
else
  echo "android_signing=false" >> "$GITHUB_OUTPUT"
  echo "::warning::Android signing secrets are incomplete; Android builds will use the debug key and store/Firebase uploads will be skipped."
fi
```

When `android_signing=true`:
- `android/key.properties` is dynamically generated
- `flutter build apk --release` uses the production keystore
- Artifacts are the release-signed APK and AAB

When `android_signing=false`:
- Release builds fallback to debug signing
- Only debug APK is generated
- Firebase/Play Store uploads are skipped

## Release Tagging Procedure

1. Update `version` in `pubspec.yaml` (e.g., `1.0.1`)
2. Commit and push:
```bash
git commit -am "chore: bump version to 1.0.1"
git push origin main
```
3. GitHub Actions triggers on `push` to `main`
4. A GitHub Release is created automatically (or manually trigger via workflow_dispatch)
5. Version format: `v1.0.1+1` (tag + build number)

## Troubleshooting

### Common Gradle Signing Errors

1. **"Release builds require key.properties with a production keystore"**
   - **Cause:** `key.properties` or `keystore.properties` doesn't exist, and release build type requires signing
   - **Fix:** Ensure `key.properties` exists with valid signing config, OR configure CI secrets

2. **"Keystore file not found for ABI: amd64"**
   - **Cause:** `storeFile` path in `key.properties` is relative or points to non-existent file
   - **Fix:** Use absolute paths, or configure CI to generate `key.properties` dynamically

3. **"Invalid keystore format"**
   - **Cause:** Corrupted base64 decoding or wrong keystore type
   - **Fix:** Ensure `ANDROID_KEYSTORE_BASE64` is base64-encoded `.jks` file, not `.p12` or other format

4. **"Could not find method signingConfigs.release.signer.."**
   - **Cause:** Incompatible Android Gradle Plugin version
   - **Fix:** Ensure AGP version matches Kotlin DSL conventions

5. **Secrets appearing in logs**
   - **Cause:** Base64 decoding or file writing issues in workflow
   - **Fix:** Use the provided `scripts/decode-secret.sh` which validates decoded files

## Version Management

### Flutter Version (`pubspec.yaml`)
```yaml
version: 1.0.0+1  # major.minor.patch+buildNumber
```

### Git Tags
- Create annotated tags for releases:
```bash
git tag -a v1.0.1 -m "Release version 1.0.1"
git push origin v1.0.1
```
- GitHub Actions triggers on tag pushes matching `v*`
- Build number from `github.run_number` or git history

## Local Verification Commands

```bash
# Clean and reinstall dependencies
flutter clean
flutter pub get

# Verify static analysis
dart format --output=none --set-exit-if-changed .
flutter analyze

# Run tests
flutter test

# Debug build (always works)
flutter build apk --debug

# Release build (requires signing)
flutter build apk --release  # works if key.properties exists

# Check signing configuration
cat android/key.properties  # exists if CI configured signing
```