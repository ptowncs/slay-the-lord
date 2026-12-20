#!/usr/bin/env bash
# Copy this repository onto the Raspberry Pi's microSD filesystem and update
# labwc autostart. Run as the normal desktop user, NOT with sudo.
# Usage: bash deploy_to_sd.sh [destination]
set -euo pipefail

SOURCE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEST="${1:-$HOME/Games/slay-the-lord}"

mkdir -p "$(dirname "$DEST")"
DEST_PARENT="$(cd "$(dirname "$DEST")" && pwd)"
DEST="$DEST_PARENT/$(basename "$DEST")"

if [[ "$SOURCE" == "$DEST" ]]; then
    echo "The repository is already at $DEST"
else
    mkdir -p "$DEST"
    # Copy the full repository, including .git when present, so git pull can be
    # used later. Do not copy macOS Finder metadata or dependency/build caches.
    cp -a "$SOURCE/." "$DEST/"
    rm -f "$DEST/.DS_Store"
    find "$DEST" -name '.DS_Store' -delete
    find "$DEST" -name '__MACOSX' -type d -prune -exec rm -rf {} +
    echo "Copied repository to: $DEST"
fi

bash "$DEST/modules/launcher/enable_autostart.sh"
echo
echo "Deployment complete. The game will launch after the next graphical login/reboot."
echo "To reboot now: sudo reboot"
