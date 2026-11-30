use <common.scad>

// 底面放置充电盘的圆槽直径，按直壁处测量（mm）。
charger_cavity_diameter = 56.156;

// 外环高度，从环底量到充电盘槽外侧的水平台阶（mm）。
charger_skirt_height = 4.141;

/* [Hidden] */
skirt_wall = 2.02;
foot_fillet = 0.505;
ledge_z = 4.141; // Datum of the measured shell and socket profiles.

function original_cavity_radius() = 28.078;
function cavity_radius(d = charger_cavity_diameter) =
    assert(is_num(d) && d > 0, "charger_cavity_diameter must be a positive number in mm") d / 2;

function skirt_bottom_z(h) =
    assert(is_num(h) && h > 0, "charger_skirt_height must be a positive number in mm") ledge_z - h;
// Each corner can use up to a third of the ring height, leaving a straight wall.
function skirt_foot_radius(h) = min(foot_fillet, h / 3);

// obj_1_组合体.stl. Work in the socket's frame until the final bed placement.
module charger_shell(cavity_diameter = charger_cavity_diameter, skirt_height = charger_skirt_height) {
    cavity_r = cavity_radius(cavity_diameter);
    outer_r = cavity_r + skirt_wall;
    pocket_scale = cavity_r / original_cavity_radius();
    bottom_z = skirt_bottom_z(skirt_height);
    foot_r = skirt_foot_radius(skirt_height);
    roof_fillet = min(0.303 * min(1, pocket_scale), skirt_height / 3);

    // Fit the shoulder between the skirt and the fixed socket foot. A skirt
    // narrower than the foot joins it directly with a conical transition.
    neck_r = 12.150;
    shoulder_scale = min(1, (cavity_r - neck_r) / (original_cavity_radius() - neck_r));
    shoulder = cavity_r <= neck_r ? [] : [
        for (p = concat(arc_points([20.8993, 13.736], 6.565, -90, -135, 6), [[15.350, 10]]))
            [neck_r + (p.x - neck_r) * shoulder_scale, p.y]
    ];
    rotate_extrude($fn = 180, convexity = 8)
        polygon(concat(
            [[0, 5.151], [20.4525 * pocket_scale, 5.151], [21.4625 * pocket_scale, ledge_z]],
            arc_points([cavity_r - roof_fillet, ledge_z - roof_fillet], roof_fillet, 90, 0, 6),
            arc_points([cavity_r + foot_r, bottom_z + foot_r], foot_r, 180, 270, 6),
            arc_points([outer_r - foot_r, bottom_z + foot_r], foot_r, -90, 0, 6),
            arc_points([cavity_r, 5.151], skirt_wall, 0, 90, 7),
            shoulder,
            [[neck_r, 10], [11.995, 10.20], [11.856, 10.54],
             [11.811, 10.90], [11.811, 12.5], [0, 12.5]]
        ));
}

module cable_opening(cavity_diameter = charger_cavity_diameter, skirt_height = charger_skirt_height) {
    cavity_r = cavity_radius(cavity_diameter);
    outer_r = cavity_r + skirt_wall;
    bottom_z = skirt_bottom_z(skirt_height);
    foot_r = skirt_foot_radius(skirt_height);
    // Half the arched opening in the tangent/Z plane, from crown to foot.
    reference_arch = [[0, ledge_z], [2.89, ledge_z], [3.60, 4.08], [3.93, 4.00],
            [4.51, 3.75], [4.89, 3.50], [5.39, 3.00], [5.72, 2.50],
            [5.93, 2.00], [6.17, 1.50], [6.54, 1.00], [7.12, 0.50],
            [7.47, 0.30], [8.04, 0.10], [8.52, 0.02], [8.88, 0]];
    height_scale = skirt_height / ledge_z;
    arch = [for (p = reference_arch) [p.x, bottom_z + p.y * height_scale]];
    function arch_point(i, allowance) =
        let (d = arch[min(i + 1, len(arch) - 1)] - arch[max(0, i - 1)])
        arch[i] + allowance * [-d.y, d.x] / norm(d);
    // Keep the cable width while its rounded mouth fits across the pocket.
    width_scale = min(1, cavity_r / (arch[len(arch) - 1].x + foot_r));
    function section(radius, allowance, flat = false) =
        let (side = [for (i = [0 : len(arch) - 1]) arch_point(i, allowance)],
             end = side[len(side) - 1].x,
             floor_z = bottom_z - 1,
             outline = concat([[0, floor_z], [end, floor_z]], [for (i = [len(side) - 1 : -1 : 0]) side[i]],
                              [for (i = [1 : len(side) - 1]) [-side[i].x, side[i].y]], [[-end, floor_z]]))
        [for (p = outline) let (t = p.x * width_scale)
            [flat ? radius : sqrt(radius * radius - t * t), t, p.y]];
    rotate([0, 0, -84.53])
        loft(concat([section(0, 0, true)],
            [for (a = [0 : 15 : 90]) section(outer_r - foot_r * (1 - sin(a)), foot_r * (1 - cos(a)))],
            [section(outer_r + foot_r, foot_r, true)]), fan_caps = true);
}

module ball_recess(ball_diameter) {
    r = ball_diameter / 2;
    ball_z = 22.3;
    // The central seat and the flexible fingers meet the ball at different
    // heights. The U-shaped relief between them lets the fingers deflect.
    function sphere_wall(radius, z0, z1, steps) = [for (i = [0 : steps])
        let (z = z0 + (z1 - z0) * i / steps)
        [sqrt(radius * radius - (z - ball_z) * (z - ball_z)), z]];
    rotate_extrude($fn = 144, convexity = 8)
        polygon(concat([[0, 13.151], [2.24, 13.151]],
            sphere_wall(r - 0.05, 14.154, 15.253, 6),
            [[4.92, 13.225], [4.99, 13.01], [5.06, 12.87], [5.22, 12.69],
             [5.41, 12.55], [5.62, 12.468], [5.85, 12.433], [6.07, 12.448],
             [6.28, 12.514], [6.62, 12.70], [6.77, 12.85], [6.89, 13.04],
             [6.97, 13.25], [7.26, 14.65], [7.45, 15.89], [7.55, 17.14]],
            sphere_wall(r, 18.494, 25.5, 16), [[sqrt(r * r - 3.2 * 3.2), 26], [0, 26]]));
}

module finger_slots(gap) {
    // Slot bottoms and the seven open ends have 0.6 mm corner radii.
    half_gap = gap / 2;
    side = concat([[half_gap - 0.6, 10.85]],
        arc_points([half_gap - 0.6, 12.1], 0.6, -90, 0, 8),
        arc_points([half_gap + 0.6, 24.9], 0.6, 180, 90, 8), [[half_gap + 0.6, 26]]);
    intersection() {
        rotate_extrude($fn = 144)
            polygon([[6.62, 11.5], [11.21, 11.5], [11.44, 11.45], [11.64, 11.31],
                     [11.76, 11.14], [11.812, 10.9], [14, 10.9], [14, 26],
                     [5.6, 26], [5.6, 12.47], [5.77, 12.4], [5.90, 12.28],
                     [6.00, 12.1], [6.07, 11.85], [6.17, 11.7], [6.32, 11.58]]);
        union() for (i = [0 : 6])
            rotate([0, 0, 10.92 + i * 360 / 7])
                rotate([90, 0, 90]) linear_extrude(15)
                    polygon(concat(side, [for (j = [len(side) - 1 : -1 : 0]) [-side[j].x, side[j].y]]));
    }
}

module magsafe_base(ball_diameter = 17, finger_gap = 1.6, pitch = joint_pitch(),
                    cavity_diameter = charger_cavity_diameter, skirt_height = charger_skirt_height) {
    // Place the ring foot on Z=0 for every height.
    translate([0, 0, -skirt_bottom_z(skirt_height)]) difference() {
        union() {
            charger_shell(cavity_diameter, skirt_height);
            intersection() {
                thread_blank(10.666, 11.811, 0.255, 0.083, 12.725, 12.45, 25.5, pitch);
                rotate_extrude($fn = 144)
                    polygon([[0, 12.45], [11.82, 12.45], [11.82, 17.99], [10.2435, 25.5], [0, 25.5]]);
            }
        }
        cable_opening(cavity_diameter, skirt_height);
        ball_recess(ball_diameter);
        finger_slots(finger_gap);
        // The uploaded base has an enclosed annular cavity around its centre pin.
        rotate_extrude($fn = 144)
            polygon(concat([[5, 10], [6.992, 10]],
                [for (i = [1 : 8]) let (r = 6.992 + (5 - 6.992) * i / 8)
                    [r, 17.271 - sqrt(10.1 * 10.1 - r * r)]]));
    }
}

magsafe_base();
