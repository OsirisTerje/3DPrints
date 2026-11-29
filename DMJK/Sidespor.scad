// Sidespor: VallekilenSCB with two L9110 motor boards, stacked left of the power board.
// Stands as ControllerBoard: heat-set inserts for M2.5, rounded feet.
include <VallekilenSCB.scad>

motor_boards = 2;
hole_comp  = 0.4;             // 4 mm printed as 3.6
screw_hole = 4 + hole_comp;   // heat-set inserts for M2.5
hole_depth = 5;               // from the stand top; the insert needs 4
fillet_r   = 4;
ear_hole   = 4 + hole_comp;
left_ears_y = [plate_l / 3, 2 * plate_l / 3];  // two ears spread evenly along the left (L9110) edge
// Low screw holes right of the Larger board, reachable from above; y as ControllerBoard.
// 8 mm screw heads stay clear of the Larger board's stand feet and the plate edge.
low_holes  = [[plate_w - 26, 9], [plate_w - 9, 9]];
larger_inset_x = 0;  // wider cut-out under the Larger board, reaching its stand centers across x
