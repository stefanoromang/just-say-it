#!/bin/zsh
# Render the actual desktop views with synthetic text. Never take a whole-desktop screenshot.
# Uses a throwaway home folder so real preferences, history and notes are never read or written.
set -eu
cd "$(dirname "$0")/.."
OUT="${1:-docs/screenshots}"
OUT="${OUT:A}"
WORK=$(mktemp -d "${TMPDIR:-/tmp}/justsayit-showcase.XXXXXX")
trap 'rm -rf "$WORK"' EXIT
REAL="$HOME/Library/Application Support/JustSayIt"
fingerprint() { [ -d "$REAL" ] && find "$REAL" -maxdepth 1 -type f \( -name prefs.json -o -name history.json \) -exec shasum {} + | sort || true; }
BEFORE=$(fingerprint)
sources=(Sources/JustSayIt/*.swift)
sources=(${sources:#Sources/JustSayIt/App.swift})
swiftc -O -swift-version 5 scripts/Showcase/main.swift $sources -o "$WORK/showcase"
# A plain executable has no app resources: give the showcase a tiny app wrapper for the real logo.
mkdir -p "$WORK/Showcase.app/Contents/MacOS" "$WORK/Showcase.app/Contents/Resources" "$WORK/home"
cp "$WORK/showcase" "$WORK/Showcase.app/Contents/MacOS/Showcase"
cp assets/brand/app-icon.png "$WORK/Showcase.app/Contents/Resources/BrandIcon.png"
CFFIXED_USER_HOME="$WORK/home" "$WORK/Showcase.app/Contents/MacOS/Showcase" "$OUT"
test -f "$WORK/home/Library/Application Support/JustSayIt/prefs.json" || { echo "Showcase did not use its isolated settings." >&2; exit 1; }
[ "$BEFORE" = "$(fingerprint)" ] || { echo "Real Just Say It settings changed during the showcase." >&2; exit 1; }
