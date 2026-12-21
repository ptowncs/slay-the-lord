#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

printf '%s\n' '====================================' ' RASPBERRY PI GAME CONSOLE SETUP' '===================================='

if ! command -v apt-get >/dev/null 2>&1; then
    echo "This installer expects Raspberry Pi OS / Debian with apt-get."
    exit 1
fi

echo "[1/4] Updating package lists..."
sudo apt-get update

echo "[2/4] Installing Python, GPIO, virtual-keyboard and audio utilities..."
PACKAGES=(python3 python3-gpiozero python3-evdev alsa-utils x11-xserver-utils)
# lgpio is the preferred GPIO backend on current Raspberry Pi OS releases.
if apt-cache show python3-lgpio >/dev/null 2>&1; then
    PACKAGES+=(python3-lgpio)
fi
sudo apt-get install -y "${PACKAGES[@]}"

echo "[3/4] Installing Chromium..."
if apt-cache show chromium >/dev/null 2>&1; then
    sudo apt-get install -y chromium
elif apt-cache show chromium-browser >/dev/null 2>&1; then
    sudo apt-get install -y chromium-browser
else
    echo "Chromium was not found in the configured package repositories."
    echo "Install Chromium using the package source recommended for your Raspberry Pi OS release."
    exit 1
fi

echo "[4/4] Setting executable permissions..."
chmod +x \
    "$ROOT/modules/buttons/button.py" \
    "$ROOT/modules/buttons/configure_uinput.sh" \
    "$ROOT/modules/audio/audio.py" \
    "$ROOT/modules/audio/configure_i2s.sh" \
    "$ROOT/modules/display/display.py" \
    "$ROOT/modules/launcher/launcher.py" \
    "$ROOT/run_game.sh" \
    "$ROOT/start_game.sh"

printf '\n%s\n' '====================================' ' INSTALLATION FINISHED' '===================================='
echo "Next: open a Raspberry Pi OS desktop session (X11 or Wayland), then run:"
echo "  bash $ROOT/start_game.sh"
echo "Before enabling physical GPIO buttons, configure uinput once with:"
echo "  sudo bash $ROOT/modules/buttons/configure_uinput.sh"
echo "Then reboot or log out and back in so the new group membership takes effect."
echo "For the NULLLAB NS4168 speaker, configure I2S once with:"
echo "  sudo bash $ROOT/modules/audio/configure_i2s.sh"
