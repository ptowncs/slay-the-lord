# Pokemon? Slay the Lord

A GBA-style creature RPG. `game/` is the playable game (open `index.html`), `app/` wraps it as a desktop app with Tauri.

Every push to `main` builds the Mac, Windows and Linux apps and publishes them under **Releases**.

## Hardware Enclosure ("PI GAME")
Custom 3D-printed handheld enclosure files (OpenSCAD source, print settings, and full dimensional specification) are located in [`hardware/`](hardware/README.md).


## Raspberry Pi 3B+ handheld console

The `game/` directory remains the authoritative game source. The Raspberry Pi
support files live under `modules/`; the launcher locates the repository from
its own file location, so the repository can be moved without editing Python
or shell paths. Handheld options are kept in the tracked
`hardware/pi-settings.json` file.

For Raspberry Pi kiosk launches (`?pi=1`), `game/input.js` reads the touch
control setting passed by the launcher. `game/index.html` and `game/main.js`
continue to provide startup diagnostics. These changes do not alter game
rules or progression.

### Configure the handheld controls

Edit `hardware/pi-settings.json` on your development computer, then commit and
push the change. The Pi reads this file when the launcher starts.

```json
{
  "touch_controls": true,
  "physical_buttons": false
}
```

- `touch_controls`: show or hide the on-screen touch controls.
- `physical_buttons`: start the GPIO button controller.

Keep the defaults while testing with the touchscreen. Once the physical
buttons are installed and wired, set `touch_controls` to `false` and
`physical_buttons` to `true`, then deploy the updated repository to the Pi
and reboot. The launcher also accepts `--no-buttons` as a manual override to
keep GPIO controls disabled.

### Run from the Raspberry Pi desktop

```bash
bash start_game.sh
```

The launcher reads the tracked settings file to decide whether to show touch
controls and start the GPIO controller.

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

### Physical button mapping

The seven-button handheld uses the following BCM GPIO assignments in
`modules/buttons/button.py`:

| Physical button | BCM GPIO | Key sent |
| --- | ---: | --- |
| Up | 17 | W |
| Down | 22 | S |
| Left | 27 | A |
| Right | 23 | D |
| A | 5 | Z |
| B | 6 | X |
| Start | 13 | Enter |

The controller creates a Linux `uinput` virtual keyboard, so the desktop
compositor receives its key events on Wayland or X11. Confirm that the
physical wiring matches these BCM assignments before enabling
`physical_buttons`.

The NS4168 I2S setup script is provided separately at
`modules/audio/configure_i2s.sh`. Its physical speaker output still needs to
be tested on the assembled device.





Running on computer:
In the project directory, slay-the-lord
Run 
python3 -m http.server 8000 --directory game

In browser access: http://localhost:8000/?touch=0
Keys:
Up/Down,left,right, 
A- Z/space, -Yes
B - esc  - No
Start - enter

