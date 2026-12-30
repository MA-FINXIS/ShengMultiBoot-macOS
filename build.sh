#!/usr/bin/env bash
set -euo pipefail

APP="Sheng Multi Boot.app"
rm -rf "$APP" AppIcon.iconset AppIcon.icns Sheng-Multi-Boot-macOS.zip

mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp Info.plist "$APP/Contents/Info.plist"

if [ -f "icon.png" ]; then
  mkdir -p AppIcon.iconset
  for sz in 16 32 128 256 512; do
    sips -z "$sz" "$sz" icon.png --out "AppIcon.iconset/icon_${sz}x${sz}.png" >/dev/null
    sz2=$((sz * 2))
    sips -z "$sz2" "$sz2" icon.png --out "AppIcon.iconset/icon_${sz}x${sz}@2x.png" >/dev/null
  done
  iconutil -c icns AppIcon.iconset -o "$APP/Contents/Resources/AppIcon.icns"
  rm -rf AppIcon.iconset
fi

swiftc -O -parse-as-library \
  -target arm64-apple-macos14.0 \
  -framework Cocoa -framework SwiftUI \
  ShengMultiBoot.swift -o "$APP/Contents/MacOS/ShengMultiBoot"

codesign --force --deep -s - "$APP"
zip -r -y Sheng-Multi-Boot-macOS.zip "$APP"
echo "Built: $APP and Sheng-Multi-Boot-macOS.zip"
