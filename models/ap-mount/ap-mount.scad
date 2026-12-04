thickness = 2;
hole_diameter = 3;
edge_clearance = 4;
pitch_x = 200;
pitch_y = 210;
corner_radius = 2;
$fn = 96;

margin = edge_clearance + hole_diameter / 2;
width = pitch_x + 2 * margin;
depth = pitch_y + 2 * margin;
assert(pitch_x > hole_diameter && pitch_y > hole_diameter);
assert(thickness > 0 && hole_diameter > 0 && edge_clearance > 0);
assert(corner_radius > 0 && corner_radius <= margin);

linear_extrude(height = thickness)
    difference() {
        hull()
            for (cx = [corner_radius, width - corner_radius],
                 cy = [corner_radius, depth - corner_radius])
                translate([cx, cy]) circle(r = corner_radius);
        for (cx = [margin, margin + pitch_x], cy = [margin, margin + pitch_y])
            translate([cx, cy]) circle(d = hole_diameter);
    }
