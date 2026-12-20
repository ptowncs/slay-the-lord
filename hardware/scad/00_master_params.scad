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

CORNER_X        = 100.0;
CORNER_Y        = 32.0;
M3_NUT_HEX_D    = 6.55;
M3_NUT_FLAT_W   = 5.70;
M3_NUT_H        = 3.00;
M3_CBORE_D      = 6.2;
M3_CBORE_DEPTH  = 12.0;
M3_CLEAR_D      = 3.4;

DPAD_CX         = -84.0;
DPAD_CY         = -8.0;
DPAD_SPREAD     = 15.0;

L_BOSS1_X       = DPAD_CX + 12.0;
L_BOSS1_Y       = DPAD_CY + 12.0;
L_BOSS2_X       = DPAD_CX - 12.0;
L_BOSS2_Y       = DPAD_CY - 12.0;

ACT_A_X = 91.0; ACT_A_Y = 8.0;
ACT_B_X = 75.0; ACT_B_Y = 0.0;
ACT_M_X = 73.0; ACT_M_Y = -22.0;

R_BOSS1_X = 74.0; R_BOSS1_Y = 16.0;
R_BOSS2_X = 90.0; R_BOSS2_Y = -10.0;

KEYCAP_HOLE_D   = 12.3;
COLLAR_OUTER_W  = 15.2;
COLLAR_INNER_W  = 12.2;
COLLAR_H        = 7.5;
PIN_SLOT_W      = 4.5;

M25_BOSS_OD     = 7.5;
M25_NUT_HEX_D   = 5.95;
M25_NUT_FLAT_W  = 5.20;
M25_NUT_H       = 2.50;
M25_BOSS_H      = 7.5;
M25_CLEAR_D     = 2.8;
PLATE_T         = 2.5;

// Speaker Mount Bosses (Centered at X=-84.0, Y=+21.5 directly behind F08 grille)
SPK_B1_X = -97.0; SPK_B1_Y = 8.5;
SPK_B2_X = -71.0; SPK_B2_Y = 34.5;

// NS4168 Amp Self-Locking Conic Pegs (16.0mm spacing, Ø4.30 -> Ø5.10mm)
AMP_BASE_D      = 6.5;
AMP_PEG_D1      = 5.10;
AMP_PEG_D2      = 4.30;
AMP_PEG_H       = 4.5;
AMP_PEG_SPACING = 16.0;
AMP_P1_X        = 66.0;
AMP_P1_Y        = 14.0;

// Screen Back Support Pegs
SCR_PEG_H       = (TOTAL_D - (FRONT_WALL_T + SCR_PCB_D) - BACK_WALL_T) - 0.2;
SCR_PEG_X       = 55.0;
SCR_PEG_Y       = 34.0;

// Split-Shell Alignment Pins & Sockets
SPLIT_PIN_D     = 1.40;
SPLIT_SOCKET_D  = 1.65;
SPLIT_PIN_L     = 3.00;
WALL_MID_Y      = SHELL_H/2 - SIDE_WALL_T/2;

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

