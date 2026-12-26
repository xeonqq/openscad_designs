/*
  front_face_bmw_alpine.scad
  Curved, sculpted BMW/Alpine-inspired model-car front fascia.
  Units: mm. Front faces +Z. Render with OpenSCAD F6.
*/
$fn = 36;

// Envelope and motor-base interface
face_width = 96;
face_height = 38;
mount_spacing = 58;       // centers at +/-29 mm
mount_hole_d = 3.2;       // M3 clearance
mount_y = -1.0;

// Curved body: ellipsoidal sections create a forward-bowed center
// and swept-back shoulders rather than a flat backing plate.
module body_core() {
    hull() {
        // Nose projects forward (negative Y); outer shoulders sweep rearward.
        translate([-39,  4.0, 0.6]) scale([9.0, 12.0, 2.8]) sphere(r=1);
        translate([-22,  1.0, 3.5]) scale([13.0, 17.0, 3.8]) sphere(r=1);
        translate([  0, -1.0, 5.2]) scale([17.0, 19.0, 4.1]) sphere(r=1);
        translate([ 22,  1.0, 3.5]) scale([13.0, 17.0, 3.8]) sphere(r=1);
        translate([ 39,  4.0, 0.6]) scale([9.0, 12.0, 2.8]) sphere(r=1);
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
        //translate([s*mount_spacing/2, mount_y, -10])
            //cylinder(d=mount_hole_d, h=30);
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

// Shallow recessed lamp pockets; LEDs sit in the pocket
module lamp_pockets() {
    for (s=[-1,1])
        translate([s*36.0, 4.0, 1.35])
            linear_extrude(height=8)
                if (s < 0) mirror([1,0,0]) lamp_shape();
                else lamp_shape();
                    }

// Two visible light bars per headlamp, following the angled lamp shape
module lamp_leds() {
    for (s=[-1,1]) {
        translate([s*36.0, 4.0, 1.55]) {
            for (dy=[-1.35,1.35])
                translate([0,dy,0])
                    rotate([0,0,s*7])
                        hull() {
                            translate([-4.4,0,0]) cylinder(d=0.95,h=0.5);
                            translate([ 4.0,0,0]) cylinder(d=0.95,h=0.5);
                        }
        }
    }
}

// Raised, tapered center blade gives the front a pointed shark-nose profile
module shark_nose_blade() {
    hull() {
        // Fine forward tip, rising into a broad center ridge toward the bonnet.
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

module front_face() {
    union() {
        difference() {
            body_core();
            body_cuts();
            lamp_pockets();
        }
        kidney_bezels();
        //grille_slats();
        lamp_leds();
        //shark_nose_blade();
       // cheek_ribs();
        //lower_lip();
    }
}

front_face();
