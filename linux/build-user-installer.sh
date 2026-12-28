#!/bin/sh
# Build on Ubuntu 22.04 x86_64 (the oldest supported system, so it runs on newer ones), never on the user's machine.
set -eu
cd "$(dirname "$0")/.."
ROOT=$(pwd)
VERSION=3.0.8
mkdir -p linux/dist
python3 -m PyInstaller --noconfirm --clean --onedir --name justsayit \
  --distpath linux/dist/bundle --workpath linux/build/freeze --specpath linux/build \
  --additional-hooks-dir "$ROOT/linux/hooks" --runtime-hook "$ROOT/linux/bundle-runtime.py" \
  --paths "$ROOT/linux" --hidden-import core --hidden-import user_install --hidden-import app --hidden-import transcribe --hidden-import appearance --hidden-import writing_tools --hidden-import writing_desk \
  --hidden-import gi.repository.Gtk --hidden-import gi.repository.WebKit2 \
  --collect-all faster_whisper --collect-all ctranslate2 --collect-all tokenizers \
  --add-data "$ROOT/linux/app.py:." --add-data "$ROOT/linux/transcribe.py:." \
  --add-data "$ROOT/linux/just-say-it.desktop:." \
  --add-data "$ROOT/assets/brand/app-icon.png:brand-icon.png" --add-data "$ROOT/assets/story.txt:." \
  --add-data "$ROOT/integrations/captions:captions" --add-data "$ROOT/integrations/ciq:ciq" \
  --add-binary '/usr/bin/ffmpeg:bin' --add-binary '/usr/bin/parec:bin' \
  linux/bundle-entry.py
# The desktop's own GTK, WebKit, GLib, display, sound-server and C++ runtime libraries are used instead
# of bundled copies: older copies inside the download clash with the newer ones on recent Debian and Ubuntu
# (Debian 13 and Ubuntu 24.04 failed to start WebKit). Speech, ffmpeg and Python stay in the download.
python3 "$ROOT/linux/prune-system-libs.py" linux/dist/bundle/justsayit/_internal
ARCHIVE=linux/build/payload.tar.gz
mkdir -p linux/build
tar -C linux/dist/bundle -czf "$ARCHIVE" justsayit
OUT="linux/dist/JustSayIt-$VERSION-linux-x64-setup.run"
cat > "$OUT" <<'EOF'
#!/bin/sh
set -eu
case "$(uname -m)" in x86_64) ;; *) echo 'This download requires x86_64 Linux.' >&2; exit 1 ;; esac
WORK=$(mktemp -d "${TMPDIR:-/tmp}/justsayit-setup.XXXXXX")
trap 'rm -rf "$WORK"' EXIT
LINE=$(awk '/^__JUSTSAYIT_PAYLOAD__$/ {print NR + 1; exit}' "$0")
tail -n +"$LINE" "$0" | tar -xz -C "$WORK"
"$WORK/justsayit/justsayit" --install-user "$@"
exit 0
__JUSTSAYIT_PAYLOAD__
EOF
cat "$ARCHIVE" >> "$OUT"
chmod 755 "$OUT"
printf '%s\n' "Built $OUT (per-user; no root required)."
