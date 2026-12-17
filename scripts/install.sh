#!/bin/zsh
# Builds OpenCaps and installs it into /Applications, then launches it.
#
# Usage: scripts/install.sh [--skip-build]
#   --skip-build   Use the existing dist/OpenCaps.app instead of rebuilding.
#
# Environment:
#   OPENCAPS_INSTALL_DIR   Override the destination directory (default: /Applications).
#   OPENCAPS_NO_OPEN=1     Do not launch the app after installing.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

SKIP_BUILD=0
for arg in "$@"; do
  case "$arg" in
    --skip-build) SKIP_BUILD=1 ;;
    -h|--help)
      /usr/bin/sed -n '2,11p' "$0" | /usr/bin/sed 's/^# \{0,1\}//'
      exit 0
      ;;
    *)
      echo "unknown argument: $arg" >&2
      exit 64
      ;;
  esac
done

if (( ! SKIP_BUILD )); then
  "$ROOT/scripts/build-app.sh" release
fi

SOURCE="$ROOT/dist/OpenCaps.app"
[[ -d "$SOURCE" ]] || { echo "missing $SOURCE; run scripts/build-app.sh first" >&2; exit 1; }

DEST_DIR="${OPENCAPS_INSTALL_DIR:-/Applications}"
DEST="$DEST_DIR/OpenCaps.app"
/bin/mkdir -p "$DEST_DIR"

run_privileged() {
  if [[ -w "$DEST_DIR" && ( ! -e "$DEST" || -w "$DEST" ) ]]; then
    "$@"
  else
    /usr/bin/sudo "$@"
  fi
}

echo "==> installing to $DEST"
# Quit a running copy so its bundle can be replaced safely.
/usr/bin/osascript -e 'tell application "OpenCaps" to quit' >/dev/null 2>&1 || true
/usr/bin/pkill -x OpenCaps >/dev/null 2>&1 || true
/bin/sleep 0.5

run_privileged /bin/rm -rf "$DEST"
run_privileged /bin/cp -R "$SOURCE" "$DEST"
/usr/bin/xattr -dr com.apple.quarantine "$DEST" >/dev/null 2>&1 || true

LSREGISTER="/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister"
if [[ -x "$LSREGISTER" ]]; then
  "$LSREGISTER" -f "$DEST" >/dev/null 2>&1 || true
fi

echo "Installed $DEST"
if [[ "${OPENCAPS_NO_OPEN:-0}" != "1" ]]; then
  echo "Launching OpenCaps…"
  /usr/bin/open "$DEST"
fi
