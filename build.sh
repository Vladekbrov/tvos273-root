#!/bin/bash
# build.sh - build the appleTvRoot SwiftUI app for tvOS arm64e (unsigned)
# Target: Apple TV 4K 3gen (J255AP / T8110), tvOS 27.3 beta 24K5286g.
# Requires: Xcode with tvOS SDK + xcodegen (brew install xcodegen).
# Mirrors .github/workflows/tvos.yml; artifact lands in dist/appleTvRoot-unsigned.ipa
set -euo pipefail
cd "$(dirname "$0")"

command -v xcodegen >/dev/null || { echo "install xcodegen: brew install xcodegen"; exit 1; }
xcrun -sdk appletvos --show-sdk-path >/dev/null || { echo "no tvOS SDK; install Xcode"; exit 1; }

xcodegen generate --spec project.yml

xcodebuild \
  -project appleTvRoot.xcodeproj \
  -scheme appleTvRoot \
  -configuration Release \
  -destination 'generic/platform=tvOS' \
  -derivedDataPath build \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGNING_REQUIRED=NO \
  CODE_SIGN_IDENTITY= \
  build

APP=$(find build -type d -name "appleTvRoot.app" | head -1)
test -n "$APP" || { echo "no .app produced"; exit 1; }

rm -rf dist && mkdir -p dist/Payload
cp -R "$APP" dist/Payload/
(cd dist && zip -qry appleTvRoot-unsigned.ipa Payload)

echo
echo "built: dist/appleTvRoot-unsigned.ipa (UNSIGNED)"
echo "sign & install: Sideloadly / AltStore / Xcode (free Apple ID = 7-day certs)"
