include <00_master_params.scad>

PRINT_PART = "both"; // Options: "left", "right", "both"

module switch_backup_peg(x, y) {
    at(x, y, BACK_WALL_T - 0.1) {
        cylinder(d = SW_BACKUP_BASE_D, h = SW_BACKUP_H - 16.0 + 0.1);
        at(0, 0, SW_BACKUP_H - 16.0)
            cylinder(d = SW_BACKUP_TIP_D, h = 16.1);
    }
}

module full_back_cover() {
    render()
    difference() {
        union() {
            linear_extrude(height = BACK_D)
                rounded_rect_2d(SHELL_W, SHELL_H, CORNER_R);

            at(-SPK_B1_X, SPK_B1_Y, BACK_WALL_T - 0.1) cylinder(d = M25_BOSS_OD, h = M25_SPK_BOSS_H + 0.1);
            at(-SPK_B2_X, SPK_B2_Y, BACK_WALL_T - 0.1) cylinder(d = M25_BOSS_OD, h = M25_SPK_BOSS_H + 0.1);
        }

        // Inner hollow cavity (keeps 4 corner tunnels & top/bottom seam gussets solid)
        difference() {
            at(0, 0, BACK_WALL_T)
                linear_extrude(height = BACK_D - BACK_WALL_T + 0.1)
                    rounded_rect_2d(SHELL_W - 2*SIDE_WALL_T, SHELL_H - 2*SIDE_WALL_T, CORNER_R - SIDE_WALL_T);

            for (sx = [-1 : 2 : 1], sy = [-1 : 2 : 1]) {
                at(sx * CORNER_X, sy * CORNER_Y, BACK_WALL_T - 0.1)
                    cylinder(d = M3_POST_OD, h = BACK_D);
            }
            at(-6.0,  36.5, BACK_WALL_T - 0.1) box(12.0, 2.5, BACK_D);
            at(-6.0, -39.0, BACK_WALL_T - 0.1) box(12.0, 2.5, BACK_D);
        }

        // B08: Deep 21.0mm Counterbore + M3 Clearance Bore
        for (sx = [-1 : 2 : 1], sy = [-1 : 2 : 1]) {
            at(sx * CORNER_X, sy * CORNER_Y, 0) {
                at(0, 0, -0.1) cylinder(d = M3_CBORE_D, h = M3_CBORE_DEPTH + 0.1);
                at(0, 0, M3_CBORE_DEPTH - 0.1) cylinder(d = M3_CLEAR_D, h = BACK_D - M3_CBORE_DEPTH + 0.2);
            }
        }

        // B04: Stepped M2.5 Heat-Set Insert Bores
        at(-SPK_B1_X, SPK_B1_Y, BACK_WALL_T + M25_SPK_BOSS_H - M25_INSERT_DEPTH)
            cylinder(d = M25_INSERT_D, h = M25_INSERT_DEPTH + 0.1);
        at(-SPK_B1_X, SPK_B1_Y, BACK_WALL_T + M25_SPK_BOSS_H - M25_GUIDE_H)
            cylinder(d = M25_GUIDE_D, h = M25_GUIDE_H + 0.1);

        at(-SPK_B2_X, SPK_B2_Y, BACK_WALL_T + M25_SPK_BOSS_H - M25_INSERT_DEPTH)
            cylinder(d = M25_INSERT_D, h = M25_INSERT_DEPTH + 0.1);
        at(-SPK_B2_X, SPK_B2_Y, BACK_WALL_T + M25_SPK_BOSS_H - M25_GUIDE_H)
            cylinder(d = M25_GUIDE_D, h = M25_GUIDE_H + 0.1);

        // B05: Oversized 20.0 x 12.0mm Top-Wall Micro-USB Power Window
        at(-31.9, SHELL_H/2 - SIDE_WALL_T - 0.1, TOTAL_D - 21.0)
            hull() {
                for (dx = [-4.0 : 8.0 : 4.0]) {
                    at(dx, 0, 0)
                        rot(-90, 0, 0)
                            cylinder(d = 12.0, h = SIDE_WALL_T + 0.2);
                }
            }

        // B07: Rear CPU Vent Slots
        for (vy = [-8.0 : 4.0 : 8.0]) {
            at(0, vy, -0.1)
                hull() {
                    at(-10.0, 0, 0) cylinder(d = 2.0, h = BACK_WALL_T + 0.2);
                    at( 10.0, 0, 0) cylinder(d = 2.0, h = BACK_WALL_T + 0.2);
                }
        }
    }

    // B03: Self-Locking Conic Amp Pegs
    for (gx = [0 : 1]) {
        at(-(AMP_P1_X + gx * AMP_PEG_SPACING), AMP_P1_Y, BACK_WALL_T - 0.1) {
            cylinder(d = AMP_BASE_D, h = 1.6);
            at(0, 0, 1.5)
                cylinder(d1 = AMP_PEG_D1, d2 = AMP_PEG_D2, h = AMP_PEG_H + 0.1);
        }
    }

    // B06: 4x Screen Support Pegs
    for (sx = [-1 : 2 : 1], sy = [-1 : 2 : 1]) {
        at(sx * SCR_PEG_X, sy * SCR_PEG_Y, BACK_WALL_T - 0.1) {
            cylinder(d1 = 7.0, d2 = 5.0, h = 6.1);
            cylinder(d = 5.0, h = SCR_PEG_H + 0.1);
        }
    }

    // B09: All 7x Fail-Safe Rear Switch Backup Pegs active
    switch_backup_peg(-DPAD_CX, DPAD_CY + DPAD_SPREAD);
    switch_backup_peg(-DPAD_CX, DPAD_CY - DPAD_SPREAD);
    switch_backup_peg(-(DPAD_CX - DPAD_SPREAD), DPAD_CY);
    switch_backup_peg(-(DPAD_CX + DPAD_SPREAD), DPAD_CY);
    switch_backup_peg(-ACT_A_X, ACT_A_Y);
    switch_backup_peg(-ACT_B_X, ACT_B_Y);
    switch_backup_peg(-ACT_M_X, ACT_M_Y);
}

module back_left_half() {
    render()
    union() {
        intersection() {
            full_back_cover();
            at(-SHELL_W/2 - 1, -SHELL_H/2 - 1, -1)
                box(SHELL_W/2 + 1, SHELL_H + 2, BACK_D + 2);
        }
        for (sy = [-1 : 2 : 1]) {
            at(-0.2, sy * 38.75, BACK_D / 2)
                rot(0, 90, 0)
                    cylinder(d1 = WALL_PIN_D1, d2 = WALL_PIN_D2, h = WALL_PIN_L + 0.2);
            at(-0.2, sy * 22.0, BACK_WALL_T / 2)
                rot(0, 90, 0)
                    cylinder(d1 = FACE_PIN_D1, d2 = FACE_PIN_D2, h = FACE_PIN_L + 0.2);
        }
    }
}

module back_right_half() {
    render()
    difference() {
        intersection() {
            full_back_cover();
            at(0, -SHELL_H/2 - 1, -1)
                box(SHELL_W/2 + 1, SHELL_H + 2, BACK_D + 2);
        }
        for (sy = [-1 : 2 : 1]) {
            at(-0.1, sy * 38.75, BACK_D / 2)
                rot(0, 90, 0)
                    cylinder(d = WALL_SOCKET_D, h = WALL_PIN_L + 0.5);
            at(-0.1, sy * 22.0, BACK_WALL_T / 2)
                rot(0, 90, 0)
                    cylinder(d = FACE_SOCKET_D, h = FACE_PIN_L + 0.5);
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

