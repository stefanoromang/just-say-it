#!/bin/zsh
# Render the actual desktop views with synthetic text. Never take a whole-desktop screenshot.
set -eu
cd "$(dirname "$0")/.."
OUT="${1:-docs/screenshots}"
WORK=$(mktemp -d "${TMPDIR:-/tmp}/justsayit-showcase.XXXXXX")
trap 'rm -rf "$WORK"' EXIT
sources=(Sources/JustSayIt/*.swift)
sources=(${sources:#Sources/JustSayIt/App.swift})
swiftc -O -swift-version 5 scripts/Showcase/main.swift $sources -o "$WORK/showcase"
# A plain executable has no app resources: give the showcase a tiny app wrapper for the real logo.
mkdir -p "$WORK/Showcase.app/Contents/MacOS" "$WORK/Showcase.app/Contents/Resources"
cp "$WORK/showcase" "$WORK/Showcase.app/Contents/MacOS/Showcase"
cp assets/brand/app-icon.png "$WORK/Showcase.app/Contents/Resources/BrandIcon.png"
"$WORK/Showcase.app/Contents/MacOS/Showcase" "$OUT"
