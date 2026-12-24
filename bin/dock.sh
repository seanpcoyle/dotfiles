#!/usr/bin/env bash

# Rebuild the Dock, skipping anything that isn't installed

items=(
  "/Applications/Spark Desktop.app"
  "/Applications/Google Chrome.app"
  "/Applications/Ghostty.app"
  "/Applications/Claude.app"
  "/System/Applications/Calendar.app"
  "/Applications/Visual Studio Code.app"
  "/Applications/Slack.app"
  "/Applications/Linear.app"
  "/Applications/WhatsApp.app"
  "/System/Applications/Messages.app"
  "/System/Applications/Music.app"
  "/Applications/Xcode.app/Contents/Developer/Applications/Simulator.app"
  "/Applications/Sublime Text.app"
  "/Applications"
  "${HOME}/Downloads"
)

dockutil --remove all --no-restart

for item in "${items[@]}"; do
  if [[ -e "${item}" ]]; then
    dockutil --add "${item}" --no-restart
  else
    echo "Not adding to the Dock (not installed): ${item}"
  fi
done

killall Dock
