// ControllerBoardCover: cover over the ControllerBoard plate, in two parts.
//   walls: a frame around the plate, standing on the bjelke and screwed to it with a round ear on each side.
//   roof:  a lid with tabs hanging down inside the walls, screwed through the walls into heat-set
//          inserts in the tabs.
// Wire and USB openings come down from the top of the walls: lay the wires in, then put the roof on.
// All sizes in mm. Export each part with -D part="walls" or -D part="roof".
//
// Walls seen from the front (plate coordinates):
//
//      notch            notch over ear + wires             notch      <- plate's top ears pass under
//   +-[    ]-----------[        |         ]--------------[    ]-+
//  [ ]                                                         [ ]  <- notches for the plate's round ears
//   |   [ Uno ]          [ shield ]           [power]           |
//  (o)                                       (vents in roof)   (o)  <- ears for the walls
//   +-------[USB]--------[ wires  ]-----------------------------+
//
// Walls print rim down: the openings are open at the top, only the ear notches bridge (18-22 mm).
// Roof prints roof down with the tabs standing up, no supports.
cover_mode = true;
include <ControllerBoard.scad>

part = "walls";    // walls or roof

wall      = 3;
roof      = 3;
cover_h   = 40;    // wall height above the bjelke; plate top is at 4, shield board top at 17
clear     = 1;     // plate edge to inner wall
opening_floor = 10;  // wire and USB openings run from the top of the walls down to this height; USB bottom at 13, wire contacts at 15

ear_notch_h = plate_t + 6;    // plate ear plus screw head
wall_ear_y  = 0.7 * plate_l;  // short-side ears for the walls, clear of the plate's round ears at 0.3 * plate_l
wall_ear_x  = 0.25 * plate_w;  // long-side ears: back one here, clear of the plate's top ears; front one mirrored

usb_left = 13;   // measured: USB socket side nearest the plate edge, from the x = 0 plate edge
usb_w    = 12;   // USB-B socket
usb_play = 4;    // each side, room for the plug body

tab_w   = 12;
tab_t   = 6;                  // takes the heat-set insert
tab_h   = 14;                 // below the roof
tab_hole_z = cover_h - tab_h / 2;
tab_ys  = [0.2, 0.8] * plate_l;  // two tabs on each short side keep the roof flat

vent_w     = 2.5;
vent_pitch = 5;

lo   = [-clear - wall, -clear - wall];  // outer corner
size = [plate_w + 2 * (clear + wall), plate_l + 2 * (clear + wall)];
inner_lo   = [-clear, -clear];
inner_size = [plate_w + 2 * clear, plate_l + 2 * clear];

// Opening through the front (y = 0) or back long wall, from height z0 to z1.
module long_wall_opening(x0, x1, z0, z1, back) {
    y = back ? plate_l + clear - 1 : lo[1] - 1;
    translate([x0, y, z0]) cube([x1 - x0, wall + 2, z1 - z0]);
}

// Hole through a short wall at height z: left (x = 0 side) or right.
module short_wall_hole(y, z, right) {
    x = right ? plate_w + clear - 1 : lo[0] - 1;
    translate([x, y, z]) rotate([0, 90, 0]) cylinder(d = ear_hole, h = wall + 2);
}

module walls() {
    shield_x = [shield_pos[0], shield_pos[0] + board_width(shield)];
    hi = lo + size;
    // [center on the outer wall face, outward direction]: left, right, back, front
    ears = [[[lo[0], wall_ear_y], [-1, 0]], [[hi[0], wall_ear_y], [1, 0]],
            [[wall_ear_x, hi[1]], [0, 1]], [[plate_w - wall_ear_x, lo[1]], [0, -1]]];
    difference() {
        union() {
            translate([lo[0], lo[1], 0]) cube([size[0], size[1], cover_h]);
            for (e = ears) translate(e[0]) cylinder(r = side_ear_r, h = plate_t);
        }
        translate([inner_lo[0], inner_lo[1], -1]) cube([inner_size[0], inner_size[1], cover_h + 2]);
        for (back = [false, true]) long_wall_opening(shield_x[0], shield_x[1], opening_floor, cover_h + 1, back);
        long_wall_opening(usb_left - usb_play, usb_left + usb_w + usb_play, opening_floor, cover_h + 1, false);
        for (x = ear_x) long_wall_opening(x - 1, x + ear_w + 1, -1, ear_notch_h, true);
        for (x = [lo[0] - 1, plate_w + clear - 1])
            translate([x, side_ear_y - side_ear_r - 1, -1]) cube([wall + 2, 2 * side_ear_r + 2, ear_notch_h + 1]);
        for (e = ears) translate([each e[0] + e[1] * side_ear_r / 2, -1]) cylinder(d = ear_hole, h = plate_t + 2);
        for (right = [false, true], y = tab_ys) short_wall_hole(y, tab_hole_z, right);
    }
}

module vents() {
    w = board_width(power);
    n = floor(w / vent_pitch);
    for (i = [0 : n - 1])
        translate([power_pos[0] + (w - (n - 1) * vent_pitch) / 2 + i * vent_pitch - vent_w / 2,
                   power_pos[1] + 5, cover_h - 1])
            cube([vent_w, board_length(power) - 10, roof + 2]);
}

// Roof in place on the walls: z from cover_h up, tabs hanging down against the short walls' inner faces.
module roof() {
    difference() {
        union() {
            translate([lo[0], lo[1], cover_h]) cube([size[0], size[1], roof]);
            for (x = [inner_lo[0], inner_lo[0] + inner_size[0] - tab_t], y = tab_ys)
                translate([x, y - tab_w / 2, cover_h - tab_h]) cube([tab_t, tab_w, tab_h + 0.01]);
        }
        vents();
        for (x = [inner_lo[0] - 1, inner_lo[0] + inner_size[0] - tab_t - 1], y = tab_ys)
            translate([x, y, tab_hole_z]) rotate([0, 90, 0]) cylinder(d = hole, h = tab_t + 2);
    }
}

echo(cover_outside = [size[0], size[1], cover_h + roof]);

if (part == "walls") {
    walls();
} else if (part == "roof") {
    // Print orientation: roof on the bed, tabs up
    translate([0, 0, cover_h + roof]) rotate([180, 0, 0]) roof();
}
