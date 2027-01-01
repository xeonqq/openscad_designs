
/*
  Two tabbed plates based on the supplied sketch.

  Units: mm
  Plate A (left):  85 x 69.4 x 1.5
  Plate B (right): 85 x 69.4 x 2.5

  Corner radius: 9.375 mm
  Tab projection: 2.5 mm
*/

$fn = 96;

// ==========================================
// Global parameters
// ==========================================

corner_radius = 9.375;
tab_projection = 2.5;

// ==========================================
// Plate A - Left plate
// ==========================================

a_width = 85;
a_height = 69.4;
a_thickness = 1.5;

a_top_tab_width = 9.7;
a_bottom_tab_width = 10;

// Distance of tab centers from plate center
a_tab_spacing = 12.5;

// ==========================================
// Plate B - Right plate
// ==========================================

b_width = 85;
b_height = 69.4;
b_thickness = 2.5;

b_tab_width = 10;
b_bottom_tab_spacing = 12.5;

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
// Preview configuration
// ==========================================

show_plate_a = true;
show_plate_b = true;

preview_gap = 12;

// Plate A on the left
if (show_plate_a) {
    translate([
        -(a_width + preview_gap) / 2,
        0,
        0
    ])
        plate_a();
}

// Plate B on the right
if (show_plate_b) {
    translate([
        (b_width + preview_gap) / 2,
        0,
        0
    ])
        plate_b();
}


