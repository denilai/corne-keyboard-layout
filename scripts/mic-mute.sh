#!/bin/bash
# macOS: mute / unmute the microphone (input volume 0 and back).
# Called by Karabiner on F17 (macos/karabiner/corne-mic-mute.json).
STATE="${TMPDIR:-/tmp}/corne-mic-volume"
cur=$(/usr/bin/osascript -e 'input volume of (get volume settings)')
if [ "$cur" -gt 0 ]; then
  echo "$cur" > "$STATE"
  /usr/bin/osascript -e 'set volume input volume 0' -e 'display notification "Микрофон выключен" with title "Corne"'
else
  prev=$(cat "$STATE" 2>/dev/null || echo 75)
  [ "$prev" -gt 0 ] || prev=75
  /usr/bin/osascript -e "set volume input volume $prev" -e 'display notification "Микрофон включён" with title "Corne"'
fi
