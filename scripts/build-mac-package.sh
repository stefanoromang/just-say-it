#!/bin/sh
# Standard double-click system package. macOS Installer handles authentication.
set -eu
cd "$(dirname "$0")/.."
VERSION=3.0.2
APP="$HOME/Applications/Just Say It.app"
test -d "$APP" || { echo 'Run ./build-app.sh first.' >&2; exit 1; }
ACTUAL=$(/usr/libexec/PlistBuddy -c 'Print CFBundleShortVersionString' "$APP/Contents/Info.plist")
test "$ACTUAL" = "$VERSION" || { echo 'Installed app version does not match package version.' >&2; exit 1; }
codesign --verify --deep --strict "$APP"
mkdir -p final
OUT="final/JustSayIt-$VERSION-mac-setup.pkg"
test ! -e "$OUT" || { echo "Refusing to overwrite $OUT" >&2; exit 1; }
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
cat > "$WORK/preinstall" <<'EOF'
#!/bin/sh
if pgrep -x JustSayIt >/dev/null; then
  echo 'Quit Just Say It after notes have saved, then run this installer again.' >&2
  exit 1
fi
EOF
chmod 755 "$WORK/preinstall"
mkdir "$WORK/root" "$WORK/scripts"
cp -R "$APP" "$WORK/root/"
mv "$WORK/preinstall" "$WORK/scripts/"
pkgbuild --analyze --root "$WORK/root" "$WORK/components.plist"
/usr/libexec/PlistBuddy -c 'Add :0:BundleIsRelocatable bool false' "$WORK/components.plist" 2>/dev/null || /usr/libexec/PlistBuddy -c 'Set :0:BundleIsRelocatable false' "$WORK/components.plist"
pkgbuild --root "$WORK/root" --component-plist "$WORK/components.plist" --install-location /Applications --identifier com.stefano.justsayit.pkg --version "$VERSION" --scripts "$WORK/scripts" "$OUT"
echo 'Package is locally built, not Developer ID signed/notarized; macOS security confirmation may be required.'
