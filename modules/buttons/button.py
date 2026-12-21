#!/usr/bin/env python3
"""Read the seven physical GPIO buttons and expose them as a virtual keyboard.

All pin numbers use BCM numbering. Wire each button between its GPIO pin and
any Raspberry Pi GND pin. gpiozero's internal pull-up is enabled.

The virtual keyboard is created through Linux uinput, so the desktop compositor
receives ordinary keyboard events on both Wayland and X11.
"""

import signal
import threading
from pathlib import Path
from signal import pause

try:
    from evdev import UInput, ecodes
except ImportError as exc:
    raise SystemExit(
        "python3-evdev is not installed. Run modules/launcher/installer.sh first."
    ) from exc

try:
    from gpiozero import Button
except ImportError as exc:
    raise SystemExit(
        "gpiozero is not installed. Run modules/launcher/installer.sh first."
    ) from exc

# The enclosure has four D-pad buttons plus Enter, Cancel and Menu.
# Enter maps to A, Cancel maps to B, and Menu maps to Start.
# Select remains available to keyboards/gamepads, but is not a physical button.
BUTTON_MAPPING = {
    17: "w",       # D-pad Up
    22: "s",       # D-pad Down
    27: "a",       # D-pad Left
    23: "d",       # D-pad Right
    5: "z",        # Enter -> A (confirm/interact)
    6: "x",        # Cancel -> B (back/cancel)
    13: "Return",  # Menu -> Start (open game menu)
}
DEBOUNCE_TIME = 0.04

KEY_CODES = {
    "w": ecodes.KEY_W,
    "s": ecodes.KEY_S,
    "a": ecodes.KEY_A,
    "d": ecodes.KEY_D,
    "z": ecodes.KEY_Z,
    "x": ecodes.KEY_X,
    "Return": ecodes.KEY_ENTER,
}

active_keys = set()
buttons = []
virtual_keyboard = None
key_lock = threading.Lock()


def write_key(key, value):
    """Send one key-down (1) or key-up (0) event to the virtual keyboard."""
    virtual_keyboard.write(ecodes.EV_KEY, KEY_CODES[key], value)
    virtual_keyboard.syn()


def press_key(key):
    with key_lock:
        if key not in active_keys and virtual_keyboard is not None:
            active_keys.add(key)
            write_key(key, 1)


def release_key(key):
    with key_lock:
        if key in active_keys and virtual_keyboard is not None:
            active_keys.discard(key)
            write_key(key, 0)


def cleanup(signum=None, frame=None):
    global virtual_keyboard

    print("\nStopping GPIO button controller...", flush=True)
    # Stop GPIO callbacks before releasing keys and closing the virtual device.
    for button in buttons:
        button.close()
    buttons.clear()

    with key_lock:
        if virtual_keyboard is not None:
            for key in list(active_keys):
                write_key(key, 0)
            active_keys.clear()
            virtual_keyboard.close()
            virtual_keyboard = None

    if signum is not None:
        raise SystemExit(0)


def initialize_virtual_keyboard():
    global virtual_keyboard

    if not Path("/dev/uinput").exists():
        raise SystemExit(
            "/dev/uinput is unavailable. Run once: sudo bash "
            "modules/buttons/configure_uinput.sh"
        )

    capabilities = {ecodes.EV_KEY: sorted(set(KEY_CODES.values()))}
    try:
        virtual_keyboard = UInput(
            capabilities,
            name="Slay the Lord GPIO Keyboard",
            vendor=0x1209,
            product=0x534C,
            version=1,
            phys="slay-the-lord/gpio",
        )
    except PermissionError as exc:
        raise SystemExit(
            "Permission denied opening /dev/uinput. Run once: sudo bash "
            "modules/buttons/configure_uinput.sh, then reboot or log out and back in."
        ) from exc

    print("Virtual keyboard ready (Linux uinput; Wayland/X11).", flush=True)


def initialize_buttons():
    for pin, key in BUTTON_MAPPING.items():
        button = Button(pin, pull_up=True, bounce_time=DEBOUNCE_TIME)
        button.when_pressed = lambda mapped_key=key: press_key(mapped_key)
        button.when_released = lambda mapped_key=key: release_key(mapped_key)
        buttons.append(button)
        print(f"BCM GPIO {pin} ready -> {key}", flush=True)


def main():
    print("====================================", flush=True)
    print(" RASPBERRY PI GPIO BUTTON CONTROLLER", flush=True)
    print("====================================", flush=True)
    initialize_virtual_keyboard()
    initialize_buttons()
    print("All seven GPIO inputs are initialized.", flush=True)
    pause()


signal.signal(signal.SIGTERM, cleanup)
signal.signal(signal.SIGINT, cleanup)

if __name__ == "__main__":
    try:
        main()
    except KeyboardInterrupt:
        cleanup()
