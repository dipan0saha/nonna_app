#!/usr/bin/env bash
# Copy built release APK to Google Drive (nonna_app.apk, overwrite).
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

APK="build/app/outputs/flutter-apk/app-release.apk"
DRIVE_APK="${NONNA_DRIVE_APK:-$HOME/Library/CloudStorage/GoogleDrive-dipan.saha@gmail.com/My Drive/Online Library/Apps/Current Work/LaNonna/nonna_app.apk}"

if [[ ! -f "$APK" ]]; then
  echo "❌ Release APK not found. Run: flutter build apk --release"
  exit 1
fi

mkdir -p "$(dirname "$DRIVE_APK")"
cp -f "$APK" "$DRIVE_APK"
echo "✅ Shipped to: $DRIVE_APK"
ls -lh "$DRIVE_APK"
