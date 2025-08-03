#!/bin/bash

echo "Starting SaveEyes uninstallation..."

echo "Closing SaveEyes..."
if pgrep -x "SaveEyes" > /dev/null; then
    killall SaveEyes 2>/dev/null
    if [ $? -eq 0 ]; then
        echo "Successfully closed SaveEyes"
    else
        echo "Warning: Could not close SaveEyes. It may have already been closed."
    fi
else
    echo "SaveEyes is not running"
fi

echo "Removing from Applications folder..."
if [ -d "/Applications/SaveEyes.app" ]; then
    rm -rf "/Applications/SaveEyes.app"
    if [ $? -eq 0 ]; then
        echo "Successfully removed from Applications"
    else
        echo "Error: Could not remove from Applications. You may need to run with sudo."
        exit 1
    fi
else
    echo "SaveEyes is not installed in Applications"
fi

echo "Removing from Login Items..."
osascript -e '
tell application "System Events"
    if exists login item "SaveEyes" then
        delete login item "SaveEyes"
        return "Successfully removed from Login Items"
    else
        return "SaveEyes was not in Login Items"
    end if
end tell' 2>/dev/null || echo "Warning: Could not access Login Items"

echo "Done! SaveEyes has been completely uninstalled."
