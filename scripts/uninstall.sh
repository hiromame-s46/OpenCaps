#!/bin/zsh
# Removes OpenCaps, its privileged helper, and its preferences.
# Usage: scripts/uninstall.sh
set -euo pipefail

LABEL="com.opencaps.helper"
SUPPORT_DIR="/Library/Application Support/OpenCaps"
LOG_DIR="/Library/Logs/OpenCaps"
HELPER_PATH="/Library/PrivilegedHelperTools/$LABEL"
PLIST_PATH="/Library/LaunchDaemons/$LABEL.plist"

sudo() { /usr/bin/sudo "$@"; }

echo "==> quitting OpenCaps"
/usr/bin/osascript -e 'tell application "OpenCaps" to quit' >/dev/null 2>&1 || true
/usr/bin/pkill -x OpenCaps >/dev/null 2>&1 || true
/bin/sleep 0.5

if [[ -f "$PLIST_PATH" || -f "$HELPER_PATH" || -d "$SUPPORT_DIR" ]]; then
  echo "==> removing privileged helper"
  sudo /bin/launchctl bootout "system/$LABEL" >/dev/null 2>&1 || true
  for _ in {1..30}; do
    if ! sudo /bin/launchctl print "system/$LABEL" >/dev/null 2>&1; then
      break
    fi
    /bin/sleep 0.1
  done
  sudo /bin/rm -f "$PLIST_PATH" "$HELPER_PATH"
  sudo /bin/rm -rf "$SUPPORT_DIR" "$LOG_DIR"
  sudo /bin/launchctl disable "system/$LABEL" >/dev/null 2>&1 || true
  # Always restore normal sleep even if the helper had already stopped.
  sudo /usr/bin/pmset -a disablesleep 0 >/dev/null 2>&1 || true
fi

for DEST in "/Applications/OpenCaps.app" "$HOME/Applications/OpenCaps.app"; do
  if [[ -d "$DEST" ]]; then
    echo "==> removing $DEST"
    if /bin/rm -rf "$DEST" 2>/dev/null; then
      :
    else
      sudo /bin/rm -rf "$DEST"
    fi
  fi
done

echo "==> removing preferences"
/usr/bin/defaults delete com.opencaps.app >/dev/null 2>&1 || true

echo "Uninstalled OpenCaps."
echo "Note: if 'OpenCaps' still appears in System Settings > General > Login Items, remove it there."
