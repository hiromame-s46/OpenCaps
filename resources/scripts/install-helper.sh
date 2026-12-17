#!/bin/zsh
# Installs the OpenCaps privileged helper. Run by OpenCaps with administrator rights.
set -euo pipefail

if (( EUID != 0 )); then
  echo "install-helper.sh must run as root" >&2
  exit 77
fi

TARGET_USER="${1:-}"
if [[ -z "$TARGET_USER" ]] || ! /usr/bin/id -u "$TARGET_USER" >/dev/null 2>&1; then
  echo "invalid target user" >&2
  exit 64
fi
if [[ "$TARGET_USER" == *[!A-Za-z0-9._-]* ]]; then
  echo "unsupported user name" >&2
  exit 64
fi

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
# resources/scripts -> Contents/Resources -> Contents -> OpenCaps.app
APP_BUNDLE="$(cd "$SCRIPT_DIR/../../.." && pwd)"
SOURCE_HELPER="$APP_BUNDLE/Contents/Resources/bin/opencaps-helper"
SOURCE_PLIST="$APP_BUNDLE/Contents/Resources/com.opencaps.helper.plist"

[[ -x "$SOURCE_HELPER" ]] || { echo "missing helper binary: $SOURCE_HELPER" >&2; exit 70; }
[[ -f "$SOURCE_PLIST" ]] || { echo "missing helper plist: $SOURCE_PLIST" >&2; exit 70; }

LABEL="com.opencaps.helper"
HELPER_DIR="/Library/PrivilegedHelperTools"
HELPER_PATH="$HELPER_DIR/com.opencaps.helper"
PLIST_PATH="/Library/LaunchDaemons/$LABEL.plist"
SUPPORT_DIR="/Library/Application Support/OpenCaps"
LEASE_PATH="$SUPPORT_DIR/awake-lease"
LOG_DIR="/Library/Logs/OpenCaps"

# Stop any previous instance before replacing its files.
/bin/launchctl bootout "system/$LABEL" >/dev/null 2>&1 || true
for _ in {1..30}; do
  if ! /bin/launchctl print "system/$LABEL" >/dev/null 2>&1; then
    break
  fi
  /bin/sleep 0.1
done

/bin/mkdir -p "$HELPER_DIR" "$SUPPORT_DIR" "$LOG_DIR" /Library/LaunchDaemons
/usr/sbin/chown root:wheel "$HELPER_DIR" "$SUPPORT_DIR" "$LOG_DIR"
/bin/chmod 0755 "$HELPER_DIR" "$SUPPORT_DIR" "$LOG_DIR"

/usr/bin/install -o root -g wheel -m 0755 "$SOURCE_HELPER" "$HELPER_PATH"

# The lease file is user-writable in place, but the surrounding directory stays root-owned.
/bin/rm -f "$LEASE_PATH"
printf '0' > "$LEASE_PATH"
/usr/sbin/chown "$TARGET_USER" "$LEASE_PATH"
/bin/chmod 0644 "$LEASE_PATH"

/usr/bin/install -o root -g wheel -m 0644 "$SOURCE_PLIST" "$PLIST_PATH"
/usr/bin/plutil -lint "$PLIST_PATH" >/dev/null

/bin/launchctl enable "system/$LABEL" >/dev/null 2>&1 || true
if ! /bin/launchctl bootstrap system "$PLIST_PATH" 2>/dev/null; then
  if ! /bin/launchctl print "system/$LABEL" >/dev/null 2>&1; then
    echo "failed to load helper daemon" >&2
    exit 70
  fi
fi
/bin/launchctl kickstart -k "system/$LABEL" >/dev/null 2>&1 || true

echo "OK"
