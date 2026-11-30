use <base.scad>
use <nut.scad>

// Set charger_cavity_diameter and charger_skirt_height in base.scad for both entries.
// Preserve the source bed positions and the clearance when the skirt grows.
base_center = [143.39696, 142.60474, 0];
nut_center = [101.01339, 101.67099, 0];
toward_nut = nut_center - base_center;
extra_radius = max(0, cavity_radius() - original_cavity_radius());

translate(base_center) magsafe_base();
translate(nut_center + extra_radius * toward_nut / norm(toward_nut)) magsafe_nut();
