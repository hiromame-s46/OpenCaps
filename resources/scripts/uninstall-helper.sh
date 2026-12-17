#!/bin/zsh
# Removes the OpenCaps privileged helper and restores normal sleep. Run with administrator rights.
set -euo pipefail

if (( EUID != 0 )); then
  echo "uninstall-helper.sh must run as root" >&2
  exit 77
fi

LABEL="com.opencaps.helper"
HELPER_PATH="/Library/PrivilegedHelperTools/com.opencaps.helper"
PLIST_PATH="/Library/LaunchDaemons/$LABEL.plist"
SUPPORT_DIR="/Library/Application Support/OpenCaps"
LOG_DIR="/Library/Logs/OpenCaps"

/bin/launchctl bootout "system/$LABEL" >/dev/null 2>&1 || true
for _ in {1..30}; do
  if ! /bin/launchctl print "system/$LABEL" >/dev/null 2>&1; then
    break
  fi
  /bin/sleep 0.1
done

/bin/rm -f "$PLIST_PATH" "$HELPER_PATH"
/bin/rm -rf "$SUPPORT_DIR" "$LOG_DIR"
/bin/launchctl disable "system/$LABEL" >/dev/null 2>&1 || true

# Always restore normal sleep, even if the helper had already stopped.
/usr/bin/pmset -a disablesleep 0 >/dev/null 2>&1 || true

echo "OK"
