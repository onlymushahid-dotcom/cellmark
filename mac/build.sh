#!/bin/sh
set -e
cd "$(dirname "$0")/.."
rm -rf "Cell Mark.app" "/Applications/Cell Mark.app"
APP="Cell Mark.app/Contents"
mkdir -p "$APP/MacOS" "$APP/Resources"
swiftc -O mac/main.swift -o "$APP/MacOS/CellMark"
cp mac/Info.plist "$APP/"
cp app/src/main/assets/*.html "$APP/Resources/"
codesign --force --deep -s - "Cell Mark.app"
mv "Cell Mark.app" /Applications/
open "/Applications/Cell Mark.app"
