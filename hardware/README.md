# "PI GAME" Handheld Retro Console — Complete Hardware & CAD Design Specification

<img src="./HardwareEnclosure.jpeg" alt="Hardware Enclosure for the Pi game" width="400">


## 1. Project Overview & Target Hardware
A custom 3D-printed landscape handheld gaming enclosure ("PI GAME") designed for compact FDM print beds by splitting both the front and back shells along the vertical centerline (`X = 0`).

* **Compute:** Raspberry Pi 3B+ (`85.0mm × 56.0mm × 1.5mm` PCB; `16.5mm` max port height for stacked USB-A/Ethernet).
* **Display:** Freenove 5" DSI Touchscreen (`121.0mm × 76.0mm × 4.0mm` PCB; mounted to Pi via `11.0mm` brass standoffs).
* **Audio Amplifier:** NULLLAB NS4168 I2S Class-D Mono Amplifier (`38.4mm × 22.4mm × 1.6mm` PCB; 2× `Ø 4.8mm` Lego-compatible mounting holes spaced `16.0mm` center-to-center).
* **Speaker:** `Ø 28.0mm × 7.0mm` mini speaker with 2 mounting tabs spaced `36.77mm` diagonally.
* **Controls:** 7× `12.0mm × 12.0mm × 4.3mm` 4-pin tactile push buttons (`4` D-Pad + `3` Action buttons) topped with round keycaps (`Ø 13.0mm` base flange, `Ø 11.8mm` plunger cap), wired directly via female DuPont jumper connectors (using 2 diagonally opposite pins per switch).
* **Fasteners (Zero Heat-Set Inserts — Cold Side-Slot Captive Hex Nuts):**
  * 4× `M3 × 20mm` socket-head cap screws + 4× `M3` DIN 934 hex nuts (`5.5mm` flats / `6.35mm` corners / `2.4mm` thick) for corner clamshell closure.
  * 6× `M2.5 × 5mm` screws + 6× `M2.5` DIN 934 hex nuts (`5.0mm` flats / `5.77mm` corners / `2.0mm` thick) — 4 for button retention plates (`P01`/`P02`) + 2 for speaker mount (`B04`).

---

## 2. Global Coordinate System & Orientation Conventions
All parts are defined in a shared parametric coordinate system (`$fn = 64`):
* **Playing Orientation (Looking straight at the front screen):**
  * **Top Edge:** `+Y` (`+41.0mm`) — Features engraved `"PI GAME"` bezel logo, Micro-USB power cutout (`B05`), top speaker grille (`F08`), speaker (`B04`), and NS4168 amplifier (`B03`).
  * **Bottom Edge:** `-Y` (`-41.0mm`) — Features 2× L-shaped screen retention lips (`F04b`).
  * **Left Wing ("PI" side):** `+X` (`+60.8mm` to `+109.0mm` when viewing front face from `-Z`) — Houses 4-button `+` D-pad, front speaker grille (`F08`), rear speaker mount (`B04`), and Micro-USB power port (`X = +31.9mm` in playing view).
  * **Right Wing ("GAME" side):** `-X` (`-60.8mm` to `-109.0mm` when viewing front face from `-Z`) — Houses `Enter`, `Cancel`, `Menu` action buttons and NS4168 amplifier (`B03`).
  * **Depth (`Z`):** `Z = 0.0mm` is the outer front bezel face; `Z = 12.0mm` is the front/back clamshell split plane; `Z = 39.0mm` is the outer back cover face.
* **Print-Bed Orientation:**
  * `02_front_shell.scad` builds **front-face down (`Z = 0`)** to `Z = 12.0mm`.
  * `03_back_cover.scad` builds **back-face down (`Z = 0`)** to `Z = 27.0mm` (closes onto front shell via `rotate([0, 180, 0])`, which mirrors `X -> -X` while preserving `+Y` as Top).

---

## 3. Master Parametric Constants (`00_master_params.scad`)

### Enclosure Envelope & Walls

| Constant | Value (`mm`) | Description |
| :--- | :--- | :--- |
| `SHELL_W` | `218.0` | Total outer width (`109.0mm` per split half) |
| `SHELL_H` | `82.0` | Total outer height |
| `FRONT_D` | `12.0` | Front shell depth (`Z = 0..12.0mm`) |
| `BACK_D` | `27.0` | Back cover depth (`Z = 12.0..39.0mm`) |
| `TOTAL_D` | `39.0` | Assembled external thickness |
| `CORNER_R` | `16.0` | Outer corner fillet radius (`13.5mm` inner radius) |
| `SIDE_WALL_T` | `2.5` | Perimeter wall thickness |
| `FRONT_WALL_T` | `2.5` | Front bezel thickness |
| `BACK_WALL_T` | `2.0` | Rear floor thickness |

### Display Cutout & Recess (`F03`, `F04`, `F04b`)

| Constant | Value (`mm`) | Description |
| :--- | :--- | :--- |
| `SCR_WIN_W` | `110.5` | Active glass viewing window width (`Z = 0..2.5mm`) |
| `SCR_WIN_H` | `66.5` | Active glass viewing window height (`Z = 0..2.5mm`) |
| `SCR_PCB_W` | `121.6` | Screen PCB pocket width (`+0.6mm` clearance over `121.0mm`) |
| `SCR_PCB_H` | `76.6` | Screen PCB pocket height (`+0.6mm` clearance over `76.0mm`) |
| `SCR_PCB_D` | `4.0` | Screen PCB pocket depth (`Z = 2.5..6.5mm`) |
| `F04b` Lips | `X = ±30.0`, `Y = -38.3` | 2× bottom-edge L-clips (`8.0mm` wide, `5.5mm` tall, `1.5mm` overhang) |

### Controls, Switch Collars & Retention Plates (`F05`–`F11`, `P01`, `P02`)

| Constant | Value (`mm`) | Description |
| :--- | :--- | :--- |
| `KEYCAP_HOLE_D` | `12.3` | Front bezel round keycap bore (`+0.5mm` over `11.8mm` cap) |
| `COLLAR_OUTER_W` | `15.2` | Square tactile switch collar outer width |
| `COLLAR_INNER_W` | `12.2` | Square tactile switch pocket (`+0.2mm` over `12.0mm` switch) |
| `COLLAR_H` | `7.5` | Collar height (`Z = 2.5..10.0mm`; matches `M25_BOSS_H` for flat plate clamping) |
| `PIN_SLOT_W` | `4.5` | Cross-shaped leg relief slots in collar walls |
| `DPAD_CX, DPAD_CY` | `-84.0, -8.0` | D-pad center; 4 switches at `DPAD_SPREAD = 15.0mm` (`Up, Down, Left, Right`) |
| `ACT_A_X, ACT_A_Y` | `91.0, 8.0` | `Enter` button (GBA-angled `+8.0mm` higher than `Cancel`) |
| `ACT_B_X, ACT_B_Y` | `75.0, 0.0` | `Cancel` button |
| `ACT_M_X, ACT_M_Y` | `73.0, -22.0` | `Menu` button |
| `PLATE_T` | `2.5` | Retention plate (`P01`/`P02`) thickness with `9.0 × 9.0mm` DuPont pin windows |

### Side-Slot Captive Hex Nut Traps (`F07`, `F11`, `F12`, `B04`)
Designed with solid roofs (`1.5mm`–`1.8mm` bridged without supports) so button presses cannot push nuts out:
* **M2.5 Bosses (`7` total: `4` in front shell + `2` in back cover):**
  * `M25_BOSS_OD = 7.5mm` *(can bump to `8.5mm` for thicker walls)*, `M25_BOSS_H = 7.5mm`, `M25_CLEAR_D = 2.8mm`.
  * Horizontal mail-slot: `M25_NUT_FLAT_W = 5.20mm` entry chute -> `M25_NUT_HEX_D = 5.95mm` (`$fn = 6`) back seat, `M25_NUT_H = 2.50mm` tall, `1.5mm` solid roof.
  * **Front Boss Coordinates & Slot Entry Angles:**
    * `L_BOSS1 = (-72.0, +4.0)` -> `45°` (opens toward top-right cavity)
    * `L_BOSS2 = (-96.0, -20.0)` -> `45°` (opens inward toward D-pad center)
    * `R_BOSS1 = (74.0, +16.0)` -> `90°` (opens upward toward `+Y`)
    * `R_BOSS2 = (90.0, -10.0)` -> `0°` (opens outward toward `+X` cavity)
  * **Back Speaker Boss Coordinates (`B04`):** `(-97.0, 8.5)` and `(-71.0, 34.5)` in playing view (`+97.0, 8.5` & `+71.0, 34.5` in `03_back_cover.scad`), both opening at `-45°` into center cavity.
* **M3 Corner Clamshell Posts (`4` corners at `X = ±100.0, Y = ±32.0`):**
  * Front post: `Ø 9.0mm` (`10.0mm` optional), `9.5mm` tall, `M3_CLEAR_D = 3.4mm`, horizontal slot `5.70mm` wide -> `6.55mm` (`$fn = 6`) × `3.00mm` tall, `1.8mm` solid roof, opening inward (`0°` on `-X` posts, `180°` on `+X` posts).
  * Back tunnel (`B08`): `Ø 9.0mm` outer, `Ø 6.2mm × 12.0mm` counterbore (`Z = 0..12.0mm`), `Ø 3.4mm` clearance bore (`Z = 12.0..27.0mm`).

### Audio, Ports, Vents & Split-Seam Alignment
* **Front Speaker Grille (`F08`):** 4 horizontal rounded slots (`18.0mm × 1.8mm`, `3.5mm` pitch) at `X = -84.0`, `Y = +23.0, +26.5, +30.0, +33.5mm`.
* **Top-Right Amplifier Conic Pegs (`B03`):** 2× self-locking tapered cones (`AMP_BASE_D = 6.5mm` × `1.5mm` pad; cone `AMP_PEG_D1 = 5.10mm` base -> `AMP_PEG_D2 = 4.30mm` tip over `AMP_PEG_H = 4.5mm`), spaced `16.0mm` in X at `X = -66.0` & `-82.0`, `Y = +14.0` in `03_back_cover.scad`.
* **Top-Wall Micro-USB Power Cutout (`B05`):** Oversized `20.0mm × 12.0mm` rounded slot centered at `X = -31.9mm` in `03_back_cover.scad` (lands at `+31.9mm` = physical Top-Left under `"PI"` when closed), `Z = 21.0mm` from front outer bezel (`TOTAL_D - 21.0 = 18.0mm` from back face).
* **Screen Back Support Pegs (`B06`):** 4× zero-screw pillars at `(±55.0, ±34.0)`, `SCR_PEG_H = 30.3mm` (`Ø 7.0 -> 5.0mm` tapered base + `Ø 5.0mm` shaft).
* **Rear CPU Vents (`B07`):** 5 horizontal slots (`22.0mm × 2.0mm`, `4.0mm` pitch) centered at `(0, -8..+8)`.
* **Center Split Seam (`X = 0`) & Alignment Pins:**
  * Both shells split at `X = 0` (`PRINT_PART = "left" | "right" | "both"`).
  * Left halves carry 4 tapered horizontal pegs (`SPLIT_PIN_L = 3.00mm`): 2 on top/bottom walls (`Y = ±39.75mm`, `Ø 1.40 -> 1.15mm` into `Ø 1.65mm` sockets) + 2 on front bezel (`Y = ±36.0mm, Z = 1.25mm`) / rear floor (`Y = ±22.0mm, Z = 1.0mm`) (`Ø 1.15 -> 0.95mm` into `Ø 1.35mm` sockets).

---

## 4. File Inventory & Print Settings
1. `00_master_params.scad` — Master dimensions & `at()`, `box()`, `rot()`, `rounded_rect_2d()` helpers.
2. `01_test_swatch.scad` — Calibration coupon (switch collar, M2.5/M3 side-slot nut traps, `Ø 4.30 -> 5.10mm` conic amp gauge, split-seam pin/socket blocks).
3. `02_front_shell.scad` — Front shell with `"PI GAME"` top bezel engraving (`PRINT_PART` toggle).
4. `03_back_cover.scad` — Back cover with `20 × 12mm` Micro-USB window & conic amp pegs (`PRINT_PART` toggle).
5. `04_retention_plates.scad` — Left (`P01`) and Right (`P02`) `2.5mm` switch retention plates.
6. `05_assembly_preview.scad` — Full hardware fit check (`EXPLODE_SPLIT_X`, `SLICE_HALF_Y` toggles).

* **Recommended Print Settings:** PETG (for Pi thermal resistance and plate flex), `0.20mm` layer height, `3–4` wall perimeters, `20%` gyroid infill, **Supports OFF** (allows clean `5.2mm`/`5.7mm` bridging over nut slots), `5mm` outer brim on shell halves.

