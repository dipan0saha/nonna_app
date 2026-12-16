#!/usr/bin/env bash
# Build release APK and copy to Google Drive (nonna_app.apk).
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

echo "Building release APK..."
flutter build apk --release
"$(dirname "$0")/copy_release_apk_to_drive.sh"
