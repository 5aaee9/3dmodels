// Dimensions in mm. Both mating threads use the same right-hand lead.
function joint_pitch() = 2;

function arc_points(center, radius, start, end, steps) = [
    for (i = [0 : steps]) let (a = start + (end - start) * i / steps)
        center + radius * [cos(a), sin(a)]
];

// Corresponding points of successive closed sections. Triangulate each strip
// explicitly since the flanks of a helix need not be planar quadrilaterals.
module loft(rings, fan_caps = false) {
    n = len(rings[0]);
    last = (len(rings) - 1) * n;
    // A fan avoids coplanarity errors after rotation. Its first vertex must
    // see the entire end contour without crossing the boundary.
    cap = fan_caps ? [for (j = [1 : n - 2]) [0, j, j + 1]] : [[for (j = [0 : n - 1]) j]];
    polyhedron(
        points = [for (ring = rings) each ring],
        faces = concat(
            cap,
            [for (i = [0 : len(rings) - 2], j = [0 : n - 1])
                let (a = i * n + j, b = i * n + (j + 1) % n)
                each [[a, a + n, b + n], [a, b + n, b]]],
            [for (face = cap) [for (j = [len(face) - 1 : -1 : 0]) last + face[j]]]
        ),
        convexity = 16
    );
}

// The caller trims the screw blank with the actual rim or shoulder.
// root_flat and crest_flat are fractions of one pitch.
module thread_blank(root_r, crest_r, root_flat, crest_flat, crest_z,
                    z_min, z_max, pitch = joint_pitch(), steps = 120, facet_phases = [0, 0]) {
    first_turn = floor((z_min - crest_z) / pitch) - 1;
    last_turn = ceil((z_max - crest_z) / pitch) + 1;
    // Extend the flank slightly into the core for a solid Boolean union.
    overlap = 0.04;
    half_crest = pitch * crest_flat / 2;
    half_base = pitch * (1 - root_flat) / 2;
    half_join = half_base + overlap * (half_base - half_crest) / (crest_r - root_r);
    tooth = [[root_r - overlap, half_join], [crest_r, half_crest],
             [crest_r, -half_crest], [root_r - overlap, -half_join]];
    union() {
        translate([0, 0, z_min - pitch]) rotate([0, 0, 360 * facet_phases.x / steps])
            cylinder(r = root_r, h = z_max - z_min + 2 * pitch, $fn = steps);
        loft([for (i = [first_turn * steps : last_turn * steps])
            let (turn = (i + facet_phases.y) / steps, a = 360 * turn, z = crest_z + pitch * turn)
            [for (p = tooth) [p.x * cos(a), p.x * sin(a), z + p.y]]]);
    }
}
