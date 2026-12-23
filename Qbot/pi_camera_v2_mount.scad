include<../roundedcube.scad>;

// ============================================================
// Raspberry Pi Camera Module 2 (v2.1) Mount – L-bracket + housing
//
// Bolts onto the front extension of coral_mini_board_mount
// with 2 × M3 screws.  Camera faces forward (+Y).
//
// Direct derivative of pi_camera_v3_mount.scad: same bracket,
// foot and attachment interface.  Differences from the v3 part:
//   - PCB is 23.862 mm tall and 1.0 mm thick (v3: 24 / 1.4)
//   - square relief for the lens base and a round lens aperture
//   - protective rim projects beyond the lens
//
// Housing encloses the Pi Camera v2 PCB with:
//   - recessed lens base and raised protective rim around the aperture
//   - open back for PCB insertion
//   - 4 × screw-through standoffs from the front
//   - ribbon-cable slots at the top and bottom
//   - side gussets for rigidity
//
// Dimensions from Raspberry Pi "Camera Module v2.1" mechanical
// drawing (RPI-CAM-V2_1, 2015-11-12) and the v2 documentation
// (25 × 24 × 9 mm module, 4 × ⌀2.2 holes on 12.5 × 21 mm centres).
// ============================================================

// ─── Pi Camera Module 2 (from RPi mechanical drawing) ───────
// PCB is 25 mm across and 23.862 mm tall.  It is inserted rotated
// 180° (the hole row that is 2 mm from a board edge goes at the
// bottom) so the lens sits high on the board, matching the v3
// mount's layout.  The ribbon therefore exits through the top slot.
cam_board_w         = 25;       // PCB width  (X)  25 mm
cam_board_h         = 23.862;   // PCB height (Z)  23.862 mm
cam_board_thick     = 1.0;      // PCB thickness (v2 is ~1.0 mm; v3 is 1.4)
cam_hole_spacing_x  = 21;       // mounting-hole pitch in X  21 mm (2 mm from each edge)
cam_hole_spacing_z  = 12.5;     // mounting-hole pitch in Z  12.5 mm (20.8 on drawing)
cam_hole_from_bottom = 2.0;     // holes nearest this edge 2.0 mm in
cam_hole_d          = 2.2;      // ⌀2.20 mm mounting holes
cam_protrusion      = 6.0;      // cavity depth allowance above the PCB
cam_lens_base_w     = 8.5;      // square base on PCB
cam_lens_base_h     = 2.25;     // base height above PCB
cam_lens_h          = 2.25;     // lens height above base
cam_lens_d          = 8.8;      // round aperture diameter (~Ø7.4-8 mm v2 barrel + clearance)
cam_lens_clearance  = 0.25;     // clearance on each side and in front of base
cam_lens_base_extra_depth = 1.0; // extra depth for the square base recess into the front wall
cam_lens_guard      = 1.0;      // rim projects at least this far beyond lens

// Optical axis is NOT centred on the 4 mounting holes: per RPI-CAM-V2_1 it is
// 9.462 mm from the ribbon edge (23.862 - 9.462 = 14.400 mm from the bottom
// edge), 6.15 mm above the hole-pattern centre.
cam_optical_from_bottom = 14.4; // lens optical axis height above the bottom edge

// ─── Ribbon cable ────────────────────────────────────────────
ribbon_w            = 18;       // 16 mm FFC ribbon cable + 2 mm print clearance
ribbon_h            = 1.5;      // slot height (thickness clearance)

// ─── Attachment to coral_mini_mount (must match) ─────────────
cam_attach_spacing_x = 20;     // matches coral_mini_board_mount
cam_attach_hole_d    = 3.2;    // M3 clearance

// ─── Bracket / housing geometry ─────────────────────────────
wall          = 2.5;            // housing wall thickness
foot_thick    = 3;              // horizontal foot plate thickness
foot_depth    = 17;             // foot extent in Y
corner_r      = 0.5;
gusset_thick  = 2.5;           // gusset plate thickness
gusset_h      = 15;            // how far up the housing the gusset reaches

// Housing internal dimensions
housing_clearance = 0.5;        // gap around the PCB
housing_inner_w   = cam_board_w + 2 * housing_clearance;      // ~26
housing_inner_h   = cam_board_h + 2 * housing_clearance;      // ~24.9
housing_inner_d   = cam_protrusion + cam_board_thick + 2;     // lens depth

// Housing outer dimensions
housing_w = housing_inner_w + 2 * wall;     // ~31
housing_total_h = foot_thick + housing_inner_h + wall;  // bottom=foot_thick, top=wall
housing_d = housing_inner_d + wall;         // front wall included

// Foot width matches housing width
bracket_w = housing_w;
bcx = bracket_w / 2;

// Standoffs inside – PCB rests against these from the back
// 2.0 mm clears the front-side Sunny flex connector (J2).
standoff_h_cam  = 2.0;
standoff_r_cam  = 2.5;
// The PCB front rests standoff_h_cam behind the front wall's inner face.
// Cap the square recess so at least 0.8 mm of the front wall remains intact.
lens_base_recess = min(wall - 0.8,
                       max(0, cam_lens_base_h - standoff_h_cam
                              + cam_lens_clearance + cam_lens_base_extra_depth));
lens_rim_projection = max(0, cam_lens_base_h + cam_lens_h
                             - standoff_h_cam - wall + cam_lens_guard);

// ─── Derived positions ──────────────────────────────────────
// Everything starts at Z=0 (flat bottom for 3D printing)
housing_oy = foot_depth - wall;

// The PCB sits centred in the housing cavity; its geometric centre is here.
pcb_center_z = foot_thick + housing_inner_h / 2;

// Mounting-hole pattern centre and lens optical axis, measured relative to the
// PCB centre (positive = toward the top of the board, away from the ribbon).
hole_center_z = pcb_center_z
    + (cam_hole_from_bottom + cam_hole_spacing_z / 2) - cam_board_h / 2;
lens_center_z = pcb_center_z
    + cam_optical_from_bottom - cam_board_h / 2;

// Front wall inner face Y
front_inner_y = housing_oy + housing_d - wall;

echo("Camera Module 2 mount");
echo("Housing outer:", housing_w, "×", housing_total_h, "×", housing_d);
echo("Bracket foot:", bracket_w, "×", foot_depth, "×", foot_thick);
echo("Lens above hole centre:", lens_center_z - hole_center_z, "mm");

// ─── Modules ─────────────────────────────────────────────────

// Horizontal foot
module bracket_foot()
{
    roundedcube([bracket_w, foot_depth, foot_thick],
                radius = corner_r, center = false);
}

// Housing box – starts at Z=0 same as foot (no step)
module housing_shell()
{
    translate([0, housing_oy, 0])
    {
        difference()
        {
            // Outer box – same Z=0 base as foot
            union()
            {
                roundedcube([housing_w, housing_d, housing_total_h],
                            radius = corner_r, center = false);

                translate([housing_w/2, housing_d - 0.01, lens_center_z])
                    rotate([-90, 0, 0])
                        cylinder(h = lens_rim_projection + 0.01,
                                 r = cam_lens_d/2 + wall, $fn = 60);
            }

            // Inner cavity (open at the back, Y=0 side)
            // Floor sits 0.3 mm below the foot top so the lower standoffs
            // overlap it instead of being tangent (keeps the mesh manifold).
            translate([wall, -1, foot_thick - 0.3])
                cube([housing_inner_w, housing_inner_d + 1, housing_inner_h + 0.3]);

            // Square relief for the base where it enters the front wall.
            translate([housing_w/2 - cam_lens_base_w/2 - cam_lens_clearance,
                       housing_d - wall - 0.01,
                       lens_center_z - cam_lens_base_w/2 - cam_lens_clearance])
                cube([cam_lens_base_w + 2 * cam_lens_clearance,
                      lens_base_recess + 0.01,
                      cam_lens_base_w + 2 * cam_lens_clearance]);

            // Round lens aperture continues through the protective rim.
            translate([housing_w/2, housing_d - wall - 1, lens_center_z])
                rotate([-90, 0, 0])
                    cylinder(h = wall + lens_rim_projection + 2,
                             r = cam_lens_d/2, $fn = 60);

            // Ribbon cable slot through the bottom wall
            translate([housing_w/2 - ribbon_w/2, -1, 0])
                cube([ribbon_w, housing_d + 2, foot_thick + ribbon_h]);

            // Ribbon cable slot through the top wall (route cable upward)
            translate([housing_w/2 - ribbon_w/2, -1, housing_total_h - wall - ribbon_h])
                cube([ribbon_w, housing_d + 2, wall + ribbon_h + 1]);
        }
    }
}

// 4 standoff bosses on the inner front wall
module housing_standoffs()
{
    hx = housing_w / 2;

    for (dx = [-cam_hole_spacing_x/2, cam_hole_spacing_x/2])
        for (dz = [-cam_hole_spacing_z/2, cam_hole_spacing_z/2])
            translate([hx + dx, front_inner_y, hole_center_z + dz])
                rotate([90, 0, 0])
                    cylinder(h = standoff_h_cam, r = standoff_r_cam, $fn = 20);
}

// 4 screw holes through the front wall + standoffs
module housing_cam_holes()
{
    r = (cam_hole_d + 0.2) / 2;
    hx = housing_w / 2;
    front_outer_y = housing_oy + housing_d;
    drill_len = wall + standoff_h_cam + 2;

    for (dx = [-cam_hole_spacing_x/2, cam_hole_spacing_x/2])
        for (dz = [-cam_hole_spacing_z/2, cam_hole_spacing_z/2])
            translate([hx + dx, front_outer_y + 1, hole_center_z + dz])
                rotate([90, 0, 0])
                    cylinder(h = drill_len, r = r, $fn = 30);
}

// Side gussets – triangular plates in the YZ plane on each side
module bracket_gussets()
{
    gy_start = housing_oy+0.5;

    for (x_off = [0, bracket_w - gusset_thick])
    {
        translate([x_off, gy_start, foot_thick])
            rotate([90, 0, 90])
                linear_extrude(height = gusset_thick)
                    polygon([
                        [0, 0],
                        [-(foot_depth - wall), 0],
                        [0, gusset_h]
                    ]);
    }
}

// 2 × M3 holes through the foot
module foot_holes()
{
    r = cam_attach_hole_d / 2;
    fy = foot_depth / 2;
    for (x = [-cam_attach_spacing_x/2, cam_attach_spacing_x/2])
        translate([bcx + x, fy, -1])
            cylinder(h = foot_thick + 2, r = r, $fn = 30);
}

// ─── Final part ──────────────────────────────────────────────

module pi_camera_v2_mount()
{
    difference()
    {
        union()
        {
            bracket_foot();
            housing_shell();
            housing_standoffs();
            bracket_gussets();
        }
        foot_holes();
        housing_cam_holes();
    }
}

pi_camera_v2_mount();
