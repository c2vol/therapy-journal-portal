#!/bin/bash
# Stops the journal from starting automatically. Your entries are not touched.
set -euo pipefail
LABEL="com.evan.therapy-journal"
PLIST="$HOME/Library/LaunchAgents/$LABEL.plist"
launchctl bootout "gui/$(id -u)/$LABEL" 2>/dev/null || true
# Moved, not deleted, so nothing is lost.
if [ -f "$PLIST" ]; then
  mkdir -p "$HOME/Pending Delete by Claude"
  mv "$PLIST" "$HOME/Pending Delete by Claude/$LABEL.plist.$(date +%s)"
fi
echo "Autostart removed."
