// X across the rack, Y rearward from the front rail, Z up. Units: mm.
show_device = false;
mount_x = 3;
mount_y_offset = 0;
$fn = 48;

// Reference STEP: 257 mm wide with 6 mm outside corner radii and 5 mm ears.
// Reduce face_width to 254 for a 256 mm bed without moving the slot centres.
face_width = 257;
height = 44.45;
gap = 0.2;
pitch = 236.19754;
levels = [[6.37074, 22.22074, 38.12074], [6.32926, 22.22926, 38.07926]];
ear_depth = 5;
ear_radius = 6;
opening_width = 214;
upper_rail_extension = 2;
width = 216;
depth = 128;
floor = 4;
floor_top = gap + floor;
plate = 4.4;
plate_depth = 39.60487;
body = [212.9, 113, 32.5];
front = ear_depth + 0.5;
// The first-fit position keeps the raised mounting web around the device mid/rear
// transition; moving it all the way to the tail leaves the UDB bottom slot unsupported.
mount_y = front + body[1] / 2 + mount_y_offset;
body_z = floor_top + plate;
eps = 0.02;

assert(abs(mount_y_offset) <= 7, "Keep the integral mount around the middle web");
assert(face_width >= 254 && opening_width > body[0]);
assert(body_z + body[2] < height - gap);

module rounded_rect(size, radius) {
    hull()
        for (side_x = [-1, 1], side_y = [-1, 1])
            translate([side_x * (size[0] / 2 - radius), side_y * (size[1] / 2 - radius)])
                circle(r = radius);
}

module rack_ear(side) {
    ear_width = (face_width - opening_width) / 2;
    ear_height = height - 2 * gap;
    translate([side * (opening_width / 2 + ear_width / 2), ear_depth, height / 2])
        rotate([90, 0, 0])
            linear_extrude(ear_depth)
                union() {
                    rounded_rect([ear_width, ear_height], ear_radius);
                    translate([-side * (ear_width - ear_radius) / 2, 0])
                        square([ear_radius, ear_height], center = true);
                }
}

module front_panel() {
    difference() {
        union() {
            for (side = [-1, 1]) rack_ear(side);
            translate([-opening_width / 2 - eps, 0, gap])
                cube([opening_width + 2 * eps, ear_depth, height - 2 * gap]);
        }
        translate([-opening_width / 2, -eps, body_z - 0.5])
            cube([opening_width, ear_depth + 2 * eps, body[2] + 1 - upper_rail_extension]);
    }
}

module tray() {
    difference() {
        union() {
            translate([-width / 2, 0, gap]) cube([width, depth, floor]);
            front_panel();
            for (side = [-1, 1]) {
                translate([side * 84 - 8, front + body[1] + 1, floor_top - eps])
                    cube([16, 4, plate + 3]);
            }
            translate([mount_x, mount_y, floor_top - eps]) raised_backplate();
        }
        for (side = [-1, 1], level = levels[side < 0 ? 0 : 1])
            hull()
                for (dx = [-2, 2])
                    translate([side * pitch / 2 + dx, -eps, level])
                        rotate([-90, 0, 0]) cylinder(d = 7, h = ear_depth + 2 * eps);
        for (index = [0, 1])
            translate([mount_x - 33.01825 + 60 * index + 5.7, mount_y - 6.8, -eps])
                cube([3.3, 13, floor_top + plate + 2 * eps]);
        for (xx = [-80 : 20 : 80], yy = [19, 103])
            if (yy == 19 || abs(xx) == 80) translate([xx, yy, 0]) linear_extrude(floor_top + eps)
                rounded_rect([12, 20], 2);
    }
}

module raised_backplate() {
    linear_extrude(plate) rounded_rect([126, plate_depth], 2);
    for (index = [0, 1]) {
        hook_x = -33.01825 + 60 * index;
        end_y = 25.6537 - plate_depth / 2;
        stem_y = 13.4 - plate_depth / 2;
        cap_y = (index == 0 ? 13.02306 : 13.27306) - plate_depth / 2;
        translate([hook_x, stem_y, plate - eps])
            cube([5.5, end_y - stem_y, 2 + eps]);
        translate([hook_x, cap_y, plate + 2 - eps])
            cube([8.57825, end_y - cap_y, 0.9 + eps]);
    }
}

translate([0, 0, -gap]) {
    tray();
    if (show_device)
        %translate([-body[0] / 2, front, body_z]) cube(body);
}
