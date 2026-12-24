#!/usr/bin/env bash

# Customized from https://mths.be/dotfiles
# ~/.macos — https://mths.be/macos

# shellcheck source=bin/lib.sh
source "$(dirname "$0")/lib.sh"

log "Closing System Settings, so that it doesn't override these settings"
killall 'System Settings' 2>/dev/null || true

log "Asking for your Mac password, if needed"
sudo -v

# Keep sudo active until this script finishes
while true; do sudo -n true; sleep 60; kill -0 "$$" || exit; done >/dev/null 2>&1 </dev/null &

###############################################################################
# General UI/UX                                                               #
###############################################################################

log "Set the computer name, and the name used on the local network"
sudo scutil --set ComputerName "SeanBookPro"
sudo scutil --set LocalHostName "SeanBookPro"

log "Set the sidebar icon size to \"small\""
defaults write NSGlobalDomain NSTableViewDefaultSizeMode -int 1

###############################################################################
# Dock                                                                        #
###############################################################################

log "Set the dock icon size"
defaults write com.apple.dock tilesize -int 70

log "Magnify icons on hover"
defaults write com.apple.dock magnification -bool true
defaults write com.apple.dock largesize -int 77

log "Do not show recent apps in the dock"
defaults write com.apple.dock show-recents -bool false

log "Keep the Dock visible at the bottom of the screen"
defaults write com.apple.dock autohide -bool false
defaults write com.apple.dock orientation -string "bottom"

log "Open Quick Note from the bottom right hot corner"
defaults write com.apple.dock wvous-br-corner -int 14
defaults write com.apple.dock wvous-br-modifier -int 0

log "Minimize open apps into their application's icon"
defaults write com.apple.dock minimize-to-application -bool true

###############################################################################
# Finder                                                                      #
###############################################################################

log "Use list view by default"
defaults write com.apple.finder FXPreferredViewStyle -string "Nlsv"

log "Open new windows in the home folder"
defaults write com.apple.finder NewWindowTarget -string "PfHm"
defaults write com.apple.finder NewWindowTargetPath -string "file://${HOME}/"

log "Show the status bar, but not the path bar"
defaults write com.apple.finder ShowStatusBar -bool true
defaults write com.apple.finder ShowPathbar -bool false

log "Don't force all file extensions or hidden files to show"
defaults write NSGlobalDomain AppleShowAllExtensions -bool false
defaults write com.apple.finder AppleShowAllFiles -bool false

log "Sort folders with files, not on top"
defaults write com.apple.finder _FXSortFoldersFirst -bool false

log "Search the whole Mac by default"
defaults write com.apple.finder FXDefaultSearchScope -string "SCev"

log "Don't hide windows when clicking the wallpaper"
defaults write com.apple.WindowManager EnableStandardClickToShowDesktop -bool false

###############################################################################
# Screen                                                                      #
###############################################################################

log "Start the screen saver after 5 minutes"
defaults -currentHost write com.apple.screensaver idleTime -int 300

log "Save screenshots to the clipboard"
defaults write com.apple.screencapture target clipboard

log "Use PNG and keep window shadows in screenshots"
defaults write com.apple.screencapture type -string "png"
defaults write com.apple.screencapture disable-shadow -bool false

###############################################################################
# Status bar                                                                  #
###############################################################################

log "Show battery percentage in the status bar"
defaults -currentHost write com.apple.controlcenter BatteryShowPercentage -bool true

log "Show month, day of week, and seconds on status bar clock"
defaults write com.apple.menuextra.clock "ShowAMPM" -bool true
defaults write com.apple.menuextra.clock "ShowDayOfMonth" -bool true
defaults write com.apple.menuextra.clock "ShowDayOfWeek" -bool true
defaults write com.apple.menuextra.clock "ShowDate" -bool true
defaults write com.apple.menuextra.clock "ShowSeconds" -bool true

###############################################################################
# Keyboard                                                                    #
###############################################################################

log "Set a blazingly fast keyboard repeat rate"
defaults write NSGlobalDomain KeyRepeat -int 2
defaults write NSGlobalDomain InitialKeyRepeat -int 15

log "Show the accent menu when holding a key"
defaults write NSGlobalDomain ApplePressAndHoldEnabled -bool true

log "Correct and format text while typing"
defaults write NSGlobalDomain NSAutomaticSpellingCorrectionEnabled -bool true
defaults write NSGlobalDomain WebAutomaticSpellingCorrectionEnabled -bool true
defaults write NSGlobalDomain NSAutomaticQuoteSubstitutionEnabled -bool true
defaults write NSGlobalDomain NSAutomaticDashSubstitutionEnabled -bool true
defaults write NSGlobalDomain NSAutomaticCapitalizationEnabled -bool true
defaults write NSGlobalDomain NSAutomaticPeriodSubstitutionEnabled -bool true

log "Use F1, F2, etc. as standard function keys"
defaults write NSGlobalDomain com.apple.keyboard.fnState -bool true

log "Open Spotlight with Command-Space"
defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add 64 \
  '<dict><key>enabled</key><true/><key>value</key><dict><key>parameters</key><array><integer>32</integer><integer>49</integer><integer>1048576</integer></array><key>type</key><string>standard</string></dict></dict>'

###############################################################################
# Trackpad and mouse                                                          #
###############################################################################

log "Turn off natural scrolling (applies to both)"
defaults write NSGlobalDomain com.apple.swipescrolldirection -bool false

log "Set trackpad speed"
defaults write NSGlobalDomain com.apple.trackpad.scaling -float 0.875

log "Turn off tap to click and three-finger drag, for built-in and Bluetooth trackpads"
for trackpad in com.apple.AppleMultitouchTrackpad com.apple.driver.AppleBluetoothMultitouch.trackpad; do
  defaults write "${trackpad}" Clicking -bool false
  defaults write "${trackpad}" TrackpadThreeFingerDrag -bool false
done

log "Set mouse speed"
defaults write -g com.apple.mouse.scaling 2

log "Disable \"shake to find mouse\""
defaults write NSGlobalDomain CGDisableCursorLocationMagnification -bool true

log "Enable right click on Apple Mouse"
defaults write com.apple.driver.AppleBluetoothMultitouch.mouse MouseButtonMode TwoButton

###############################################################################
# System Updates                                                              #
###############################################################################

log "Automatically install MacOS updates"
sudo defaults write /Library/Preferences/com.apple.SoftwareUpdate AutomaticallyInstallMacOSUpdates -boolean true

log "Automatically install App Store updates"
sudo defaults write /Library/Preferences/com.apple.commerce.plist AutoUpdate -bool true

log "Check for software updates daily, not just once per week"
defaults write com.apple.SoftwareUpdate ScheduleFrequency -int 1

###############################################################################
# Misc                                                                        #
###############################################################################

log "Calendar: turn on time zone support"
defaults write com.apple.iCal "TimeZone support enabled" -bool true

log "Turn off Apple's personalized ads"
defaults write com.apple.AdLib allowApplePersonalizedAdvertising -bool false

log "Turn off AirPlay Receiver (\"Reciever\" is Apple's spelling)"
defaults -currentHost write com.apple.controlcenter AirplayRecieverEnabled -bool false

log "Turn off the warning about opening downloaded apps"
defaults write com.apple.LaunchServices LSQuarantine -bool false

###############################################################################
# Apply                                                                       #
###############################################################################

log "Apply the settings now, where macOS allows it (such as scroll direction)"
activate_settings=/System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings
if [[ -x "${activate_settings}" ]]; then
  "${activate_settings}" -u || log "Couldn't apply them now. Log out and back in instead."
else
  log "This version of macOS can't apply them now. Log out and back in instead."
fi
killall Finder SystemUIServer 2>/dev/null || true

log "Log out and back in to be sure that everything has taken effect"
