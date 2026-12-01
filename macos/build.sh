#!/bin/sh
set -eu

ROOT=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
BUILD="$ROOT/build/macos"
DIST="$ROOT/dist"
APP="$BUILD/Zapret.app"
CONTENTS="$APP/Contents"
MACOS="$CONTENTS/MacOS"
RESOURCES="$CONTENTS/Resources"
SDK=$(/usr/bin/xcrun --sdk macosx --show-sdk-path)
SWIFTC=$(/usr/bin/xcrun -f swiftc)
CLANG=$(/usr/bin/xcrun -f clang)

/bin/rm -rf "$BUILD"
/bin/mkdir -p "$MACOS" "$RESOURCES" "$DIST"
/usr/bin/make -C "$ROOT/nfq" clean mac CC="$CLANG" SDKROOT="$SDK"
"$SWIFTC" -O -parse-as-library -sdk "$SDK" -target x86_64-apple-macos14.0 -framework AppKit "$ROOT/macos/App/ZapretMacApp.swift" -o "$BUILD/ZapretMac-x86_64"
"$SWIFTC" -O -parse-as-library -sdk "$SDK" -target arm64-apple-macos14.0 -framework AppKit "$ROOT/macos/App/ZapretMacApp.swift" -o "$BUILD/ZapretMac-arm64"
"$SWIFTC" -O -sdk "$SDK" -target x86_64-apple-macos14.0 -framework Network -framework Security "$ROOT/macos/Payload/tls13-probe.swift" -o "$BUILD/tls13-probe-x86_64"
"$SWIFTC" -O -sdk "$SDK" -target arm64-apple-macos14.0 -framework Network -framework Security "$ROOT/macos/Payload/tls13-probe.swift" -o "$BUILD/tls13-probe-arm64"
"$SWIFTC" -O -sdk "$SDK" -framework AppKit "$ROOT/macos/App/generate-app-icon.swift" -o "$BUILD/generate-app-icon"
/bin/mkdir -p "$BUILD/AppIcon.iconset"
"$BUILD/generate-app-icon" "$BUILD/AppIcon.png"
for SIZE in 16 32 64 128 256 512 1024; do
    /usr/bin/sips -s format png -z "$SIZE" "$SIZE" "$BUILD/AppIcon.png" --out "$BUILD/AppIcon-$SIZE.png" >/dev/null
done
/bin/cp "$BUILD/AppIcon-16.png" "$BUILD/AppIcon.iconset/icon_16x16.png"
/bin/cp "$BUILD/AppIcon-32.png" "$BUILD/AppIcon.iconset/icon_16x16@2x.png"
/bin/cp "$BUILD/AppIcon-32.png" "$BUILD/AppIcon.iconset/icon_32x32.png"
/bin/cp "$BUILD/AppIcon-64.png" "$BUILD/AppIcon.iconset/icon_32x32@2x.png"
/bin/cp "$BUILD/AppIcon-128.png" "$BUILD/AppIcon.iconset/icon_128x128.png"
/bin/cp "$BUILD/AppIcon-256.png" "$BUILD/AppIcon.iconset/icon_128x128@2x.png"
/bin/cp "$BUILD/AppIcon-256.png" "$BUILD/AppIcon.iconset/icon_256x256.png"
/bin/cp "$BUILD/AppIcon-512.png" "$BUILD/AppIcon.iconset/icon_256x256@2x.png"
/bin/cp "$BUILD/AppIcon-512.png" "$BUILD/AppIcon.iconset/icon_512x512.png"
/bin/cp "$BUILD/AppIcon-1024.png" "$BUILD/AppIcon.iconset/icon_512x512@2x.png"
/usr/bin/lipo -create "$BUILD/ZapretMac-x86_64" "$BUILD/ZapretMac-arm64" -output "$MACOS/ZapretMac"
/bin/cp "$ROOT/macos/Info.plist" "$CONTENTS/Info.plist"
/usr/bin/ditto "$ROOT/macos/Payload" "$RESOURCES/Payload"
/bin/cp "$ROOT/nfq/utunws" "$RESOURCES/Payload/bin/utunws"
/usr/bin/lipo -create "$BUILD/tls13-probe-x86_64" "$BUILD/tls13-probe-arm64" -output "$RESOURCES/Payload/bin/tls13-probe"
/usr/bin/iconutil -c icns "$BUILD/AppIcon.iconset" -o "$RESOURCES/AppIcon.icns"
/bin/chmod 755 "$MACOS/ZapretMac" "$RESOURCES/Payload/bin/utunws" "$RESOURCES/Payload/bin/tls13-probe" "$RESOURCES/Payload/install.sh" "$RESOURCES/Payload/run.sh" "$RESOURCES/Payload/restart.sh" "$RESOURCES/Payload/stop.sh" "$RESOURCES/Payload/test-strategies.sh" "$RESOURCES/Payload/update-app.sh" "$RESOURCES/Payload/watchdog.sh"
/usr/bin/codesign --force --deep --sign - "$APP"
/bin/rm -f "$DIST/ZapretMac-macOS-universal.zip"
/usr/bin/ditto -c -k --sequesterRsrc --keepParent "$APP" "$DIST/ZapretMac-macOS-universal.zip"
/usr/bin/file "$MACOS/ZapretMac" "$RESOURCES/Payload/bin/utunws"
/usr/bin/codesign --verify --deep --strict "$APP"
