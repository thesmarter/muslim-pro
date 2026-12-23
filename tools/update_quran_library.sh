#!/bin/bash
# Updates the local quran_library fork and rebases our build delta.
#
# Branch model — exactly two long-lived branches
# (see ../quran_library/BUILD_BRANCH.md):
#   upstream/main (alheekmahlib) <- main (thesmarter fork, PUBLIC:
#     upstream + upstreamable fixes only, the only branch published
#     upstream)
#     <- build/no-bundled-qcf4-fonts (SHIPPING: main + build-only
#        delta, never published upstream)
#
# This script:
#   1. fetches upstream + origin
#   2. rebases main onto upstream/main and tests it
#   3. rebases build/no-bundled-qcf4-fonts onto main and tests it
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
PUBLIC_BRANCH="main"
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

echo "== Rebasing $PUBLIC_BRANCH onto upstream/main =="
run git checkout "$PUBLIC_BRANCH"
run git rebase upstream/main
run flutter test

echo "== Rebasing $BUILD_BRANCH onto $PUBLIC_BRANCH =="
run git checkout "$BUILD_BRANCH"
run git rebase "$PUBLIC_BRANCH"
run flutter test test/quran_fonts_service_cache_version_test.dart

echo "== Refreshing muslimapp dependencies =="
cd "$ROOT"
run flutter pub get

echo "Done. Publish (only these two branches, never anything else):"
echo "  git -C ../quran_library push origin $PUBLIC_BRANCH"
echo "  git -C ../quran_library push --force-with-lease origin $BUILD_BRANCH"
