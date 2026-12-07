/*
 CABINET MAGLOCK + ENGAGING CATCH — COMPONENT POSITIONING FIXTURE
 Physical seating floors; independent component Z positions (millimetres).
 Reinforced full-height side cheeks follow the existing connecting arms.

 Compared with the previous version:
 * The lock pocket has a SOLID FLOOR up to maglock_base_z; it does NOT
   merely extend the perimeter rails downward.
 * The upright catch has a solid horizontal bottom ledge whose TOP is
   catch_base_z. Both seats are positioned in the assembly coordinate system.
 * The geometry automatically extends down to a common print-bed datum.
 * The lock floor has holes in the three actual SVG-derived mounting positions.
 * The engagement mouth is cut clear THROUGH the floor (no internal ledge).

 IMPORTANT: The maglock mounting surface is now elevated above the print bed
 by its seat thickness. Check clearance to cabinet mounting surfaces and
 tool accessibility before using the fixture to mark cabinet holes.
*/

// Component seating heights relative to the assembly datum (independent)
maglock_base_z = 3.2;         // TOP surface of the maglock's solid support floor
catch_base_z   = 0;         // TOP surface of the catch's bottom support ledge

// Minimum 3D-printable support depth under each component
maglock_floor_min_thickness = 2.0;
catch_floor_min_thickness = 2.0;

// Lock profile / perimeter
lock_clearance = 0.35;
lock_rail_width = 3;
lock_rail_height = 5;
lock_front_slot_opening = 11;
// SVG notch reaches about X=21.43 mm; clear the floor as well as the wall.
lock_slot_depth = 22.0;
// Through-floor access holes correspond to the three SVG M4 mounting centres.
// These may be enlarged to admit a marking tool or screw head if required.
lock_access_hole_diameter = 4.5;

// Open-top rear cable channel, opposite the catch engagement mouth (X = 73).
cable_hole_diameter = 10;
cable_hole_y = -2;
// Centre height is measured in the same assembly coordinates as the seats.
cable_hole_center_z = 2+ maglock_base_z + cable_hole_diameter/2;


// Catch: 34.5 mm wide along Y, 20 mm tall along Z.
catch_clearance = 0.35;
catch_width = 34.5;
catch_height = 20;
catch_rail_width = 3;
catch_rail_depth = 4;
catch_face_x = -5; // face of cabinet/catch reference plane

// Connecting arms outside the engagement opening
link_thickness = 4;
link_width = 4;
$fn = 48;

eps = 0.02;
// Physical shared print-bed level, in assembly coordinates.  The individual
// Z offsets affect the support SURFACES, not only the upper ends of the rails.
common_bottom = min(maglock_base_z-maglock_floor_min_thickness,
                    catch_base_z-catch_floor_min_thickness);
print_z_shift = -common_bottom;

// Supplied SVG maglock outline, transformed so Y=0 bisects engagement slot.
lock_outline = [
 [0,-20.7],[8.6,-29],[64.7,-29],[73,-20.7],
 [73,23],[67,29],[8.6,29],[0,20.4],
 [0,3.45],[21.42623,2.92083],[21.42623,-2.92083],[0,-3.45]
];
// Source SVG coordinates were in Y=0..58; this model uses Y=-29..29.
lock_holes = [[6.5,-18.25],[6.5,18.25],[42.5,0]];

module lock_shape_2d() { polygon(lock_outline); }
module lock_perimeter_2d() {
 difference() {
  offset(delta=lock_clearance+lock_rail_width) lock_shape_2d();
  offset(delta=lock_clearance) lock_shape_2d();
 }
}
module lock_access_bores(z0,z1) {
 for (p=lock_holes)
  translate([p[0],p[1],z0-eps])
   cylinder(d=lock_access_hole_diameter,h=z1-z0+2*eps);
}
module maglock_locator() {
 difference() {
  union() {
   // ACTUAL SEAT: solid silhouette floor, flat TOP at maglock_base_z.
   translate([0,0,common_bottom])
    linear_extrude(height=maglock_base_z-common_bottom)
     offset(delta=lock_clearance) lock_shape_2d();
   // Locating walls start at the same support datum; their top follows
   // the desired maglock seating height.
   translate([0,0,common_bottom])
    linear_extrude(height=maglock_base_z+lock_rail_height-common_bottom)
     lock_perimeter_2d();
  }
  // Leave the ENTIRE engaging mouth open, including through the floor.
  // Previously this only cut to X=0, leaving a ledge projecting into the
  // 21.43 mm deep SVG notch.  The remainder of the seat is one flat plane.
  translate([-7,-lock_front_slot_opening/2,common_bottom-eps])
   cube([7+lock_slot_depth,lock_front_slot_opening,
         maglock_base_z+lock_rail_height-common_bottom+2*eps]);
  lock_access_bores(common_bottom,maglock_base_z);
 }
}

module catch_locator() {
 outer_y = -catch_width/2-catch_clearance-catch_rail_width;
 total_width = catch_width+2*(catch_clearance+catch_rail_width);
 upper = catch_base_z+catch_height+catch_clearance+catch_rail_width;
 // This is a U-shaped upright cradle. The open window begins exactly at
 // catch_base_z, so the catch plate RESTS on that ledge. The ledge is
 // extended all the way down to the common print datum when needed.
 translate([catch_face_x,outer_y,common_bottom])
 difference() {
  cube([catch_rail_depth,total_width,upper-common_bottom]);
  translate([-eps,catch_rail_width,catch_base_z-common_bottom])
   cube([catch_rail_depth+2*eps,
         catch_width+2*catch_clearance,
         catch_height+catch_clearance+eps]);
 }
}

// A continuous solid side cheek runs from each catch side rail to the
// existing maglock-side link termination. Its plan follows the link and
// remains OUTSIDE the catch opening and lock's engagement mouth.
// The cheek extends up to the top edge of the catch cradle, making the
// front assembly substantially stiffer than the original low arms.
module reinforced_link(side=1) {
 outer_edge = catch_width/2 + catch_clearance + catch_rail_width;
 inner_edge = catch_width/2 + catch_clearance;
 cheek_top = catch_base_z + catch_height + catch_clearance + catch_rail_width;
 link_top = max(maglock_base_z,catch_base_z) + link_thickness;

 // Preserve the original low connecting arms, including their footprint.
 translate([0,0,common_bottom])
  linear_extrude(height=link_top-common_bottom)
   hull() {
    translate([catch_face_x+catch_rail_depth/2,
               side*(outer_edge-1)]) circle(d=link_width);
    translate([7.5,side*(29+lock_clearance+lock_rail_width-1)])
     circle(d=link_width);
   }

 // Side walls expand into the full link profile, but do not cover the
 // central catch window. Each wall merges into its original side rail.
 translate([0,0,common_bottom])
  linear_extrude(height=cheek_top-common_bottom)
   hull() {
    // Use a centred rectangle so both side cheek footprints are symmetric.
    translate([catch_face_x+catch_rail_depth/2,
               side*(inner_edge+catch_rail_width/2)])
     square([catch_rail_depth,catch_rail_width],center=true);
    translate([7.5,side*(29+lock_clearance+lock_rail_width-1)])
     circle(d=link_width);
   }
}

// Reinforcement may touch the inside edge of the maglock's rail.  Keep the
// entire original maglock pocket clear above the seating plane; this restores
// exactly the fit set by lock_clearance without changing the catch cheeks.
module reinforced_links_clear_of_lock_pocket() {
 difference() {
  union() { reinforced_link(-1); reinforced_link(1); }
  translate([0,0,maglock_base_z-eps])
   linear_extrude(height=catch_base_z+catch_height+catch_clearance+
                         catch_rail_width-maglock_base_z+2*eps)
    offset(delta=lock_clearance) lock_shape_2d();
 }
}

// The rear cable outlet is cut directly through the ORIGINAL maglock rail.
// No boss or raised U-shaped arms: the rail height stays unchanged.
module rear_cable_open_slot() {
 // Rounded bottom bored along X through the existing rear perimeter wall.
 translate([69,cable_hole_y,cable_hole_center_z])
  rotate([0,90,0]) cylinder(d=cable_hole_diameter,h=12);

 // Straight-sided subtraction extends past the rail top, opening the slot
 // without creating any raised wall or new material.
 translate([69,cable_hole_y-cable_hole_diameter/2,cable_hole_center_z])
  cube([12, cable_hole_diameter,
        max(cable_hole_diameter + lock_rail_height, 15)]);
}

module fixture() {
 translate([0,0,print_z_shift])
 difference() {
  union() {
   maglock_locator();
   catch_locator();
   reinforced_links_clear_of_lock_pocket();
  }
  rear_cable_open_slot();
 }
}

assert(maglock_floor_min_thickness>0 && catch_floor_min_thickness>0);
assert(lock_rail_height>0 && catch_rail_depth>0);
assert(catch_face_x<0 && lock_clearance>=0 && catch_clearance>=0);
assert(link_thickness>0 && link_width>0 && catch_rail_width>0);
assert(lock_access_hole_diameter>0 && lock_slot_depth>=21.43);
assert(cable_hole_diameter>0);
fixture();
