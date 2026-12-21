#!/usr/bin/env python3
"""Read the seven physical GPIO buttons and send matching keys to Chromium.

All pin numbers below use BCM numbering. Wire each button between its GPIO
pin and a Raspberry Pi GND pin. gpiozero's internal pull-up is enabled.
"""

import shutil
import signal
import subprocess
import sys
from signal import pause

try:
    from gpiozero import Button
except ImportError as exc:
    raise SystemExit(
        "gpiozero is not installed. Run modules/launcher/installer.sh first."
    ) from exc

# The enclosure has four D-pad buttons plus Enter, Cancel and Menu.
# Enter maps to A, Cancel maps to B, and Menu maps to Start.
# Select is not a physical button on this seven-button enclosure.
# xdotool key names match game/input.js DEFAULT_KEYS.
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

active_keys = set()
buttons = []


def send_key(action, key):
    try:
        subprocess.run(
            ["xdotool", action, key],
            check=False,
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL,
            timeout=2,
        )
    except (OSError, subprocess.TimeoutExpired) as error:
        print(f"Could not send {key}: {error}", flush=True)


def press_key(key):
    if key not in active_keys:
        active_keys.add(key)
        send_key("keydown", key)


def release_key(key):
    if key in active_keys:
        active_keys.discard(key)
        send_key("keyup", key)


def cleanup(signum=None, frame=None):
    print("\nStopping GPIO button controller...", flush=True)
    for key in list(active_keys):
        release_key(key)
    for button in buttons:
        button.close()
    buttons.clear()
    if signum is not None:
        raise SystemExit(0)


def initialize_buttons():
    for pin, key in BUTTON_MAPPING.items():
        button = Button(pin, pull_up=True, bounce_time=DEBOUNCE_TIME)
        button.when_pressed = lambda mapped_key=key: press_key(mapped_key)
        button.when_released = lambda mapped_key=key: release_key(mapped_key)
        buttons.append(button)
        print(f"BCM GPIO {pin} ready -> {key}", flush=True)


def main():
    if not shutil.which("xdotool"):
        raise SystemExit("xdotool is missing. Run modules/launcher/installer.sh first.")

    if not __import__("os").environ.get("DISPLAY"):
        raise SystemExit("DISPLAY is not set. Start the game from the Raspberry Pi graphical desktop.")

    if __import__("os").environ.get("XDG_SESSION_TYPE") == "wayland":
        print("WARNING: Wayland session detected; xdotool key injection may not work. X11 is recommended.", flush=True)

    print("====================================", flush=True)
    print(" RASPBERRY PI GPIO BUTTON CONTROLLER", flush=True)
    print("====================================", flush=True)
    initialize_buttons()
    print("All seven GPIO inputs are initialized. Press Ctrl+C in the launcher terminal to stop.", flush=True)
    pause()


signal.signal(signal.SIGTERM, cleanup)
signal.signal(signal.SIGINT, cleanup)

if __name__ == "__main__":
    try:
        main()
    except KeyboardInterrupt:
        cleanup()
