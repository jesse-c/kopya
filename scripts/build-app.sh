#!/bin/bash
set -euo pipefail

binary=${1:?Expected the path to the kopya executable}
version=$("$binary" --version)
version=${version#v}
# Untagged local builds report a Git hash instead of a release version.
if [[ ! $version =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
    version=0.0.0
fi

app=build/Kopya.app
plist="$app/Contents/Info.plist"
rm -rf "$app"
mkdir -p "$app/Contents/MacOS"
install -m 755 "$binary" "$app/Contents/MacOS/kopya"
cp Resources/Info.plist "$plist"
plutil -insert CFBundleVersion -string "$version" "$plist"
plutil -insert CFBundleShortVersionString -string "$version" "$plist"
codesign --force --sign - "$app"
codesign --verify --strict "$app"
ditto -c -k --keepParent "$app" "$app.zip"
