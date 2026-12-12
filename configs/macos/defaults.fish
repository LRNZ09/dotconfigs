# The macOS settings I keep on every Mac, personal and work, as defaults
# writes. I picked them one by one on 2026-12-12 from the old Mac's settings.
#
# Run it once on a new Mac, with Safari, Mail, Calendar and Music quit:
#   fish configs/macos/defaults.fish
# The last four lines restart the Dock, Finder and the menu bar. Then log out
# and back in once: the keyboard, quote and language settings need it.
#
# The Razer line acts only while that keyboard model (vendor 5426, product
# 614) is connected. Safari's and Mail's lines need Full Disk Access for the
# terminal. The quote lines use fish quoting and do not run in bash or zsh.

# --- Appearance and windows
defaults write -g AppleScrollerPagingBehavior -bool true  # Click in the scroll bar jumps to the clicked spot
defaults write -g AppleWindowTabbingMode -string always  # Always prefer tabs when opening documents
defaults write -g NSCloseAlwaysConfirmsChanges -bool true  # Ask to keep changes when closing documents

# --- Keyboard and text input
defaults write -g KB_DoubleQuoteOption -string '"abc"'  # Double quote style set to straight quotes in Keyboard settings
defaults write -g KB_SingleQuoteOption -string '\'abc\''  # Single quote style set to straight quotes in Keyboard settings
defaults write -g NSUserQuotesArray -array '<string>"</string>' '<string>"</string>' '<string>\'</string>' '<string>\'</string>'  # Smart quote substitution inserts straight quotes
defaults -currentHost write -g com.apple.keyboard.modifiermapping.5426-614-0 -array '<dict><key>HIDKeyboardModifierMappingDst</key><integer>30064771302</integer><key>HIDKeyboardModifierMappingSrc</key><integer>30064771303</integer></dict>' '<dict><key>HIDKeyboardModifierMappingDst</key><integer>30064771299</integer><key>HIDKeyboardModifierMappingSrc</key><integer>30064771298</integer></dict>' '<dict><key>HIDKeyboardModifierMappingDst</key><integer>30064771072</integer><key>HIDKeyboardModifierMappingSrc</key><integer>280379760050179</integer></dict>' '<dict><key>HIDKeyboardModifierMappingDst</key><integer>30064771303</integer><key>HIDKeyboardModifierMappingSrc</key><integer>30064771302</integer></dict>' '<dict><key>HIDKeyboardModifierMappingDst</key><integer>30064771298</integer><key>HIDKeyboardModifierMappingSrc</key><integer>30064771299</integer></dict>' '<dict><key>HIDKeyboardModifierMappingDst</key><integer>30064771072</integer><key>HIDKeyboardModifierMappingSrc</key><integer>1095216660483</integer></dict>'  # One external keyboard model: swap Option and Command, fn does nothing

# --- Language and region
defaults write -g AppleLanguages -array en-US de-CH fr-CH it-CH zh-Hans-CH  # Preferred languages: English, German, French, Italian, Simplified Chinese

# --- Sound
defaults write -g com.apple.sound.beep.feedback -int 1  # Play feedback sound when volume is changed

# --- Mouse and scrolling
defaults write -g com.apple.mouse.linear -bool true  # Turn off mouse pointer acceleration

# --- Dock, Mission Control and hot corners
defaults write com.apple.dock magnification -bool true  # Magnify Dock icons on hover
defaults write com.apple.dock minimize-to-application -bool true  # Minimize windows into their app icon
defaults write com.apple.dock mru-spaces -bool false  # Do not rearrange Spaces by most recent use
defaults write com.apple.dock expose-group-apps -bool true  # Group windows by app in Mission Control

# --- Menu bar and Control Center
defaults write com.apple.menuextra.clock IsAnalog -bool true  # Show an analog clock in the menu bar
defaults -currentHost write com.apple.controlcenter BatteryShowPercentage -bool true  # Show battery percentage in the menu bar
defaults -currentHost write com.apple.Spotlight MenuItemHidden -bool true  # Hide the Spotlight icon from the menu bar
defaults write com.apple.Siri StatusMenuVisible -bool false  # Hide the Siri icon in the menu bar

# --- Finder
defaults write -g AppleShowAllExtensions -bool true  # Show all filename extensions
defaults write com.apple.finder AppleShowAllFiles -bool true  # Show hidden files in Finder
defaults write com.apple.finder FXDefaultSearchScope -string SCcf  # Search the current folder by default
defaults write com.apple.finder FXRemoveOldTrashItems -bool true  # Remove items from the Trash after 30 days
defaults write com.apple.finder ShowHardDrivesOnDesktop -bool true  # Show internal hard disks on the desktop
defaults write com.apple.finder ShowMountedServersOnDesktop -bool true  # Show connected servers on the desktop
defaults write com.apple.finder ShowPathbar -bool true  # Show the path bar in Finder windows
defaults write com.apple.finder _FXShowPosixPathInTitle -bool true  # Show the full folder path in the Finder title bar
defaults write com.apple.finder _FXSortFoldersFirst -bool true  # Keep folders on top when sorting by name in windows
defaults write com.apple.finder _FXSortFoldersFirstOnDesktop -bool true  # Keep folders on top when sorting on the desktop
defaults write com.apple.finder _FXEnableColumnAutoSizing -bool true  # Auto-size column widths in Finder column view
defaults write com.apple.finder QLHidePanelOnDeactivate -bool true  # Hide the Quick Look panel when Finder is not active
defaults write com.apple.desktopservices DSDontWriteNetworkStores -bool true  # Do not create .DS_Store files on network volumes

# --- Screenshots
defaults write com.apple.screencapture target-screenshot -string clipboard  # Copy screenshots to the clipboard (per-type key in newer macOS)
defaults write com.apple.screencapture showsClicks -bool true  # Show mouse clicks in screen recordings

# --- Sharing
defaults -currentHost write com.apple.controlcenter AirplayReceiverEnabled -bool false  # Turn off AirPlay Receiver on this Mac

# --- Safari
defaults write com.apple.Safari ShowFullURLInSmartSearchField -bool true  # Show the full website address in the Safari address bar
defaults write com.apple.Safari AlwaysShowTabBar -bool true  # Always show the Safari tab bar, even with one tab
defaults write com.apple.Safari NewTabBehavior -int 1  # Safari new tabs open with an empty page
defaults write com.apple.Safari AlwaysRestoreSessionAtLaunch -bool true  # Safari opens with the windows from the last session
defaults write com.apple.Safari ExcludePrivateWindowWhenRestoringSessionAtLaunch -bool true  # Restore only non-private windows when Safari opens
defaults write com.apple.Safari AutoOpenSafeDownloads -bool false  # Do not open safe files automatically after Safari downloads them
defaults write com.apple.Safari ReadingListSaveArticlesOfflineAutomatically -bool true  # Save Reading List articles for offline reading automatically
defaults write com.apple.Safari IncludeDevelopMenu -bool true  # Show the Develop menu in Safari
defaults write com.apple.Safari.SandboxBroker ShowDevelopMenu -bool true  # Show the Safari Develop menu (sandbox helper copy of the setting)
defaults write com.apple.Safari WebKitDeveloperExtrasEnabledPreferenceKey -bool true  # Enable Web Inspector in Safari pages (legacy key)
defaults write com.apple.Safari WebKitPreferences.developerExtrasEnabled -bool true  # Enable Web Inspector in Safari pages
defaults write com.apple.Safari PrintHeadersAndFooters -bool false  # Do not print headers and footers from Safari
defaults write com.apple.Safari WebKitShouldPrintBackgroundsPreferenceKey -bool true  # Print web page backgrounds from Safari (legacy key)
defaults write com.apple.Safari WebKitPreferences.shouldPrintBackgrounds -bool true  # Print web page backgrounds from Safari
defaults write com.apple.Safari WebKitDefaultTextEncodingName -string utf-8  # Use UTF-8 as the Safari default text encoding (legacy key)
defaults write com.apple.Safari WebKitPreferences.defaultTextEncodingName -string utf-8  # Use UTF-8 as the Safari default text encoding

# --- Mail
defaults write com.apple.mail SendFormat -string Plain  # Compose Mail messages in plain text instead of rich text
defaults write com.apple.mail ConversationViewSortDescending -bool true  # Show the most recent message at the top of Mail conversations
defaults write com.apple.mail ShouldShowUnreadMessagesInBold -bool true  # Show unread Mail messages in bold
defaults write com.apple.mail ShowBccHeader -int 1  # Show the Bcc field in new Mail messages

# --- Calendar
defaults write com.apple.iCal CALPrefOverlayCalendarIdentifier -string chinese  # Show the Chinese calendar as an alternate calendar in Calendar
defaults write com.apple.iCal 'Show heat map in Year View' -bool true  # Show events as a heat map in Calendar Year view

# --- Music
defaults write com.apple.Music eqEnabled -bool true  # Turn on the Music equalizer
defaults write com.apple.Music eqName -string Loudness  # Use the Loudness equalizer preset in Music
defaults write com.apple.Music losslessEnabled -bool true  # Turn on Lossless audio in Music
defaults write com.apple.Music preferredDownloadAudioQuality -int 20  # Download Music songs at the highest lossless quality tier

# --- Other apps
defaults write com.apple.QuickTimePlayerX MGRecordingCompressionPresetIdentifier -string MGCompressionPresetMaximumQuality  # Record in QuickTime Player at Maximum quality instead of High
defaults write com.apple.DiskUtility SidebarShowAllDevices -bool true  # Show all devices, not only volumes, in the Disk Utility sidebar
defaults write com.apple.dt.Xcode IDEFileExtensionDisplayMode -int 1  # Show all file extensions in Xcode navigators

# --- Restart what reads these settings, then log out and back in once
killall Dock  # applies the Dock, hot corner and Mission Control lines
killall Finder  # applies the Finder lines
killall SystemUIServer  # applies the screenshot and menu bar lines
killall ControlCenter  # applies the clock and Control Center lines
