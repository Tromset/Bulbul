#!/usr/bin/env bash
# Compile Bulbul en vraie application macOS : dist/Bulbul-darwin-<arch>/Bulbul.app
#   bash scripts/build-mac.sh                 compile (pour ce Mac)
#   bash scripts/build-mac.sh --install       compile puis installe dans ~/Applications
#   bash scripts/build-mac.sh --dmg           compile puis crée dist/Bulbul-<version>-<arch>.dmg
# Options combinables : --install, --dmg, --universal (une seule app pour Apple Silicon et Intel)
#
# Il faut les outils Swift d'Apple (xcode-select --install).
set -euo pipefail
cd "$(dirname "$0")/.."

INSTALL=0 DMG=0 UNIVERSAL=0
for arg in "$@"; do
  case "$arg" in
    --install) INSTALL=1 ;;
    --dmg) DMG=1 ;;
    --universal) UNIVERSAL=1 ;;
    *) echo "Option inconnue : $arg (attendu : --install, --dmg, --universal)" >&2; exit 1 ;;
  esac
done

VERSION="$(tr -d '[:space:]' < VERSION)"
MIN_OS="13.0"
HOST="$(uname -m)"
ARCH="$HOST"; [ "$ARCH" = "x86_64" ] && ARCH="x64"
ARCHS=("$HOST")
if [ "$UNIVERSAL" = 1 ]; then ARCH="universal"; ARCHS=(arm64 x86_64); fi
OUT="dist/Bulbul-darwin-$ARCH"
# On monte et signe l'app hors du projet : sur un Bureau synchronisé, macOS recolle des
# infos Finder sur le dossier .app et la vérification de signature échoue.
SIGNDIR="$(mktemp -d)"
trap 'rm -rf "$SIGNDIR"' EXIT
APP="$SIGNDIR/Bulbul.app"
BUILD="build"

command -v swiftc >/dev/null 2>&1 || { echo "✖ swiftc introuvable : installe les outils avec « xcode-select --install »." >&2; exit 1; }

echo "✦ Compilation ($ARCH, Bulbul $VERSION)"
rm -rf "$BUILD/bin" && mkdir -p "$BUILD/bin"
BINS=()
for A in "${ARCHS[@]}"; do
  swiftc -O -target "$A-apple-macos$MIN_OS" Bulbul/*.swift -o "$BUILD/bin/Bulbul-$A"
  BINS+=("$BUILD/bin/Bulbul-$A")
done
lipo -create "${BINS[@]}" -output "$BUILD/bin/Bulbul"

echo "✦ Icône"
# L'icône est dessinée par Bulbul lui-même (même code que le chat à l'écran).
ICONSET="$BUILD/Bulbul.iconset"
rm -rf "$ICONSET" && mkdir -p "$ICONSET"
"$BUILD/bin/Bulbul-$HOST" --icon "$BUILD/icon.png" 2>/dev/null || "$BUILD/bin/Bulbul" --icon "$BUILD/icon.png"
for S in 16 32 128 256 512; do
  sips -z $S $S "$BUILD/icon.png" --out "$ICONSET/icon_${S}x${S}.png" >/dev/null
  sips -z $((S * 2)) $((S * 2)) "$BUILD/icon.png" --out "$ICONSET/icon_${S}x${S}@2x.png" >/dev/null
done
iconutil -c icns "$ICONSET" -o "$BUILD/Bulbul.icns"

echo "✦ Paquet .app"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$BUILD/bin/Bulbul" "$APP/Contents/MacOS/Bulbul"
cp "$BUILD/Bulbul.icns" "$APP/Contents/Resources/Bulbul.icns"
cat > "$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleName</key><string>Bulbul</string>
<key>CFBundleDisplayName</key><string>Bulbul</string>
<key>CFBundleIdentifier</key><string>com.bulbul.desktoppet</string>
<key>CFBundleExecutable</key><string>Bulbul</string>
<key>CFBundleIconFile</key><string>Bulbul</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>$VERSION</string>
<key>CFBundleVersion</key><string>$VERSION</string>
<key>LSUIElement</key><true/>
<key>LSMinimumSystemVersion</key><string>$MIN_OS</string>
<key>NSHighResolutionCapable</key><true/>
</dict></plist>
PLIST
REV="$(git rev-parse HEAD 2>/dev/null || echo unknown)"
echo "$REV" > "$APP/Contents/Resources/bulbul-commit"

echo "✦ Signature locale (ad hoc)"
xattr -cr "$APP"
codesign --force --deep --sign - "$APP"
codesign --verify --deep --strict "$APP"
rm -rf "$OUT" && mkdir -p "$OUT"
ditto --norsrc --noextattr "$APP" "$OUT/Bulbul.app"
APP="$OUT/Bulbul.app"
echo "✦ Prêt : $APP ($(du -sh "$APP" | cut -f1), $(lipo -archs "$APP/Contents/MacOS/Bulbul"), macOS $MIN_OS minimum)"

if [ "$INSTALL" = 1 ]; then
  DEST="$HOME/Applications/Bulbul.app"
  pkill -f "Bulbul.app/Contents/MacOS/Bulbul" 2>/dev/null || true
  mkdir -p "$HOME/Applications" && rm -rf "$DEST"
  ditto --norsrc --noextattr "$APP" "$DEST"
  echo "✦ Installé dans $DEST"
  open "$DEST"
fi

if [ "$DMG" = 1 ]; then
  DMG_PATH="dist/Bulbul-$VERSION-$ARCH.dmg"
  STAGE="$SIGNDIR/dmg"
  echo "✦ Image disque"
  rm -rf "$STAGE" && mkdir -p "$STAGE"
  ditto --norsrc --noextattr "$APP" "$STAGE/Bulbul.app"
  ln -s /Applications "$STAGE/Applications"
  cp scripts/dmg-lisez-moi.txt "$STAGE/Si macOS bloque l’ouverture.txt"
  rm -f "$DMG_PATH"
  # hdiutil échoue parfois avec « Resource busy » (XProtect, Spotlight) : on réessaie.
  TRIES=5
  for TRY in $(seq 1 "$TRIES"); do
    hdiutil create -volname "Bulbul" -srcfolder "$STAGE" -fs HFS+ -format UDZO -ov "$DMG_PATH" >/dev/null && break
    if [ "$TRY" -eq "$TRIES" ]; then echo "✦ hdiutil échoue toujours après $TRIES essais" >&2; exit 1; fi
    echo "✦ hdiutil occupé, nouvel essai dans $((TRY * 5)) s ($TRY/$TRIES)"
    rm -f "$DMG_PATH"; sleep $((TRY * 5))
  done
  rm -rf "$STAGE"
  echo "✦ Prêt à partager : $DMG_PATH ($(du -sh "$DMG_PATH" | cut -f1))"
fi
