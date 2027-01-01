#!/usr/bin/env bash
# Checks that the APKs are signed with Ritmo's key. With any other one Android refuses to update the app, and
# uninstalling it to get around that would erase the data.
#   bin/check-signature.sh APK...
set -euo pipefail
expected=cb31dd5aea89709accfacc89fc24960991e3f74908fde6d9f960496c34350269
sdk="${ANDROID_HOME:-$HOME/Android/Sdk}"
tool="$(find "$sdk/build-tools" -name apksigner | sort -V | tail -1)"
[[ -n "$tool" ]] || { echo "apksigner not found in $sdk/build-tools" >&2; exit 1; }
[[ $# -gt 0 ]] || { echo 'Usage: bin/check-signature.sh APK...' >&2; exit 1; }
for apk in "$@"; do
  # Up to build-tools 36 the line starts with «Signer #1 certificate»; since 37, with «V2 Signer: certificate».
  found="$("$tool" verify --print-certs "$apk" 2>/dev/null | sed -nE 's/^(Signer #|V[0-9.]+ Signer).*certificate SHA-256 digest: //p' | sort -u)"
  if [[ "$found" != "$expected" ]]; then
    echo "$apk is not signed with Ritmo's key (found: ${found:-none})" >&2
    exit 1
  fi
  echo "$apk: signed with Ritmo's key"
done
