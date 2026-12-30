#!/usr/bin/env bash
# prepare.sh FOLDER  Puts our exercises in a copy of free-exercise-3d, ready to draw them.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
cp "$here"/src/*.js "$1/src/"
cp "$here"/*.py "$1/"
patch --binary -d "$1" -p0 < "$here/changes.patch"
