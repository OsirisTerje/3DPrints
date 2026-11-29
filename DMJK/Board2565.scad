// Board2565: base plate carrying one 25/65 prototype board flat, with a round ear on each short end.
// Stands as ControllerBoard: heat-set inserts for M2.5, rounded feet. Drill the four corner raster holes.
// All sizes in mm. Prints flat, no supports.
//
//     +-------------------------------------+
//     | o                                 o |
//   o(|   [        25/65 board          ]   |)o  <- round ears with screw holes
//     | o                                 o |
//     +-------------------------------------+
//  (0,0)
use <../boards.scad>
use <../stands.scad>

$fn = 48;

plate_t    = 4;      // plate thickness
margin     = 5;      // plate edge to board edge
stand_d    = 8;
stand_h    = 7;      // stand height above the plate
hole_comp  = 0.4;    // printed holes come out this much small (4 mm printed as 3.6)
hole       = 4 + hole_comp;  // stand hole for heat-set inserts
hole_depth = 5;      // from the stand top; the insert needs 4
fillet_r   = 4;      // rounded foot where a stand meets the plate
frame      = 5;      // plate left around the cut-out, measured from the stand edges

board      = board_25_65();
// no mounting holes: drill the corner raster holes
holes      = [for (c = [1, 25], r = [1, 9]) [margin, margin] + board_raster_xy(board, c, r)];

plate_w    = margin + board_length(board) + margin;
plate_l    = margin + board_width(board) + margin;

ear_r      = 10;     // round ears on the short ends
ear_hole   = 4 + hole_comp;

module plate() {
    difference() {
        union() {
            cube([plate_w, plate_l, plate_t]);
            for (x = [0, plate_w]) translate([x, plate_l / 2, 0]) cylinder(r = ear_r, h = plate_t);
        }
        for (x = [-ear_r / 2, plate_w + ear_r / 2])
            translate([x, plate_l / 2, -1]) cylinder(d = ear_hole, h = plate_t + 2);
        // Cut-out between the stands: the stands sit only 20 mm apart across y, so the x inset
        // alone keeps the plate around them and the cut-out reaches their centers across y.
        inset = stand_d / 2 + fillet_r + frame;
        lo = [min([for (q = holes) q[0]]) + inset, min([for (q = holes) q[1]])];
        hi = [max([for (q = holes) q[0]]) - inset, max([for (q = holes) q[1]])];
        translate([lo[0], lo[1], -1]) cube([hi[0] - lo[0], hi[1] - lo[1], plate_t + 2]);
    }
}

echo(plate = [plate_w, plate_l]);

plate();
clip_to_plate(plate_w, plate_l)
    for (q = holes) translate([q[0], q[1], plate_t]) standoff(stand_d, stand_h, hole, hole_depth, fillet_r);

// Board shown see-through in preview (F5) only
%translate([margin, margin, plate_t + stand_h]) board(board);
