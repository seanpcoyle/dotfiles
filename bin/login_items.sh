#!/usr/bin/env bash

# Open these apps at login. macOS may ask to let the terminal control System Events.

# shellcheck source=bin/lib.sh
source "$(dirname "$0")/lib.sh"

apps=(
  "/Applications/Docker.app"
  "/Applications/Unsplash Wallpapers.app"
)

for app in "${apps[@]}"; do
  if [[ ! -e "${app}" ]]; then
    log "Skipping ${app} (not installed)"
    continue
  fi

  log "Opening ${app} at login"
  osascript - "${app}" <<'EOF' >/dev/null || log "FAILED: ${app}"
on run argv
  set appPath to item 1 of argv
  tell application "System Events"
    if appPath is not in (path of every login item) then
      make login item at end with properties {path:appPath, hidden:true}
    end if
  end tell
end run
EOF
done
