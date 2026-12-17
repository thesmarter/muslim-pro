#!/bin/bash
set -euo pipefail

PATH_PROJECT=$(pwd)

# Build one APK per ABI. A universal APK bundles every ABI's native
# libraries (the sherpa-onnx speech engine alone is tens of MB per ABI)
# and is several times larger than what a phone actually downloads.
# Debug symbols go to a separate folder to slim libapp.so.
flutter build apk --flavor production --release --split-per-abi \
  --split-debug-info="$PATH_PROJECT/build/app/outputs/symbols"

# Distribute the arm64 APK (the overwhelmingly common phone ABI).
cp "$PATH_PROJECT/build/app/outputs/flutter-apk/app-arm64-v8a-production-release.apk" "$PATH_PROJECT/azkar-app.apk"
ls -lh "$PATH_PROJECT/azkar-app.apk"
