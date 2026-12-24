#!/usr/bin/env bash

# Requires being signed in to the App Store. Keeps going if one app fails.
status=0

# Unsplash Wallpapers
mas get 1284863847 || status=1

# Keynote
mas get 361285480 || status=1

# Numbers
mas get 361304891 || status=1

# Pages
mas get 361309726 || status=1

# Xcode (last because it's a large download)
mas get 497799835 || status=1

exit "${status}"
