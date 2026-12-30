#!/usr/bin/env bash
# Gives GitHub Actions the key that signs Ritmo, as encrypted secrets of the repo (once). It is the key this computer
# already uses; the workflow needs it so that its APKs update the installed app. Needs `gh auth login`.
#   bin/ci-key.sh [KEYSTORE] [ALIAS]     # asks for the password; Enter uses the one of Android's development key
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
keystore="${1:-}"
if [[ -z "$keystore" ]]; then
  for place in "${XDG_CONFIG_HOME:-$HOME/.config}/.android/debug.keystore" "$HOME/.android/debug.keystore"; do
    if [[ -f "$place" ]]; then keystore="$place"; break; fi
  done
fi
[[ -f "$keystore" ]] || { echo 'Keystore not found; pass its path.' >&2; exit 1; }
alias="${2:-androiddebugkey}"
read -rsp "Password of $keystore (Enter: android): " password; echo
password="${password:-android}"
expected="$(sed -n 's/^expected=//p' bin/check-signature.sh)"
found="$(KS="$password" keytool -list -v -keystore "$keystore" -alias "$alias" -storepass:env KS 2>/dev/null | sed -n 's/.*SHA256: //p' | tr -d ':' | tr 'A-F' 'a-f' || true)"
if [[ "$found" != "$expected" ]]; then
  echo "That is not the key the installed Ritmo is signed with (found: ${found:-none})." >&2
  exit 1
fi
base64 -w0 "$keystore" | gh secret set ANDROID_KEYSTORE_BASE64
printf '%s' "$password" | gh secret set ANDROID_KEYSTORE_PASSWORD
printf '%s' "$alias" | gh secret set ANDROID_KEY_ALIAS
gh secret list
echo "Keep a copy of $keystore somewhere safe: without it there are no more updates."
