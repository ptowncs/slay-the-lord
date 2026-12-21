$fn = 64;

SHELL_W         = 218.0;
SHELL_H         = 82.0;
FRONT_D         = 12.0;
BACK_D          = 27.0;
TOTAL_D         = FRONT_D + BACK_D;
CORNER_R        = 16.0;
SIDE_WALL_T     = 2.5;
FRONT_WALL_T    = 2.5;
BACK_WALL_T     = 2.0;

SCR_WIN_W       = 110.5;
SCR_WIN_H       = 66.5;
SCR_PCB_W       = 121.6;
SCR_PCB_H       = 76.6;
SCR_PCB_D       = 4.0;

// Corner Clamshell Pillars (Tuned for M3 x 12mm Screws + Stepped Heat-Set Inserts)
CORNER_X        = 100.0;
CORNER_Y        = 32.0;
M3_POST_OD      = 9.5;
M3_GUIDE_D      = 5.10;  // Top 1.2mm self-centering alignment cup for M3 insert
M3_GUIDE_H      = 1.20;
M3_INSERT_D     = 4.50;  // Lower knurl grip bore
M3_INSERT_DEPTH = 6.50;  // Total stepped bore depth
M3_CBORE_D      = 6.4;
M3_CBORE_DEPTH  = 21.0;  // Leaves 6.0mm back wall so M3 x 12mm screw engages 6.0mm into insert
M3_CLEAR_D      = 3.4;

// Left D-Pad Wing (Centered at -84, -8)
DPAD_CX         = -84.0;
DPAD_CY         = -8.0;
DPAD_SPREAD     = 15.0;

L_BOSS1_X       = DPAD_CX + 12.0;
L_BOSS1_Y       = DPAD_CY + 12.0;
L_BOSS2_X       = DPAD_CX - 12.0;
L_BOSS2_Y       = DPAD_CY - 12.0;

// Right Action Wing (Shifted -6.0mm down so all 7 rear backup pegs clear the NS4168 amp)
ACT_A_X = 91.0; ACT_A_Y = 2.0;
ACT_B_X = 75.0; ACT_B_Y = -6.0;
ACT_M_X = 73.0; ACT_M_Y = -28.0;

R_BOSS1_X = 74.0; R_BOSS1_Y = 10.0;
R_BOSS2_X = 90.0; R_BOSS2_Y = -16.0;

// Tactile Switch Collars & M2.5 x 8mm Stepped Heat-Set Insert Bosses
KEYCAP_HOLE_D   = 12.3;
COLLAR_OUTER_W  = 15.2;
COLLAR_INNER_W  = 12.2;
COLLAR_H        = 9.0;   // Matches M25_BOSS_H = 9.0mm so retention plates sit flush
PIN_SLOT_W      = 4.5;

M25_BOSS_OD     = 8.0;
M25_BOSS_H      = 9.0;   // 2.5mm plate + 5.5mm M2.5x8mm thread engagement + 0.5mm clearance
M25_SPK_BOSS_H  = 7.5;   // Speaker tab (~1.5mm) + 6.0mm M2.5x8mm thread engagement
M25_GUIDE_D     = 4.10;  // Top 1.2mm self-centering alignment cup for M2.5 insert
M25_GUIDE_H     = 1.20;
M25_INSERT_D    = 3.40;  // Lower knurl grip bore
M25_INSERT_DEPTH= 6.00;  // Total stepped bore depth
M25_CLEAR_D     = 2.8;
PLATE_T         = 2.5;

// Top-Left Speaker Bosses (B04)
SPK_B1_X = -97.0; SPK_B1_Y = 8.5;
SPK_B2_X = -71.0; SPK_B2_Y = 34.5;

// Top-Right NS4168 Amp Self-Locking Conic Pegs (B03 — full clearance around all 7 backup pegs)
AMP_BASE_D      = 6.5;
AMP_PEG_D1      = 5.10;
AMP_PEG_D2      = 4.30;
AMP_PEG_H       = 4.5;
AMP_PEG_SPACING = 16.0;
AMP_P1_X        = 65.0;
AMP_P1_Y        = 18.5;

// Screen Back Support Pegs (B06)
SCR_PEG_H       = (TOTAL_D - (FRONT_WALL_T + SCR_PCB_D) - BACK_WALL_T) - 0.2;
SCR_PEG_X       = 55.0;
SCR_PEG_Y       = 34.0;

// Fail-Safe Rear Switch Backup Pegs (B09 — passes through 9x9mm plate windows between DuPont plugs)
SW_BACKUP_H     = (TOTAL_D - (FRONT_WALL_T + 4.3) - BACK_WALL_T) - 0.2; // 30.0mm
SW_BACKUP_BASE_D= 5.5;
SW_BACKUP_TIP_D = 3.0;   // Slim 3.0mm shaft leaves >0.7mm air around all 4 DuPont plugs

// Beefier Split-Shell Alignment Pins & Sockets (4 per shell)
WALL_PIN_D1     = 2.20;
WALL_PIN_D2     = 1.70;
WALL_SOCKET_D   = 2.50;
WALL_PIN_L      = 5.00;
WALL_MID_Y      = SHELL_H/2 - SIDE_WALL_T/2;

FACE_PIN_D1     = 1.50;
FACE_PIN_D2     = 1.15;
FACE_SOCKET_D   = 1.80;
FACE_PIN_L      = 4.50;

module at(x, y, z = 0) {
    translate([x, y, z]) children();
}

module box(w, h, d) {
    cube([w, h, d]);
}

module rot(rx, ry, rz) {
    rotate([rx, ry, rz]) children();
}

module rounded_rect_2d(w, h, r) {
    hull() {
        for (sx = [-1 : 2 : 1], sy = [-1 : 2 : 1]) {
            at(sx * (w/2 - r), sy * (h/2 - r))
                circle(r = r);
        }
    }
}

