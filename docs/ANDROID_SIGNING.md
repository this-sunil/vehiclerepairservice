# Android Signing Configuration

## Keystore Files

### `android/key.properties` (Gitignored)
Dynamically generated during CI/CD from GitHub Secrets. Contains:
```
storePassword=<keystore_password>
keyPassword=<key_alias_password>
keyAlias=<key_alias>
storeFile=upload-keystore.jks
```

**Never commit this file to Git.** It is generated during the release workflow.

### `android/upload-keystore.jks` (Gitignored)
Production release keystore file. Contains the actual cryptographic keys.

**Never commit this file to Git.** Path is referenced in `key.properties`.

### `android/keystore.properties` (Legacy, Gitignored)
Fallback configuration file. The current `build.gradle.kts` prefers `key.properties`.

## Generating a Production Keystore

```bash
# Generate the keystore
keytool -genkeypair \
  -alias upload \
  -keyalg RSA \
  -keysize 2048 \
  -validity 9125 \
  -keystore upload-keystore.jks \
  -dname "CN=Vehicle Repair Service, O=Brand" \
  -storetype JKS

# Set secure passwords (generate random strong passwords)
# Example: openssl rand -base64 16

# Export base64 for GitHub Actions (single line, no quotes or newlines)
base64 -i upload-keystore.jks | tr -d '\n' > /tmp/keystore_b64.txt
cat /tmp/keystore_b64.txt
```

## GitHub Secrets Configuration

| Secret | Value |
|--------|-------|
| `ANDROID_KEYSTORE_BASE64` | Base64-encoded `.jks` file content, single line |
| `ANDROID_KEYSTORE_PASSWORD` | Keystore password (e.g., `Sunil@870$`) |
| `ANDROID_KEY_PASSWORD` | Key password (usually same as keystore password) |
| `ANDROID_KEY_ALIAS` | `upload` |

## CI/CD Signing Workflow

The GitHub Actions workflow (`ci.yml`) implements:

1. **Secret validation** at job start:
```bash
if [[ -n "$ANDROID_KEYSTORE_BASE64" && -n "$ANDROID_KEYSTORE_PASSWORD" && -n "$ANDROID_KEY_PASSWORD" && -n "$ANDROID_KEY_ALIAS" ]]; then
  echo "android_signing=true"
else
  echo "android_signing=false"
  echo "::warning::Android signing secrets are incomplete"
fi
```

2. **Dynamic key.properties generation** (only when secrets are complete):
- Decodes base64 keystore to temporary file
- Validates it's a valid JKS/PKCS#12 file
- Generates `android/key.properties` with credentials
- Places `upload-keystore.jks` in `android/`

3. **Build logic**:
- When `android_signing=true`: `flutter build apk --release --flavor production`
- When `android_signing=false`: fallback to debug signing

## Security Best Practices

### Keystore Protection

1. **Rotate passwords annually** or after any suspected compromise
2. **Never store passwords** in code, comments, or README files
3. **Use different passwords** for keystore vs. key alias (can be same, but best practice is different)
4. **Set validity** to reasonable period (9125 days ≈ 25 years is standard for Flutter)
5. **Keep backup** of the `.jks` file in a secure location (not in the repository)

### Git Protection

1. `android/key.properties` is gitignored (already configured)
2. `android/upload-keystore.jks` is gitignored (already configured)
3. Regularly audit `.gitignore` to ensure no secret files are tracked
4. Use `git filter-branch` or BFG Repo-Cleaner if secrets were accidentally committed

### CI/CD Security

1. Rotate secrets if they may have been exposed
2. Use environment-level secrets (not repository-level) when possible
3. Limit workflow permissions to minimum required
4. Validate secrets before attempting builds
5. Clean up temporary files after build completion

## Troubleshooting

### Common Issues

| Problem | Cause | Fix |
|---------|-------|-----|
| `ANDROID_KEYSTORE_BASE64` invalid | Truncated base64, newlines, or quotes | Remove all whitespace/newlines, ensure single line |
| `storeFile not found` | Relative path in key.properties | Use absolute path or ensure file is in `android/` directory |
| `Alias not found` | Wrong `keyAlias` value | Verify `ANDROID_KEY_ALIAS` matches keystore alias |
| Release build uses debug key | `key.properties` missing or invalid | Ensure all 4 secrets are configured in GitHub |
| "Debug signing is not permitted" | Release build without proper signing config | Configure release signing via CI secrets or `key.properties` |

### Validating Keystore Before CI

```bash
# Verify the base64 decodes correctly
base64 -d <<< "$ANDROID_KEYSTORE_BASE64" > /tmp/test-keystore.jks

# Verify it's a valid JKS
keytool -list -keystore /tmp/test-keystore.jks

# Check alias exists
keytool -list -keystore /tmp/test-keystore.jks -alias upload
```