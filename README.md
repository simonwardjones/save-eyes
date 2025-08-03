# Save Eyes

A simple macOS menu bar application that helps protect your eyes by reminding you to take regular breaks. The app shows a full-screen popup at configurable intervals to remind you to rest your eyes.

## Features

- Lives in the macOS menu bar
- Configurable reminder intervals (default: 20 minutes)
- Configurable break duration (default: 20 seconds)
- Strict mode with customizable exit phrase
- Preview break functionality
- Pause and resume timer
- Displays countdown timer in menu bar
- Launches automatically at login

## Setup Instructions

### Using Command Line (Recommended)
1. Clone this repository
2. Open Terminal and navigate to the project directory
3. Run the build script:
   ```bash
   ./build.sh
   ```
   This will build the app, install it to your Applications folder, and add it to login items automatically.

Note: You need Xcode Command Line Tools installed:
```bash
xcode-select --install
```

### Using Xcode
1. Clone this repository
2. Open `SaveEyes.xcodeproj` in Xcode
3. Build and run the project (⌘+R)

## Uninstalling

To remove SaveEyes completely:
1. Run the uninstall script:
   ```bash
   ./uninstall.sh
   ```
   This will:
   - Close the app
   - Remove it from Applications
   - Remove it from Login Items

## Developer Notes

### Architecture Overview

The app is built using a hybrid of AppKit and SwiftUI:

- **AppDelegate.swift**: Main application controller
  - Manages menu bar item and timer logic
  - Handles break window presentation
  - Controls application lifecycle
  - Manages settings persistence

- **Views**:
  - **TimerView.swift**: Menu bar popover interface
    - Shows countdown timer
    - Contains pause/preview controls
    - Access to settings

  - **BreakView.swift**: Full-screen break interface
    - Displays break message
    - Handles strict mode text input
    - Skip break functionality

  - **SettingsView.swift**: Configuration interface
    - Break interval/duration settings
    - Strict mode toggle
    - Exit phrase customization

### Technical Details

- **Menu Bar Integration**: Uses `NSStatusItem` for the menu bar icon
- **Window Management**: `NSWindow` with `screenSaver` level for breaks
- **State Management**: Combination of `@State` and `@Binding` for view state
- **Timer System**: `Timer.scheduledTimer` for countdown and breaks
- **Login Item**: Uses AppleScript to add app to system login items
- **Build System**: Custom shell script for CLI building and installation

### Requirements

- Swift 5
- SwiftUI
- macOS 11.0+
- AppKit Framework
- CoreServices Framework

### Build Process

The `build.sh` script:
1. Compiles Swift sources
2. Creates app bundle structure
3. Configures Info.plist
4. Installs to Applications
5. Sets up login item

### Design Decisions

1. **Hybrid Framework Approach**:
   - SwiftUI for modern, declarative UI
   - AppKit for system integration and window management

2. **Menu Bar vs Dock**:
   - Menu bar app for minimal interference
   - No dock icon (LSUIElement = true)

3. **Break Window**:
   - Screen saver level for maximum visibility
   - Prevents window being hidden

4. **Settings Storage**:
   - Stored in UserDefaults
   - Persists between app restarts
   - Accessible via CLI (see below)

### Viewing Settings from CLI

You can view and modify settings using the macOS `defaults` command:

1. View all settings:
   ```bash
   defaults read com.example.SaveEyes
   ```

2. View individual settings:
   ```bash
   # Break interval (in minutes)
   defaults read com.example.SaveEyes breakInterval

   # Break duration (in seconds)
   defaults read com.example.SaveEyes breakDuration

   # Strict mode (1 = enabled, 0 = disabled)
   defaults read com.example.SaveEyes strictMode
   ```

3. Using the provided script:
   ```bash
   ./read_settings.sh
   ```
   This shows a formatted view of all settings.

4. Modify settings:
   ```bash
   # Set break interval to 30 minutes
   defaults write com.example.SaveEyes breakInterval 30

   # Set break duration to 15 seconds
   defaults write com.example.SaveEyes breakDuration 15

   # Enable strict mode
   defaults write com.example.SaveEyes strictMode -bool true
   ```

Settings are stored in `~/Library/Preferences/com.example.SaveEyes.plist`
