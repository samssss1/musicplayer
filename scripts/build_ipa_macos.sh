#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

echo "==> Mengunduh dependensi Flutter..."
flutter pub get

echo "==> Merakit aplikasi iOS Release (tanpa codesign berbayar)..."
flutter build ios --release --no-codesign

echo "==> Mengemas OfflineMusic-iOS.ipa..."
rm -rf Payload OfflineMusic-iOS.ipa
mkdir -p Payload
cp -R build/ios/iphoneos/Runner.app Payload/
zip -qry OfflineMusic-iOS.ipa Payload
rm -rf Payload

echo "==> Selesai! File siap dipasang ke iPhone: $(pwd)/OfflineMusic-iOS.ipa"
