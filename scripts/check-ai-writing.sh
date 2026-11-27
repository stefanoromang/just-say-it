#!/bin/sh
# Run manually on an Apple-Intelligence-enabled Mac; synthetic data, no microphone or insertion.
set -eu
cd "$(dirname "$0")/.."
WORK=$(mktemp -d "${TMPDIR:-/tmp}/justsayit-ai-check.XXXXXX")
trap 'rm -rf "$WORK"' EXIT
swiftc -O -swift-version 5 scripts/AIWritingChecks/main.swift scripts/AIWritingChecks/ContextStub.swift \
  Sources/JustSayIt/TextBrain.swift Sources/JustSayIt/ScribeRules.swift Sources/JustSayIt/Store.swift Sources/JustSayIt/Appearance.swift Sources/JustSayIt/WritingTools.swift \
  -o "$WORK/check"
"$WORK/check"
