// HavnaMotors: four L9110 motor boards along the top, two at each side edge, for easy wiring.
// Power board (a raster piece of the Larger board) turned flat right of the Larger board, its top 10 mm lower.
// 156.3 x 140.9 with ears: fits the Ultimaker 3 either way round.
//
//   +----+---------------------------------------------------+----+
//   | o  |                                                   |  o |
//   +----+---------------------------------------------------+----+
//   |  [L9110]                                     [L9110]        |
//   |  [L9110]           (window)                  [L9110]        |
//   |  [ Larger board  ]    [ power, Larger board piece  ]        )o
// o(|  [ 20 columns    ]    [ 15 columns, turned flat    ]        |
//   |                                              o     o        |  <- low screw holes
//   +-------------------------------------------------------------+
//  (0,0)
include <scb_lib.scad>

motor_boards = 4;
motor_cols   = 2;
motor_rot    = [0, 180, 0, 180];  // right column turned half round, mirroring the left column
// Power board: a 15-column piece of the Larger board (veroboard), turned flat: rows A-X along x.
// Stands at B1, X1 (bottom) and B14, X14 (top), boards.scad numbering. Started from the 40/60 hole spacing
// rounded down to the raster, 2 pitches narrower; then the bottom pair moved 1 pitch down: 13 x 22 pitches.
power       = larger_board(15);
power_rot   = 90;
// Power board and its stands moved 2 raster steps (5.08) right, away from the Larger board.
power_pos   = [margin + board_length(larger) + gap + 2 * 2.54, margin + board_width(larger) - power_size[1] - 10];  // top 10 below the Larger board top
plate_w     = margin + board_length(larger) + gap + 2 * 2.54 + power_size[0] + margin;
motor_col_x = [margin, plate_w - margin - motor_col_w[1]];  // right column at the right plate edge
power_inset = [stand_clear, 0];  // larger cut-out: reaches the stand centers along y
// Empty area between the two L9110 columns, above the Larger board and the power board.
extra_windows = [[[max([for (q = l9110_stands) if (q[0] < plate_w / 2) q[0]]) + stand_clear,
                   max_axis(concat(larger_stands, power_stands), 1) + stand_clear],
                  [min([for (q = l9110_stands) if (q[0] > plate_w / 2) q[0]]) - stand_clear, plate_l - frame]]];
power_holes = [for (c = [1, 14], r = ["B", "X"]) board_raster_xy(power, c, raster_row(r))];

// Larger board: a 20-column piece, columns 3-22 as marked on it. Numbers increase to the right,
// row A at the top, letters increase downwards (boards.scad counts columns from 1 at the left edge, rows upwards).
// Stands at A4, A14 (top) and X6, X14 (bottom).
larger       = larger_board(20);
larger_holes = [for (h = [[4, "A"], [14, "A"], [6, "X"], [14, "X"]])
                   board_raster_xy(larger, h[0] - 2, 25 - raster_row(h[1]))];
motor_outer_d = 4.5;  // L9110 stands at the plate edges hold no insert: solid, 4.5 at the top, rounded foot

// Stands and low holes as Sidespor.
hole_comp  = 0.4;             // 4 mm printed as 3.6
screw_hole = 4 + hole_comp;   // heat-set inserts for M2.5
hole_depth = 5;               // from the stand top; the insert needs 4
fillet_r   = 4;
ear_hole   = 4 + hole_comp;
left_ears_y = [plate_l / 3];  // one ear on the left edge, as low as on Sidespor
// Low screw holes, reachable from above: two in the gap between the Larger board and the power board,
// one below the power board's right half, 8 mm screw heads clear of the power stand feet.
low_holes  = let (x = (larger_pos[0] + board_length(larger) + power_pos[0]) / 2)  // middle of the gap
             [[x, 9], [x, 69], [plate_w - 18, 9]];  // the second one 60 above the first
larger_inset_x = 0;  // wider cut-out under the Larger board, reaching its stand centers across x
