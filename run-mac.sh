#!/usr/bin/env bash
# Build Le Bocal (Debug) for native macOS, sign it, and launch it.
#
# Keep DerivedData OUT of any iCloud-synced folder or `codesign` fails
# ("resource fork, Finder information, or similar detritus not allowed").
set -euo pipefail
cd "$(dirname "$0")"

DD="${BOCAL_MAC_DD:-/tmp/le-bocal-mac-dd}"   # DerivedData OUTSIDE iCloud

echo "==> Generating project…"
{ ./gen.sh >/dev/null 2>&1 || xcodegen generate >/dev/null; }

echo "==> Building (Debug) + signing for macOS…"
xcodebuild -project LeBocal.xcodeproj -scheme "LeBocal" \
  -configuration Debug -destination 'platform=macOS' \
  -derivedDataPath "$DD" build

APP="$DD/Build/Products/Debug/LeBocal.app"
[[ -d "$APP" ]] || { echo "Build product not found at $APP" >&2; exit 1; }

echo "==> Launching $APP"
open "$APP" ${@:+--args "$@"}

echo
echo "==> Le Bocal (macOS) launched."
