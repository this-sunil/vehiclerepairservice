#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

if ! command -v gh >/dev/null 2>&1; then
  echo "Error: GitHub CLI (gh) is not installed. Run: brew install gh" >&2
  exit 1
fi

if ! gh auth status >/dev/null 2>&1; then
  echo "GitHub CLI is not authenticated. Launching browser login..."
  gh auth login -h github.com -p https -w
fi

REPO="${1:-}"
if [[ -z "$REPO" ]]; then
  REMOTE_URL="$(git remote get-url origin 2>/dev/null || true)"
  REPO="$(printf '%s' "$REMOTE_URL" | sed -E 's#(git@github\.com:|https://github\.com/)##; s#\.git$##')"
fi

if [[ -z "$REPO" ]]; then
  read -rp "Enter GitHub repository (owner/name): " REPO
fi

echo "Target GitHub repository: $REPO"
echo "Press Enter at any prompt to skip that secret."
echo

set_repository_variable() {
  local name="$1"
  local value="$2"
  gh variable set "$name" --body "$value" -R "$REPO"
  echo "  ✔ Set variable $name"
}

echo "Configuring GitHub Actions build variables..."
set_repository_variable "FLUTTER_VERSION" "3.50.2"
set_repository_variable "FLUTTER_CHANNEL" "stable"
set_repository_variable "JAVA_VERSION" "17"
set_repository_variable "ANDROID_PACKAGE_NAME" "com.brand.vehiclerepairservice"
set_repository_variable "IOS_BUNDLE_ID" "com.brand.vehiclerepairservice"
set_repository_variable "MACOS_APP_NAME" "vehicle_repair_service"
echo

expand_path() {
  local p="$1"
  p="${p/#\~/$HOME}"
  printf '%s' "$p"
}

encode_file_base64() {
  local file_path encoded
  file_path="$(expand_path "$1")"
  if [[ ! -f "$file_path" ]]; then
    echo "File not found: $file_path" >&2
    return 1
  fi
  # Produce a single line without the wrapping some `base64` builds add, then
  # make sure the result is actually decodable instead of uploading garbage.
  encoded="$(base64 < "$file_path" | tr -d '\r\n')"
  if [[ ! "$encoded" =~ ^[A-Za-z0-9+/]+={0,2}$ ]]; then
    echo "Failed to base64-encode $file_path" >&2
    return 1
  fi
  printf '%s' "$encoded"
}

is_expected_file() {
  local file_path kind head_hex
  file_path="$(expand_path "$1")"
  kind="${2:-any}"
  head_hex="$(head -c 4 "$file_path" | od -An -tx1 | tr -d ' \n')"
  case "$kind" in
    any) return 0 ;;
    keystore|pkcs12)
      case "$head_hex" in
        feedfeed|cececece|3081*|3082*) return 0 ;;
      esac ;;
    p8)
      [[ "$(head -c 5 "$file_path")" == "-----" ]] && return 0 ;;
    provisioning)
      case "$head_hex" in
        3081*|3082*) return 0 ;;
      esac ;;
  esac
  echo "  ✘ $file_path does not look like a $kind file (leading bytes: $head_hex)" >&2
  return 1
}

set_secret_value() {
  local name="$1"
  local value="$2"
  printf '%s' "$value" | gh secret set "$name" -R "$REPO"
  echo "  ✔ Set $name"
}

set_secret_from_file() {
  local name="$1"
  local file_path
  file_path="$(expand_path "$2")"
  if [[ ! -f "$file_path" ]]; then
    echo "  ✘ Skipped $name (file not found: $file_path)" >&2
    return 1
  fi
  gh secret set "$name" -R "$REPO" < "$file_path"
  echo "  ✔ Set $name"
}

set_secret_base64_file() {
  local name="$1"
  local file_path="$2"
  local kind="${3:-any}"
  local encoded
  if [[ ! -f "$(expand_path "$file_path")" ]]; then
    echo "  ✘ Skipped $name (file not found: $(expand_path "$file_path"))" >&2
    return 1
  fi
  if ! is_expected_file "$file_path" "$kind"; then
    echo "  ✘ Skipped $name" >&2
    return 1
  fi
  if encoded="$(encode_file_base64 "$file_path")"; then
    set_secret_value "$name" "$encoded"
  else
    echo "  ✘ Skipped $name" >&2
    return 1
  fi
}

prompt_text_secret() {
  local name="$1"
  local prompt="$2"
  local default_val="${3:-}"
  local val
  if [[ -n "$default_val" ]]; then
    read -rp "$prompt [$default_val]: " val
    val="${val:-$default_val}"
  else
    read -rp "$prompt: " val
  fi
  if [[ -n "$val" ]]; then
    set_secret_value "$name" "$val"
  fi
}

# App API configuration is a secret file, not a plain Actions variable.
read -rp "Configure app runtime .env secret? [Y/n]: " ans
if [[ "${ans:-Y}" =~ ^[Yy]$ ]]; then
  default_env=""
  if [[ -f ".env" ]]; then
    default_env=".env"
  fi
  if [[ -n "$default_env" ]]; then
    read -rp "Path to private .env file [$default_env]: " env_path
    env_path="${env_path:-$default_env}"
  else
    read -rp "Path to private .env file: " env_path
  fi
  if [[ -n "$env_path" ]]; then
    set_secret_from_file "APP_ENV_FILE" "$env_path"
  else
    echo "  ✘ Skipped APP_ENV_FILE (no path supplied)"
  fi
  echo
fi

# 1. Android Keystore & Google Play
read -rp "Configure Android signing secrets? [Y/n]: " ans
if [[ "${ans:-Y}" =~ ^[Yy]$ ]]; then
  default_jks=""
  if [[ -f "upload-keystore.jks" ]]; then
    default_jks="upload-keystore.jks"
  elif [[ -f "android/app/upload-keystore.jks" ]]; then
    default_jks="android/app/upload-keystore.jks"
  fi

  if [[ -n "$default_jks" ]]; then
    read -rp "Path to Android .jks keystore [$default_jks]: " jks_path
    jks_path="${jks_path:-$default_jks}"
  else
    read -rp "Path to Android .jks keystore: " jks_path
  fi

  ks_pass=""
  key_pass=""
  key_alias=""
  local_store_pass=""
  local_key_pass=""
  local_key_alias=""

  if [[ -f "android/key.properties" ]]; then
    local_store_pass="$(sed -n 's/^storePassword=//p' android/key.properties | head -n 1)"
    local_key_pass="$(sed -n 's/^keyPassword=//p' android/key.properties | head -n 1)"
    local_key_alias="$(sed -n 's/^keyAlias=//p' android/key.properties | head -n 1)"
  fi

  if [[ -n "$jks_path" ]]; then
    set_secret_base64_file "ANDROID_KEYSTORE_BASE64" "$jks_path" keystore

    if [[ -n "$local_store_pass" ]]; then
      read -rsp "ANDROID_KEYSTORE_PASSWORD (Enter to use android/key.properties): " ks_pass
      ks_pass="${ks_pass:-$local_store_pass}"
    else
      read -rsp "ANDROID_KEYSTORE_PASSWORD: " ks_pass
    fi
    echo
    if [[ -n "$ks_pass" ]]; then
      set_secret_value "ANDROID_KEYSTORE_PASSWORD" "$ks_pass"
    fi

    if [[ -n "$local_key_pass" ]]; then
      read -rsp "ANDROID_KEY_PASSWORD (Enter to use android/key.properties): " key_pass
      key_pass="${key_pass:-$local_key_pass}"
    else
      read -rsp "ANDROID_KEY_PASSWORD (Enter to reuse keystore password): " key_pass
      key_pass="${key_pass:-$ks_pass}"
    fi
    echo
    if [[ -n "$key_pass" ]]; then
      set_secret_value "ANDROID_KEY_PASSWORD" "$key_pass"
    fi

    default_alias="${local_key_alias:-upload}"
    read -rp "ANDROID_KEY_ALIAS [$default_alias]: " key_alias
    key_alias="${key_alias:-$default_alias}"
    set_secret_value "ANDROID_KEY_ALIAS" "$key_alias"

    if [[ -n "$ks_pass" && -n "$key_pass" ]]; then
      read -rp "Also write local android/key.properties (gitignored)? [Y/n]: " write_props
      if [[ "${write_props:-Y}" =~ ^[Yy]$ ]]; then
        abs_jks="$(cd "$(dirname "$(expand_path "$jks_path")")" && pwd)/$(basename "$(expand_path "$jks_path")")"
        {
          printf 'storePassword=%s\n' "$ks_pass"
          printf 'keyPassword=%s\n' "$key_pass"
          printf 'keyAlias=%s\n' "$key_alias"
          printf 'storeFile=%s\n' "$abs_jks"
        } > android/key.properties
        echo "  ✔ Wrote android/key.properties"
      fi
    fi
  fi

  read -rp "Path to Google Play service account JSON (optional): " play_json
  if [[ -n "$play_json" ]]; then
    set_secret_from_file "GOOGLE_PLAY_SERVICE_ACCOUNT_JSON" "$play_json"
  fi
  echo
fi

# 2. Firebase App Distribution
read -rp "Configure Firebase App Distribution secrets? [y/N]: " ans
if [[ "${ans:-N}" =~ ^[Yy]$ ]]; then
  prompt_text_secret "FIREBASE_ANDROID_APP_ID" "FIREBASE_ANDROID_APP_ID"
  prompt_text_secret "FIREBASE_IOS_APP_ID" "FIREBASE_IOS_APP_ID"
  read -rp "Path to Firebase service account JSON: " fb_json
  if [[ -n "$fb_json" ]]; then
    set_secret_from_file "FIREBASE_SERVICE_CREDENTIALS" "$fb_json"
  fi
  prompt_text_secret "FIREBASE_TESTER_GROUPS" "FIREBASE_TESTER_GROUPS" "testers"
  echo
fi

# 3. iOS Signing
read -rp "Configure iOS signing secrets? [y/N]: " ans
if [[ "${ans:-N}" =~ ^[Yy]$ ]]; then
  read -rp "Path to iOS distribution .p12 certificate: " ios_p12
  if [[ -n "$ios_p12" ]]; then
    set_secret_base64_file "IOS_BUILD_CERTIFICATE_BASE64" "$ios_p12" pkcs12
    read -rsp "IOS_P12_PASSWORD: " ios_p12_pass
    echo
    if [[ -n "$ios_p12_pass" ]]; then
      set_secret_value "IOS_P12_PASSWORD" "$ios_p12_pass"
    fi
  fi

  read -rp "Path to iOS App Store .mobileprovision: " ios_profile
  if [[ -n "$ios_profile" ]]; then
    set_secret_base64_file "IOS_PROVISION_PROFILE_BASE64" "$ios_profile" provisioning
  fi

  read -rp "Path to iOS Ad-Hoc .mobileprovision (optional, for Firebase): " ios_adhoc
  if [[ -n "$ios_adhoc" ]]; then
    set_secret_base64_file "IOS_ADHOC_PROVISION_PROFILE_BASE64" "$ios_adhoc" provisioning
  fi

  prompt_text_secret "APPLE_TEAM_ID" "APPLE_TEAM_ID (10-char Team ID)"
  read -rsp "KEYCHAIN_PASSWORD (optional, Enter for workflow default): " kc_pass
  echo
  if [[ -n "$kc_pass" ]]; then
    set_secret_value "KEYCHAIN_PASSWORD" "$kc_pass"
  fi
  echo
fi

# 4. macOS Signing
read -rp "Configure macOS signing secrets? [y/N]: " ans
if [[ "${ans:-N}" =~ ^[Yy]$ ]]; then
  read -rp "Path to macOS .p12 certificate: " mac_p12
  if [[ -n "$mac_p12" ]]; then
    set_secret_base64_file "MACOS_BUILD_CERTIFICATE_BASE64" "$mac_p12" pkcs12
    read -rsp "MACOS_P12_PASSWORD: " mac_p12_pass
    echo
    if [[ -n "$mac_p12_pass" ]]; then
      set_secret_value "MACOS_P12_PASSWORD" "$mac_p12_pass"
    fi
  fi

  prompt_text_secret "MACOS_SIGNING_IDENTITY" "MACOS_SIGNING_IDENTITY (e.g. Developer ID Application: ...)"
  read -rp "Path to macOS Installer .p12 (optional, Mac App Store only): " mac_inst_p12
  if [[ -n "$mac_inst_p12" ]]; then
    set_secret_base64_file "MACOS_INSTALLER_CERTIFICATE_BASE64" "$mac_inst_p12" pkcs12
  fi
  prompt_text_secret "MACOS_INSTALLER_SIGNING_IDENTITY" "MACOS_INSTALLER_SIGNING_IDENTITY (optional)"
  echo
fi

# 5. App Store Connect API
read -rp "Configure App Store Connect API secrets (iOS TestFlight / macOS Notarization)? [y/N]: " ans
if [[ "${ans:-N}" =~ ^[Yy]$ ]]; then
  prompt_text_secret "APP_STORE_CONNECT_API_KEY_ID" "APP_STORE_CONNECT_API_KEY_ID"
  prompt_text_secret "APP_STORE_CONNECT_ISSUER_ID" "APP_STORE_CONNECT_ISSUER_ID"
  read -rp "Path to AuthKey_<ID>.p8 file: " asc_p8
  if [[ -n "$asc_p8" ]]; then
    set_secret_base64_file "APP_STORE_CONNECT_API_KEY_BASE64" "$asc_p8" p8
  fi
  echo
fi

echo "Current GitHub Actions secrets on $REPO:"
gh secret list -R "$REPO"
