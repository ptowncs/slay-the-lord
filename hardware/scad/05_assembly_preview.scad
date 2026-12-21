include <00_master_params.scad>
use <02_front_shell.scad>
use <03_back_cover.scad>
use <04_retention_plates.scad>

SHOW_FRONT_SHELL  = true;
SHOW_BACK_COVER   = true;
SHOW_PLATES       = true;
SHOW_HARDWARE     = true;
SHOW_DUPONT_PLUGS = true;
EXPLODE_SPLIT_X   = 0.0;
SLICE_HALF_Y      = true;

module dummy_switch(x, y) {
    at(x, y, 0) {
        color("DimGray") at(-6.0, -6.0, FRONT_WALL_T) box(12.0, 12.0, 4.3);
        color("Gold")    at(0, 0, 1.0) cylinder(d = 3.8, h = 1.6);
        color("DarkSlateGray", 0.9) {
            at(0, 0, 1.2)  cylinder(d = 13.0, h = 1.2);
            at(0, 0, -4.0) cylinder(d = 11.8, h = 5.3);
        }
        if (SHOW_DUPONT_PLUGS) {
            color("Crimson", 0.75)
                for (sx = [-1 : 2 : 1], sy = [-1 : 2 : 1])
                    at(sx * 3.25 - 1.25, sy * 2.25 - 1.25, FRONT_WALL_T + 4.3)
                        box(2.5, 2.5, 14.0);
        }
    }
}

module dummy_hardware() {
    color("DarkGreen", 0.85)
        at(-121/2, -76/2, FRONT_WALL_T)
            box(121, 76, SCR_PCB_D);

    // 4x 11.0mm Brass Standoffs
    color("Gold")
        for (sx = [-1 : 2 : 1], sy = [-1 : 2 : 1])
            at(sx * 29.0, sy * 24.5, FRONT_WALL_T + SCR_PCB_D)
                cylinder(d = 5.0, h = 11.0);

    pi_z = FRONT_WALL_T + SCR_PCB_D + 11.0;
    color("ForestGreen", 0.9)
        at(-85/2, -56/2, pi_z) box(85, 56, 1.5);
    color("Silver") {
        at(85/2 - 21.5, -56/2 + 2.0, pi_z + 1.5)  box(21.5, 16.0, 13.5);
        at(85/2 - 17.5, -56/2 + 21.0, pi_z + 1.5) box(17.5, 13.5, 16.5);
        at(85/2 - 17.5, -56/2 + 39.0, pi_z + 1.5) box(17.5, 13.5, 16.5);
        at(31.9 - 4.0, 56/2 - 5.0, pi_z + 1.5)    box(8.0, 6.5, 3.2);
    }
    color("DimGray")
        at(-85/2 + 7.0, 56/2 - 6.0, pi_z + 1.5) box(51.0, 5.0, 8.5);
    if (SHOW_DUPONT_PLUGS) {
        color("DodgerBlue", 0.75)
            at(-85/2 + 7.0, 56/2 - 6.0, pi_z + 10.0) box(51.0, 5.0, 11.0);
    }

    color("Purple", 0.85)
        at(AMP_P1_X + AMP_PEG_SPACING/2 - 38.4/2, AMP_P1_Y - 22.4/2, TOTAL_D - BACK_WALL_T - 1.5 - 1.6)
            box(38.4, 22.4, 1.6);

    color("Black", 0.85)
        at((SPK_B1_X + SPK_B2_X)/2, (SPK_B1_Y + SPK_B2_Y)/2, TOTAL_D - BACK_WALL_T - 5.5 - 7.0)
            cylinder(d = 28.0, h = 7.0);

    dummy_switch(DPAD_CX, DPAD_CY + DPAD_SPREAD);
    dummy_switch(DPAD_CX, DPAD_CY - DPAD_SPREAD);
    dummy_switch(DPAD_CX - DPAD_SPREAD, DPAD_CY);
    dummy_switch(DPAD_CX + DPAD_SPREAD, DPAD_CY);
    dummy_switch(ACT_A_X, ACT_A_Y);
    dummy_switch(ACT_B_X, ACT_B_Y);
    dummy_switch(ACT_M_X, ACT_M_Y);
}

module full_assembly() {
    if (SHOW_FRONT_SHELL) {
        color("LightSteelBlue", 0.65) at(-EXPLODE_SPLIT_X, 0, 0) front_left_half();
        color("CornflowerBlue", 0.65) at( EXPLODE_SPLIT_X, 0, 0) front_right_half();
    }
    if (SHOW_BACK_COVER) {
        at(0, 0, TOTAL_D) rot(0, 180, 0) {
            color("SteelBlue", 0.40) at(-EXPLODE_SPLIT_X, 0, 0) back_left_half();
            color("SlateBlue", 0.40) at( EXPLODE_SPLIT_X, 0, 0) back_right_half();
        }
    }
    if (SHOW_PLATES) {
        color("Orange", 0.9) {
            at(0, 0, FRONT_WALL_T + COLLAR_H) plate_P01();
            at(0, 0, FRONT_WALL_T + COLLAR_H) plate_P02();
        }
    }
    if (SHOW_HARDWARE) dummy_hardware();
}

if (SLICE_HALF_Y) {
    difference() {
        full_assembly();
        at(-SHELL_W, -SHELL_H, -10) box(SHELL_W*2, SHELL_H, TOTAL_D + 20);
    }
} else {
    full_assembly();
}

