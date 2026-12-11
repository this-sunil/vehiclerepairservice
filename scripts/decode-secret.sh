#!/usr/bin/env bash
#
# Decode a base64-encoded GitHub Actions secret into a file.
#
# Usage:
#   scripts/decode-secret.sh <ENV_VAR_NAME> <OUTPUT_PATH> [kind]
#
#   kind: any | keystore | pkcs12 | p8 | provisioning   (default: any)
#
# The value is read from the environment (never from argv) so it does not show
# up in process listings. Before decoding, the value is normalized: whitespace
# and line wrapping are removed, surrounding quotes and `data:...;base64,`
# prefixes are stripped, base64url characters are mapped to standard base64,
# and missing `=` padding is restored. The decoded bytes are then validated
# against the expected file type. The output file is only created once every
# check passes, so a partial/corrupt decode never reaches the build.
set -euo pipefail

usage() {
  echo "usage: $0 <ENV_VAR_NAME> <OUTPUT_PATH> [any|keystore|pkcs12|p8|provisioning]" >&2
  exit 2
}

[[ $# -ge 2 && $# -le 3 ]] || usage

name="$1"
out="$2"
kind="${3:-any}"

fail() {
  echo "::error title=Invalid secret ${name}::$*" >&2
  exit 1
}

value="${!name:-}"
if [[ -z "$value" ]]; then
  fail "Secret ${name} is empty or not set. Run scripts/setup-github-secrets.sh to configure it."
fi

# Strip a UTF-8 byte-order mark that can be introduced when base64 is copied
# from a UTF-8 text editor. It is not part of the encoded payload.
value="$(printf '%s' "$value" | LC_ALL=C tr -d '\357\273\277')"

# 1. Strip common transport artifacts: data URI prefix and wrapping quotes.
value="${value#data:*;base64,}"
value="${value#\"}"; value="${value%\"}"
value="${value#\'}"; value="${value%\'}"

# 2. Remove every whitespace character (line wrapping, CRLF, stray spaces).
compact="$(printf '%s' "$value" | LC_ALL=C tr -d '[:space:]')"

# 3. Accept base64url output (`-`/`_` instead of `+`/`/`).
compact="$(printf '%s' "$compact" | LC_ALL=C tr '_-' '/+')"

# 4. Validate the alphabet first so the error names the actual problem.
if [[ ! "$compact" =~ ^[A-Za-z0-9+/]+={0,2}$ ]]; then
  bad="$(printf '%s' "$compact" | LC_ALL=C tr -d 'A-Za-z0-9+/=' | cut -c1)"
  if [[ "$bad" == "=" ]]; then
    reason="padding '=' appears in the middle of the value"
  elif [[ -n "$bad" ]]; then
    reason="unexpected character '$(printf '%s' "$bad" | cat -v)'"
  else
    reason="the value has an invalid length"
  fi
  fail "Secret ${name} is not valid base64 (${reason}). Re-create it with scripts/setup-github-secrets.sh, or paste single-line base64 output with no quotes or blank lines."
fi

# 5. Restore `=` padding to a multiple of 4.
case $(( ${#compact} % 4 )) in
  0) ;;
  2) compact+="==" ;;
  3) compact+="=" ;;
  1) fail "Secret ${name} is not valid base64 (length ${#compact} is 1 more than a multiple of 4, so the value looks truncated)." ;;
esac

# 6. Decode into a temp file and only move it into place after validation.
out_dir="$(dirname "$out")"
[[ -d "$out_dir" ]] || mkdir -p "$out_dir"

tmp="$(mktemp "${TMPDIR:-/tmp}/decode-secret.XXXXXX")"
trap 'rm -f "$tmp"' EXIT

if ! printf '%s' "$compact" | base64 --decode > "$tmp" 2>/dev/null; then
  # BSD/macOS base64 historically only supports -D.
  if ! printf '%s' "$compact" | base64 -D > "$tmp" 2>/dev/null; then
    fail "Secret ${name} could not be decoded as base64. Re-create it with scripts/setup-github-secrets.sh."
  fi
fi

[[ -s "$tmp" ]] || fail "Secret ${name} decoded to an empty file."

head_hex="$(head -c 4 "$tmp" | od -An -tx1 | tr -d ' \n')"

case "$kind" in
  any) ;;
  keystore|pkcs12)
    case "$head_hex" in
      feedfeed|cececece|3081*|3082*) ;;  # JKS / JCEKS / PKCS#12
      *)
        fail "Secret ${name} does not decode to a JKS/PKCS#12 keystore (leading bytes '${head_hex}'). Make sure you base64-encode the .jks/.p12 file itself, not its path or a different file."
        ;;
    esac
    ;;
  p8)
    if [[ "$(head -c 5 "$tmp")" != "-----" ]]; then
      fail "Secret ${name} does not decode to a .p8 private key (expected a '-----BEGIN PRIVATE KEY-----' header)."
    fi
    ;;
  provisioning)
    case "$head_hex" in
      3081*|3082*) ;;  # DER-encoded CMS/PKCS#7 profile
      *) fail "Secret ${name} does not decode to a .mobileprovision profile (leading bytes '${head_hex}')." ;;
    esac
    ;;
  *) usage ;;
esac

mv -f "$tmp" "$out"
trap - EXIT
