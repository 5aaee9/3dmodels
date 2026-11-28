use <common.scad>

// obj_2_Body1.stl. Sections through half of one grip, mirrored and repeated
// around the nut. Each row gives Z, body radius, then radial relief in mm at
// the angles in half_angles. The extra three angles span the round valley.
module grip_body(grip_scale) {
    half_angles = [0, 2.26, 3.04, 3.79, 4.45, 5, 5.38, 6.81, 7.68, 8.83,
                   10.27, 11.95, 13.85, 15.89, 18.02, 22, 26, 30];
    straight = [3.844, 3.859, 3.838, 3.754, 3.614, 3.421, 3.197, 2.101, 1.601, 1.154, 0.754, 0.435, 0.196, 0.050];
    rows = [
        [0, 14.8, [3.844, 3.859, 3.828, 3.716, 3.521, 3.151, 2.843, 1.856, 1.457, 1.066, 0.708, 0.412, 0.188, 0.049]],
        [0.2, 15, straight], [4, 15, straight],
        [4.599, 15, [3.799, 3.814, 3.786, 3.706, 3.575, 3.388, 3.181, 2.101, 1.601, 1.155, 0.755, 0.435, 0.196, 0.050]],
        [5.184, 15, [3.665, 3.679, 3.662, 3.593, 3.469, 3.309, 3.140, 2.101, 1.601, 1.156, 0.755, 0.435, 0.196, 0.050]],
        [5.742, 15, [3.445, 3.459, 3.454, 3.395, 3.290, 3.150, 3.020, 2.101, 1.601, 1.156, 0.755, 0.435, 0.196, 0.050]],
        [6.262, 15, [3.143, 3.157, 3.159, 3.120, 3.032, 2.917, 2.811, 2.101, 1.601, 1.157, 0.755, 0.435, 0.196, 0.050]],
        [6.586, 15, [2.883, 2.897, 2.908, 2.886, 2.820, 2.722, 2.625, 2.060, 1.601, 1.157, 0.755, 0.435, 0.196, 0.050]],
        [6.900, 15, [2.583, 2.597, 2.608, 2.606, 2.551, 2.469, 2.390, 1.939, 1.576, 1.158, 0.755, 0.435, 0.192, 0.032]],
        [7.200, 15, [2.240, 2.253, 2.264, 2.268, 2.239, 2.175, 2.108, 1.738, 1.462, 1.100, 0.724, 0.397, 0.128]],
        [7.500, 15, [1.777, 1.790, 1.801, 1.814, 1.810, 1.778, 1.728, 1.448, 1.227, 0.921, 0.579, 0.245, 0.011]],
        [7.720, 15, [1.312, 1.324, 1.335, 1.347, 1.361, 1.356, 1.336, 1.136, 0.949, 0.683, 0.353, 0.061]],
        [7.900, 15, [0.728, 0.740, 0.750, 0.762, 0.775, 0.788, 0.797, 0.724, 0.573, 0.329, 0.103, 0.004]],
        [8.000, 15, [0.216, 0.217, 0.222, 0.225, 0.226, 0.228, 0.230, 0.250, 0.219, 0.136, 0.040]],
        [8.086, 15, [0.088, 0.085, 0.089, 0.091, 0.090, 0.091, 0.093, 0.102, 0.089, 0.053, 0.008]],
        [8.210, 14.992, [0.010, 0.007, 0.010, 0.012, 0.010, 0.010, 0.010, 0.016, 0.012, 0.005]],
        [8.345, 14.966, []], [8.586, 14.866, []], [8.793, 14.707, []],
        [9.707, 13.793, []], [9.866, 13.586, []], [9.966, 13.345, []],
        [10, 13.0858, []], [10.4, 13.0858, []]
    ];
    function point(row, j, angle) =
        let (extra = j < len(row[2]) ? row[2][j] : 0, r = row[1] + grip_scale * extra)
        [r * cos(angle), r * sin(angle), row[0]];
    loft([for (row = rows) [for (lobe = [0 : 5]) let (a = 14 + 60 * lobe) each concat(
        [for (j = [0 : len(half_angles) - 2]) point(row, j, a + half_angles[j])],
        [for (j = [len(half_angles) - 1 : -1 : 1]) point(row, j, a + 60 - half_angles[j])]
    )]]);
}

module nut_bore(pitch, fit_offset) {
    // The female crest and root diameters have separate clearances. The rim
    // narrows above the last turn to compress the fingers on the ball.
    root = 11.111 + fit_offset;
    crest = 12.228 + fit_offset;
    root_flat = 0.214;
    crest_flat = 0.141;
    phase = 0.089;
    intersection() {
        // Stagger core and tooth samples relative to the lead-in. Coincident
        // edges can otherwise collapse at print-bed coordinates in a float STL.
        thread_blank(root, crest, root_flat, crest_flat, phase, -0.1, 10.5, pitch,
                     facet_phases = [1 / 2, 1 / 6]);
        rotate_extrude($fn = 144)
            polygon([[0, -0.2], [crest + 1, -0.2], [crest + 1, 8.1], [11.682, 8.1],
                     [10.126, 9.423], [10, 9.8], [10, 10.5], [0, 10.5]]);
    }
    // A 0.2 mm lead-in follows the helical edge at the bed side.
    function lead_radius(a, z) =
        let (cycle = (z - phase) / pitch - a / 360,
             d = abs(cycle - round(cycle)),
             rise = min(1, max(0, (d - crest_flat / 2) * 2 / (1 - root_flat - crest_flat))))
        crest + (root - crest) * rise + 0.2 - z;
    // Past 0.2 mm the cutter tapers inside the bore for a solid overlap.
    loft([for (z = [-0.04, 0, 0.1, 0.23]) [for (a = [0 : 3 : 357])
        let (r = lead_radius(a, z)) [r * cos(a), r * sin(a), z]]]);
}

module magsafe_nut(grip_scale = 1, fit_offset = 0, pitch = joint_pitch()) {
    difference() {
        grip_body(grip_scale);
        nut_bore(pitch, fit_offset);
    }
}

magsafe_nut();
