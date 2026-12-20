include <00_master_params.scad>

module switch_pin_window() {
    at(-4.5, -4.5, -0.1)
        box(9.0, 9.0, PLATE_T + 0.2);
}

module plate_P01() {
    difference() {
        union() {
            at(DPAD_CX - 21.5, DPAD_CY - 7.0, 0) box(43.0, 14.0, PLATE_T);
            at(DPAD_CX - 7.0, DPAD_CY - 21.5, 0) box(14.0, 43.0, PLATE_T);
            hull() {
                at(DPAD_CX, DPAD_CY, 0) cylinder(d = 14.0, h = PLATE_T);
                at(L_BOSS1_X, L_BOSS1_Y, 0) cylinder(d = 8.5, h = PLATE_T);
            }
            hull() {
                at(DPAD_CX, DPAD_CY, 0) cylinder(d = 14.0, h = PLATE_T);
                at(L_BOSS2_X, L_BOSS2_Y, 0) cylinder(d = 8.5, h = PLATE_T);
            }
        }
        at(DPAD_CX, DPAD_CY + DPAD_SPREAD, 0) switch_pin_window();
        at(DPAD_CX, DPAD_CY - DPAD_SPREAD, 0) switch_pin_window();
        at(DPAD_CX - DPAD_SPREAD, DPAD_CY, 0) switch_pin_window();
        at(DPAD_CX + DPAD_SPREAD, DPAD_CY, 0) switch_pin_window();

        at(L_BOSS1_X, L_BOSS1_Y, -0.1) cylinder(d = M25_CLEAR_D, h = PLATE_T + 0.2);
        at(L_BOSS2_X, L_BOSS2_Y, -0.1) cylinder(d = M25_CLEAR_D, h = PLATE_T + 0.2);
    }
}

module plate_P02() {
    difference() {
        union() {
            hull() {
                at(ACT_A_X, ACT_A_Y, 0)     cylinder(d = 14.4, h = PLATE_T);
                at(ACT_B_X, ACT_B_Y, 0)     cylinder(d = 14.4, h = PLATE_T);
                at(R_BOSS1_X, R_BOSS1_Y, 0) cylinder(d = 8.5, h = PLATE_T);
            }
            hull() {
                at(ACT_B_X, ACT_B_Y, 0)     cylinder(d = 14.4, h = PLATE_T);
                at(ACT_M_X, ACT_M_Y, 0)     cylinder(d = 14.4, h = PLATE_T);
                at(R_BOSS2_X, R_BOSS2_Y, 0) cylinder(d = 8.5, h = PLATE_T);
            }
        }
        at(ACT_A_X, ACT_A_Y, 0) switch_pin_window();
        at(ACT_B_X, ACT_B_Y, 0) switch_pin_window();
        at(ACT_M_X, ACT_M_Y, 0) switch_pin_window();

        at(R_BOSS1_X, R_BOSS1_Y, -0.1) cylinder(d = M25_CLEAR_D, h = PLATE_T + 0.2);
        at(R_BOSS2_X, R_BOSS2_Y, -0.1) cylinder(d = M25_CLEAR_D, h = PLATE_T + 0.2);
    }
}

at(50.0, 8.0, 0)  plate_P01();
at(-50.0, 4.0, 0) plate_P02();

