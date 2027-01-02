
/*
  Modular rounded box case.

  Front / Back plates (from the supplied sketch):
    Plate A (front): 85 x 69.4 x 1.5, 2 top + 2 bottom tabs
    Plate B (back):  85 x 69.4 x 2.5, 1 top + 2 bottom + 2 side tabs

  Side plates (top / bottom / left / right):
    - The four side plates form a rounded-rectangle tube around the
      front/back plates.
    - Inner cross-section: 85 x 69.4, corner radius 9.375
    - Outer cross-section: 90 x 74.4, corner radius 11.875
    - Wall thickness: 2.5 (= tab projection), so the tabs finish flush
      with the outside surface when inserted.
    - Depth: 50 mm.
    - Through slots in the side plates match every tab, with 0.15 mm
      clearance per side on width and thickness (0.30 mm total).
    - Four M3 screws join the side plates: two on the left wall and two
      on the right wall. Each screw passes through the left/right plate
      into an internal corner boss printed on the top or bottom plate.
      A captive M3 hex nut pocket is built into each boss (nut inserted
      from the inside of the case).

  Units: mm
*/

$fn = 96;

// ==========================================
// Global parameters
// ==========================================

corner_radius = 9.5;
tab_projection = 2.5;

depth = 55;
side_thickness = 2.5;
tab_slot_clearance = 0.15;

// Front/back plates are set inward so the tabs and slots sit inside
// the box ends instead of flush with the side-plate edges.
end_inset = 2.5;

// ==========================================
// Plate A - Front plate
// ==========================================

a_width = 85;
a_height = 69.4;
a_thickness = 1.5;

a_top_tab_width = 9.7;
a_bottom_tab_width = 10;

// Distance of tab centers from plate center
a_tab_spacing = 12.5;

// ==========================================
// Plate B - Back plate
// ==========================================

b_width = 85;
b_height = 69.4;
b_thickness = 2.5;

b_tab_width = 10;
b_bottom_tab_spacing = 12.5;

// ==========================================
// Derived geometry
// ==========================================

outer_width = a_width + 2 * tab_projection;       // 90
outer_height = a_height + 2 * tab_projection;     // 74.4
outer_radius = corner_radius + side_thickness;    // 11.875

// Half lengths of the straight wall sections
straight_half_w = a_width / 2 - corner_radius;    // 33.125
straight_half_h = a_height / 2 - corner_radius;   // 25.325

// Z placement of the front/back plates
front_plate_z = end_inset;                        // bottom face of plate A
back_plate_z = depth - end_inset - b_thickness;   // front face of plate B

slot_extra = 2 * tab_slot_clearance;

a_slot_z = front_plate_z + a_thickness / 2;
a_slot_h = a_thickness + slot_extra;

b_slot_z = back_plate_z + b_thickness / 2;
b_slot_h = b_thickness + slot_extra;

// ==========================================
// M3 screw hardware parameters
// ==========================================

m3_clearance_d = 3.4;        // through hole in left/right wall and boss
m3_head_cb_d = 6.2;          // counterbore for screw head
m3_head_cb_depth = 1.8;      // counterbore depth from outside

// M3 hex nut (DIN 934 / ISO 4032 style)
m3_nut_af = 5.5;             // across flats
m3_nut_thickness = 2.4;
nut_clearance = 0.15;        // clearance per side in the nut pocket
m3_nut_pocket_af = m3_nut_af + 2 * nut_clearance;
m3_nut_pocket_depth = m3_nut_thickness + 2 * nut_clearance;
// $fn=6 cylinder: d is across corners, so convert from across flats
m3_nut_pocket_d = m3_nut_pocket_af / cos(30);

// Screw positions on the left/right walls
screw_y = 21.0;              // +/- from center
screw_z = depth / 2;

// Internal corner bosses (printed as part of top/bottom plates)
// 5.5 mm thick base: 2.7 mm nut pocket + 2.8 mm material behind it.
// With the 1.8 mm counterbore, an M3 x 6 screw engages the full nut.
boss_thickness_x = 5.5;      // inward from inner wall face
boss_y_min = 15.5;           // positive-side boss y range
boss_y_max = a_height / 2;   // top is trimmed to the shell inner curve
boss_length_z = 10.0;        // along box depth, centered at screw_z
boss_z0 = screw_z - boss_length_z / 2;
boss_embed = 0.5;            // merge overlap into the plate shell

// MicroSD card opening (card is 11 x 15 x 1 mm)
// Vertical slot through the right side plate: card width along Y,
// slot thickness along Z. Change microsd_side to "left" if needed.
microsd_side = "right";
microsd_center_y = -15;      // shifted toward the bottom plate (-Y)
microsd_center_z = 40;       // toward back plate B / its side-tab end
microsd_width = 11.5;        // along case height (Y), vertical
microsd_thickness = 2.;     // along box depth (Z)

// USB Type-C charging opening, centered on the left plate
usbc_center_y = 0;           // vertical center of left plate
usbc_center_z = depth / 2;   // middle along box depth
usbc_width = 13.0;           // along box depth (Z), clearance for plug/cable head
usbc_height = 7.0;           // along case height (Y), clearance for plug/cable head

// LED light openings: 7 circular-arc slots on the top plate
led_count = 7;
led_ring_radius = 15;
led_arc_width = 2.0;         // radial width of each arc
led_arc_angle = 30;          // angular length of each arc (degrees)
led_ring_center_x = 0;
led_ring_center_z = depth / 2;

// ESP32-S3-CAM board mounting holes on the bottom plate (4 holes)
// Verified from Waveshare ESP32-S3-CAM-OVxxxx (Rev 1.1) dimensions:
//   board outline 37.0 x 37.0 mm, corner radius 2.25 mm
//   hole pattern 32.60 x 32.60 mm (hole centers 2.2 mm from board edges)
//   board mounting holes approx. 2.5 mm dia (fits M2 / M2.5 hardware)
// Note: Espressif ESP32-S3-DevKitC-1 has no mounting holes.
esp32_hole_spacing_x = 32.6; // hole center spacing along X
esp32_hole_spacing_z = 32.6; // hole center spacing along Z (depth)
esp32_center_x = 0;
esp32_center_z = depth / 2;
esp32_hole_d = 2.8;          // M2.5 screw clearance through bottom plate

// MH-ET LIVE ESP32-S3 mounting holes on the top plate (4 holes)
// Board outline: 37.5 x 25.0 mm (placed at top, width along X, depth along Z)
// Outer-hole pattern from the image (center-to-center distances):
//   horizontal spacing 33.0 mm, vertical spacing 21.0 mm
//   all four outer corner positions are cut
top_board_center_x = 0;
top_board_center_z = depth / 2;
top_board_hole_spacing_x = 33.0;
top_board_hole_spacing_z = 21.0;
top_board_hole_d = 2.2;      // M2 screw clearance
top_board_head_cb_d = 4.2;   // M2 screw head counterbore
top_board_head_cb_depth = 1.6; // lets the M2 head sit below the top surface

// Sound adjustment knob hole on the top plate, right side
knob_hole_d = 6.8;
knob_center_x = 29.0;        // near the right edge of the flat top
knob_center_z = depth / 2;

// ==========================================
// Rounded rectangle
// ==========================================

module rounded_rectangle(width, height, radius) {
    offset(r = radius)
        square([
            width - 2 * radius,
            height - 2 * radius
        ], center = true);
}

// ==========================================
// Edge tab
// ==========================================

module edge_tab(width, height, edge, position,
                tab_width, projection) {

    if (edge == "top") {
        translate([
            position,
            height / 2 + projection / 2
        ])
            square([
                tab_width,
                projection
            ], center = true);
    }

    else if (edge == "bottom") {
        translate([
            position,
            -height / 2 - projection / 2
        ])
            square([
                tab_width,
                projection
            ], center = true);
    }

    else if (edge == "left") {
        translate([
            -width / 2 - projection / 2,
            position
        ])
            square([
                projection,
                tab_width
            ], center = true);
    }

    else if (edge == "right") {
        translate([
            width / 2 + projection / 2,
            position
        ])
            square([
                projection,
                tab_width
            ], center = true);
    }
}

// ==========================================
// Plate A - 2 top + 2 bottom tabs
// ==========================================

module plate_a_2d() {

    union() {

        // Main rounded body
        rounded_rectangle(
            a_width,
            a_height,
            corner_radius
        );

        // Top tabs
        edge_tab(
            a_width, a_height,
            "top",
            -a_tab_spacing,
            a_top_tab_width,
            tab_projection
        );

        edge_tab(
            a_width, a_height,
            "top",
            a_tab_spacing,
            a_top_tab_width,
            tab_projection
        );

        // Bottom tabs
        edge_tab(
            a_width, a_height,
            "bottom",
            -a_tab_spacing,
            a_bottom_tab_width,
            tab_projection
        );

        edge_tab(
            a_width, a_height,
            "bottom",
            a_tab_spacing,
            a_bottom_tab_width,
            tab_projection
        );
    }
}

module plate_a() {
    linear_extrude(height = a_thickness)
        plate_a_2d();
}

// ==========================================
// Plate B - 1 top + 2 bottom + 2 side tabs
// ==========================================

module plate_b_2d() {

    union() {

        // Main rounded body
        rounded_rectangle(
            b_width,
            b_height,
            corner_radius
        );

        // Top center tab
        edge_tab(
            b_width, b_height,
            "top",
            0,
            b_tab_width,
            tab_projection
        );

        // Bottom tabs
        edge_tab(
            b_width, b_height,
            "bottom",
            -b_bottom_tab_spacing,
            b_tab_width,
            tab_projection
        );

        edge_tab(
            b_width, b_height,
            "bottom",
            b_bottom_tab_spacing,
            b_tab_width,
            tab_projection
        );

        // Left side tab
        edge_tab(
            b_width, b_height,
            "left",
            0,
            b_tab_width,
            tab_projection
        );

        // Right side tab
        edge_tab(
            b_width, b_height,
            "right",
            0,
            b_tab_width,
            tab_projection
        );
    }
}

module plate_b() {
    linear_extrude(height = b_thickness)
        plate_b_2d();
}

// ==========================================
// Side-wall cross-section (rounded tube)
// ==========================================

// 2D ring between the outer and inner rounded rectangles
module tube_ring_2d() {
    difference() {
        rounded_rectangle(outer_width, outer_height, outer_radius);
        rounded_rectangle(a_width, a_height, corner_radius);
    }
}

// Top / bottom plates include the curved corner sections
module top_profile_2d() {
    intersection() {
        tube_ring_2d();
        translate([-outer_width, straight_half_h])
            square([2 * outer_width, outer_height]);
    }
}

module bottom_profile_2d() {
    intersection() {
        tube_ring_2d();
        translate([-outer_width, -straight_half_h - outer_height])
            square([2 * outer_width, outer_height]);
    }
}

// Left / right plates are the straight side strips between the corners
module left_profile_2d() {
    translate([-outer_width / 2, -straight_half_h])
        square([side_thickness, 2 * straight_half_h]);
}

module right_profile_2d() {
    translate([a_width / 2, -straight_half_h])
        square([side_thickness, 2 * straight_half_h]);
}

// ==========================================
// Slot and hole cutting helpers
// ==========================================

// Slot through the top or bottom wall.
// sign_y = +1 top, -1 bottom
module y_wall_slot(sign_y, x_center, slot_width, z_center, z_height) {
    y_start = sign_y > 0
        ? a_height / 2 - 1
        : -a_height / 2 - side_thickness - 1;

    translate([
        x_center - slot_width / 2,
        y_start,
        z_center - z_height / 2
    ])
        cube([
            slot_width,
            side_thickness + 2,
            z_height
        ]);
}

// Slot through the left or right wall.
// sign_x = -1 left, +1 right
module x_wall_slot(sign_x, y_center, slot_width, z_center, z_height) {
    x_start = sign_x > 0
        ? a_width / 2 - 1
        : -a_width / 2 - side_thickness - 1;

    translate([
        x_start,
        y_center - slot_width / 2,
        z_center - z_height / 2
    ])
        cube([
            side_thickness + 2,
            slot_width,
            z_height
        ]);
}

// Cylinder along X between x0 and x1 (order-independent)
module x_hole(x0, x1, y, z, diameter) {
    xa = min(x0, x1);
    xb = max(x0, x1);

    translate([xa, y, z])
        rotate([0, 90, 0])
            cylinder(h = xb - xa, d = diameter);
}

// Hexagonal prism along X between x0 and x1, centered on (y, z).
// diameter is the circumscribed diameter (across corners).
module x_hex_hole(x0, x1, y, z, diameter) {
    xa = min(x0, x1);
    xb = max(x0, x1);

    translate([xa, y, z])
        rotate([0, 90, 0])
            cylinder(h = xb - xa, d = diameter, $fn = 6);
}

// ==========================================
// Internal corner bosses for the M3 screws
// ==========================================

module corner_bosses_3d(sign_y) {
    translate([0, 0, boss_z0])
        linear_extrude(height = boss_length_z)
            for (side = [-1, 1]) {
                x0 = side < 0
                    ? -a_width / 2
                    : a_width / 2 - boss_thickness_x;

                y0 = sign_y > 0 ? boss_y_min : -boss_y_max;

                // Trim the boss to the inner shell curve so its full top
                // surface merges into the top/bottom plate (no gap to bridge).
                intersection() {
                    translate([x0, y0])
                        square([
                            boss_thickness_x,
                            boss_y_max - boss_y_min
                        ]);

                    rounded_rectangle(
                        a_width + 2 * boss_embed,
                        a_height + 2 * boss_embed,
                        corner_radius + boss_embed
                    );
                }
            }
}

module boss_screw_holes(sign_y) {
    y = sign_y * screw_y;

    for (side = [-1, 1]) {
        wall_inner_x = side * a_width / 2;
        boss_inner_x = side * (a_width / 2 - boss_thickness_x);
        pocket_start_x = side * (a_width / 2 - boss_thickness_x
                                 + m3_nut_pocket_depth);

        // Clearance hole through boss material up to the nut pocket
        x_hole(
            wall_inner_x + side * 0.5,
            pocket_start_x - side * 0.2,
            y,
            screw_z,
            m3_clearance_d
        );

        // Hex nut pocket, open toward the inside of the case
        x_hex_hole(
            pocket_start_x,
            boss_inner_x - side * 0.5,
            y,
            screw_z,
            m3_nut_pocket_d
        );
    }
}

// ==========================================
// Top plate
// ==========================================

module top_slots() {
    // Plate A top tabs: 2 tabs, width 9.7
    for (x = [-a_tab_spacing, a_tab_spacing])
        y_wall_slot(
            +1,
            x,
            a_top_tab_width + slot_extra,
            a_slot_z,
            a_slot_h
        );

    // Plate B top tab: 1 center tab, width 10
    y_wall_slot(
        +1,
        0,
        b_tab_width + slot_extra,
        b_slot_z,
        b_slot_h
    );
}

// --------------------------------------------------
// LED arc cutouts on the top plate
// --------------------------------------------------

module annular_sector_2d(r_inner, r_outer, a0, a1, steps = 16) {
    polygon(points = concat(
        [
            for (i = [0:steps])
                let (a = a0 + (a1 - a0) * i / steps)
                [r_outer * cos(a), r_outer * sin(a)]
        ],
        [
            for (i = [steps:-1:0])
                let (a = a0 + (a1 - a0) * i / steps)
                [r_inner * cos(a), r_inner * sin(a)]
        ]
    ));
}

module led_arc_cutouts() {
    cut_length = side_thickness + 2;

    // Local XY maps to world XZ, local Z maps to -world Y
    translate([0, a_height / 2 + tab_projection + 1, 0])
        rotate([90, 0, 0])
            linear_extrude(height = cut_length)
                translate([led_ring_center_x, led_ring_center_z])
                    for (i = [0:led_count - 1])
                        rotate(i * 360 / led_count)
                            annular_sector_2d(
                                led_ring_radius - led_arc_width / 2,
                                led_ring_radius + led_arc_width / 2,
                                -led_arc_angle / 2,
                                led_arc_angle / 2
                            );
}

// 4 mounting holes matching the 33 x 21 mm outer-hole pattern
module top_board_mount_holes() {
    hole_offsets = [
        [-top_board_hole_spacing_x / 2, -top_board_hole_spacing_z / 2],
        [ top_board_hole_spacing_x / 2, -top_board_hole_spacing_z / 2],
        [-top_board_hole_spacing_x / 2,  top_board_hole_spacing_z / 2],
        [ top_board_hole_spacing_x / 2,  top_board_hole_spacing_z / 2]
    ];

    for (p = hole_offsets) {
        // M2 clearance hole through the top wall
        translate([
            top_board_center_x + p[0],
            outer_height / 2 + 1,
            top_board_center_z + p[1]
        ])
            rotate([90, 0, 0])
                cylinder(
                    h = side_thickness + 2,
                    d = top_board_hole_d,
                    $fn = 48
                );

        // Counterbore from the outside top surface for the M2 screw head
        translate([
            top_board_center_x + p[0],
            outer_height / 2 + 1,
            top_board_center_z + p[1]
        ])
            rotate([90, 0, 0])
                cylinder(
                    h = top_board_head_cb_depth + 1,
                    d = top_board_head_cb_d,
                    $fn = 48
                );
    }
}

// Sound adjustment knob hole through the top plate
module top_knob_hole() {
    translate([knob_center_x, outer_height / 2 + 1, knob_center_z])
        rotate([90, 0, 0])
            cylinder(
                h = side_thickness + 2,
                d = knob_hole_d,
                $fn = 64
            );
}

module top_plate() {
    difference() {
        union() {
            linear_extrude(height = depth)
                top_profile_2d();
            corner_bosses_3d(+1);
        }
        top_slots();
        led_arc_cutouts();
        top_board_mount_holes();
        top_knob_hole();
        boss_screw_holes(+1);
    }
}

// ==========================================
// Bottom plate
// ==========================================

module bottom_slots() {
    // Plate A bottom tabs: 2 tabs, width 10
    for (x = [-a_tab_spacing, a_tab_spacing])
        y_wall_slot(
            -1,
            x,
            a_bottom_tab_width + slot_extra,
            a_slot_z,
            a_slot_h
        );

    // Plate B bottom tabs: 2 tabs, width 10
    for (x = [-b_bottom_tab_spacing, b_bottom_tab_spacing])
        y_wall_slot(
            -1,
            x,
            b_tab_width + slot_extra,
            b_slot_z,
            b_slot_h
        );
}

// 4 mounting holes through the bottom plate for the ESP32-S3 board
module esp32_mount_holes() {
    for (x = [-esp32_hole_spacing_x / 2, esp32_hole_spacing_x / 2])
        for (z = [-esp32_hole_spacing_z / 2, esp32_hole_spacing_z / 2])
            translate([
                esp32_center_x + x,
                -outer_height / 2 - 1,
                esp32_center_z + z
            ])
                rotate([-90, 0, 0])
                    cylinder(
                        h = side_thickness + 2,
                        d = esp32_hole_d,
                        $fn = 48
                    );
}

module bottom_plate() {
    difference() {
        union() {
            linear_extrude(height = depth)
                bottom_profile_2d();
            corner_bosses_3d(-1);
        }
        bottom_slots();
        esp32_mount_holes();
        boss_screw_holes(-1);
    }
}

// MicroSD card capsule-shaped cut through the left/right wall.
// sign_x = -1 left wall, +1 right wall
module microsd_opening_cut(sign_x) {
    x_start = sign_x > 0
        ? a_width / 2 - 1
        : -outer_width / 2 - 1;
    cut_length = side_thickness + 2;
    end_offset = (microsd_width - microsd_thickness) / 2;

    hull() {
        for (y_off = [-end_offset, end_offset])
            translate([
                x_start,
                microsd_center_y + y_off,
                microsd_center_z
            ])
                rotate([0, 90, 0])
                    cylinder(
                        h = cut_length,
                        d = microsd_thickness,
                        $fn = 48
                    );
    }
}

// USB Type-C capsule-shaped cut through the left wall.
// sign_x = -1 left wall, +1 right wall
module usbc_opening_cut(sign_x) {
    x_start = sign_x > 0
        ? a_width / 2 - 1
        : -outer_width / 2 - 1;
    cut_length = side_thickness + 2;
    end_offset = (usbc_width - usbc_height) / 2;

    hull() {
        for (z_off = [-end_offset, end_offset])
            translate([
                x_start,
                usbc_center_y,
                usbc_center_z + z_off
            ])
                rotate([0, 90, 0])
                    cylinder(
                        h = cut_length,
                        d = usbc_height,
                        $fn = 48
                    );
    }
}

// ==========================================
// Left / right plates with M3 wall holes
// ==========================================

// sign_x = -1 left wall, +1 right wall
module side_wall_screw_holes(sign_x) {
    outer_x = sign_x * outer_width / 2;
    inner_x = sign_x * a_width / 2;

    for (ys = [-1, 1]) {
        y = ys * screw_y;

        // Through clearance hole
        x_hole(
            outer_x + sign_x * 1,
            inner_x - sign_x * 0.5,
            y,
            screw_z,
            m3_clearance_d
        );

        // Counterbore from outside
        x_hole(
            outer_x + sign_x * 1,
            outer_x - sign_x * m3_head_cb_depth,
            y,
            screw_z,
            m3_head_cb_d
        );
    }
}

module left_plate() {
    difference() {
        linear_extrude(height = depth)
            left_profile_2d();

        // Plate B left side tab
        x_wall_slot(
            -1,
            0,
            b_tab_width + slot_extra,
            b_slot_z,
            b_slot_h
        );

        if (microsd_side == "left")
            microsd_opening_cut(-1);

        // USB Type-C charging opening
        usbc_opening_cut(-1);

        side_wall_screw_holes(-1);
    }
}

module right_plate() {
    difference() {
        linear_extrude(height = depth)
            right_profile_2d();

        // Plate B right side tab
        x_wall_slot(
            +1,
            0,
            b_tab_width + slot_extra,
            b_slot_z,
            b_slot_h
        );

        if (microsd_side == "right")
            microsd_opening_cut(+1);

        side_wall_screw_holes(+1);
    }
}

// ==========================================
// Preview / export configuration
// ==========================================

// "assembly", "plate_a", "plate_b", "top", "bottom", "left", "right"
part = "assembly";

// Exploded view distance for assembly preview (0 = assembled)
explode = 0;

// Top plate has 3 tab slots (2 for Plate A + 1 for Plate B)
top_plate_color = "DodgerBlue";

// Warm, similar tones for the other plates so the blue top stands out
plate_a_color = "Gold";
plate_b_color = "SandyBrown";
bottom_plate_color = "Goldenrod";
left_plate_color = "Khaki";
right_plate_color = "blue";//"BurlyWood";

module assembly() {
    // Front plate A
    color(plate_a_color)
        translate([0, 0, front_plate_z - explode])
            plate_a();

    // Back plate B
    color(plate_b_color)
        translate([0, 0, back_plate_z + explode])
            plate_b();

    // Side plates
    color(top_plate_color)
        translate([0, explode, 0])
            top_plate();

    color(bottom_plate_color)
        translate([0, -explode, 0])
            bottom_plate();

    color(left_plate_color)
        translate([-explode, 0, 0])
            left_plate();

    color(right_plate_color)
        translate([explode, 0, 0])
            right_plate();
}

if (part == "assembly") {
    assembly();
} else if (part == "plate_a") {
    color(plate_a_color)
        plate_a();
} else if (part == "plate_b") {
    color(plate_b_color)
        plate_b();
} else if (part == "top") {
    color(top_plate_color)
        top_plate();
} else if (part == "bottom") {
    color(bottom_plate_color)
        bottom_plate();
} else if (part == "left") {
    color(left_plate_color)
        left_plate();
} else if (part == "right") {
    color(right_plate_color)
        right_plate();
}
