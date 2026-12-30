# Release Guide for Vehicle Repair Service

## Version Scheme

```yaml
# pubspec.yaml
version: 1.0.0+1  # major.minor.patch+buildNumber
```

### Version Components
- **Major**: Incompatible API changes
- **Minor**: New features, backward-compatible
- **Patch**: Bug fixes, backward-compatible
- **Build**: Auto-incremented by CI/CD

## Release Types

### 1. Debug Build
- Used for internal testing, QA, development
- Always works without signing configuration
- Command: `flutter build apk --debug`

### 2. Release Build (Android)
- Production-signed APK/AAB for Google Play Store
- Requires valid production keystore
- Command (with CI secrets): `flutter build apk --release --flavor production`
- Command (local with key.properties): Same command, `key.properties` must exist

### 3. Release Build (iOS)
- Archive for App Store Connect
- Requires Apple Developer credentials
- macOS runner only
- Command: `flutter build ios --release --flavor production`

### 4. macOS Build
- Desktop application package
- Requires macOS runner and Apple signing credentials
- Command: `flutter build macos --release --flavor production`

## Release Checklist

### Pre-Release

- [ ] Update version in `pubspec.yaml` (e.g., `1.0.1` → `1.0.2`)
- [ ] Update Flutter build number if needed
- [ ] Run `flutter test` - all tests must pass
- [ ] Run `flutter analyze` - no errors or warnings
- [ ] Format code: `dart format --output=none --set-exit-if-changed .`
- [ ] Verify `CHANGELOG.md` or release notes are updated
- [ ] Check that all required GitHub secrets are configured

### Android Release

- [ ] Generate/rotate production keystore if needed
- [ ] Configure GitHub Secrets:
  - `ANDROID_KEYSTORE_BASE64`
  - `ANDROID_KEYSTORE_PASSWORD`
  - `ANDROID_KEY_PASSWORD`
  - `ANDROID_KEY_ALIAS`
- [ ] Push trigger: `git push origin main` or create git tag
- [ ] Verify GitHub Actions workflow runs successfully
- [ ] Check Android APK/AAB artifacts in workflow run
- [ ] Test Firebase App Distribution distribution (if configured)
- [ ] Test Google Play Store upload (if configured)

### iOS Release (macOS runner)

- [ ] Configure Apple Developer credentials in GitHub Secrets:
  - `IOS_BUILD_CERTIFICATE_BASE64`
  - `IOS_P12_PASSWORD`
  - `IOS_PROVISION_PROFILE_BASE64`
  - `APPLE_TEAM_ID`
  - `KEYCHAIN_PASSWORD`
  - `APP_STORE_CONNECT_API_KEY_ID`, `ISSUER_ID`, `API_KEY_BASE64` (for TestFlight/App Store)
- [ ] Push trigger or manually trigger workflow
- [ ] Verify iOS artifacts are generated
- [ ] Test Firebase App Distribution distribution (if configured)
- [ ] Test TestFlight or App Store Connect upload (if configured)

### Post-Release

- [ ] Tag the release: `git tag -a v1.0.2 -m "Release version 1.0.2"`
- [ ] Push tag: `git push origin v1.0.2`
- [ ] Verify GitHub Release was created successfully
- [ ] Distribute to testers via Firebase App Distribution
- [ ] Monitor Firebase Crashlytics (if enabled)
- [ ] Update any feature flags or feature toggles
- [ ] Schedule follow-up tasks for post-launch monitoring

## GitHub Release Workflow

When a push occurs to `main` or a tag matching `v*` is pushed:

1. GitHub Actions workflow triggers
2. All phases run: Analyze & Test → Build Android → Build iOS (if macOS) → Build macOS (if macOS) → Create Release
3. If all jobs succeed, a GitHub Release is published
4. Release notes are auto-generated from commits
5. Artifacts (APK, AAB, IPA, DMG) are attached

### Manual Trigger

Use `workflow_dispatch` input:
- `deploy_target`: `none`, `firebase`, `stores`, or `all`
- `android_track`: `internal`, `alpha`, `beta`, `production`

```bash
# Trigger release workflow manually
gh workflow run "Build and Deploy Apps" \
  -f deploy_target=all \
  -f android_track=production
```

## Rollback Procedure

If a release has issues:

1. **Immediate**: Do not publish further releases until issue is resolved
2. **Hotfix**: Create new release version with fix
3. **Rollback**: If on App Store/Play Store, submit hotfix update
4. **Data**: Check if any data migrations or database changes were included

### Git Tag Rollback

```bash
# List recent tags
git tag --sort=-version:refname | head -5

# Go back to previous version
git checkout v1.0.1

# Create new hotfix tag
git checkout -b hotfix/v1.0.2
# ... apply fixes ...
git commit -am "Hotfix for v1.0.2"
git tag -a v1.0.2 -m "Hotfix for v1.0.2"
git push origin v1.0.2
```

## Local Pre-Release Verification

Before pushing to trigger CI:

```bash
# 1. Verify code quality
flutter clean
flutter pub get
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test

# 2. Debug build (always works)
flutter build apk --debug
flutter build ios --debug  # only on macOS

# 3. Release build check (requires key.properties or CI secrets)
# If key.properties exists:
flutter build apk --release --flavor production

# 4. If no signing configured, verify debug build works
# This confirms the app structure is sound
```

## Version Tag Format

```
v1.0.0     # Initial release
v1.1.0     # New features
v1.1.1     # Bug fixes
v2.0.0     # Major version bump
```

Tags are pushed to GitHub and trigger the GitHub Actions workflow automatically.

## Artifact Management

### Expected Artifacts per Platform

| Platform | Debug Artifact | Release Artifact |
|----------|---------------|------------------|
| Android  | `app-debug.apk` | `app-release.apk`, `app-release.aab` |
| iOS      | `Runner.app` (unsigned) | Signed `.ipa` |
| macOS    | `.app` bundle | DMG package |

### Post-Release Verification

- [ ] Download release artifacts from GitHub Actions run
- [ ] Verify APK installs on test device
- [ ] Verify AAB can be uploaded to Play Console (internal testing)
- [ ] Verify IPA installs on test device (if iOS)
- [ ] Verify DMG mounts and app launches (if macOS)
- [ ] Check bundle identifiers match expected values
- [ ] Verify version names/numbers match `pubspec.yaml`

## Emergency Procedures

### Revoked or Compromised Keystore

1. **Immediately**: Revoke the compromised keystore
2. **Generate new keystore** with new alias
3. **Update GitHub Secrets** with new base64-encoded keystore
4. **Push trigger** to regenerate release builds
5. **Inform stakeholders** that a new release is in progress

### Missing Secrets Error

If CI fails with "signing secrets incomplete":

1. **Do not** commit `key.properties` or keystore files
2. Add missing GitHub Secrets
3. Re-trigger the workflow
4. For local testing: ensure `android/key.properties` exists with valid config

## Document History

| Date | Version | Changes |
|------|---------|---------|
| 2026-12-30 | 1.0.0 | Initial documentation |
| - | - | - |