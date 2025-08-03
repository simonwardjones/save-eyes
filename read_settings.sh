#!/bin/bash

# Read settings directly from defaults (no fallback/defaults)
interval=$(defaults read com.example.SaveEyes "breakInterval" 2>/dev/null)
duration=$(defaults read com.example.SaveEyes "breakDuration" 2>/dev/null)
strict_mode=$(defaults read com.example.SaveEyes "strictMode" 2>/dev/null)
exit_phrase=$(defaults read com.example.SaveEyes "exitPhrase" 2>/dev/null)

# Format strict mode
if [ "$strict_mode" = "1" ] || [ "$strict_mode" = "true" ]; then
    strict_status="enabled"
else
    strict_status="disabled"
fi

# Print settings in a formatted way
echo "SaveEyes Settings:"
echo "-----------------"
printf "Break interval: %d minutes (after this time, a break will start)\n" "$interval"
printf "Break duration: %d seconds (how long each break lasts)\n" "$duration"
printf "Strict mode: %s\n" "$strict_status"

if [ "$strict_mode" = "1" ] || [ "$strict_mode" = "true" ]; then
    printf "Exit phrase: \"%s\" (type this to end a break early)\n" "$exit_phrase"
fi
