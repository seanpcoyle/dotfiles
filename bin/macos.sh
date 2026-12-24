#!/usr/bin/env bash

# Customized from https://mths.be/dotfiles
# ~/.macos — https://mths.be/macos

# Close any open System Settings panes, to prevent them from overriding
# settings we’re about to change
killall 'System Settings' 2>/dev/null || true

# Ask for the administrator password upfront
sudo -v

# Keep-alive: update existing `sudo` time stamp until `macos.sh` has finished
while true; do sudo -n true; sleep 60; kill -0 "$$" || exit; done 2>/dev/null &

###############################################################################
# General UI/UX                                                               #
###############################################################################

# Set the computer name, and the name used on the local network
sudo scutil --set ComputerName "SeanBookPro"
sudo scutil --set LocalHostName "SeanBookPro"

# Set the sidebar icon size to "small"
defaults write NSGlobalDomain NSTableViewDefaultSizeMode -int 1

###############################################################################
# Dock                                                                        #
###############################################################################

# Set the dock icon size
defaults write com.apple.dock tilesize -int 70

# Magnify icons on hover
defaults write com.apple.dock magnification -bool true
defaults write com.apple.dock largesize -int 77

# Do not show recent apps in the dock
defaults write com.apple.dock show-recents -bool false

# Keep the Dock visible at the bottom of the screen
defaults write com.apple.dock autohide -bool false
defaults write com.apple.dock orientation -string "bottom"

# Open Quick Note from the bottom right hot corner
defaults write com.apple.dock wvous-br-corner -int 14
defaults write com.apple.dock wvous-br-modifier -int 0

# Minimize open apps into their application's icon
defaults write com.apple.dock minimize-to-application -bool true

###############################################################################
# Finder                                                                      #
###############################################################################

# Use list view by default
defaults write com.apple.finder FXPreferredViewStyle -string "Nlsv"

# Open new windows in the home folder
defaults write com.apple.finder NewWindowTarget -string "PfHm"
defaults write com.apple.finder NewWindowTargetPath -string "file://${HOME}/"

# Show the status bar, but not the path bar
defaults write com.apple.finder ShowStatusBar -bool true
defaults write com.apple.finder ShowPathbar -bool false

# Don't force all file extensions or hidden files to show
defaults write NSGlobalDomain AppleShowAllExtensions -bool false
defaults write com.apple.finder AppleShowAllFiles -bool false

# Sort folders with files, not on top
defaults write com.apple.finder _FXSortFoldersFirst -bool false

# Search the whole Mac by default
defaults write com.apple.finder FXDefaultSearchScope -string "SCev"

# Don't hide windows when clicking the wallpaper
defaults write com.apple.WindowManager EnableStandardClickToShowDesktop -bool false

###############################################################################
# Screen                                                                      #
###############################################################################

# Start the screen saver after 5 minutes
defaults -currentHost write com.apple.screensaver idleTime -int 300

# Save screenshots to the clipboard
defaults write com.apple.screencapture target clipboard

# Use PNG and keep window shadows in screenshots
defaults write com.apple.screencapture type -string "png"
defaults write com.apple.screencapture disable-shadow -bool false

###############################################################################
# Status bar                                                                  #
###############################################################################

# Show battery percentage in the status bar
defaults -currentHost write com.apple.controlcenter BatteryShowPercentage -bool true

# Show month, day of week, and seconds on status bar clock
defaults write com.apple.menuextra.clock "ShowAMPM" -bool true
defaults write com.apple.menuextra.clock "ShowDayOfMonth" -bool true
defaults write com.apple.menuextra.clock "ShowDayOfWeek" -bool true
defaults write com.apple.menuextra.clock "ShowDate" -bool true
defaults write com.apple.menuextra.clock "ShowSeconds" -bool true

###############################################################################
# Keyboard                                                                    #
###############################################################################

# Set a blazingly fast keyboard repeat rate
defaults write NSGlobalDomain KeyRepeat -int 2
defaults write NSGlobalDomain InitialKeyRepeat -int 15

# Show the accent menu when holding a key
defaults write NSGlobalDomain ApplePressAndHoldEnabled -bool true

# Correct and format text while typing
defaults write NSGlobalDomain NSAutomaticSpellingCorrectionEnabled -bool true
defaults write NSGlobalDomain WebAutomaticSpellingCorrectionEnabled -bool true
defaults write NSGlobalDomain NSAutomaticQuoteSubstitutionEnabled -bool true
defaults write NSGlobalDomain NSAutomaticDashSubstitutionEnabled -bool true
defaults write NSGlobalDomain NSAutomaticCapitalizationEnabled -bool true
defaults write NSGlobalDomain NSAutomaticPeriodSubstitutionEnabled -bool true

# Use F1, F2, etc. as standard function keys
defaults write NSGlobalDomain com.apple.keyboard.fnState -bool true

# Open Spotlight with Command-Space
defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add 64 \
  '<dict><key>enabled</key><true/><key>value</key><dict><key>parameters</key><array><integer>32</integer><integer>49</integer><integer>1048576</integer></array><key>type</key><string>standard</string></dict></dict>'

###############################################################################
# Trackpad and mouse                                                          #
###############################################################################

# Turn off natural scrolling (applies to both)
defaults write NSGlobalDomain com.apple.swipescrolldirection -bool false

# Set trackpad speed
defaults write NSGlobalDomain com.apple.trackpad.scaling -float 0.875

# Turn off tap to click and three-finger drag, for built-in and Bluetooth trackpads
for trackpad in com.apple.AppleMultitouchTrackpad com.apple.driver.AppleBluetoothMultitouch.trackpad; do
  defaults write "${trackpad}" Clicking -bool false
  defaults write "${trackpad}" TrackpadThreeFingerDrag -bool false
done

# Set mouse speed
defaults write -g com.apple.mouse.scaling 2

# Disable "shake to find mouse"
defaults write NSGlobalDomain CGDisableCursorLocationMagnification -bool true

# Enable right click on Apple Mouse
defaults write com.apple.driver.AppleBluetoothMultitouch.mouse MouseButtonMode TwoButton

###############################################################################
# System Updates                                                              #
###############################################################################

# Automatically install MacOS updates
sudo defaults write /Library/Preferences/com.apple.SoftwareUpdate AutomaticallyInstallMacOSUpdates -boolean true

# Automatically install App Store updates
sudo defaults write /Library/Preferences/com.apple.commerce.plist AutoUpdate -bool true

# Check for software updates daily, not just once per week
defaults write com.apple.SoftwareUpdate ScheduleFrequency -int 1

###############################################################################
# Default apps                                                                #
###############################################################################

# macOS may ask to confirm the browser
if command -v duti >/dev/null; then
  duti -s com.google.Chrome http
  duti -s com.readdle.SparkDesktop mailto
fi

###############################################################################
# Apps                                                                        #
###############################################################################

# CleanShot X: hide desktop icons in captures
defaults write pl.maketheweb.cleanshotx captureWithoutDesktopIcons -bool true

# CleanShot X: highlight clicks and hide the cursor in recordings
defaults write pl.maketheweb.cleanshotx highlightClicks -bool true
defaults write pl.maketheweb.cleanshotx showCursorOnRecordings -bool false

# CleanShot X: GIF frame rate and maximum size
defaults write pl.maketheweb.cleanshotx gifFPS -int 15
defaults write pl.maketheweb.cleanshotx gifMaxSize -int 1200

# Xcode: turn off the minimap and predictive code completion
defaults write com.apple.dt.Xcode DVTTextShowMinimap -bool false
defaults write com.apple.dt.Xcode DVTTextEnablePredictiveCompletion -bool false

# Calendar: turn on time zone support
defaults write com.apple.iCal "TimeZone support enabled" -bool true

###############################################################################
# Misc                                                                        #
###############################################################################

# Turn off Apple's personalized ads
defaults write com.apple.AdLib allowApplePersonalizedAdvertising -bool false

# Turn off AirPlay Receiver ("Reciever" is Apple's spelling)
defaults -currentHost write com.apple.controlcenter AirplayRecieverEnabled -bool false

# Disable the “Are you sure you want to open this application?” dialog
defaults write com.apple.LaunchServices LSQuarantine -bool false

# Start Unsplash on startup and update all screens, updating daily
defaults write com.unsplash.Wallpapers LaunchOnStartup -bool true
defaults write com.unsplash.Wallpapers UpdateAllScreensEnabled -bool true
defaults write com.unsplash.Wallpapers UpdateFrequency -int 0

echo "Done. Note that some of these changes require a logout/restart to take effect."
