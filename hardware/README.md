# "PI GAME" Handheld Retro Console — Complete Hardware & CAD Design Specification

## 1. Project Overview & Target Hardware
A custom 3D-printed landscape handheld gaming enclosure ("PI GAME") designed for compact FDM print beds by splitting both the front and back shells along the vertical centerline (`X = 0`).

* **Compute:** Raspberry Pi 3B+ (`85.0mm × 56.0mm × 1.5mm` PCB; `16.5mm` max port height for stacked USB-A/Ethernet).
* **Display:** Freenove 5" DSI Touchscreen (`121.0mm × 76.0mm × 4.0mm` PCB; mounted to Pi via `11.0mm` brass standoffs).
* **Audio Amplifier:** NULLLAB NS4168 I2S Class-D Mono Amplifier (`38.4mm × 22.4mm × 1.6mm` PCB; 2× `Ø 4.8mm` Lego-compatible mounting holes spaced `16.0mm` center-to-center).
* **Speaker:** `Ø 28.0mm × 7.0mm` mini speaker with 2 mounting tabs spaced `36.77mm` diagonally.
* **Controls:** 7× `12.0mm × 12.0mm × 4.3mm` 4-pin tactile push buttons (`4` D-Pad + `3` Action buttons) topped with round keycaps (`Ø 13.0mm` base flange, `Ø 11.8mm` plunger cap), wired directly via female DuPont jumper connectors (using 2 diagonally opposite pins per switch).
* **Fasteners (Stepped Brass Heat-Set Inserts with Self-Centering Top Alignment Grooves):**
  * 4× `M3 × 12mm` socket-head cap screws + 4× `M3 × 5mm` brass heat-set inserts (pushed `~0.5mm` below flush) for corner clamshell closure.
  * 6× `M2.5 × 8mm` screws + 6× `M2.5 × 4mm` brass heat-set inserts (pushed `~0.5mm` below flush) — 4 for button retention plates (`P01`/`P02`) + 2 for speaker mount (`B04`).
  * *(Optional: 4× `M3 × 6mm` screws for mounting Pi 3B+ PCB onto brass standoffs.)*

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
| `COLLAR_H` | `9.0` | Collar height (`Z = 2.5..11.5mm`; matches `M25_BOSS_H = 9.0mm` for flat plate clamping) |
| `PIN_SLOT_W` | `4.5` | Cross-shaped leg relief slots in collar walls |
| `DPAD_CX, DPAD_CY` | `-84.0, -8.0` | D-pad center; 4 switches at `DPAD_SPREAD = 15.0mm` (`Up, Down, Left, Right`) |
| `ACT_A_X, ACT_A_Y` | `91.0, 2.0` | `Enter` button (shifted `-6.0mm` down so all 7 rear backup pegs clear the NS4168 amp) |
| `ACT_B_X, ACT_B_Y` | `75.0, -6.0` | `Cancel` button |
| `ACT_M_X, ACT_M_Y` | `73.0, -28.0` | `Menu` button |
| `PLATE_T` | `2.5` | Retention plate (`P01`/`P02`) thickness with `9.0 × 9.0mm` DuPont & backup-peg windows |

### Stepped Heat-Set Insert Bosses (`F07`, `F11`, `F12`, `B04`)
Every insert post features a **2-stage stepped bore**: a `1.20mm`-deep wider top alignment cup that holds the cold brass insert upright before heating, leading into the lower knurl-grip bore:
* **M2.5 Bosses (`6` total: `4` in front shell + `2` in back cover — tuned for `M2.5 × 8mm` screws & `M2.5 × 4mm` inserts):**
  * `M25_BOSS_OD = 8.0mm`, `M25_CLEAR_D = 2.8mm`.
  * Stepped bore (`M25_INSERT_DEPTH = 6.00mm`): Top alignment groove `M25_GUIDE_D = 4.10mm` × `M25_GUIDE_H = 1.20mm` -> lower grip bore `M25_INSERT_D = 3.40mm`.
  * **Front Button Bosses (`M25_BOSS_H = 9.0mm`):** `L_BOSS1 = (-72.0, +4.0)`, `L_BOSS2 = (-96.0, -20.0)`, `R_BOSS1 = (74.0, +10.0)`, `R_BOSS2 = (90.0, -16.0)`.
  * **Back Speaker Bosses (`B04`, `M25_SPK_BOSS_H = 7.5mm`):** `(-97.0, 8.5)` and `(-71.0, 34.5)` in playing view (`+97.0, 8.5` & `+71.0, 34.5` in `03_back_cover.scad`).
* **M3 Corner Clamshell Posts (`4` corners at `X = ±100.0, Y = ±32.0` — tuned for `M3 × 12mm` screws & `M3 × 5mm` inserts):**
  * Front post: `M3_POST_OD = 9.5mm`, `9.5mm` tall, stepped bore (`M3_INSERT_DEPTH = 6.50mm`): Top alignment groove `M3_GUIDE_D = 5.10mm` × `M3_GUIDE_H = 1.20mm` -> lower grip bore `M3_INSERT_D = 4.50mm`.
  * Back tunnel (`B08`): `Ø 9.5mm` outer, `M3_CBORE_D = 6.4mm` × `M3_CBORE_DEPTH = 21.0mm` deep counterbore (`Z = 0..21.0mm`), `M3_CLEAR_D = 3.4mm` clearance bore (`Z = 21.0..27.0mm`, leaving `6.0mm` tunnel wall for `M3 × 12mm` screws).

### Dual Switch Support, Audio, Ports, Vents & Split-Seam Alignment
* **Fail-Safe Rear Switch Backup Pegs (`B09` in `03_back_cover.scad`):** All **7×** stepped columns active (`4` D-Pad + `3` Action buttons; `SW_BACKUP_H = 30.0mm` total height, `0.2mm` kiss-fit behind switch back at `Z = 6.8mm`). Wide `SW_BACKUP_BASE_D = 5.5mm` lower base (`14.0mm` tall) stepping down to a slim `SW_BACKUP_TIP_D = 3.0mm` upper shaft (`16.0mm` tall) that passes straight through the `9.0 × 9.0mm` retention plate windows and clears all 4 female DuPont connectors (`>0.7mm` air gap) and bent wires. Works simultaneously with or without retention plates.
* **Front Speaker Grille (`F08`):** 4 horizontal rounded slots (`18.0mm × 1.8mm`, `3.5mm` pitch) at `X = -84.0`, `Y = +23.0, +26.5, +30.0, +33.5mm`.
* **Top-Right Amplifier Conic Pegs (`B03`):** 2× self-locking tapered cones (`AMP_BASE_D = 6.5mm` × `1.5mm` pad; cone `AMP_PEG_D1 = 5.10mm` base -> `AMP_PEG_D2 = 4.30mm` tip over `AMP_PEG_H = 4.5mm`), spaced `16.0mm` in X at `AMP_P1_X = 65.0`, `AMP_P1_Y = 18.5` (`X = -65.0` & `-81.0`, `Y = +18.5` in `03_back_cover.scad`, giving `4.0mm+` clearance around all edges and backup pegs).
* **Top-Wall Micro-USB Power Cutout (`B05`):** Oversized `20.0mm × 12.0mm` rounded slot centered at `X = -31.9mm` in `03_back_cover.scad` (lands at `+31.9mm` = physical Top-Left under `"PI"` when closed), `Z = 21.0mm` from front outer bezel (`TOTAL_D - 21.0 = 18.0mm` from back face).
* **Screen Back Support Pegs (`B06`):** 4× zero-screw pillars at `(±55.0, ±34.0)`, `SCR_PEG_H = 30.3mm` (`Ø 7.0 -> 5.0mm` tapered base + `Ø 5.0mm` shaft).
* **Rear CPU Vents (`B07`):** 5 horizontal slots (`22.0mm × 2.0mm`, `4.0mm` pitch) centered at `(0, -8..+8)`.
* **Center Split Seam (`X = 0`) & Beefier Alignment Pins (`4` per shell):**
  * Both shells split at `X = 0` (`PRINT_PART = "left" | "right" | "both"`), with symmetrical `12.0 × 2.5mm` top/bottom internal wall gussets at `Y = +36.5mm` and `Y = -39.0mm` in `03_back_cover.scad` (front shell omits internal gussets to keep the `121.6 × 76.6mm` screen pocket clear).
  * Left halves carry 4 tapered horizontal pegs:
    * Front shell perimeter pins (`Y = ±39.75mm`, `Z = 6.0mm`): `Ø 1.75mm -> 1.35mm`, `5.00mm` long into `Ø 2.05mm` sockets.
    * Back cover perimeter pins (`Y = ±38.75mm`, `Z = 13.5mm`): `WALL_PIN_D1 = 2.20mm` -> `WALL_PIN_D2 = 1.70mm`, `WALL_PIN_L = 5.00mm` into `WALL_SOCKET_D = 2.50mm` sockets.
    * Front bezel (`Y = ±36.0mm, Z = 1.25mm`) & rear floor (`Y = ±22.0mm, Z = 1.0mm`) pins: `FACE_PIN_D1 = 1.50mm` -> `FACE_PIN_D2 = 1.15mm`, `FACE_PIN_L = 4.50mm` into `FACE_SOCKET_D = 1.80mm` sockets.

---

## 4. File Inventory & Print Settings
1. `00_master_params.scad` — Master dimensions & `at()`, `box()`, `rot()`, `rounded_rect_2d()` helpers.
2. `01_test_swatch.scad` — Calibration coupon (switch collar, M2.5/M3 stepped insert bores, `Ø 4.30 -> 5.10mm` conic amp gauge, `Ø 2.20mm` split-seam pin/socket blocks).
3. `02_front_shell.scad` — Front shell with `"PI GAME"` top bezel engraving (`PRINT_PART` toggle, `0.1mm` coplanar overlap for clean manifold export).

