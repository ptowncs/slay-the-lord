#!/usr/bin/env bash
# Allow the desktop user to create virtual keyboard events through /dev/uinput.
# Run once from the Pi as: sudo bash modules/buttons/configure_uinput.sh
set -euo pipefail

if [[ "$EUID" -ne 0 ]]; then
    echo "Run with sudo: sudo bash modules/buttons/configure_uinput.sh" >&2
    exit 1
fi

TARGET_USER="${SUDO_USER:-}"
if [[ -z "$TARGET_USER" || "$TARGET_USER" == "root" ]] || ! id "$TARGET_USER" >/dev/null 2>&1; then
    echo "Could not determine the desktop user. Run this script with sudo from that user's SSH session." >&2
    exit 1
fi

if ! getent group uinput >/dev/null 2>&1; then
    groupadd --system uinput
fi
usermod -aG uinput "$TARGET_USER"

install -d -m 0755 /etc/modules-load.d /etc/udev/rules.d
printf '%s\n' 'uinput' > /etc/modules-load.d/slay-the-lord-uinput.conf
cat > /etc/udev/rules.d/70-slay-the-lord-uinput.rules <<'EOF'
SUBSYSTEM=="misc", KERNEL=="uinput", GROUP="uinput", MODE="0660"
EOF

modprobe uinput
if [[ ! -e /dev/uinput ]]; then
    echo "The uinput module loaded, but /dev/uinput was not created." >&2
    exit 1
fi
chgrp uinput /dev/uinput
chmod 0660 /dev/uinput
udevadm control --reload-rules

printf '\n%s\n' "Configured /dev/uinput permissions for user: $TARGET_USER"     "The user was added to the dedicated 'uinput' group."     "Reboot (recommended) before testing the physical buttons."
