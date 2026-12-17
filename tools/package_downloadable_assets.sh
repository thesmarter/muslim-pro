#!/bin/bash
# Builds the two downloadable content packs whose URLs are hard-coded in
#   - lib/src/features/quran/data/repository/mushaf_fonts_download_service.dart
#   - lib/src/features/zikr_audio_player/data/repository/azkar_sounds_download_service.dart
#
# Outputs (in dist/):
#   dist/qcf4_fonts.zip     flat QCF4###_COLOR-Regular.ttf.gz entries
#                           (source: ../quran_library/assets/fonts/quran_fonts_qfc4/)
#   dist/azkar_sounds.zip   flat audio_*.mp3 entries re-encoded to
#                           24 kbps mono (source: assets/sounds/azkar/)
#   dist/azkar_sounds/*.mp3 the same re-encoded files, for per-file
#                           release assets (first-play downloads)
#
# Upload (matches the URLs in code), e.g.:
#   gh release create qcf4_fonts dist/qcf4_fonts.zip \
#     --repo thesmarter/quran_library -t "QCF4 fonts pack" -n "Mushaf page fonts"
#   gh release create azkar_sounds dist/azkar_sounds.zip dist/azkar_sounds/*.mp3 \
#     --repo thesmarter/quran_library -t "Azkar sounds pack" -n "Azkar recitation audio (24 kbps mono)"
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
FONTS_SRC="$ROOT/../quran_library/assets/fonts/quran_fonts_qfc4"
AZKAR_SRC="$ROOT/assets/sounds/azkar"
DIST="$ROOT/dist"

command -v zip >/dev/null || { echo "zip is required" >&2; exit 1; }
command -v ffmpeg >/dev/null || { echo "ffmpeg is required" >&2; exit 1; }
[ -d "$FONTS_SRC" ] || { echo "missing fonts source: $FONTS_SRC" >&2; exit 1; }
[ -d "$AZKAR_SRC" ] || { echo "missing azkar source: $AZKAR_SRC" >&2; exit 1; }

mkdir -p "$DIST/azkar_sounds"

echo "== QCF4 fonts pack =="
rm -f "$DIST/qcf4_fonts.zip"
# Store (no recompression): entries are already gzip.
(cd "$FONTS_SRC" && zip -0 -q "$DIST/qcf4_fonts.zip" QCF4*.ttf.gz)
ls -lh "$DIST/qcf4_fonts.zip"

echo "== Azkar sounds pack (24 kbps mono mp3) =="
rm -f "$DIST/azkar_sounds"/*.mp3 "$DIST/azkar_sounds.zip"
for f in "$AZKAR_SRC"/*.mp3; do
  ffmpeg -y -v error -i "$f" -ac 1 -b:a 24k -codec:a libmp3lame \
    "$DIST/azkar_sounds/$(basename "$f")"
done
(cd "$DIST/azkar_sounds" && zip -0 -q "$DIST/azkar_sounds.zip" *.mp3)
ls -lh "$DIST/azkar_sounds.zip"
du -sh "$DIST/azkar_sounds"

echo "== Upload commands =="
cat <<EOF
gh release create qcf4_fonts "$DIST/qcf4_fonts.zip" \\
  --repo thesmarter/quran_library -t "QCF4 fonts pack" -n "Mushaf page fonts"
gh release create azkar_sounds "$DIST/azkar_sounds.zip" "$DIST"/azkar_sounds/*.mp3 \\
  --repo thesmarter/quran_library -t "Azkar sounds pack" -n "Azkar recitation audio (24 kbps mono)"
EOF
