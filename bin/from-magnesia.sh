#!/usr/bin/env bash
# Brings the screens and the logic that Ritmo shares with Magnesia's app. What is only Ritmo's stays:
#   lib/local/                   color, reminders, backup and the import from 0.8
#   lib/core/{config,local}.dart its name and color, and the door to lib/local
#   lib/core/clips.dart           the animations of assets/clips
#   lib/ui/brand/logo.dart       its logo
#   lib/features/coach/          empty: here nobody coaches anybody
# The watch comes from magnesia-watch the same way.
#   bin/from-magnesia.sh [FOLDER_WITH_THE_MAGNESIA_REPOS]
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
from="${1:-../gym-fitness}"
app="$from/magnesia-app"

# Without --delete a file that Magnesia renamed would stay here with its old name.
for part in app core data devices domain features ui; do
  mkdir -p "lib/$part"
  rsync -a --delete --exclude /config.dart --exclude /clips.dart --exclude /local.dart --exclude /brand/logo.dart --exclude /coach/ \
    "$app/lib/$part/" "lib/$part/"
done
cp "$app/lib/main.dart" lib/
# Without the drawings, because here the exercises have the animations of assets/clips, nor the catalog, which is
# Ritmo's own: short names, nothing twice and more exercises.
rsync -a --exclude /drawings/ --exclude /data/catalog.json "$app/assets/" assets/
# store_test is about syncing with a server, which Ritmo does not do.
for t in support training_test devices_test rules_test leaving_test screens_test; do
  sed 's/package:magnesia\//package:fitness_local_first\//' "$app/test/$t.dart" > "test/$t.dart"
done

# kotlin FROM TO OLD_PACKAGE NEW_PACKAGE: copies a tree of Kotlin files under another package.
kotlin() {
  mkdir -p "$2"
  rsync -a --delete "$1/" "$2/"
  find "$2" -name '*.kt' -exec sed -i "s/${3//./\\.}/$4/g; s/\"Magnesia\"/\"Ritmo\"/g; s/0x1F5FBF/0x7446C7/g" {} +
}
watch=android/wear/src
kotlin "$from/magnesia-watch/app/src/main/kotlin/mx/magnesia/watch" $watch/main/kotlin/dev/localfirst/ritmo/wear mx.magnesia.watch dev.localfirst.ritmo.wear
kotlin "$from/magnesia-watch/app/src/test/kotlin/mx/magnesia/watch" $watch/test/kotlin/dev/localfirst/ritmo/wear mx.magnesia.watch dev.localfirst.ritmo.wear

native=android/app/src/main/kotlin/dev/localfirst/fitness_local_first
for f in WatchLink HealthLink PrivacyActivity; do
  sed 's/^package mx\.magnesia\.app/package dev.localfirst.fitness_local_first/' "$app/android/app/src/main/kotlin/mx/magnesia/app/$f.kt" > "$native/$f.kt"
done
echo "Listo. Revisa los cambios con git diff y corre bin/check.sh"
