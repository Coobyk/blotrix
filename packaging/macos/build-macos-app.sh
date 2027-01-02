#!/usr/bin/env bash
# Builds a macOS .app bundle for the Blotrix Blood port (run on macOS).
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/../.." && pwd)
BLOOD="$ROOT/blood"
DIST="$ROOT/dist"
VERSION="${VERSION:-0.1.4}"
ARCH="${ARCH:-$(uname -m)}"
APP="$DIST/Blotrix.app"

export PATH="$HOME/.blood/bin:$PATH"
(cd "$BLOOD" && \
  blood build --release blotrix.cli.main -o "$DIST/blotrix" && \
  blood build --release blotrix.ui.main -o "$DIST/blotrix-ui" && \
  blood build --release aria2.cli.main -o "$DIST/aria2c" && \
  blood build --release blotrix.cli.bt.main -o "$DIST/blotrix-bt" && \
  blood build --release blotrix.cli.bt_seed.main -o "$DIST/blotrix-bt-seed")

rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$DIST/blotrix" "$DIST/blotrix-ui" "$DIST/aria2c" "$DIST/blotrix-bt" "$DIST/blotrix-bt-seed" "$APP/Contents/MacOS/"
cp "$ROOT/packaging/macos/Info.plist" "$APP/Contents/Info.plist"

cat > "$APP/Contents/MacOS/launch" <<'LAUNCH'
#!/bin/sh
DIR="$(cd "$(dirname "$0")" && pwd)"
exec "$DIR/blotrix-ui" "$@"
LAUNCH
chmod +x "$APP/Contents/MacOS/launch"

# Optional ad-hoc signature; real distribution should be signed and notarized.
if command -v codesign >/dev/null 2>&1; then
  codesign --force --deep --sign - "$APP" >/dev/null 2>&1 || true
fi

STAGE="$DIST/dmg-stage"
rm -rf "$STAGE"
mkdir -p "$STAGE"
cp -R "$APP" "$STAGE/"
ln -s /Applications "$STAGE/Applications"
DMG="$DIST/Blotrix-${VERSION}-macos-${ARCH}.dmg"
rm -f "$DMG"
hdiutil create -volname "Blotrix" -srcfolder "$STAGE" -ov -format UDZO "$DMG" >/dev/null
rm -rf "$STAGE"
echo "built: $DMG"
