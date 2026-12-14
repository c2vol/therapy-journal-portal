#!/bin/bash
# Makes the journal start by itself when you log in to this Mac, and restart
# if it ever crashes. Run it once:   bash autostart/install.sh
# Add --phone to also serve it to your phone over home Wi-Fi:
#                                    bash autostart/install.sh --phone
# To undo:                           bash autostart/uninstall.sh
#
# By default it only listens on this Mac (127.0.0.1), like running it by hand.
set -euo pipefail

APP_DIR="$(cd "$(dirname "$0")/.." && pwd)"
PY="$APP_DIR/.venv/bin/python"
LABEL="com.evan.therapy-journal"
PLIST="$HOME/Library/LaunchAgents/$LABEL.plist"
LOG_DIR="$HOME/Library/Logs/therapy-journal"

if [ ! -x "$PY" ]; then
  echo "Can't find $PY. Create the virtual environment first (see README)." >&2
  exit 1
fi

EXTRA=""
if [ "${1:-}" = "--phone" ]; then
  EXTRA="<string>--phone</string>"
fi

mkdir -p "$HOME/Library/LaunchAgents" "$LOG_DIR"

cat > "$PLIST" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key><string>$LABEL</string>
  <key>ProgramArguments</key>
  <array>
    <string>/usr/bin/caffeinate</string>
    <string>-i</string>
    <string>$PY</string>
    <string>$APP_DIR/app.py</string>
    $EXTRA
  </array>
  <key>WorkingDirectory</key><string>$APP_DIR</string>
  <key>RunAtLoad</key><true/>
  <key>KeepAlive</key><true/>
  <key>StandardOutPath</key><string>$LOG_DIR/out.log</string>
  <key>StandardErrorPath</key><string>$LOG_DIR/err.log</string>
</dict>
</plist>
PLIST

# Reload if it was already installed.
launchctl bootout "gui/$(id -u)/$LABEL" 2>/dev/null || true
launchctl bootstrap "gui/$(id -u)" "$PLIST"

echo "Installed. The journal is starting now at http://127.0.0.1:5000"
echo "Logs: $LOG_DIR"
echo "Note: it asks for your password each time it restarts (that's by design)."
