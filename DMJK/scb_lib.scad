// Shared base plate for the DMJK SCB boards: a Larger board piece lower left, L9110 motor boards
// upper left, a power board upright upper right, ears for fastening it to a bjelke.
// All sizes in mm. Prints flat, stands up, no supports.
// Part files load this with: include <scb_lib.scad>
// and then set the values that differ from the defaults below. The plate is drawn here.
// An override is evaluated where this file first assigns the variable, so it can only use variables
// assigned above that point here. A helper variable new in the part file is undef there: use let() instead.
//
//   +----+---------------------------------------+----+  <- ears with screw holes
//   | o  |                                       |  o |
//   +----+---------------------------------------+----+
//   |  [L9110]          [ power 40/60, upright ]      |
// o(|                   [                      ]      )o  <- round ears
//   |  [ Larger board  ]                              |
//   |  [ 17 columns    ]                              |
//   +-------------------------------------------------+
//  (0,0)
use <../boards.scad>
use <../stands.scad>

$fn = 48;

plate_t = 4;      // plate thickness
margin  = 5;      // plate edge to board edge
gap     = 5;      // between boards
stand_d = 8;
stand_h = 7;      // stand height above the plate, same for all boards
hole_comp  = 0;   // printed holes come out this much small
screw_hole = 2.5; // M2.5 self-tapping screws on all boards
hole_depth = stand_h;  // from the stand top; stand_h goes down to the plate
fillet_r   = 0;   // rounded foot where a stand meets the plate, 0 for none
frame   = 5;      // plate left around a cut-out, measured from the stand edges

// Larger board broken at column 17. Holes drilled at B2 and X2 now, B15 and X15 to come.
larger       = larger_board(17);
larger_holes = [for (c = [2, 15], r = ["B", "X"]) board_raster_xy(larger, c, raster_row(r))];

l9110   = l9110_driver();
motor_boards = 1;  // L9110 boards, placed from the top-left corner
motor_cols   = 1;  // columns of L9110 boards, filled left to right, then down
motor_rot    = [for (i = [0 : motor_boards - 1]) 0];  // turn of each L9110 in degrees: 0, 90 anti-clockwise, -90 clockwise, 180

// L9110 block: each row as tall as its tallest board, each column as wide as its widest; boards sit at the top of their row.
function footprint(b, rot) = abs(rot) == 90 ? [board_width(b), board_length(b)] : [board_length(b), board_width(b)];
function motor_size(i) = footprint(l9110, motor_rot[i]);
function sum_first(v, n) = n == 0 ? 0 : v[n - 1] + sum_first(v, n - 1);
motor_rows  = ceil(motor_boards / motor_cols);
motor_col_w = [for (c = [0 : motor_cols - 1]) max([for (i = [c : motor_cols : motor_boards - 1]) motor_size(i)[0]])];
motor_row_h = [for (r = [0 : motor_rows - 1])
                  max([for (i = [r * motor_cols : min(motor_boards, (r + 1) * motor_cols) - 1]) motor_size(i)[1]])];
motor_block = [sum_first(motor_col_w, motor_cols) + (motor_cols - 1) * gap,
               sum_first(motor_row_h, motor_rows) + (motor_rows - 1) * gap];
power   = board_40_60();
power_rot = 90;    // 90: upright, the 60 mm edge along y
power_size = footprint(power, power_rot);
power_holes = board_holes(power);  // stand positions in board coordinates

plate_w = margin + max(board_length(larger), motor_block[0] + gap + power_size[0]) + margin;
plate_l = margin + board_width(larger) + gap + max(power_size[1], motor_block[1]) + margin;

larger_pos = [margin, margin];
// Left edge of each L9110 column; a part file can spread the columns out, e.g. one at the right plate edge.
motor_col_x = [for (c = [0 : motor_cols - 1]) margin + sum_first(motor_col_w, c) + c * gap];
l9110_pos  = [for (i = [0 : motor_boards - 1])
                 let (c = i % motor_cols, r = floor(i / motor_cols))
                 [motor_col_x[c],
                  plate_l - margin - sum_first(motor_row_h, r) - r * gap - motor_size(i)[1]]];
power_pos  = [plate_w - margin - power_size[0], plate_l - margin - power_size[1]];

ear_w      = 16;  // top-corner tabs
ear_l      = 12;
ear_hole   = 3.2;
low_holes  = [];  // screw holes right of the Larger board, below the empty area
larger_inset_x = stand_d / 2 + fillet_r + frame;  // cut-out inset across x under the Larger board
side_ear_r = 10;  // round ears on the left and right edges
side_ear_y = 0.3 * plate_l;
left_ears_y = [side_ear_y];  // round ears on the left edge, where the L9110 boards are
side_ears  = concat([for (y = left_ears_y) [0, y]], [[plate_w, side_ear_y]]);  // ear centers on the plate edge

// Board point v after turning the board by rot, measured from the lower-left corner of its footprint.
function turned(b, rot, v) = rot == 90 ? [board_width(b) - v[1], v[0]] : rot == -90 ? [v[1], board_length(b) - v[0]]
                           : rot == 180 ? [board_length(b) - v[0], board_width(b) - v[1]] : v;
module turn(b, rot) {
    translate(rot == 90 ? [board_width(b), 0] : rot == -90 ? [0, board_length(b)]
              : rot == 180 ? [board_length(b), board_width(b)] : [0, 0]) rotate(rot) children();
}
function power_xy(v) = power_pos + turned(power, power_rot, v);

module stands(points, h, screw) {
    for (q = points) translate([q[0], q[1], plate_t]) standoff(stand_d, h, screw, hole_depth, fillet_r);
}

// Rectangular hole through the plate from corner lo to corner hi; skipped if it has no area.
module window(lo, hi) {
    if (hi[0] > lo[0] && hi[1] > lo[1])
        translate([lo[0], lo[1], -1]) cube([hi[0] - lo[0], hi[1] - lo[1], plate_t + 2]);
}

// Cut-out inside a rectangle of stands, keeping `frame` of plate around each stand.
// inset_x = 0 lets the cut-out reach the stand centers across x; the y inset alone keeps the plate around the stands then.
// inset_y = 0 does the same along y.
module cutout(points, inset_x = stand_d / 2 + fillet_r + frame, inset_y = stand_d / 2 + fillet_r + frame) {
    window([min([for (q = points) q[0]]) + inset_x, min([for (q = points) q[1]]) + inset_y],
           [max([for (q = points) q[0]]) - inset_x, max([for (q = points) q[1]]) - inset_y]);
}

function min_axis(points, a) = min([for (q = points) q[a]]);
function max_axis(points, a) = max([for (q = points) q[a]]);
stand_clear = stand_d / 2 + fillet_r + frame;  // plate kept between a window and a stand center
power_inset = [stand_clear, stand_clear];  // cut-out inset under the power board, x and y; 0 reaches the stand centers

module plate() {
    difference() {
        union() {
            cube([plate_w, plate_l, plate_t]);
            for (x = [0, plate_w - ear_w]) translate([x, plate_l, 0]) cube([ear_w, ear_l, plate_t]);
            for (e = side_ears) translate([e[0], e[1], 0]) cylinder(r = side_ear_r, h = plate_t);
        }
        for (x = [ear_w / 2, plate_w - ear_w / 2])
            translate([x, plate_l + ear_l / 2, -1]) cylinder(d = ear_hole, h = plate_t + 2);
        for (q = low_holes) translate([q[0], q[1], -1]) cylinder(d = ear_hole, h = plate_t + 2);
        for (e = side_ears)
            translate([e[0] + (e[0] > 0 ? 1 : -1) * side_ear_r / 2, e[1], -1]) cylinder(d = ear_hole, h = plate_t + 2);
        cutout([for (v = larger_holes) larger_pos + v], larger_inset_x);
        cutout(power_stands, power_inset[0], power_inset[1]);
        for (w = extra_windows) window(w[0], w[1]);
        // empty area right of the Larger board, below the power board
        window([larger_pos[0] + board_length(larger) + frame,
                len(low_holes) > 0 ? max_axis(low_holes, 1) + ear_hole / 2 + frame : frame],
               [plate_w - frame, min_axis(power_stands, 1) - stand_clear]);
        // empty area between the Larger board and the lowest L9110, left of the power board
        window([frame, max_axis(larger_stands, 1) + stand_clear],
               [min_axis(power_stands, 0) - stand_clear, min_axis(l9110_stands, 1) - stand_clear]);
    }
}

larger_stands = [for (v = larger_holes) larger_pos + v];
l9110_stands  = [for (i = [0 : motor_boards - 1], v = board_holes(l9110)) l9110_pos[i] + turned(l9110, motor_rot[i], v)];
motor_outer_d = 0;  // > 0: the L9110 holes towards the nearer side edge get solid stands this wide at the top, no insert
// L9110 stands that are outer (true) or not (false); with motor_outer_d = 0 none are outer.
function l9110_outer(i, q) = let (mid = l9110_pos[i][0] + motor_size(i)[0] / 2)
    motor_outer_d > 0 && (q[0] < mid) == (mid < plate_w / 2);
function l9110_select(outer) = [for (i = [0 : motor_boards - 1], v = board_holes(l9110))
    let (q = l9110_pos[i] + turned(l9110, motor_rot[i], v)) if (l9110_outer(i, q) == outer) q];
assert(min_axis(l9110_pos, 1) >= larger_pos[1] + board_width(larger) + gap - 0.01, "motor boards overlap the Larger board");
power_stands  = [for (v = power_holes) power_xy(v)];
extra_windows = [];  // more [lo, hi] cut-outs for a layout's own empty areas
echo(plate = [plate_w, plate_l]);

plate();
clip_to_plate(plate_w, plate_l) {
    stands(larger_stands, stand_h, screw_hole);
    stands(l9110_select(false), stand_h, screw_hole);
    for (q = l9110_select(true)) translate([q[0], q[1], plate_t]) standoff(motor_outer_d, stand_h, 0, 0, fillet_r);
    stands(power_stands, stand_h, screw_hole);
}

// Boards shown see-through in preview (F5) only
%translate([larger_pos[0], larger_pos[1], plate_t + stand_h]) board(larger);
for (i = [0 : motor_boards - 1]) %translate([l9110_pos[i][0], l9110_pos[i][1], plate_t + stand_h]) turn(l9110, motor_rot[i]) board(l9110);
%translate([power_pos[0], power_pos[1], plate_t + stand_h]) turn(power, power_rot) board(power);
