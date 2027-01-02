#!/bin/bash
set -euo pipefail

directory=${APPLICATIONS_DIR:-/Applications}
app="$directory/Kopya.app"
mkdir -p "$directory"
stage=$(mktemp -d "$directory/.kopya.XXXXXXXX")
trap 'if [[ ! -e "$stage/previous.app" ]]; then rm -rf "$stage"; fi' EXIT

# Verify a clean copy before moving the existing installation out of the way.
ditto build/Kopya.app "$stage/Kopya.app"
codesign --verify --strict "$stage/Kopya.app"
if [[ -L "$app" ]]; then
    echo "Refusing to replace a symlink at $app" >&2
    exit 1
fi
if [[ -e "$app" ]]; then
    identifier=$(plutil -extract CFBundleIdentifier raw "$app/Contents/Info.plist")
    [[ "$identifier" == com.jesse-c.kopya ]] || exit 1
    mv "$app" "$stage/previous.app"
fi
if ! mv "$stage/Kopya.app" "$app"; then
    if [[ -e "$stage/previous.app" ]]; then
        mv "$stage/previous.app" "$app"
    fi
    exit 1
fi
rm -rf "$stage/previous.app"
