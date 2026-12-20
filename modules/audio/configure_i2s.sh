#!/usr/bin/env bash
set -euo pipefail

# Configure the NULLLAB NS4168 I2S amplifier using the Raspberry Pi wiring
# documented by the module's manufacturer/community repository.
# Run with: sudo bash modules/audio/configure_i2s.sh

if [[ "${EUID}" -ne 0 ]]; then
    echo "Please run this script with sudo:"
    echo "  sudo bash modules/audio/configure_i2s.sh"
    exit 1
fi

if [[ -f /boot/firmware/config.txt ]]; then
    CONFIG="/boot/firmware/config.txt"
elif [[ -f /boot/config.txt ]]; then
    CONFIG="/boot/config.txt"
else
    echo "Could not find /boot/firmware/config.txt or /boot/config.txt."
    echo "This script is intended for Raspberry Pi OS."
    exit 1
fi

BACKUP="${CONFIG}.bak.$(date +%Y%m%d-%H%M%S)"
cp -a "$CONFIG" "$BACKUP"
echo "Backed up $CONFIG to $BACKUP"

# Avoid the onboard PWM audio driver competing with the I2S audio setup.
# Only comment out the standard active setting; leave other settings untouched.
if grep -Eq '^[[:space:]]*dtparam=audio=on([[:space:]]|$)' "$CONFIG"; then
    sed -i -E 's/^([[:space:]]*)dtparam=audio=on([[:space:]]*)$/\1# disabled for NS4168 I2S: dtparam=audio=on\2/' "$CONFIG"
    echo "Disabled the standard onboard PWM audio setting."
fi

# Add a fresh [all] section so these settings apply to this Raspberry Pi model,
# even if the existing file ends inside a model-specific section.
NEED_I2S=0
NEED_OVERLAY=0
grep -Eq '^[[:space:]]*dtparam=i2s=on([,[:space:]]|$)' "$CONFIG" || NEED_I2S=1
grep -Eq '^[[:space:]]*dtoverlay=hifiberry-dac([,[:space:]]|$)' "$CONFIG" || NEED_OVERLAY=1

if [[ "$NEED_I2S" -eq 1 || "$NEED_OVERLAY" -eq 1 ]]; then
    {
        printf '\n[all]\n'
        printf '# NULLLAB NS4168 I2S amplifier\n'
        if [[ "$NEED_I2S" -eq 1 ]]; then
            printf 'dtparam=i2s=on\n'
        fi
        if [[ "$NEED_OVERLAY" -eq 1 ]]; then
            printf 'dtoverlay=hifiberry-dac\n'
        fi
    } >> "$CONFIG"
fi

echo
echo "Configured I2S in: $CONFIG"
echo "Wiring for the NS4168 board:"
echo "  Pi physical pin 12 (BCM GPIO18) -> BCLK"
echo "  Pi physical pin 35 (BCM GPIO19) -> LRCLK / WS"
echo "  Pi physical pin 40 (BCM GPIO21) -> DIN"
echo "  Pi physical pin 2 or 4 (5V)     -> VCC"
echo "  Pi physical pin 6 (GND)         -> GND"
echo
echo "Reboot the Raspberry Pi for the change to take effect:"
echo "  sudo reboot"
echo
echo "After reboot, check that ALSA sees the I2S device with:"
echo "  aplay -l"
echo
echo "If you need to undo this change, restore the backup shown above."
