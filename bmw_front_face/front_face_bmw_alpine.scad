/*
  front_face_bmw_alpine.scad
  Curved, sculpted BMW/Alpine-inspired model-car front fascia.
  Units: mm. Front faces +Z. Render with OpenSCAD F6.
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
lamp_recess = 1.0;      // curved headlamp recess depth into the front skin
led_slot_depth = 1.6;   // LED seating groove depth below the recess floor
led_slot_d = 1.1;       // groove width (0.95 mm LED bar + clearance)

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

module body_ellipsoids(inset=0) {
    translate([-39,  4.0, 0.6]) scale([9.0-inset, 12.0-inset, 2.8-inset]) sphere(r=1);
    translate([-22,  1.0, 3.5]) scale([13.0-inset, 17.0-inset, 3.8-inset]) sphere(r=1);
    translate([  0, -1.0, 5.2]) scale([17.0-inset, 19.0-inset, 4.1-inset]) sphere(r=1);
    translate([ 22,  1.0, 3.5]) scale([13.0-inset, 17.0-inset, 3.8-inset]) sphere(r=1);
    translate([ 39,  4.0, 0.6]) scale([9.0-inset, 12.0-inset, 2.8-inset]) sphere(r=1);
}

// Curved body: ellipsoidal sections create a forward-bowed center
// and swept-back shoulders rather than a flat backing plate.
module body_core() {
    hull() body_ellipsoids();
}

module body_footprint_2d() {
    hull() {
        translate([-39,  4.0]) scale([9.0, 12.0]) circle(r=1);
        translate([-22,  1.0]) scale([13.0, 17.0]) circle(r=1);
        translate([  0, -1.0]) scale([17.0, 19.0]) circle(r=1);
        translate([ 22,  1.0]) scale([13.0, 17.0]) circle(r=1);
        translate([ 39,  4.0]) scale([9.0, 12.0]) circle(r=1);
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

// Kidney outline, slightly tapered and vertically stretched
module kidney_shape(w=14.5, h=25.0) {
    scale([w/2, h/2])
        polygon(points=[
            [-0.56,-1], [0.46,-1], [0.83,-0.72], [1,-0.22],
            [0.98,0.42], [0.76,0.82], [0.42,1],
            [-0.55,1], [-0.88,0.72], [-1,0.18], [-0.94,-0.55]
        ]);
}

// Through-openings and mounting holes cut along the front axis
module body_cuts() {
    for (s=[-1,1]) {
        translate([s*7.4, 0, -10])
            linear_extrude(height=30)
                kidney_shape(11.9, 22.0);
    }
}

// Front-facing grille surround rings
module kidney_bezels_old() {
    for (s=[-1,1]) {
        translate([s*7.4, 0, 8.35])
            linear_extrude(height=0.8)
                difference() {
                    kidney_shape(14.5, 25.0);
                    kidney_shape(11.9, 22.0);
                }
    }
}

module kidney_bezels() {
    for (s=[-1,1]) {
        translate([s*7.4, 0, 0])
            intersection() {
                // Bezel geometry
                translate([0,0,0])
                    linear_extrude(height=30)
                        difference() {
                            kidney_shape(14.5, 25.0);
                            kidney_shape(11.9, 22.0);
                        }

                // Conform bezel to the curved front surface.
                // Keep only the frontmost 0.8 mm of the body.
                translate([0,0,0])
                    intersection() {
                        body_core();
                        translate([-100,-100,7.55])
                            cube([200,200,1.6]);
                    }
            }
    }
}

// Vertical grille slats, with a slight crown
module grille_slats() {
    for (s=[-1,1])
        for (i=[-2:2]) {
            x = i*1.85;
            translate([s*7.4+x, 0, 7.65])
                hull() {
                    translate([0,-9.4,0]) cylinder(d=1.15,h=1.0);
                    translate([0, 9.4,0]) cylinder(d=1.15,h=1.0);
                }
        }
}

// Aggressive horizontal headlamp aperture, swept toward the outside
module lamp_shape(w=13.0,h=6.4) {
    polygon(points=[
        [-w/2,-h/2+0.7], [w/2-1.0,-h/2],
        [w/2,h/2-1.0], [w/2-2.2,h/2],
        [-w/2+0.5,h/2-0.8], [-w/2-0.4,0.4]
    ]);
}

// Footprint of the two headlamp recesses (true left/right mirrors)
module lamp_footprints() {
    for (s=[-1,1])
        translate([s*36.0, 4.0, -10])
            linear_extrude(height=30)
                if (s < 0) mirror([1,0,0]) lamp_shape();
                else lamp_shape();
}

// Curved recesses: remove only the frontmost lamp_recess mm of the body
// within each lamp footprint so the shell keeps a continuous 1.2 mm floor.
module lamp_pockets() {
    intersection() {
        lamp_footprints();
        difference() {
            body_core();
            translate([0, 0, -lamp_recess]) body_core();
        }
    }
}

// Two LED seating grooves per headlamp, following the angled lamp shape
module lamp_led_slot_detail() {
    rotate([0,0,7])
        for (dy=[-1.35,1.35])
            translate([0,dy,0])
                linear_extrude(height=30)
                    hull() {
                        translate([-4.4,0]) circle(d=led_slot_d);
                        translate([ 4.0,0]) circle(d=led_slot_d);
                    }
}

module lamp_led_slot_bars() {
    for (s=[-1,1])
        translate([s*36.0, 4.0, -10]) {
            if (s < 0) mirror([1,0,0]) lamp_led_slot_detail();
            else lamp_led_slot_detail();
        }
}

// Cut the LED-shaped grooves into the curved recess floor so separate
// LED bars can be seated in the headlamps later.
module lamp_led_slots() {
    intersection() {
        lamp_led_slot_bars();
        difference() {
            body_core();
            translate([0, 0, -lamp_recess - led_slot_depth]) body_core();
        }
    }
}

// Raised, tapered center blade gives the front a pointed shark-nose profile
module shark_nose_blade() {
    hull() {
        translate([0,-26.0,2.2]) scale([0.75,1.1,0.45]) sphere(r=1);
        translate([0,-19.0,4.8]) scale([2.0,4.2,0.75]) sphere(r=1);
        translate([0,-10.0,7.5]) scale([4.8,5.2,0.95]) sphere(r=1);
        translate([0,  1.0,8.6]) scale([2.6,7.0,0.65]) sphere(r=1);
    }
}

// Swept muscular cheeks and lower bumper shoulders
module cheek_ribs() {
    for (s=[-1,1]) {
        hull() {
            translate([s*20,-12.5,6.1]) scale([2.0,5.2,0.7]) sphere(r=1);
            translate([s*31,-5.0,4.8]) scale([5.0,3.0,0.65]) sphere(r=1);
            translate([s*43, 4.0,2.7]) scale([2.5,4.0,0.55]) sphere(r=1);
        }
        // Upper brow over each lamp
        hull() {
            translate([s*28,8.0,5.1]) scale([5.0,1.5,0.65]) sphere(r=1);
            translate([s*39,7.0,2.9]) scale([5.0,1.1,0.55]) sphere(r=1);
        }
    }
}

// Lower splitter lip, curved with the body
module lower_lip() {
    hull() {
        translate([-37,  3.0,0.2]) scale([7.0,1.8,0.7]) sphere(r=1);
        translate([  0,-24.0,2.0]) scale([17.0,2.0,0.9]) sphere(r=1);
        translate([ 37,  3.0,0.2]) scale([7.0,1.8,0.7]) sphere(r=1);
    }
}

module front_face_local() {
    union() {
        difference() {
            body_shell();
            body_cuts();
            lamp_pockets();
            lamp_led_slots();
        }
        kidney_bezels();
        //grille_slats();
        //shark_nose_blade();
        //cheek_ribs();
        //lower_lip();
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
