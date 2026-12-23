#!/bin/zsh
# Builds OpenCaps.app into ./dist using Swift Package Manager.
#
# Usage: scripts/build-app.sh [release|debug] [--native]
#   --native     Build only for this Mac's architecture (faster for development).
#                By default a universal (arm64 + x86_64) app is produced.
#
# Environment:
#   CODESIGN_IDENTITY   "Developer ID Application: ..." to sign for distribution.
#                       Defaults to ad-hoc signing ("-").
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

APP_NAME="OpenCaps"
DIST="$ROOT/dist"
APP="$DIST/$APP_NAME.app"
CONFIG="release"
UNIVERSAL=1

for arg in "$@"; do
  case "$arg" in
    debug|release) CONFIG="$arg" ;;
    --universal) UNIVERSAL=1 ;;
    --native) UNIVERSAL=0 ;;
    -h|--help)
      /usr/bin/sed -n '2,12p' "$0" | /usr/bin/sed 's/^# \{0,1\}//'
      exit 0
      ;;
    *)
      echo "unknown argument: $arg (expected release, debug, --native, or --universal)" >&2
      exit 64
      ;;
  esac
done

ARCH_FLAGS=()
if (( UNIVERSAL )); then
  ARCH_FLAGS=(--arch arm64 --arch x86_64)
fi

echo "==> swift build -c $CONFIG ${ARCH_FLAGS[*]:-}"
swift build -c "$CONFIG" "${ARCH_FLAGS[@]}"

BIN_DIR="$(swift build -c "$CONFIG" "${ARCH_FLAGS[@]}" --show-bin-path)"
APP_BIN="$BIN_DIR/OpenCaps"
HELPER_BIN="$BIN_DIR/opencaps-helper"

[[ -x "$APP_BIN" ]] || { echo "missing $APP_BIN" >&2; exit 1; }
[[ -x "$HELPER_BIN" ]] || { echo "missing $HELPER_BIN" >&2; exit 1; }

echo "==> assembling $APP"
/bin/rm -rf "$APP"
/bin/mkdir -p "$APP/Contents/MacOS" \
             "$APP/Contents/Resources/Fonts" \
             "$APP/Contents/Resources/scripts" \
             "$APP/Contents/Resources/bin"

/usr/bin/install -m 0755 "$APP_BIN" "$APP/Contents/MacOS/OpenCaps"
/usr/bin/install -m 0755 "$HELPER_BIN" "$APP/Contents/Resources/bin/opencaps-helper"
/usr/bin/install -m 0644 "$ROOT/resources/Info.plist" "$APP/Contents/Info.plist"
/usr/bin/install -m 0644 "$ROOT/resources/com.opencaps.helper.plist" "$APP/Contents/Resources/com.opencaps.helper.plist"
/usr/bin/install -m 0644 "$ROOT/resources/fonts/"*.ttf "$APP/Contents/Resources/Fonts/"
/usr/bin/install -m 0644 "$ROOT/resources/fonts/OFL.txt" "$APP/Contents/Resources/Fonts/OFL.txt"
/usr/bin/install -m 0755 "$ROOT/resources/scripts/install-helper.sh" "$APP/Contents/Resources/scripts/install-helper.sh"
/usr/bin/install -m 0755 "$ROOT/resources/scripts/uninstall-helper.sh" "$APP/Contents/Resources/scripts/uninstall-helper.sh"
printf 'APPL????' > "$APP/Contents/PkgInfo"

echo "==> rendering app icon"
ICON_MASTER="$DIST/icon-1024.png"
if [[ "${OPENCAPS_USE_PREVIEW_ICON:-0}" == "1" ]]; then
  /bin/cp "$ROOT/previews/icon-1024.png" "$ICON_MASTER"
else
  "$APP/Contents/MacOS/OpenCaps" --render-icon "$ICON_MASTER"
fi

ICONSET="$DIST/AppIcon.iconset"
/bin/rm -rf "$ICONSET"
/bin/mkdir -p "$ICONSET"
for size in 16 32 128 256 512; do
  /usr/bin/sips -z "$size" "$size" "$ICON_MASTER" --out "$ICONSET/icon_${size}x${size}.png" >/dev/null
  double=$((size * 2))
  if (( double == 1024 )); then
    /bin/cp "$ICON_MASTER" "$ICONSET/icon_${size}x${size}@2x.png"
  else
    /usr/bin/sips -z "$double" "$double" "$ICON_MASTER" --out "$ICONSET/icon_${size}x${size}@2x.png" >/dev/null
  fi
done
/usr/bin/iconutil -c icns "$ICONSET" -o "$APP/Contents/Resources/AppIcon.icns"
/bin/rm -rf "$ICONSET"

IDENTITY="${CODESIGN_IDENTITY:--}"
if [[ -z "$IDENTITY" || "$IDENTITY" == "-" ]]; then
  echo "==> codesign (ad-hoc)"
  /usr/bin/codesign --force --sign - "$APP/Contents/Resources/bin/opencaps-helper"
  /usr/bin/codesign --force --sign - "$APP"
else
  echo "==> codesign ($IDENTITY)"
  /usr/bin/codesign --force --options runtime --timestamp --sign "$IDENTITY" "$APP/Contents/Resources/bin/opencaps-helper"
  /usr/bin/codesign --force --options runtime --timestamp --sign "$IDENTITY" "$APP"
fi
/usr/bin/codesign --verify --deep --strict "$APP"

echo "Built $APP"
