#!/usr/bin/env bash
# Bumps the version, commits "chore: Release X.Y.Z" and pushes to main. The Release workflow on GitHub tests it, builds
# the APKs of the phone and the watch and publishes them.
#   bin/release.sh [--minor|--major]
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
[[ -z "$(git status --porcelain)" ]] || { echo 'The working tree has changes. Commit or stash them first.' >&2; exit 1; }
[[ "$(git branch --show-current)" == main ]] || { echo 'Releases come out of main. Merge your branch first.' >&2; exit 1; }
[[ "$(sed -n 's/^version: *//p' pubspec.yaml)" =~ ^([0-9]+)\.([0-9]+)\.([0-9]+)\+([0-9]+)$ ]] || { echo 'pubspec.yaml: version should be X.Y.Z+N' >&2; exit 1; }
major="${BASH_REMATCH[1]}" minor="${BASH_REMATCH[2]}" patch="${BASH_REMATCH[3]}" build="${BASH_REMATCH[4]}"
case "${1:-}" in
  --major) major=$((major + 1)); minor=0; patch=0 ;;
  --minor) minor=$((minor + 1)); patch=0 ;;
  '') patch=$((patch + 1)) ;;
  *) echo 'Usage: bin/release.sh [--minor|--major]' >&2; exit 1 ;;
esac
version="$major.$minor.$patch"
sed -i "s/^version: .*/version: $version+$((build + 1))/" pubspec.yaml
git add pubspec.yaml
git commit -q -m "chore: Release $version"
git push -q origin main
echo "Pushed $version. GitHub is building it: $(git remote get-url origin | sed 's/\.git$//')/actions"
