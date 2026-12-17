#!/bin/bash
# Updates the local quran_library fork and rebases our build delta.
#
# Branch model (see ../quran_library/BUILD_BRANCH.md):
#   upstream/main (alheekmahlib) <- origin/main (thesmarter fork)
#     <- fix/audio-playback                  (upstreamable fixes)
#     <- build/no-bundled-qcf4-fonts         (build-only: no bundled fonts)
#
# This script:
#   1. fetches upstream + origin
#   2. rebases fix/audio-playback onto upstream/main and tests it
#   3. rebases build/no-bundled-qcf4-fonts onto fix/audio-playback and tests it
#   4. refreshes this app's dependencies (path dependency picks it up)
#
# Usage: tools/update_quran_library.sh [--dry-run]
# Aborts safely on a dirty tree or rebase conflicts (resolve manually,
# then re-run the remaining steps from BUILD_BRANCH.md).
set -euo pipefail

DRY_RUN=0
[ "${1:-}" = "--dry-run" ] && DRY_RUN=1

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
LIB="$ROOT/../quran_library"
FIX_BRANCH="fix/audio-playback"
BUILD_BRANCH="build/no-bundled-qcf4-fonts"

run() {
  if [ "$DRY_RUN" = "1" ]; then echo "[dry-run] $*"; else echo "+ $*"; "$@"; fi
}

[ -d "$LIB/.git" ] || { echo "quran_library checkout not found at $LIB" >&2; exit 1; }

cd "$LIB"
if [ -n "$(git status --porcelain)" ]; then
  echo "quran_library working tree is dirty — commit or stash first:" >&2
  git status --short >&2
  exit 1
fi

# upstream = alheekmahlib/quran_library (original), origin = thesmarter fork.
git remote get-url upstream >/dev/null 2>&1 || \
  run git remote add upstream https://github.com/alheekmahlib/quran_library.git

run git fetch upstream
run git fetch origin

echo "== Rebasing $FIX_BRANCH onto upstream/main =="
run git checkout "$FIX_BRANCH"
run git rebase upstream/main
run flutter test test/quran_fonts_service_cache_version_test.dart

echo "== Rebasing $BUILD_BRANCH onto $FIX_BRANCH =="
run git checkout "$BUILD_BRANCH"
run git rebase "$FIX_BRANCH"
run flutter test test/quran_fonts_service_cache_version_test.dart

echo "== Refreshing muslimapp dependencies =="
cd "$ROOT"
run flutter pub get

echo "Done. If CI needs the build branch, push it to the fork only:"
echo "  git -C ../quran_library push origin $BUILD_BRANCH"
