#!/bin/bash
# Compile games/<Name> into build/<Name>.ipa (unsigned; xtool signs it when installing).
# Needs an iOS SDK: any Xcode from 15 up, here or on a GitHub Mac runner.
#   scripts/build.sh Stack              iPhone build
#   scripts/build.sh Stack simulator    build/simulator/Stack.app
set -euo pipefail
cd "$(dirname "$0")/.."

name="${1:?usage: scripts/build.sh <Game> [simulator]}"
kind="${2:-device}"
game="games/$name"
min_ios="16.0"
[ -d "$game/Sources" ] || { echo "No game called '$name' in games/" >&2; exit 1; }

if [ "$kind" = simulator ]; then
  sdk=iphonesimulator; target="$(uname -m)-apple-ios$min_ios-simulator"; platform=iPhoneSimulator
  app="build/simulator/$name.app"
else
  sdk=iphoneos; target="arm64-apple-ios$min_ios"; platform=iPhoneOS
  app="build/Payload/$name.app"
fi

rm -rf "$app"
mkdir -p "$app"
find "$game/Sources" -name '*.swift' -print0 | sort -z | xargs -0 \
  xcrun --sdk "$sdk" swiftc -parse-as-library -swift-version 5 -O \
    -target "$target" -module-name "$name" -o "$app/$name"

cp "$game/Info.plist" "$app/Info.plist"
/usr/libexec/PlistBuddy \
  -c "Add :CFBundleExecutable string $name" \
  -c "Add :CFBundlePackageType string APPL" \
  -c "Add :MinimumOSVersion string $min_ios" \
  -c "Add :LSRequiresIPhoneOS bool true" \
  -c "Add :CFBundleSupportedPlatforms array" \
  -c "Add :CFBundleSupportedPlatforms:0 string $platform" \
  "$app/Info.plist"
if [ -d "$game/Resources" ]; then cp -R "$game/Resources/." "$app/"; fi

if [ "$kind" = device ]; then
  rm -f "build/$name.ipa"
  (cd build && zip -qry "$name.ipa" "Payload/$name.app")
  rm -rf build/Payload
  echo "Built build/$name.ipa"
else
  echo "Built $app"
fi
