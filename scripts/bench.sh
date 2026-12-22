#!/bin/sh
# Builds once into build/, then runs the text benchmark. Synthetic text only.
set -eu
cd "$(dirname "$0")/.."
BIN=build/textbench
SRC="scripts/Bench/main.swift scripts/AIWritingChecks/ContextStub.swift Sources/JustSayIt/TextBrain.swift Sources/JustSayIt/ScribeRules.swift Sources/JustSayIt/Store.swift Sources/JustSayIt/Appearance.swift Sources/JustSayIt/WritingTools.swift"
mkdir -p build
if [ ! -x "$BIN" ] || [ -n "$(find $SRC -newer "$BIN" 2>/dev/null)" ]; then
  swiftc -O -g -swift-version 5 $SRC -o "$BIN" 2>/dev/null
fi
exec "$BIN"
