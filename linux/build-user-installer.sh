#!/bin/sh
# Build on Debian 12 x86_64, never on the user's machine.
set -eu
cd "$(dirname "$0")/.."
VERSION=2.8.0
mkdir -p linux/dist
python3 -m PyInstaller --noconfirm --clean --onedir --name justsayit \
  --distpath linux/dist/bundle --workpath linux/build/freeze --specpath linux/build \
  --additional-hooks-dir linux/hooks --runtime-hook linux/bundle-runtime.py \
  --paths linux --hidden-import core --hidden-import user_install \
  --hidden-import gi.repository.Gtk --hidden-import gi.repository.WebKit2 \
  --collect-all faster_whisper --collect-all ctranslate2 --collect-all tokenizers \
  --add-data 'linux/app.py:.' --add-data 'linux/transcribe.py:.' \
  --add-data 'linux/just-say-it.desktop:.' \
  --add-data 'integrations/captions:captions' --add-data 'integrations/ciq:ciq' \
  --add-binary '/usr/bin/ffmpeg:bin' --add-binary '/usr/bin/parec:bin' \
  linux/bundle-entry.py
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
