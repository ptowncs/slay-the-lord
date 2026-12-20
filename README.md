# Pokemon? Slay the Lord

A GBA-style creature RPG. `game/` is the playable game (open `index.html`), `app/` wraps it as a desktop app with Tauri.

Every push to `main` builds the Mac, Windows and Linux apps and publishes them under **Releases**.

## Hardware Enclosure ("PI GAME")
Custom 3D-printed handheld enclosure files (OpenSCAD source, print settings, and full dimensional specification) are located in [`hardware/`](hardware/README.md).


## Raspberry Pi 3B+ handheld console

The `game/` directory remains the authoritative game source. The Raspberry Pi
support files live under `modules/`; the launcher locates the repository from
its own file location, so the repository can be moved without editing Python
or shell paths.

For Raspberry Pi kiosk launches (`?pi=1`), `game/input.js` forces the on-screen
controls to remain visible, while `game/index.html` and `game/main.js` provide
startup diagnostics. These changes do not alter game rules or progression.

### Run from the Raspberry Pi desktop

```bash
bash start_game.sh --no-buttons
```

The `--no-buttons` option is intentional in the currently verified Wayland
setup: the existing GPIO script uses `xdotool`, which is an X11/XWayland input
method and is not enabled by this startup. Touch controls remain available.

### Copy the repository onto the microSD and enable power-on startup

After the repository is available on the Pi (for example, copied from USB into
Downloads), run this from its root directory:

```bash
bash deploy_to_sd.sh
```

By default this copies the repository to:

```text
~/Games/slay-the-lord
```

It then registers that absolute project location with the current user's
labwc autostart. The next graphical login or reboot launches the game. You can
choose a different destination by passing it as an argument:

```bash
bash deploy_to_sd.sh "$HOME/Games/slay-the-lord"
```

The deploy script does not install packages or modify Raspberry Pi OS boot
settings. Chromium and any required Python packages must already be installed.
Run the deploy script as the normal desktop user, not with `sudo`.

### Update the autostart entry after moving the repository

From the new repository root, run:

```bash
bash modules/launcher/enable_autostart.sh
```

This replaces the previous Slay the Lord autostart entry, including the older
`~/Downloads/advanced_cs` entry, while preserving other labwc autostart lines.

The startup log is written to:

```text
~/.local/state/slay-the-lord.log
```

### Important hardware note

The enclosure specification describes seven physical buttons: four D-pad
buttons plus Enter, Cancel, and Menu. The current `modules/buttons/button.py`
configuration still describes eight GPIO buttons, and the current known-working
Wayland startup uses `--no-buttons`. Do not enable that GPIO controller until
its pin assignments and seven-button mapping have been matched to the actual
wiring and its Wayland input method has been addressed.

The NS4168 I2S setup script is provided separately at
`modules/audio/configure_i2s.sh`. Its physical speaker output still needs to be
tested on the assembled device.
