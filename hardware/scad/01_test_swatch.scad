include <00_master_params.scad>

module main_calibration_swatch() {
    base_w = 40.0;
    base_h = 34.0;
    base_t = FRONT_WALL_T;

    difference() {
        union() {
            hull() {
                for (x = [4 : 32 : 36], y = [4 : 26 : 30])
                    at(x, y, 0) cylinder(r = 4, h = base_t);
            }
            at(12.0, 17.0, base_t)
                at(-COLLAR_OUTER_W/2, -COLLAR_OUTER_W/2, 0)
                    box(COLLAR_OUTER_W, COLLAR_OUTER_W, COLLAR_H);

            at(30.0, 24.5, base_t) cylinder(d = M25_BOSS_OD, h = M25_BOSS_H);
            at(30.0,  9.5, base_t) cylinder(d = M3_POST_OD, h = 9.5);
        }

        at(12.0, 17.0, -0.1) cylinder(d = KEYCAP_HOLE_D, h = base_t + 0.2);
        at(12.0, 17.0, base_t) {
            at(-COLLAR_INNER_W/2, -COLLAR_INNER_W/2, -0.1)
                box(COLLAR_INNER_W, COLLAR_INNER_W, COLLAR_H + 0.2);
            at(-(COLLAR_OUTER_W + 0.4)/2, -PIN_SLOT_W/2, -0.1)
                box(COLLAR_OUTER_W + 0.4, PIN_SLOT_W, COLLAR_H + 0.2);
            at(-PIN_SLOT_W/2, -(COLLAR_OUTER_W + 0.4)/2, -0.1)
                box(PIN_SLOT_W, COLLAR_OUTER_W + 0.4, COLLAR_H + 0.2);
        }

        // M2.5 Stepped Heat-Set Insert Bore (1.2mm alignment cup + 4.8mm grip bore)
        at(30.0, 24.5, base_t + M25_BOSS_H - M25_INSERT_DEPTH)
            cylinder(d = M25_INSERT_D, h = M25_INSERT_DEPTH + 0.1);
        at(30.0, 24.5, base_t + M25_BOSS_H - M25_GUIDE_H)
            cylinder(d = M25_GUIDE_D, h = M25_GUIDE_H + 0.1);

        // M3 Stepped Heat-Set Insert Bore (1.2mm alignment cup + 5.3mm grip bore)
        at(30.0, 9.5, base_t + 9.5 - M3_INSERT_DEPTH)
            cylinder(d = M3_INSERT_D, h = M3_INSERT_DEPTH + 0.1);
        at(30.0, 9.5, base_t + 9.5 - M3_GUIDE_H)
            cylinder(d = M3_GUIDE_D, h = M3_GUIDE_H + 0.1);
    }
}

module amp_conic_gauge() {
    strip_w = 10.0;
    strip_h = 26.0;
    strip_t = 1.6;

    hull() {
        for (x = [3 : 4 : 7], y = [3 : 20 : 23])
            at(x, y, 0) cylinder(r = 3, h = strip_t);
    }
    for (gy = [0 : 1]) {
        at(strip_w / 2, 5.0 + gy * AMP_PEG_SPACING, strip_t) {
            cylinder(d = AMP_BASE_D, h = 1.5);
            at(0, 0, 1.5) cylinder(d1 = AMP_PEG_D1, d2 = AMP_PEG_D2, h = AMP_PEG_H);
        }
    }
}

module split_seam_test() {
    at(0, 0, 0) {
        box(12.0, 12.0, 6.0);
        at(12.0, 6.0, 3.0)
            rot(0, 90, 0)
                cylinder(d1 = WALL_PIN_D1, d2 = WALL_PIN_D2, h = WALL_PIN_L);
    }
    at(20.0, 0, 0) {
        difference() {
            box(12.0, 12.0, 6.0);
            at(-0.1, 6.0, 3.0)
                rot(0, 90, 0)
                    cylinder(d = WALL_SOCKET_D, h = WALL_PIN_L + 0.5);
        }
    }
}

main_calibration_swatch();
at(48.0, 4.0, 0) amp_conic_gauge();
at(66.0, 11.0, 0) split_seam_test();

