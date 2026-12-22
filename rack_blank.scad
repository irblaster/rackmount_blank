// Modular Rack Blank Faceplate (2-Piece, Multi-U) + Front Ventilation

/* [Render Selection] */
// Options: "exploded", "assembly", "left", "right"
part = "right"; 

/* [Rack Size] */
rack_units = 1;           // Number of rack units (1U, 2U, 3U, etc.)

/* [Ventilation Options] */
// Options: "none", "slots", "round", "hex"
vent_style = "slots";
vent_margin_x = 12.0;     // Padding from rack ears & center blocks (mm)
vent_margin_y = 7.0;      // Padding from top/bottom edges (mm)

// Vertical Slots Settings ("slots")
slot_width = 4.0;
slot_spacing = 8.0;

// Perforated Round Holes Settings ("round")
hole_dia = 5.0;
hole_spacing = 8.0;

// Honeycomb Hex Settings ("hex")
hex_dia = 8.0;
hex_wall = 2.0;

/* [1U Rack Standard Dimensions (mm)] */
rack_width = 482.6;
unit_height = 44.45;      // Height per 1U (44.45mm standard)
hole_spacing_x = 465.1;
hole_spacing_y = 31.75;   // Vertical slot spacing within each 1U
rack_slot_w = 10.0;
rack_slot_h = 6.5;

/* [Structural & Profile Dimensions (mm)] */
face_thickness = 3.5;
ear_thickness = 2.0;
ear_width = 18.0;
flange_depth = 16.0;
wall_thickness = 2.4;

/* [Full-Through Dovetail Dimensions] */
dt_length = 6.0;
dt_neck_y = 11.0;
dt_flare_y = 16.0;
dt_clearance = 0.20;

/* [M2.5 Hardware Dimensions (mm)] */
insert_hole_dia = 3.6;
screw_clear_dia = 2.8;
cbore_dia = 5.2;
block_length = 12.0;

$fn = 40;

// Derived Calculations
total_height = unit_height * rack_units;
half_width = rack_width / 2;
cav_h = total_height - 2 * wall_thickness;
cav_depth = flange_depth - face_thickness;
y_rot = concat(0, 1, 0);

if (part == "left") {
    left_half();
} else if (part == "right") {
    right_half();
} else if (part == "assembly") {
    color("#3a86ff") left_half();
    color("#fb5607") translate(concat(half_width, 0, 0)) right_half();
} else if (part == "exploded") {
    color("#3a86ff") left_half();
    color("#fb5607") translate(concat(half_width + 15, 0, -10)) right_half();
}

module c_channel_box(length) {
    translate(concat(0, 0, -face_thickness))
        cube(concat(length, total_height, face_thickness));
    translate(concat(0, 0, -flange_depth))
        cube(concat(length, wall_thickness, flange_depth));
    translate(concat(0, total_height - wall_thickness, -flange_depth))
        cube(concat(length, wall_thickness, flange_depth));
}

module rack_slot() {
    hull() {
        translate(concat(-(rack_slot_w - rack_slot_h)/2, 0, -ear_thickness - 1))
            cylinder(d = rack_slot_h, h = ear_thickness + 2);
        translate(concat((rack_slot_w - rack_slot_h)/2, 0, -ear_thickness - 1))
            cylinder(d = rack_slot_h, h = ear_thickness + 2);
    }
}

module dovetail_z(len_x, neck_y, flare_y, depth_z) {
    p0 = concat(0, -neck_y / 2);
    p1 = concat(len_x, -flare_y / 2);
    p2 = concat(len_x, flare_y / 2);
    p3 = concat(0, neck_y / 2);
    linear_extrude(height = depth_z) {
        polygon(points = concat(list(p0), list(p1), list(p2), list(p3)));
    }
}

function list(x) = [x];

module vent_cutouts(x_start, x_end) {
    zone_w = x_end - x_start;
    zone_h = total_height - 2 * vent_margin_y;
    center_x = (x_start + x_end) / 2;
    center_y = total_height / 2;
    cut_h = face_thickness + 2;

    if (vent_style != "none" && zone_w > 10 && zone_h > 5) {
        intersection() {
            translate(concat(x_start, vent_margin_y, -face_thickness - 1))
                cube(concat(zone_w, zone_h, cut_h));

            if (vent_style == "slots") {
                cols = floor((zone_w - slot_width) / slot_spacing);
                start_x = center_x - (cols * slot_spacing) / 2;
                for (i = [0 : cols]) {
                    translate(concat(start_x + i * slot_spacing, center_y, -face_thickness - 1))
                        hull() {
                            translate(concat(0, -(zone_h - slot_width)/2, 0))
                                cylinder(d = slot_width, h = cut_h);
                            translate(concat(0, (zone_h - slot_width)/2, 0))
                                cylinder(d = slot_width, h = cut_h);
                        }
                }
            } else if (vent_style == "round") {
                cols = floor((zone_w - hole_dia) / hole_spacing);
                rows = floor((zone_h - hole_dia) / hole_spacing);
                start_x = center_x - (cols * hole_spacing) / 2;
                start_y = center_y - (rows * hole_spacing) / 2;
                for (i = [0 : cols]) {
                    for (j = [0 : rows]) {
                        translate(concat(start_x + i * hole_spacing, start_y + j * hole_spacing, -face_thickness - 1))
                            cylinder(d = hole_dia, h = cut_h);
                    }
                }
            } else if (vent_style == "hex") {
                r = hex_dia / 2;
                dx = 1.5 * r + hex_wall * cos(30);
                dy = sqrt(3) * r + hex_wall;
                cols = floor(zone_w / dx) + 1;
                rows = floor(zone_h / dy) + 1;
                start_x = center_x - ((cols - 1) * dx) / 2;
                start_y = center_y - ((rows - 1) * dy) / 2;

                for (i = [0 : cols - 1]) {
                    y_offset = (i % 2 == 1) ? dy / 2 : 0;
                    for (j = [0 : rows - 1]) {
                        translate(concat(start_x + i * dx, start_y + j * dy - y_offset, -face_thickness - 1))
                            cylinder(d = hex_dia, h = cut_h, $fn = 6);
                    }
                }
            }
        }
    }
}

module left_half() {
    hole_z = -flange_depth + cav_depth / 2;

    difference() {
        union() {
            translate(concat(ear_width, 0, 0))
                c_channel_box(half_width - ear_width);
            translate(concat(0, 0, -ear_thickness))
                cube(concat(ear_width + 0.01, total_height, ear_thickness));
            
            // One Full-Through Male Z-Dovetail per U
            for (u = [0 : rack_units - 1]) {
                u_center_y = (u + 0.5) * unit_height;
                translate(concat(half_width - 0.01, u_center_y, -flange_depth))
                    dovetail_z(dt_length, dt_neck_y, dt_flare_y, flange_depth);
            }
            
            // Full-Height Internal Clamping Block
            translate(concat(half_width - block_length, wall_thickness - 0.01, -flange_depth))
                cube(concat(block_length, cav_h + 0.02, cav_depth + 0.01));
        }
        
        // Front Ventilation Cutouts
        vent_cutouts(ear_width + vent_margin_x, half_width - block_length - vent_margin_x);
        
        // 2 Heat-Set Insert Pilot Holes per U
        for (u = [0 : rack_units - 1]) {
            u_base = u * unit_height;
            hole_y = concat(u_base + wall_thickness + 5.5, u_base + unit_height - wall_thickness - 5.5);
            for (hy = hole_y) {
                translate(concat(half_width - block_length / 2, hy, hole_z))
                    rotate(a = 90, v = y_rot)
                    cylinder(d = insert_hole_dia, h = block_length + 2, center = true);
            }
        }
        
        // 2 Rack Ear Mounting Slots per U (Left Side)
        ear_x = (rack_width - hole_spacing_x) / 2;
        for (u = [0 : rack_units - 1]) {
            u_center_y = (u + 0.5) * unit_height;
            for (y_off = concat(-hole_spacing_y/2, hole_spacing_y/2)) {
                translate(concat(ear_x, u_center_y + y_off, 0))
                    rack_slot();
            }
        }
    }
}

module right_half() {
    pad_len = dt_length + 2.5;
    total_block_len = pad_len + block_length; 
    hole_z = -flange_depth + cav_depth / 2;
    
    difference() {
        union() {
            c_channel_box(half_width - ear_width);
            translate(concat(half_width - ear_width - 0.01, 0, -ear_thickness))
                cube(concat(ear_width + 0.01, total_height, ear_thickness));
            
            // Full-Height Combined Receiver + Screw Clamping Block
            translate(concat(0, wall_thickness - 0.01, -flange_depth))
                cube(concat(total_block_len, cav_h + 0.02, cav_depth + 0.01));
        }
        
        // Front Ventilation Cutouts
        vent_cutouts(total_block_len + vent_margin_x, half_width - ear_width - vent_margin_x);
        
        // Cut Full-Through Female Z-Dovetail Mortise per U
        for (u = [0 : rack_units - 1]) {
            u_center_y = (u + 0.5) * unit_height;
            translate(concat(-0.01, u_center_y, -flange_depth - 0.1))
                dovetail_z(dt_length + dt_clearance, 
                           dt_neck_y + 2 * dt_clearance, 
                           dt_flare_y + 2 * dt_clearance, 
                           flange_depth + 0.2);
        }
        
        // 2 Continuous M2.5 Screw Through-Holes + Counterbores per U
        for (u = [0 : rack_units - 1]) {
            u_base = u * unit_height;
            hole_y = concat(u_base + wall_thickness + 5.5, u_base + unit_height - wall_thickness - 5.5);
            for (hy = hole_y) {
                translate(concat(total_block_len / 2, hy, hole_z))
                    rotate(a = 90, v = y_rot)
                    cylinder(d = screw_clear_dia, h = total_block_len + 2, center = true);
                cbore_depth = total_block_len - 10.0;
                translate(concat(total_block_len - cbore_depth / 2 + 0.1, hy, hole_z))
                    rotate(a = 90, v = y_rot)
                    cylinder(d = cbore_dia, h = cbore_depth + 0.2, center = true);
            }
        }
        
        // 2 Rack Ear Mounting Slots per U (Right Side)
        ear_x = half_width - (rack_width - hole_spacing_x) / 2;
        for (u = [0 : rack_units - 1]) {
            u_center_y = (u + 0.5) * unit_height;
            for (y_off = concat(-hole_spacing_y/2, hole_spacing_y/2)) {
                translate(concat(ear_x, u_center_y + y_off, 0))
                    rack_slot();
            }
        }
    }
}
