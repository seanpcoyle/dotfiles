#!/usr/bin/env bash

# Settings for installed apps. Runs after everything is installed, and skips missing apps.

installed() {
  [[ -e "/Applications/$1.app" ]] || { echo "Skipping settings (not installed): $1"; return 1; }
}

if installed "CleanShot X"; then
  # Hide desktop icons in captures
  defaults write pl.maketheweb.cleanshotx captureWithoutDesktopIcons -bool true

  # Highlight clicks and hide the cursor in recordings
  defaults write pl.maketheweb.cleanshotx highlightClicks -bool true
  defaults write pl.maketheweb.cleanshotx showCursorOnRecordings -bool false

  # GIF frame rate and maximum size
  defaults write pl.maketheweb.cleanshotx gifFPS -int 15
  defaults write pl.maketheweb.cleanshotx gifMaxSize -int 1200
fi

if installed "Xcode"; then
  # Turn off the minimap and predictive code completion
  defaults write com.apple.dt.Xcode DVTTextShowMinimap -bool false
  defaults write com.apple.dt.Xcode DVTTextEnablePredictiveCompletion -bool false
fi

if installed "Unsplash Wallpapers"; then
  # macOS creates this app's settings folder the first time it opens
  container="${HOME}/Library/Containers/com.unsplash.Wallpapers/Data/Library/Preferences"

  if [[ ! -d "${container}" ]]; then
    open -gj -a "Unsplash Wallpapers"
    for _ in {1..30}; do
      [[ -d "${container}" ]] && break
      sleep 1
    done
  fi

  # Close it so that it doesn't overwrite the settings, then reopen it
  killall "Unsplash Wallpapers" 2>/dev/null || true
  sleep 1

  # Update all screens, daily
  defaults write com.unsplash.Wallpapers UpdateAllScreensEnabled -bool true
  defaults write com.unsplash.Wallpapers UpdateFrequency -int 0

  open -gj -a "Unsplash Wallpapers"
fi

# Default apps. macOS may ask to confirm the browser.
if command -v duti >/dev/null; then
  if installed "Google Chrome"; then duti -s com.google.Chrome http; fi
  if installed "Spark Desktop"; then duti -s com.readdle.SparkDesktop mailto; fi
fi
