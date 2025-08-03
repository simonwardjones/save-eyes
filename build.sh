#!/bin/bash

echo "Closing existing instances..."
killall SaveEyes 2>/dev/null

echo "Cleaning up previous settings..."
defaults delete com.example.SaveEyes 2>/dev/null

echo "Building SaveEyes..."

# Create necessary directories
mkdir -p SaveEyes.app/Contents/MacOS

# Compile main app
swiftc -o SaveEyes.app/Contents/MacOS/SaveEyes \
    SaveEyes/*.swift \
    -framework AppKit \
    -framework SwiftUI \
    -framework CoreServices

if [ $? -ne 0 ]; then
    echo "Build failed!"
    exit 1
fi

# Create Info.plist for main app
cat > SaveEyes.app/Contents/Info.plist << EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleIdentifier</key>
    <string>com.example.SaveEyes</string>
    <key>CFBundleName</key>
    <string>SaveEyes</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleIconFile</key>
    <string>AppIcon</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0</string>
    <key>LSMinimumSystemVersion</key>
    <string>11.0</string>
    <key>LSUIElement</key>
    <true/>
    <key>NSSupportsAutomaticTermination</key>
    <false/>
    <key>NSSupportsSuddenTermination</key>
    <false/>
    <key>NSPrincipalClass</key>
    <string>NSApplication</string>
</dict>
</plist>
EOF

# Create PkgInfo file
echo "APPL????" > SaveEyes.app/Contents/PkgInfo

# Set executable permissions
chmod +x SaveEyes.app/Contents/MacOS/SaveEyes

# Create app icon
echo "🎨 Creating app icon..."
mkdir -p SaveEyes.app/Contents/Resources
cp SaveEyes.app/Contents/Resources/AppIcon.svg SaveEyes.app/Contents/Resources/AppIcon.icns

echo "✅ Build successful!"

echo "Removing existing installation..."
rm -rf "/Applications/SaveEyes.app"

echo "Installing to Applications folder..."
cp -R SaveEyes.app "/Applications/"

echo "Adding to Login Items..."
osascript -e '
tell application "System Events"
    if not (exists login item "SaveEyes") then
        make login item at end with properties {name:"SaveEyes", path:"/Applications/SaveEyes.app", hidden:false}
    end if
end tell' > /dev/null 2>&1

if [ $? -eq 0 ]; then
    echo "Successfully added to Login Items"
else
    echo "Warning: Could not add to Login Items. You may need to add it manually in System Settings."
fi

echo "Launching SaveEyes..."
echo "App launch log:"
open "/Applications/SaveEyes.app"

echo "Done! SaveEyes should now be running in your menu bar and will start automatically at login."
