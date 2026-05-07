#!/bin/bash

# Path to your archive folder
WATCH_DIR="$HOME/Documents/Supply_Archive"
OUTLOOK_CMD="/usr/bin/flatpak run io.github.mahmoudbahaa.outlook_for_linux"

echo "Watching $WATCH_DIR for new supply plans..."

# Monitor the folder for "moved_to" or "create" events
inotifywait -m "$WATCH_DIR" -e moved_to -e create |
    while read -r directory events filename; do
        if [[ "$filename" == *.pdf ]]; then
            echo "New plan detected: $filename. Launching Outlook..."
            # Trigger the Flatpak command you provided
            $OUTLOOK_CMD > /dev/null 2>&1 &
        fi
    done
