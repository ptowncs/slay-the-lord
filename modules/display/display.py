#!/usr/bin/env python3
"""Launch Slay the Lord in Chromium on Raspberry Pi OS (X11 or Wayland)."""

import argparse
import os
import shutil
import subprocess
import sys
import tempfile
import time
from pathlib import Path

DEFAULT_URL = "http://127.0.0.1:8000/?pi=1"
CHROMIUM_FLAGS = [
    "--kiosk",
    "--start-fullscreen",
    "--no-first-run",
    "--no-default-browser-check",
    "--noerrdialogs",
    "--disable-infobars",
    "--disable-session-crashed-bubble",
    "--autoplay-policy=no-user-gesture-required",
    "--disable-dev-shm-usage",
    # Route Chromium audio to the NS4168 I2S amplifier.
    "--alsa-output-device=plughw:CARD=sndrpihifiberry,DEV=0",
    "--touch-events=enabled",
    "--password-store=basic",
]


def find_browser():
    # Package names differ slightly between Raspberry Pi OS releases.
    for name in ("chromium", "chromium-browser", "google-chrome"):
        path = shutil.which(name)
        if path:
            print(f"Browser found: {path}", flush=True)
            return path
    raise RuntimeError(
        "Chromium is not installed. Run: bash modules/launcher/installer.sh"
    )


def detect_display_backend():
    """Return 'x11' or 'wayland', preferring XWayland if DISPLAY is available."""
    display = os.environ.get("DISPLAY", "").strip()
    wayland = os.environ.get("WAYLAND_DISPLAY", "").strip()
    session = os.environ.get("XDG_SESSION_TYPE", "unknown").lower()

    print(f"DISPLAY: {display or '(not set)'}", flush=True)
    print(f"WAYLAND_DISPLAY: {wayland or '(not set)'}", flush=True)
    print(f"Desktop session: {session}", flush=True)

    # Prefer XWayland when available for compatibility; GPIO input is handled
    # separately through Linux uinput and works with either desktop backend.
    if display:
        return "x11"
    if wayland and os.environ.get("XDG_RUNTIME_DIR"):
        return "wayland"

    raise RuntimeError(
        "No graphical desktop session was detected. Open a terminal on the "
        "Raspberry Pi desktop (not a text-only SSH terminal), then run ./start_game.sh. "
        "The launcher supports both X11 and Wayland."
    )


def launch_game(url, backend):
    browser = find_browser()
    profile_root = Path.home() / ".cache" / "slay-the-lord" / "profiles"
    profile_root.mkdir(parents=True, exist_ok=True)
    # A unique profile avoids a stale Chromium lock or an already-open desktop
    # browser preventing the kiosk window from starting.
    profile = Path(tempfile.mkdtemp(prefix="pi-game-", dir=profile_root))
    command = [browser, *CHROMIUM_FLAGS]
    if backend == "wayland":
        command += ["--enable-features=UseOzonePlatform", "--ozone-platform=wayland"]
    command += [f"--user-data-dir={profile}", url]

    print(f"Display backend: {backend}", flush=True)
    print(f"Opening game: {url}", flush=True)
    print("Starting Chromium kiosk window...", flush=True)
    process = subprocess.Popen(command)
    print(f"Chromium started (PID {process.pid}).", flush=True)
    return process


def main():
    parser = argparse.ArgumentParser(description="Open Slay the Lord in fullscreen Chromium.")
    parser.add_argument("--url", default=DEFAULT_URL, help="Local game URL")
    args = parser.parse_args()

    process = None
    try:
        backend = detect_display_backend()
        process = launch_game(args.url, backend)
        while process.poll() is None:
            time.sleep(1)
        return process.returncode or 0
    except KeyboardInterrupt:
        return 130
    except Exception as exc:
        print(f"DISPLAY ERROR: {exc}", file=sys.stderr, flush=True)
        return 1
    finally:
        if process is not None and process.poll() is None:
            process.terminate()
            try:
                process.wait(timeout=5)
            except subprocess.TimeoutExpired:
                process.kill()
                process.wait()


if __name__ == "__main__":
    raise SystemExit(main())
