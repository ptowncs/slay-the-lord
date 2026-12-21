#!/usr/bin/env python3
"""Start the Slay the Lord game console on a Raspberry Pi."""

import argparse
import json
import re
import socket
import subprocess
import sys
import time
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
GAME_DIR = ROOT / "game"
MODULES = ROOT / "modules"
BUTTONS = MODULES / "buttons" / "button.py"
AUDIO = MODULES / "audio" / "audio.py"
DISPLAY = MODULES / "display" / "display.py"
processes = {}

SETTINGS_FILE = ROOT / "hardware" / "pi-settings.json"
DEFAULT_PI_SETTINGS = {
    "touch_controls": True,
    "physical_buttons": False,
}


def load_pi_settings():
    """Load the tracked handheld settings, falling back safely to defaults."""
    try:
        with SETTINGS_FILE.open(encoding="utf-8") as settings_file:
            loaded = json.load(settings_file)
        if not isinstance(loaded, dict):
            raise ValueError("Pi settings must contain a JSON object.")
        return {
            "touch_controls": (
                loaded.get("touch_controls")
                if isinstance(loaded.get("touch_controls"), bool)
                else DEFAULT_PI_SETTINGS["touch_controls"]
            ),
            "physical_buttons": (
                loaded.get("physical_buttons")
                if isinstance(loaded.get("physical_buttons"), bool)
                else DEFAULT_PI_SETTINGS["physical_buttons"]
            ),
        }
    except (OSError, json.JSONDecodeError, ValueError):
        print("Could not read hardware/pi-settings.json; using default Pi settings.", flush=True)
        return DEFAULT_PI_SETTINGS.copy()


def start_process(name, command, cwd=None):
    print(f"Starting {name}...", flush=True)
    process = subprocess.Popen(command, cwd=cwd)
    processes[name] = process
    print(f"{name} started (PID {process.pid}).", flush=True)
    return process


def stop_all():
    print("\nShutting down game console...", flush=True)
    for name, process in reversed(list(processes.items())):
        if process.poll() is None:
            print(f"Stopping {name}...", flush=True)
            process.terminate()
            try:
                process.wait(timeout=5)
            except subprocess.TimeoutExpired:
                process.kill()
                process.wait()
    processes.clear()
    print("Shutdown complete.", flush=True)


def validate_project():
    required = [
        GAME_DIR / "index.html",
        BUTTONS,
        AUDIO,
        DISPLAY,
        ROOT / "run_game.sh",
    ]
    missing = [str(path) for path in required if not path.is_file()]
    if missing:
        raise FileNotFoundError("Missing project file(s):\n  " + "\n  ".join(missing))

    html = (GAME_DIR / "index.html").read_text(encoding="utf-8")
    for relative in re.findall(r'<script[^>]+src=["\']([^"\']+)["\']', html):
        if not (GAME_DIR / relative).is_file():
            raise FileNotFoundError(f"Game script is missing: {relative}")

    # Every custom front/back sprite referenced by main.js must be present.
    main_js = (GAME_DIR / "main.js").read_text(encoding="utf-8")
    sprite_block = re.search(r'const SPRITE_FILES\s*=\s*\[(.*?)\];', main_js, re.S)
    if sprite_block:
        names = re.findall(r'"([a-z0-9_]+)"', sprite_block.group(1))
        for name in names:
            for side in ("front", "back"):
                image = GAME_DIR / "sprites" / f"{name}_{side}.png"
                if not image.is_file():
                    raise FileNotFoundError(f"Game sprite is missing: {image}")

    print("Game files and sprite assets verified.", flush=True)


def find_free_port():
    # Avoid a hard failure when another service happens to be using port 8000.
    with socket.socket(socket.AF_INET, socket.SOCK_STREAM) as sock:
        sock.bind(("127.0.0.1", 0))
        return sock.getsockname()[1]


def wait_for_server(url, timeout=30):
    deadline = time.monotonic() + timeout
    while time.monotonic() < deadline:
        server = processes.get("server")
        if server is None or server.poll() is not None:
            raise RuntimeError("The local game web server stopped unexpectedly.")
        try:
            with urllib.request.urlopen(url, timeout=2) as response:
                if response.status == 200:
                    print("Local game server is ready.", flush=True)
                    return
        except Exception:
            time.sleep(0.4)
    raise RuntimeError("The local game server did not respond in time.")


def run_audio_diagnostics():
    print("\nRunning optional audio diagnostics...", flush=True)
    try:
        result = subprocess.run([sys.executable, str(AUDIO)], check=False, timeout=12)
        if result.returncode != 0:
            print("Audio diagnostics reported a problem; the game will still launch.", flush=True)
    except subprocess.TimeoutExpired:
        print("Audio diagnostics timed out; the game will still launch.", flush=True)


def main():
    parser = argparse.ArgumentParser(description="Launch Slay the Lord on Raspberry Pi.")
    parser.add_argument("--no-buttons", action="store_true", help="Do not start GPIO controls")
    parser.add_argument("--audio-check", action="store_true", help="Run ALSA diagnostics before launch")
    args = parser.parse_args()

    try:
        print("====================================", flush=True)
        print(" SLAY THE LORD - RASPBERRY PI", flush=True)
        print("====================================", flush=True)
        print(f"Project folder: {ROOT}", flush=True)
        validate_project()

        settings = load_pi_settings()
        port = find_free_port()
        touch_value = "1" if settings["touch_controls"] else "0"
        game_url = f"http://127.0.0.1:{port}/?pi=1&touch={touch_value}"
        start_process(
            "server",
            [sys.executable, "-m", "http.server", str(port), "--bind", "127.0.0.1"],
            cwd=GAME_DIR,
        )
        wait_for_server(game_url)

        if args.audio_check:
            run_audio_diagnostics()

        # The display module handles X11 and native Wayland itself.
        display = start_process(
            "display",
            [sys.executable, str(DISPLAY), "--url", game_url],
        )
        time.sleep(2.5)
        if display.poll() is not None:
            raise RuntimeError(
                "The browser did not stay open. Read the DISPLAY ERROR above. "
                "Make sure this script was started from the Raspberry Pi desktop."
            )

        # The GPIO controller creates a Linux uinput virtual keyboard.
        # --no-buttons remains available as an emergency/manual override.
        if settings["physical_buttons"] and not args.no_buttons:
            start_process("buttons", [sys.executable, str(BUTTONS)])

        print(
            "\nGAME IS OPEN. "
            f"Touch controls: {'on' if settings['touch_controls'] else 'off'}. "
            f"Physical buttons: {'on' if settings['physical_buttons'] and not args.no_buttons else 'off'}.",
            flush=True,
        )
        print(f"Local URL: {game_url}", flush=True)
        print("Keep this terminal open while playing. Press Ctrl+C to exit.", flush=True)

        while display.poll() is None:
            server = processes.get("server")
            if server and server.poll() is not None:
                raise RuntimeError("The local game web server stopped unexpectedly.")
            buttons = processes.get("buttons")
            if buttons and buttons.poll() is not None:
                print("GPIO controller stopped; touchscreen controls remain available.", flush=True)
                processes.pop("buttons", None)
            time.sleep(1)

        print("Chromium closed.", flush=True)
        return display.returncode or 0

    except KeyboardInterrupt:
        print("\nShutdown requested.", flush=True)
        return 130
    except Exception as error:
        print(f"\nERROR: {error}", file=sys.stderr, flush=True)
        return 1
    finally:
        stop_all()


if __name__ == "__main__":
    raise SystemExit(main())
