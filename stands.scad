// Shared stands for board plates. All sizes in mm.
// Part files load this with: use <stands.scad>

// Stand of diameter d and height h, with a concave rounded foot of radius fillet_r (0 for none).
// The hole (0 for a solid stand) goes hole_depth down from the top.
// The top leg_clear stays d wide, clear of component legs under the board.
module standoff(d, h, hole, hole_depth, fillet_r, leg_clear = 3) {
    assert(h - fillet_r >= leg_clear, "stand too short for its fillet");
    difference() {
        union() {
            cylinder(d = d, h = h);
            if (fillet_r > 0) rotate_extrude() translate([d / 2, 0]) difference() {
                square(fillet_r);
                translate([fillet_r, fillet_r]) circle(r = fillet_r);
            }
        }
        if (hole > 0) translate([0, 0, h - hole_depth]) cylinder(d = hole, h = hole_depth + 1);
    }
}

// Cuts away whatever the children put outside the plate rectangle, such as stand feet at the edge.
module clip_to_plate(w, l) {
    intersection() {
        children();
        cube([w, l, 100]);
    }
}
