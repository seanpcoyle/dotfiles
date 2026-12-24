#!/usr/bin/env bash

# Requires being signed in to the App Store. Keeps going if one app fails.

# shellcheck source=bin/lib.sh
source "$(dirname "$0")/lib.sh"

status=0

get() {
  log "Getting $2 from the App Store"
  mas get "$1" || { log "FAILED: $2"; status=1; }
}

get 1284863847 "Unsplash Wallpapers"
get 361285480 "Keynote"
get 361304891 "Numbers"
get 361309726 "Pages"
get 497799835 "Xcode (this is a large download)"

if [[ "${status}" != 0 ]]; then
  log "Check that you're signed in to the App Store"
fi

exit "${status}"
