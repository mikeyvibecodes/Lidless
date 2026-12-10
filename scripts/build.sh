#!/bin/zsh
# Builds Lidless.app.
#
#   ./scripts/build.sh            build into ./build/Lidless.app
#   ./scripts/build.sh --install  build, copy to /Applications and open it
#   ./scripts/build.sh --zip      build and create ./build/Lidless.zip
#   ./scripts/build.sh --release  build and create both Lidless.dmg and Lidless.zip
set -euo pipefail
cd "$(dirname "$0")/.."

ROOT=$PWD
BUILD="$ROOT/build"
APP="$BUILD/Lidless.app"

echo "→ Cleaning"
rm -rf "$BUILD"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"

echo "→ Compiling (universal: Apple silicon + Intel)"
for arch in arm64 x86_64; do
  swiftc -O -swift-version 5 -target "$arch-apple-macos13.0" Sources/main.swift \
    -o "$BUILD/Lidless-$arch" \
    -framework Cocoa -framework ServiceManagement
done
lipo -create "$BUILD"/Lidless-arm64 "$BUILD"/Lidless-x86_64 -output "$APP/Contents/MacOS/Lidless"
rm "$BUILD"/Lidless-arm64 "$BUILD"/Lidless-x86_64

echo "→ Making the app icon"
swift scripts/make-icon.swift "$BUILD" >/dev/null
ICONSET="$BUILD/AppIcon.iconset"
mkdir -p "$ICONSET"
for s in 16 32 128 256 512; do
  sips -z $s $s "$BUILD/logo-1024.png" --out "$ICONSET/icon_${s}x${s}.png" >/dev/null
  sips -z $((s*2)) $((s*2)) "$BUILD/logo-1024.png" --out "$ICONSET/icon_${s}x${s}@2x.png" >/dev/null
done
iconutil -c icns "$ICONSET" -o "$APP/Contents/Resources/AppIcon.icns"
rm -rf "$ICONSET" "$BUILD/logo-1024.png"

cp Resources/Info.plist "$APP/Contents/Info.plist"

echo "→ Signing (ad-hoc)"
codesign --force --sign - "$APP"

echo "✓ Built $APP"

case "${1:-}" in
  --install)
    pkill -x Lidless 2>/dev/null || true
    rm -rf /Applications/Lidless.app
    cp -R "$APP" /Applications/
    echo "✓ Installed to /Applications/Lidless.app"
    open /Applications/Lidless.app
    ;;
  --zip|--release)
    ditto -c -k --keepParent "$APP" "$BUILD/Lidless.zip"
    echo "✓ Created $BUILD/Lidless.zip"
    if [[ "$1" == "--release" ]]; then
      # Disk image: Lidless.app next to an Applications shortcut, so users just drag one onto the other.
      STAGE="$BUILD/dmg"
      mkdir -p "$STAGE"
      cp -R "$APP" "$STAGE/"
      ln -s /Applications "$STAGE/Applications"
      hdiutil create -volname "Lidless" -srcfolder "$STAGE" -fs HFS+ -format UDZO -ov \
        "$BUILD/Lidless.dmg" >/dev/null
      rm -rf "$STAGE"
      echo "✓ Created $BUILD/Lidless.dmg"
    fi
    ;;
esac
