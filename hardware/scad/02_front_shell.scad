include <00_master_params.scad>

PRINT_PART = "both"; // Options: "left", "right", "both"

module collar_solid() {
    at(-COLLAR_OUTER_W/2, -COLLAR_OUTER_W/2, FRONT_WALL_T)
        box(COLLAR_OUTER_W, COLLAR_OUTER_W, COLLAR_H);
}

module collar_cutout() {
    at(0, 0, FRONT_WALL_T) {
        at(-COLLAR_INNER_W/2, -COLLAR_INNER_W/2, -0.1)
            box(COLLAR_INNER_W, COLLAR_INNER_W, COLLAR_H + 0.2);
        at(-(COLLAR_OUTER_W + 0.4)/2, -PIN_SLOT_W/2, -0.1)
            box(COLLAR_OUTER_W + 0.4, PIN_SLOT_W, COLLAR_H + 0.2);
        at(-PIN_SLOT_W/2, -(COLLAR_OUTER_W + 0.4)/2, -0.1)
            box(PIN_SLOT_W, COLLAR_OUTER_W + 0.4, COLLAR_H + 0.2);
    }
}

module m25_side_nut_cutout(slot_angle = 0) {
    at(0, 0, FRONT_WALL_T) {
        at(0, 0, 1.5)
            cylinder(d = M25_CLEAR_D, h = M25_BOSS_H);
        at(0, 0, M25_BOSS_H - 1.5 - M25_NUT_H)
            rot(0, 0, slot_angle) {
                cylinder(d = M25_NUT_HEX_D, h = M25_NUT_H, $fn = 6);
                at(0, -M25_NUT_FLAT_W / 2, 0)
                    box(M25_BOSS_OD, M25_NUT_FLAT_W, M25_NUT_H);
            }
    }
}

module full_front_shell() {
    difference() {
        union() {
            linear_extrude(height = FRONT_D)
                rounded_rect_2d(SHELL_W, SHELL_H, CORNER_R);

            at(DPAD_CX, DPAD_CY + DPAD_SPREAD, 0) collar_solid();
            at(DPAD_CX, DPAD_CY - DPAD_SPREAD, 0) collar_solid();
            at(DPAD_CX - DPAD_SPREAD, DPAD_CY, 0) collar_solid();
            at(DPAD_CX + DPAD_SPREAD, DPAD_CY, 0) collar_solid();
            at(ACT_A_X, ACT_A_Y, 0) collar_solid();
            at(ACT_B_X, ACT_B_Y, 0) collar_solid();
            at(ACT_M_X, ACT_M_Y, 0) collar_solid();

            at(L_BOSS1_X, L_BOSS1_Y, FRONT_WALL_T) cylinder(d = M25_BOSS_OD, h = M25_BOSS_H);
            at(L_BOSS2_X, L_BOSS2_Y, FRONT_WALL_T) cylinder(d = M25_BOSS_OD, h = M25_BOSS_H);
            at(R_BOSS1_X, R_BOSS1_Y, FRONT_WALL_T) cylinder(d = M25_BOSS_OD, h = M25_BOSS_H);
            at(R_BOSS2_X, R_BOSS2_Y, FRONT_WALL_T) cylinder(d = M25_BOSS_OD, h = M25_BOSS_H);

            for (sx = [-1 : 2 : 1], sy = [-1 : 2 : 1]) {
                at(sx * CORNER_X, sy * CORNER_Y, FRONT_WALL_T)
                    cylinder(d = 9.0, h = FRONT_D - FRONT_WALL_T);
            }
        }

        difference() {
            at(0, 0, FRONT_WALL_T)
                linear_extrude(height = FRONT_D - FRONT_WALL_T + 0.1)
                    rounded_rect_2d(SHELL_W - 2*SIDE_WALL_T, SHELL_H - 2*SIDE_WALL_T, CORNER_R - SIDE_WALL_T);

            at(DPAD_CX, DPAD_CY + DPAD_SPREAD, 0) collar_solid();
            at(DPAD_CX, DPAD_CY - DPAD_SPREAD, 0) collar_solid();
            at(DPAD_CX - DPAD_SPREAD, DPAD_CY, 0) collar_solid();
            at(DPAD_CX + DPAD_SPREAD, DPAD_CY, 0) collar_solid();
            at(ACT_A_X, ACT_A_Y, 0) collar_solid();
            at(ACT_B_X, ACT_B_Y, 0) collar_solid();
            at(ACT_M_X, ACT_M_Y, 0) collar_solid();
            at(L_BOSS1_X, L_BOSS1_Y, FRONT_WALL_T) cylinder(d = M25_BOSS_OD, h = M25_BOSS_H);
            at(L_BOSS2_X, L_BOSS2_Y, FRONT_WALL_T) cylinder(d = M25_BOSS_OD, h = M25_BOSS_H);
            at(R_BOSS1_X, R_BOSS1_Y, FRONT_WALL_T) cylinder(d = M25_BOSS_OD, h = M25_BOSS_H);
            at(R_BOSS2_X, R_BOSS2_Y, FRONT_WALL_T) cylinder(d = M25_BOSS_OD, h = M25_BOSS_H);
            for (sx = [-1 : 2 : 1], sy = [-1 : 2 : 1]) {
                at(sx * CORNER_X, sy * CORNER_Y, FRONT_WALL_T)
                    cylinder(d = 9.0, h = FRONT_D - FRONT_WALL_T);
            }
        }

        // Engraved "PI GAME" Logo on Top Front Bezel (Z = 0..0.6mm, Y = +36.8mm)
        // Mirrored in X so it reads right-side-up when viewing the front face!
        at(0, 36.8, -0.1)
            mirror([1, 0, 0])
                linear_extrude(height = 0.7)
                    text("PI GAME", size = 3.8, font = "Liberation Sans:style=Bold", halign = "center", valign = "center", spacing = 1.15);

        at(-SCR_WIN_W/2, -SCR_WIN_H/2, -0.1) box(SCR_WIN_W, SCR_WIN_H, FRONT_WALL_T + 0.2);
        at(-SCR_PCB_W/2, -SCR_PCB_H/2, FRONT_WALL_T) box(SCR_PCB_W, SCR_PCB_H, SCR_PCB_D);

        at(DPAD_CX, DPAD_CY + DPAD_SPREAD, -0.1) cylinder(d = KEYCAP_HOLE_D, h = FRONT_WALL_T + 0.2);
        at(DPAD_CX, DPAD_CY - DPAD_SPREAD, -0.1) cylinder(d = KEYCAP_HOLE_D, h = FRONT_WALL_T + 0.2);
        at(DPAD_CX - DPAD_SPREAD, DPAD_CY, -0.1) cylinder(d = KEYCAP_HOLE_D, h = FRONT_WALL_T + 0.2);
        at(DPAD_CX + DPAD_SPREAD, DPAD_CY, -0.1) cylinder(d = KEYCAP_HOLE_D, h = FRONT_WALL_T + 0.2);
        at(ACT_A_X, ACT_A_Y, -0.1) cylinder(d = KEYCAP_HOLE_D, h = FRONT_WALL_T + 0.2);
        at(ACT_B_X, ACT_B_Y, -0.1) cylinder(d = KEYCAP_HOLE_D, h = FRONT_WALL_T + 0.2);
        at(ACT_M_X, ACT_M_Y, -0.1) cylinder(d = KEYCAP_HOLE_D, h = FRONT_WALL_T + 0.2);

        at(DPAD_CX, DPAD_CY + DPAD_SPREAD, 0) collar_cutout();
        at(DPAD_CX, DPAD_CY - DPAD_SPREAD, 0) collar_cutout();
        at(DPAD_CX - DPAD_SPREAD, DPAD_CY, 0) collar_cutout();
        at(DPAD_CX + DPAD_SPREAD, DPAD_CY, 0) collar_cutout();
        at(ACT_A_X, ACT_A_Y, 0) collar_cutout();
        at(ACT_B_X, ACT_B_Y, 0) collar_cutout();
        at(ACT_M_X, ACT_M_Y, 0) collar_cutout();

        at(L_BOSS1_X, L_BOSS1_Y, 0) m25_side_nut_cutout(45);
        at(L_BOSS2_X, L_BOSS2_Y, 0) m25_side_nut_cutout(45);
        at(R_BOSS1_X, R_BOSS1_Y, 0) m25_side_nut_cutout(90);
        at(R_BOSS2_X, R_BOSS2_Y, 0) m25_side_nut_cutout(0);

        for (sx = [-1 : 2 : 1], sy = [-1 : 2 : 1]) {
            at(sx * CORNER_X, sy * CORNER_Y, FRONT_WALL_T) {
                post_h = FRONT_D - FRONT_WALL_T;
                slot_ang = (sx > 0) ? 180 : 0;
                at(0, 0, 2.0) cylinder(d = M3_CLEAR_D, h = post_h);
                at(0, 0, post_h - 1.8 - M3_NUT_H)
                    rot(0, 0, slot_ang) {
                        cylinder(d = M3_NUT_HEX_D, h = M3_NUT_H, $fn = 6);
                        at(0, -M3_NUT_FLAT_W / 2, 0) box(9.0, M3_NUT_FLAT_W, M3_NUT_H);
                    }
            }
        }

        for (gy = [23.0 : 3.5 : 33.5]) {
            at(DPAD_CX, gy, -0.1)
                hull() {
                    at(-8.1, 0, 0) cylinder(d = 1.8, h = FRONT_WALL_T + 0.2);
                    at( 8.1, 0, 0) cylinder(d = 1.8, h = FRONT_WALL_T + 0.2);
                }
        }
    }

    for (sx = [-1 : 2 : 1]) {
        at(sx * 30.0, -SCR_PCB_H/2, FRONT_WALL_T) {
            at(-4.0, -0.2, 0)   box(8.0, 0.4, 5.5);
            at(-4.0, -0.2, 4.0) box(8.0, 1.9, 1.5);
        }
    }
}

module front_left_half() {
    union() {
        intersection() {
            full_front_shell();
            at(-SHELL_W/2 - 1, -SHELL_H/2 - 1, -1)
                box(SHELL_W/2 + 1, SHELL_H + 2, FRONT_D + 2);
        }
        for (sy = [-1 : 2 : 1]) {
            at(0, sy * WALL_MID_Y, FRONT_D / 2)
                rot(0, 90, 0)
                    cylinder(d1 = SPLIT_PIN_D, d2 = SPLIT_PIN_D - 0.25, h = SPLIT_PIN_L);
            at(0, sy * 36.0, FRONT_WALL_T / 2)
                rot(0, 90, 0)
                    cylinder(d1 = 1.15, d2 = 0.95, h = SPLIT_PIN_L);
        }
    }
}

module front_right_half() {
    difference() {
        intersection() {
            full_front_shell();
            at(0, -SHELL_H/2 - 1, -1)
                box(SHELL_W/2 + 1, SHELL_H + 2, FRONT_D + 2);
        }
        for (sy = [-1 : 2 : 1]) {
            at(-0.1, sy * WALL_MID_Y, FRONT_D / 2)
                rot(0, 90, 0)
                    cylinder(d = SPLIT_SOCKET_D, h = SPLIT_PIN_L + 0.4);
            at(-0.1, sy * 36.0, FRONT_WALL_T / 2)
                rot(0, 90, 0)
                    cylinder(d = 1.35, h = SPLIT_PIN_L + 0.4);
        }
    }
}

if (PRINT_PART == "left") {
    front_left_half();
} else if (PRINT_PART == "right") {
    front_right_half();
} else {
    at(-6, 0, 0) front_left_half();
    at( 6, 0, 0) front_right_half();
}

