/*
  front_face_bmw_alpine.scad
  Curved, sculpted BMW XM-inspired model-car front fascia.
  Units: mm. Front faces +Z. Render with OpenSCAD F6.

  The leading cues from the reference are a wide, horizontal twin-kidney
  grille with raised trim rings and four horizontal bars per kidney, split
  slim headlamps, a large angular lower bumper with vertical side intakes,
  a blank center plate, a hood roundel, and a projecting lower splitter.
*/
use <../Qbot/motor_base.scad>;

$fn = 36;

// Envelope and motor-base interface
face_width = 96;
face_height = 38;
mount_spacing = 58;       // centers at +/-29 mm
mount_hole_d = 3.2;       // M3 clearance
mount_y = -1.0;

base_width = 138.875;
base_length = 118.2875;
base_thickness = 4;
mount_tab_thickness = 3;  // hidden ear thickness (Z = 9..12)
mount_tab_r = 3.5;        // compact pad around each M3 hole
mount_tab_reach = 8.3;    // pad around the M3 hole
mount_tab_intrude = 12;   // long ear rib clipped to the face's inner front surface
mount_front_margin = 0.8; // ear stays behind the curved front skin
mount_tab_z = 9;          // above the lower edge of the face so the ear is hidden
mount_y_from_front = 8;   // face M3 hole distance behind the base front edge
face_front_offset = 3;
face_z_lift = 20;
shell_thickness = 2.2;

// Lamp and grille relief depths
lamp_recess = 1.0;        // main headlamp pocket depth into the front skin
led_slot_depth = 1.4;     // additional depth of the two main LED seating grooves
led_slot_d = 1.1;         // groove width (0.95 mm LED bar + clearance)
drl_recess = 1.05;        // unified shallow panel pocket depth
panel_recess = 1.05;
grille_slat_setback = 0.55;

// Twin-kidney grille layout (wide horizontal BMW XM-style kidneys)
kidney_cx = 13.8;
kidney_cy = 4.0;
kidney_w = 25.2;
kidney_h = 12.2;
kidney_chamfer = 2.7;
kidney_inner_ic = 0.9;
kidney_ring = 1.6;
kidney_inner_w = kidney_w - 2*kidney_ring;
kidney_inner_h = kidney_h - 2*kidney_ring;
kidney_inner_chamfer = kidney_chamfer - kidney_ring*0.9;

mount_x = mount_spacing/2;
base_front_y = base_length/2;
mount_hole_y = base_front_y - mount_y_from_front;
face_origin_y = base_front_y - face_front_offset;

show_base_reference = false;

module face_pose() {
    translate([0, face_origin_y, face_z_lift])
        rotate([0, 180, 0]) rotate([-90, 0, 0])
            children();
}

// ---------------------------------------------------------------------------
// Body shell: broad, squarer XM-style front silhouette with a curved crown.
// Each section is [cx, cy, cz, rx, ry, rz] in local face coordinates.
// ---------------------------------------------------------------------------
body_sections = [
    [  0,  -0.5, 5.2, 26.0, 16.0, 4.2], // central crown
    [  0, -10.8, 3.6, 30.0,  8.2, 3.2], // broad lower bumper
    [  0,  11.2, 3.4, 32.0,  7.8, 3.1], // broad hood / upper edge
    [-28,  -7.0, 3.0, 20.0, 11.5, 3.1], // lower cheeks
    [ 28,  -7.0, 3.0, 20.0, 11.5, 3.1],
    [-27,   5.5, 2.9, 21.0, 12.5, 3.0], // upper cheeks / fenders
    [ 27,   5.5, 2.9, 21.0, 12.5, 3.0]
];

module body_ellipsoids(inset=0) {
    for (e = body_sections)
        translate([e[0], e[1], e[2]])
            scale([e[3]-inset, e[4]-inset, e[5]-inset])
                sphere(r=1, $fn=24);
}

module body_footprint_2d() {
    hull()
        for (e = body_sections)
            translate([e[0], e[1]])
                scale([e[3], e[4]])
                    circle(r=1);
}

module body_core() {
    intersection() {
        hull() body_ellipsoids();
        translate([0, 0, -8])
            linear_extrude(height=25)
                body_footprint_2d();
    }
}

module body_shell(t=shell_thickness) {
    union() {
        difference() {
            body_core();
            translate([0, 0, -t]) body_core();
        }
        intersection() {
            body_core();
            translate([0, 0, -10])
                linear_extrude(height=30)
                    difference() {
                        body_footprint_2d();
                        offset(delta=-t) body_footprint_2d();
                    }
        }
    }
}

// ---------------------------------------------------------------------------
// Conformal 2D feature helpers.
// All 2D patterns are extruded through the full body depth, then clipped to
// the curved front skin so details wrap the body instead of floating flat.
// ---------------------------------------------------------------------------
module full_depth_extrude() {
    translate([0, 0, -8])
        linear_extrude(height=25)
            children();
}

module conformal_recess(depth) {
    intersection() {
        full_depth_extrude() children();
        difference() {
            body_core();
            translate([0, 0, -depth]) body_core();
        }
    }
}

module conformal_raise(raise=0.5, layer=1.2) {
    translate([0, 0, raise])
        intersection() {
            full_depth_extrude() children();
            difference() {
                body_core();
                translate([0, 0, -layer]) body_core();
            }
        }
}

module conformal_setback(setback=grille_slat_setback, layer=0.9) {
    translate([0, 0, -setback])
        intersection() {
            full_depth_extrude() children();
            difference() {
                body_core();
                translate([0, 0, -layer]) body_core();
            }
        }
}

module mirror_pair_2d() {
    children();
    mirror([1, 0, 0]) children();
}

// ---------------------------------------------------------------------------
// Twin-kidney grille
// ---------------------------------------------------------------------------
// Right-hand kidney outline, centered on its own origin. The outer (+X) side
// has larger chamfers than the inner (-X) side, like the reference kidneys.
module kidney_outline(w, h, c, ic=0.8) {
    polygon(points=[
        [-w/2 + ic,  h/2],
        [ w/2 - c,   h/2],
        [ w/2,       h/2 - c],
        [ w/2,      -h/2 + c],
        [ w/2 - c,  -h/2],
        [-w/2 + ic, -h/2],
        [-w/2,      -h/2 + ic],
        [-w/2,       h/2 - ic]
    ]);
}

module kidney_placement(s) {
    if (s > 0)
        translate([kidney_cx, kidney_cy, 0]) children();
    else
        mirror([1, 0, 0])
            translate([kidney_cx, kidney_cy, 0]) children();
}

module kidney_outer_pair_2d() {
    for (s = [-1, 1])
        kidney_placement(s)
            kidney_outline(kidney_w, kidney_h, kidney_chamfer, 0.9);
}

module kidney_inner_pair_2d() {
    for (s = [-1, 1])
        kidney_placement(s)
            kidney_outline(kidney_inner_w, kidney_inner_h,
                           kidney_inner_chamfer, kidney_inner_ic);
}

// Through-openings in the shell for the two wide kidneys
module kidney_openings() {
    full_depth_extrude() kidney_inner_pair_2d();
}

// Raised champagne-style kidney surrounds (represented geometrically)
module kidney_bezels() {
    conformal_raise(raise=0.55, layer=1.25)
        difference() {
            kidney_outer_pair_2d();
            kidney_inner_pair_2d();
        }
}

// Four horizontal bars per kidney, slightly recessed inside the opening
module grille_slats() {
    for (s = [-1, 1])
        kidney_placement(s)
            for (dy = [-2.7, -0.9, 0.9, 2.7])
                translate([0, dy, 0])
                    square([kidney_inner_w + 0.8, 0.72], center=true);
}

// ---------------------------------------------------------------------------
// Split slim headlamps: thin upper DRL strip + lower angular main lamp pod
// ---------------------------------------------------------------------------
module headlamp_2d() {
    // Lower main lamp pod, swept upward toward the fender
    polygon(points=[
        [27.2, 4.4], [44.8, 6.2], [44.8, 10.2], [27.2, 9.4]
    ]);
}

module drl_2d() {
    // Slim upper daytime-running-light blade above the main pod
    polygon(points=[
        [27.2, 10.9], [42.0, 12.4], [42.0, 13.7], [27.2, 12.4]
    ]);
}

module headlamp_footprints() {
    mirror_pair_2d() headlamp_2d();
}

module drl_footprints() {
    mirror_pair_2d() drl_2d();
}

// Two LED seating grooves per main headlamp, following the pod's rise
module main_led_slot_bars_2d() {
    translate([27.2, 6.9]) rotate([0, 0, 4.2])
        for (dy = [-0.95, 0.95])
            translate([8.4, dy])
                hull() {
                    translate([-6.0, 0]) circle(d=led_slot_d);
                    translate([ 6.0, 0]) circle(d=led_slot_d);
                }
}

module main_led_slot_bars() {
    mirror_pair_2d() main_led_slot_bars_2d();
}

module pocket_patterns_2d() {
    headlamp_footprints();
    drl_footprints();
    lower_center_intake_2d();
    side_intake_pair_2d();
    outer_air_curtain_pair_2d();
}

module panel_pockets() {
    conformal_recess(panel_recess) pocket_patterns_2d();
}

// Through-slots in the front skin for the LED bars
module lamp_led_slots() {
    full_depth_extrude() main_led_slot_bars();
}

// ---------------------------------------------------------------------------
// Lower bumper intakes: center lower grille, vertical side intakes, outer
// air curtains, raised center plate with roundel, and projecting splitter.
// ---------------------------------------------------------------------------
lower_grille_2d = [
    [-16.5,  -7.6], [ 16.5,  -7.6],
    [ 16.5, -10.8], [ 13.6, -14.3],
    [-13.6, -14.3], [-16.5, -10.8]
];

module lower_center_intake_2d() {
    polygon(points=lower_grille_2d);
}

module side_intake_2d() {
    // Right-hand vertical bumper intake; mirrored for the left side
    polygon(points=[
        [20.8,  -5.2], [30.8, -4.5],
        [29.8, -14.4], [22.5, -14.6]
    ]);
}

module side_intake_pair_2d() {
    mirror_pair_2d() side_intake_2d();
}

module outer_air_curtain_2d() {
    // Right-hand fender air curtain; mirrored for the left side
    polygon(points=[
        [39.4,  -4.1], [44.5,  -4.8],
        [44.2, -11.5], [39.3, -11.0]
    ]);
}

module outer_air_curtain_pair_2d() {
    mirror_pair_2d() outer_air_curtain_2d();
}

module lower_grille_slats_2d() {
    // Three horizontal bars across the center lower intake
    for (b = [
        [-9.1, 16.9],
        [-10.9, 16.9],
        [-12.7, 15.3]
    ])
        translate([0, b[0], 0])
            square([2*b[1], 0.68], center=true);
}

// Blank front plate panel under the kidneys
module plate_panel_2d() {
    translate([0, -5.0, 0])
        polygon(points=[
            [-10.75, -2.10], [ 10.75, -2.10],
            [ 10.75,  1.45], [ 10.05,  2.15],
            [-10.05,  2.15], [-10.75,  1.45]
        ]);
}

// Small BMW-style hood roundel above the grille
module roundel_2d() {
    translate([0, 13.35, 0])
        difference() {
            union() {
                difference() {
                    circle(r=1.65);
                    circle(r=1.12);
                }
                square([2.20, 0.34], center=true);
                square([0.34, 2.20], center=true);
            }
            circle(r=0.24);
        }
}

// Projecting lower splitter lip with raised corners and a center notch
module splitter_2d() {
    difference() {
        polygon(points=[
            [-47.0, -11.8], [-40.0, -13.0], [-34.0, -15.2],
            [-24.0, -15.7], [ 24.0, -15.7], [ 34.0, -15.2],
            [ 40.0, -13.0], [ 47.0, -11.8], [ 47.0, -21.0],
            [-47.0, -21.0]
        ]);
        translate([-3.4, -21.0])
            square([6.8, 3.2]);
    }
}

module splitter_lip() {
    conformal_raise(raise=0.90, layer=2.0)
        splitter_2d();
}

// ---------------------------------------------------------------------------
// Assembled front face
// ---------------------------------------------------------------------------
module recessed_slat_inserts() {
    conformal_setback(setback=0.55, layer=0.95) {
        grille_slats();
        lower_grille_slats_2d();
    }
}

module small_raised_trim() {
    conformal_raise(raise=0.35, layer=0.95) {
        plate_panel_2d();
        roundel_2d();
    }
}

module front_face_local() {
    union() {
        difference() {
            body_shell();
            kidney_openings();
            panel_pockets();
            lamp_led_slots();
        }
        kidney_bezels();
        recessed_slat_inserts();
        small_raised_trim();
        splitter_lip();
    }
}

// Two M3 mounting ears completely hidden behind the face.
// Holes align with the two front M3 holes in Qbot/motor_base.scad
// (wing_attach_hole_pattern: x = +/-29, y = length/2 - 5, d = 3.2).
// Each ear extends forward along Y deep into the face shell, trimmed by the
// curved front surface minus mount_front_margin so it never shows from the
// front; a long M3 screw passes up from the base and is fixed with a nut.
module mount_tabs() {
    for (s=[-1,1]) {
        union() {
            // Compact pad carrying the M3 hole
            translate([s*mount_x, mount_hole_y, mount_tab_z])
                linear_extrude(height=mount_tab_thickness)
                    hull() {
                        translate([0, -2.0]) circle(r=mount_tab_r);
                        translate([0, mount_tab_reach - mount_tab_r]) circle(r=mount_tab_r);
                    }
            // Long rib intruding into the face, conformal with the front skin
            intersection() {
                translate([s*mount_x, mount_hole_y, mount_tab_z])
                    linear_extrude(height=mount_tab_thickness)
                        hull() {
                            translate([0, -2.0]) circle(r=mount_tab_r);
                            translate([0, mount_tab_intrude]) circle(r=mount_tab_r);
                        }
                face_pose()
                    translate([0, 0, -mount_front_margin])
                        body_core();
            }
        }
    }
}

module mount_holes() {
    for (s=[-1,1])
        translate([s*mount_x, mount_hole_y, -1])
            cylinder(h=mount_tab_z + mount_tab_thickness + 2, d=mount_hole_d);
}

module front_face() {
    difference() {
        union() {
            face_pose() front_face_local();
            mount_tabs();
        }
        mount_holes();
    }
}

module face_on_base() {
    translate([0, 0, base_thickness]) front_face();
}

// Actual Qbot motor base, shifted from its (0,0) origin into the face's
// centered frame. Its two wing-attach M3 holes (wing_attach_y = length - 5)
// are aligned with the face's two M3 ears whatever mount_y_from_front is.
base_wing_hole_from_front = 5;
module base_reference() {
    color("gray", 0.25)
        translate([-base_width/2,
                   mount_hole_y - (base_length - base_wing_hole_from_front), 0])
            difference() {
                union() {
                    base_with_screw_holes();
                    base_wing_attach_pads();
                    battery_front_stop();
                }
                wing_attach_hole_pattern();
            }
}

if (show_base_reference) {
    base_reference();
    front_face();
} else {
    front_face();
}

echo("BMW face mount holes:", [[-mount_x, mount_hole_y], [mount_x, mount_hole_y]]);
