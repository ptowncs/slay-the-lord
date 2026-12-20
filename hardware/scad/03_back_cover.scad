include <00_master_params.scad>

PRINT_PART = "both"; // Options: "left", "right", "both"

module full_back_cover() {
    difference() {
        union() {
            difference() {
                linear_extrude(height = BACK_D)
                    rounded_rect_2d(SHELL_W, SHELL_H, CORNER_R);

                at(0, 0, BACK_WALL_T)
                    linear_extrude(height = BACK_D - BACK_WALL_T + 0.1)
                        rounded_rect_2d(SHELL_W - 2*SIDE_WALL_T, SHELL_H - 2*SIDE_WALL_T, CORNER_R - SIDE_WALL_T);
            }

            for (sx = [-1 : 2 : 1], sy = [-1 : 2 : 1]) {
                at(sx * CORNER_X, sy * CORNER_Y, 0)
                    cylinder(d = 9.0, h = BACK_D);
            }

            at(-SPK_B1_X, SPK_B1_Y, BACK_WALL_T) cylinder(d = M25_BOSS_OD, h = M25_BOSS_H);
            at(-SPK_B2_X, SPK_B2_Y, BACK_WALL_T) cylinder(d = M25_BOSS_OD, h = M25_BOSS_H);
        }

        for (sx = [-1 : 2 : 1], sy = [-1 : 2 : 1]) {
            at(sx * CORNER_X, sy * CORNER_Y, 0) {
                at(0, 0, -0.1) cylinder(d = M3_CBORE_D, h = M3_CBORE_DEPTH + 0.1);
                at(0, 0, M3_CBORE_DEPTH - 0.1) cylinder(d = M3_CLEAR_D, h = BACK_D - M3_CBORE_DEPTH + 0.2);
            }
        }

        at(-SPK_B1_X, SPK_B1_Y, BACK_WALL_T) {
            at(0, 0, 1.5) cylinder(d = M25_CLEAR_D, h = M25_BOSS_H);
            at(0, 0, M25_BOSS_H - 1.5 - M25_NUT_H)
                rot(0, 0, -45) {
                    cylinder(d = M25_NUT_HEX_D, h = M25_NUT_H, $fn = 6);
                    at(0, -M25_NUT_FLAT_W / 2, 0) box(M25_BOSS_OD, M25_NUT_FLAT_W, M25_NUT_H);
                }
        }
        at(-SPK_B2_X, SPK_B2_Y, BACK_WALL_T) {
            at(0, 0, 1.5) cylinder(d = M25_CLEAR_D, h = M25_BOSS_H);
            at(0, 0, M25_BOSS_H - 1.5 - M25_NUT_H)
                rot(0, 0, -45) {
                    cylinder(d = M25_NUT_HEX_D, h = M25_NUT_H, $fn = 6);
                    at(0, -M25_NUT_FLAT_W / 2, 0) box(M25_BOSS_OD, M25_NUT_FLAT_W, M25_NUT_H);
                }
        }

        // B05: Oversized 20.0 x 12.0mm Top-Wall Micro-USB Power Window
        // Centered at Z = 21.0mm from front outer bezel (spans Z = 15.0..27.0mm, X = -41.9..-21.9mm)
        at(-31.9, SHELL_H/2 - SIDE_WALL_T - 0.1, TOTAL_D - 21.0)
            hull() {
                for (dx = [-4.0 : 8.0 : 4.0]) {
                    at(dx, 0, 0)
                        rot(-90, 0, 0)
                            cylinder(d = 12.0, h = SIDE_WALL_T + 0.2);
                }
            }

        for (vy = [-8.0 : 4.0 : 8.0]) {
            at(0, vy, -0.1)
                hull() {
                    at(-10.0, 0, 0) cylinder(d = 2.0, h = BACK_WALL_T + 0.2);
                    at( 10.0, 0, 0) cylinder(d = 2.0, h = BACK_WALL_T + 0.2);
                }
        }
    }

    for (gx = [0 : 1]) {
        at(-(AMP_P1_X + gx * AMP_PEG_SPACING), AMP_P1_Y, BACK_WALL_T) {
            cylinder(d = AMP_BASE_D, h = 1.5);
            at(0, 0, 1.5)
                cylinder(d1 = AMP_PEG_D1, d2 = AMP_PEG_D2, h = AMP_PEG_H);
        }
    }

    for (sx = [-1 : 2 : 1], sy = [-1 : 2 : 1]) {
        at(sx * SCR_PEG_X, sy * SCR_PEG_Y, BACK_WALL_T) {
            cylinder(d1 = 7.0, d2 = 5.0, h = 6.0);
            cylinder(d = 5.0, h = SCR_PEG_H);
        }
    }
}

module back_left_half() {
    union() {
        intersection() {
            full_back_cover();
            at(-SHELL_W/2 - 1, -SHELL_H/2 - 1, -1)
                box(SHELL_W/2 + 1, SHELL_H + 2, BACK_D + 2);
        }
        for (sy = [-1 : 2 : 1]) {
            at(0, sy * WALL_MID_Y, BACK_D / 2)
                rot(0, 90, 0)
                    cylinder(d1 = SPLIT_PIN_D, d2 = SPLIT_PIN_D - 0.25, h = SPLIT_PIN_L);
            at(0, sy * 22.0, BACK_WALL_T / 2)
                rot(0, 90, 0)
                    cylinder(d1 = 1.15, d2 = 0.95, h = SPLIT_PIN_L);
        }
    }
}

module back_right_half() {
    difference() {
        intersection() {
            full_back_cover();
            at(0, -SHELL_H/2 - 1, -1)
                box(SHELL_W/2 + 1, SHELL_H + 2, BACK_D + 2);
        }
        for (sy = [-1 : 2 : 1]) {
            at(-0.1, sy * WALL_MID_Y, BACK_D / 2)
                rot(0, 90, 0)
                    cylinder(d = SPLIT_SOCKET_D, h = SPLIT_PIN_L + 0.4);
            at(-0.1, sy * 22.0, BACK_WALL_T / 2)
                rot(0, 90, 0)
                    cylinder(d = 1.35, h = SPLIT_PIN_L + 0.4);
        }
    }
}

if (PRINT_PART == "left") {
    back_left_half();
} else if (PRINT_PART == "right") {
    back_right_half();
} else {
    at(-6, 0, 0) back_left_half();
    at( 6, 0, 0) back_right_half();
}

