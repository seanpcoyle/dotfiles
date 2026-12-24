#!/usr/bin/env bash

# Settings for installed apps. Runs after everything is installed, and skips missing apps.

# shellcheck source=bin/lib.sh
source "$(dirname "$0")/lib.sh"

installed() {
  [[ -e "/Applications/$1.app" ]] || { log "Skipping $1 (not installed)"; return 1; }
}

if installed "CleanShot X"; then
  log "CleanShot X: hide desktop icons in captures"
  defaults write pl.maketheweb.cleanshotx captureWithoutDesktopIcons -bool true

  log "CleanShot X: highlight clicks and hide the cursor in recordings"
  defaults write pl.maketheweb.cleanshotx highlightClicks -bool true
  defaults write pl.maketheweb.cleanshotx showCursorOnRecordings -bool false

  log "CleanShot X: set the GIF frame rate and maximum size"
  defaults write pl.maketheweb.cleanshotx gifFPS -int 15
  defaults write pl.maketheweb.cleanshotx gifMaxSize -int 1200
fi

if installed "Xcode"; then
  log "Xcode: turn off the minimap and predictive code completion"
  defaults write com.apple.dt.Xcode DVTTextShowMinimap -bool false
  defaults write com.apple.dt.Xcode DVTTextEnablePredictiveCompletion -bool false
fi

if installed "Unsplash Wallpapers"; then
  # macOS creates this app's settings folder the first time it opens
  container="${HOME}/Library/Containers/com.unsplash.Wallpapers/Data/Library/Preferences"

  if [[ ! -d "${container}" ]]; then
    log "Unsplash: opening it for the first time (waits up to 30 seconds)"
    open -gj -a "Unsplash Wallpapers"
    for _ in {1..30}; do
      [[ -d "${container}" ]] && break
      sleep 1
    done
  fi

  # Close it so that it doesn't overwrite the settings, then reopen it
  killall "Unsplash Wallpapers" 2>/dev/null || true
  sleep 1

  log "Unsplash: update all screens, daily"
  defaults write com.unsplash.Wallpapers UpdateAllScreensEnabled -bool true
  defaults write com.unsplash.Wallpapers UpdateFrequency -int 0

  open -gj -a "Unsplash Wallpapers"
fi

if installed "Google Chrome"; then
  # Chrome installs extensions listed here the next time it opens, and asks to enable them
  log "Chrome: add the 1Password extension"
  extensions="${HOME}/Library/Application Support/Google/Chrome/External Extensions"
  mkdir -p "${extensions}"
  echo '{ "external_update_url": "https://clients2.google.com/service/update2/crx" }' \
    > "${extensions}/aeblfdkhhhdcdjpifhhbdiojplfjncoa.json"
fi

# Default apps. macOS may ask to confirm the browser.
if command -v duti >/dev/null; then
  if installed "Google Chrome"; then
    log "Making Chrome the default browser"
    duti -s com.google.Chrome http
  fi

  if installed "Spark Desktop"; then
    log "Making Spark the default email app"
    duti -s com.readdle.SparkDesktop mailto
  fi
fi
