#!/usr/bin/env python3
"""Report ALSA devices used by the Slay the Lord Chromium game."""

import argparse
import shutil
import subprocess
from pathlib import Path


def run_command(command):
    if shutil.which(command[0]) is None:
        print(f"Utility not installed: {command[0]}")
        return None
    try:
        return subprocess.run(
            command,
            capture_output=True,
            text=True,
            check=False,
            timeout=8,
        )
    except (OSError, subprocess.TimeoutExpired) as exc:
        print(f"Could not run {' '.join(command)}: {exc}")
        return None


def show_command(title, command):
    print(f"\n=== {title} ===")
    result = run_command(command)
    if result is None:
        return
    output = result.stdout.strip() or result.stderr.strip()
    print(output if output else "No information was returned.")


def main():
    parser = argparse.ArgumentParser(description="Diagnose Raspberry Pi NS4168 audio")
    parser.add_argument("--test", type=Path, help="Optional WAV file to play with aplay")
    args = parser.parse_args()

    print("====================================")
    print(" RASPBERRY PI / NS4168 AUDIO CHECK")
    print("====================================")
    show_command("PLAYBACK HARDWARE", ["aplay", "-l"])
    show_command("ALSA OUTPUT NAMES", ["aplay", "-L"])
    show_command("MIXER CONTROLS", ["amixer", "scontrols"])

    print("\n=== NS4168 SETUP ===")
    print("The game generates music and effects in Chromium using the Web Audio API.")
    print("For the pictured NULLLAB NS4168 board, connect:")
    print("  BCM GPIO18 -> BCLK; BCM GPIO19 -> LRCLK/WS; BCM GPIO21 -> DIN")
    print("  Pi 5V -> VCC; Pi GND -> GND")
    print("Then run: sudo bash modules/audio/configure_i2s.sh")
    print("Reboot and confirm the device appears in 'aplay -l'.")

    if args.test:
        if not args.test.is_file():
            print(f"\nWAV test file not found: {args.test}")
            return 1
        result = run_command(["aplay", str(args.test)])
        if result is None or result.returncode != 0:
            print("WAV playback test failed.")
            if result:
                print(result.stderr)
            return 1
        print("WAV playback test completed.")

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
