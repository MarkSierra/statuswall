// StatusWall – all printed parts except the labels
// (labels: label generator in the web UI / website, or labels.scad)
//
// Choose a part in the OpenSCAD Customizer or on the command line:
//   openscad -D 'part="module"' -o module.stl statuswall.scad
//
// All dimensions in millimetres. Please measure the values under "Purchased parts"
// on your own parts – magnetic pogo connectors in particular differ slightly in size.
//
// DE: Teil im Customizer auswählen. Werte unter "Purchased parts" mit den eigenen
//     Teilen nachmessen (vor allem die Pogo-Stecker). Anleitung: docs/de/drucken.md

/* [Part] */
// Which part to generate
part = "module"; // [module, head, end_cap, rail, rail_top, rail_end, foot, test_piece]
// Number of slots of a rail segment (1–5)
slots = 5; // [1:1:5]
// Text on the front of the head
head_text = "STATUSWALL";

/* [Purchased parts – measure!] */
// Pogo connector: width of the contact face (long side)
pogo_w = 12.0;
// Pogo connector: depth of the contact face (short side)
pogo_d = 4.6;
// ESP32-C3 Super Mini: board width
esp_w = 18.0;
// ESP32-C3 Super Mini: board length (without USB socket)
esp_l = 22.6;
// ESP32-C3 Super Mini: board thickness
esp_t = 1.0;
// LED strip: width
strip_w = 10.0;
// LED strip: length of a piece with one LED (60 LEDs/m = 16.7 mm)
strip_l = 16.7;

/* [Fit] */
// Clearance for sliding and plug-in fits (increase if parts are too tight)
clearance = 0.25;
// Extra room behind the label (label too tight -> increase; covers a sagging bridge behind the label)
label_depth_play = 0.25;
// Room for wire + solder under the ends of the LED piece (the pads are on the LED side)
wire_room = 1.2;
// Width of the wire slots at the top and bottom of the LED pocket
wire_slot = 8;
// Grip of the rail peg in the module (larger = tighter)
peg_grip = 0.15;
// Wall thickness of the light chamber (white housings: 2.4 or more, see docs)
chamber_wall = 1.6;
// 45° chamfer on the front edges (absorbs the slightly wider first layer, "elephant foot",
// so modules sit flush on each other)
front_chamfer = 0.6;
// Gap between stacked blocks (module, head and end cap are this much lower than their pitch)
block_gap = 0.2;
// 45° chamfer on the upper back edge: presses in the spring pins of the block above while a module is pushed on
pin_chamfer = 1.0;
// Grip at the left end of the label channel, per side (label too loose -> increase, does not go in fully -> 0)
label_grip = 0.15;
// Layer height you print with (used for the two-step bridges over the LED openings)
layer_h = 0.2;

/* [Hidden] */
$fn = 48;
e = 0.01;

// ---------- base dimensions ----------
W  = 100;      // module width
H  = 30;       // module height = rail pitch
D  = 22;       // module depth = total depth on the wall (rail sits inside the module)
wall = 1.6;

// label channel (dovetail, label slides in from the right)
lab_t   = 1.2;               // label thickness
lab_h   = 20;                // label height at the back
lab_hf  = lab_h - 2*lab_t;   // label height at the front (45° edges)
chan_x  = 5;                 // left stop
front_t = 1.2;               // front wall behind the label
// depth of the label channel, rounded up to a whole layer so the bridges behind it start on a layer boundary
lab_d   = ceil((lab_t + clearance + label_depth_play) / layer_h - 0.01) * layer_h;
y_in    = lab_d + front_t;   // interior starts here

// LED window and light chamber
win_x   = chan_x + 10;       // centre of the LED window (matches the circle on the label)
cham_i  = 11.5;              // light chamber inside = square LED window in the front wall
cham_l  = 6;                 // length up to the LED stop
led_o   = 7;                 // opening in the stop for the 5x5 mm LED

// pogo connector position (same for head and modules so everything lines up)
pogo_x = 30;
pogo_y = 11;

// rail and the channel for it in the back of the head and the modules
R_w = 20;                    // rail width
R_t = 7;                     // rail thickness
rail_cl = 0.3;               // clearance around the rail
ch_w = R_w + 2*rail_cl;      // channel width
ch_d = R_t + rail_cl;        // channel depth
cable_w = 4.6;               // cable channel in the back of the rail (USB cable)
cable_t = 4.2;
cable_x = 1.2;
dove_neck = 6;
dove_head = 10;
dove_l = 7;
dove_x = 12.5;               // centre of the dovetail, off-centre so it keeps clear of the cable channel

// peg on the rail, pocket in the module
peg_w = 12;
peg_h = 6;
peg_l = 5.5;
pocket_depth = 6.5;

// ======================================================================
// helpers
// ======================================================================

// trapezoid prism for the label channel: along X, cross-section in Y/Z
module label_profile(len, extra=0) {
    // 45° edges up to the label's back face, then straight back to the full channel depth
    hf = lab_hf + 2*extra;
    hb = lab_h  + 2*extra;
    t  = lab_t + extra;
    rotate([90,0,90]) linear_extrude(len)
        polygon([[0, H/2-hf/2], [0, H/2+hf/2], [t, H/2+hb/2], [lab_d, H/2+hb/2],
                 [lab_d, H/2-hb/2], [t, H/2-hb/2]]);
}

// label channel with a small ramp above and below at the left end. It pinches the back corners of
// the label on the last few millimetres. The ramps stand on the 45° edges (no overhang) and end
// before the LED window.
module label_channel() {
    x1 = win_x - cham_i/2 - 0.7;
    p  = clearance + label_grip;                // how far the ramp reaches into the channel
    difference() {
        translate([chan_x, -e, 0]) label_profile(W, clearance);
        if (label_grip > 0) for (s = [0, 1]) translate([0, 0, s*H]) mirror([0, 0, s])
            translate([0, lab_d + 1, H/2 - lab_h/2 - clearance]) rotate([90, 0, 0])
                linear_extrude(lab_d + 2)
                    polygon([[chan_x - 1, -1], [x1, -1], [x1, 0], [x1 - 2, p], [chan_x - 1, p]]);
    }
}

// cut-out and collar for a pogo connector in the floor (top=false) or ceiling (top=true)
// Cross-section of the pogo opening (X/Y): the connector's rectangle plus a 45° roof towards the
// back. Printed front down, the roof builds up without a bridge (a flat top here left loose strands
// in the opening). The roof narrows at once, so the connector cannot slip into it.
module pogo_profile(grow = 0) {
    w = pogo_w + 2*clearance; d = pogo_d + 2*clearance;
    x0 = pogo_x - w/2; y0 = pogo_y - d/2;
    offset(delta = grow)
        polygon([[x0, y0], [x0 + w, y0], [x0 + w, y0 + d], [pogo_x, y0 + d + w/2], [x0, y0 + d]]);
}
module pogo_hole(z0) {
    translate([0, 0, z0 - e]) linear_extrude(wall + 2*e) pogo_profile();
}
module pogo_collar(z0, top) {
    k = 1.2; hk = 4;
    translate([0, 0, top ? z0 - hk : z0])
        difference() {
            linear_extrude(hk + wall) pogo_profile(k);
            translate([0, 0, -e]) linear_extrude(hk + wall + 2*e) pogo_profile();
        }
}

// solid block between the front wall and a pogo collar, so the collar does not start in mid-air
module pogo_collar_base(top, h = H) {
    k = 1.2; hk = 4;
    y1 = pogo_y - pogo_d/2 - clearance - k;
    translate([pogo_x - pogo_w/2 - clearance - k, y_in - e, top ? h - wall - hk : 0])
        cube([pogo_w + 2*clearance + 2*k, y1 - y_in + 2*e, hk + wall]);
}

// Opening of w (X) x h (Z) through a wall that is printed as a bridge (print direction = +Y).
// The first layer leaves a slot over the whole span (Z, size span), so its bridges run from
// wall to wall; the second layer bridges across the slot in X. Every bridge line is anchored
// at both ends - no loose strands falling into the hole.
module bridged_hole(cx, cz, w, h, span, y0, t) {
    translate([cx - w/2, y0 - e, cz - span/2]) cube([w, layer_h + e, span]);
    translate([cx - w/2, y0 - e, cz - h/2]) cube([w, t + 2*e, h]);
}

// outer edges of a block of width W and pitch h: takes half of block_gap off the top and bottom,
// cuts a 45° chamfer along the four front edges and, with pins=true, one along the upper back edge
module block_edges(h, pins = false) {
    c = front_chamfer;
    g = block_gap/2;
    tri = [[-e, -e], [c + e, -e], [-e, c + e]];
    for (z = [-1, h - g]) translate([-1, -1, z]) cube([W + 2, D + 2, 1 + g]);
    if (pins) translate([-e, D, h - g]) rotate([90, 0, 90]) linear_extrude(W + 2*e)
        polygon([[e, e], [-pin_chamfer - e, e], [e, -pin_chamfer - e]]);
    if (c > 0) {
        for (z = [g, h - g]) translate([-e, 0, z]) mirror([0, 0, z > g ? 1 : 0])
            rotate([90, 0, 90]) linear_extrude(W + 2*e) polygon(tri);
        for (x = [0, W]) translate([x, 0, -e]) mirror([x > 0 ? 1 : 0, 0, 0])
            linear_extrude(h + 2*e) polygon(tri);
    }
}

// shell shared by head and module: open at the back, with a channel for the rail
// h = height, pz = height of the peg pocket centre (modules and head: one slot, pocket in the middle)
module housing(pogo_top = true, pogo_bottom = true, h = H, pz = H/2) {
    cx0 = W/2 - ch_w/2;              // channel
    floor_y = D - ch_d;              // face the rail rests on
    difference() {
        union() {
            difference() {
                cube([W, D, h]);
                translate([wall, y_in, wall]) cube([W - 2*wall, D, h - 2*wall]);
            }
            // channel: two side walls and a floor plate
            translate([cx0 - wall, floor_y - wall, 0]) cube([ch_w + 2*wall, wall, h]);
            for (x = [cx0 - wall, cx0 + ch_w]) translate([x, floor_y - wall, 0]) cube([wall, ch_d + wall, h]);
            // sleeve for the peg pocket, standing on the front wall (prints without support)
            translate([W/2 - peg_w/2 - clearance - 1.2, y_in - e, pz - peg_h/2 - clearance - 1.2])
                cube([peg_w + 2*clearance + 2.4, floor_y - y_in + e, peg_h + 2*clearance + 2.4]);
            if (pogo_bottom) { pogo_collar(0, false); pogo_collar_base(false); }
            if (pogo_top) { pogo_collar(h - wall, true); pogo_collar_base(true, h); }
        }
        // the channel itself (open at the back, top and bottom)
        translate([cx0, floor_y, -e]) cube([ch_w, ch_d + e, h + 2*e]);
        // peg pocket
        translate([W/2 - peg_w/2 - clearance/2 + peg_grip, floor_y - pocket_depth, pz - peg_h/2 - clearance/2 + peg_grip])
            cube([peg_w + clearance - 2*peg_grip, pocket_depth + e, peg_h + clearance - 2*peg_grip]);
        if (pogo_bottom) pogo_hole(0);
        if (pogo_top) pogo_hole(h - wall);
    }
}

// ======================================================================
// module
// ======================================================================
module status_module() {
    difference() {
        union() {
            housing();
            // light chamber: tube from the window to the LED stop, then a pocket for the strip piece.
            // One straight block outside, so nothing overhangs when printed front down.
            cw = max(cham_i, strip_w + 2*clearance) + 2*chamber_wall;
            ch = max(cham_i, strip_l + 2*clearance) + 2*chamber_wall;
            translate([win_x - cw/2, y_in - e, H/2 - ch/2]) cube([cw, cham_l + 1.2 + 3 + e, ch]);
        }
        label_channel();
        block_edges(H, pins = true);
        // square LED window in the front wall (bridged over the label channel) and the chamber behind it
        bridged_hole(win_x, H/2, cham_i, cham_i, lab_h + 2*clearance, lab_d, front_t);
        translate([win_x - cham_i/2, y_in - 2*e, H/2 - cham_i/2]) cube([cham_i, cham_l + 3*e, cham_i]);
        // LED stop with the opening for the LED (bridged over the chamber)
        bridged_hole(win_x, H/2, led_o, led_o, cham_i, y_in + cham_l, 1.2);
        // pocket for the strip piece, inserted from the back
        pk = y_in + cham_l + 1.2;                       // floor of the pocket (front face of the strip)
        translate([win_x - strip_w/2 - clearance, pk, H/2 - strip_l/2 - clearance])
            cube([strip_w + 2*clearance, 3 + e, strip_l + 2*clearance]);
        // The solder pads sit on the LED side at both ends of the piece. Under each end a recess
        // for the soldered wires, and a slot through the end wall so the wires run out flat
        // towards the pogo connectors (no sharp bend at the solder joint).
        for (s = [-1, 1]) {
            z_in  = H/2 + s*(cham_i/2 + 0.6);                // keep 0.6 mm wall to the light chamber
            z_out = H/2 + s*(strip_l/2 + clearance);
            translate([win_x - strip_w/2 - clearance, pk - wire_room, min(z_in, z_out)])
                cube([strip_w + 2*clearance, wire_room + e, abs(z_out - z_in)]);
            z_blk = H/2 + s*(max(cham_i, strip_l + 2*clearance)/2 + chamber_wall + 0.5);   // just past the block
            translate([win_x - wire_slot/2, pk - wire_room, min(z_out, z_blk)])
                cube([wire_slot, 3 + wire_room + e, abs(z_blk - z_out)]);
        }
    }
}

// ======================================================================
// head (ESP32-C3 Super Mini, USB-C at the top)
// ======================================================================
esp_x = 73;        // centre of the board
esp_y = 6;         // front side of the board
module head() {
    slot = esp_t + 0.4;
    post = 3;
    lip = 2;                             // thickness of the posts behind the board
    ew = esp_w/2 + 0.2;                  // half width of the guide
    bottom = H - wall - 0.3 - esp_l;     // lower edge of the board
    difference() {
        union() {
            housing(pogo_top = false);
            cube([W, y_in, H]);           // plain front, no label channel
            // posts and the block under the board stand on the front wall (no start in mid-air)
            for (s = [-1, 1])
                translate([esp_x + s*(esp_w/2 + post/2 - 0.6) - post/2, y_in - e, wall - e])
                    cube([post, esp_y + slot + lip - y_in + e, H - 2*wall + 2*e]);
            translate([esp_x - esp_w/2, y_in - e, wall - e]) cube([esp_w, esp_y + slot + lip - y_in + e, bottom - wall + e]);
        }
        block_edges(H);
        // slot in the posts: the board is pushed in from the top. The lips that hold it rise at 45°
        // towards the middle, so they print without lines hanging over the slot.
        translate([0, 0, bottom]) linear_extrude(H)
            polygon([[esp_x - ew, esp_y], [esp_x + ew, esp_y], [esp_x + ew, esp_y + slot - 0.2],
                     [esp_x + ew - 1.2, esp_y + slot + 1], [esp_x - ew + 1.2, esp_y + slot + 1], [esp_x - ew, esp_y + slot - 0.2]]);
        // opening in the ceiling; component side (with the USB socket) faces the back.
        // 1.2 mm of room in front of the board for solder joints, 45° roof with a 6 mm flat top
        // (short bridge) towards the back.
        ry = esp_y + slot + 1;
        translate([0, 0, H - wall - e]) linear_extrude(wall + 1)
            polygon([[esp_x - ew, esp_y - 1.2], [esp_x + ew, esp_y - 1.2], [esp_x + ew, ry],
                     [esp_x + 3, ry + ew - 3], [esp_x - 3, ry + ew - 3], [esp_x - ew, ry]]);
        // engraved text on the front, 0.6 mm deep
        translate([W/2, -e, H/2]) rotate([90,0,0]) translate([0,0,-0.6 - e]) linear_extrude(0.6 + 2*e)
            text(head_text, size = 5.5, font = "Liberation Sans:style=Bold", halign = "center", valign = "center", spacing = 1.25);
    }
}

// ======================================================================
// end cap (below the lowest module): covers the spring pins of the last module.
// Holds the spare pogo socket of the head's pair (unwired, held by the magnets) and
// clicks onto the peg of rail_end like a module.
// ======================================================================
cap_h = 20;        // height of the end cap and of rail_end
cap_pz = 10.4;     // peg / pocket centre: just above the dovetail socket, leaves room for a screw above the peg
module end_cap() {
    difference() {
        union() {
            housing(pogo_top = true, pogo_bottom = false, h = cap_h, pz = cap_pz);
            cube([W, y_in, cap_h]);       // plain front like the head
        }
        block_edges(cap_h, pins = true);
    }
}

// ======================================================================
// rail segment (1–5 slots), joined by a dovetail
// ======================================================================
module dovetail(z0, extra=0) {
    translate([0, -e, 0]) rotate([90,0,0]) mirror([0,0,1])
        linear_extrude(R_t + 2*e)
            polygon([[dove_x - dove_neck/2 - extra, z0 - e], [dove_x + dove_neck/2 + extra, z0 - e],
                     [dove_x + dove_head/2 + extra, z0 + dove_l + extra], [dove_x - dove_head/2 - extra, z0 + dove_l + extra]]);
}

module peg() {
    // points forward (-Y), slightly tapered for a clamping fit
    hull() {
        translate([R_w/2 - peg_w/2, -e, -peg_h/2]) cube([peg_w, e, peg_h]);
        translate([R_w/2 - peg_w/2 + 0.3, -peg_l, -peg_h/2 + 0.3]) cube([peg_w - 0.6, e, peg_h - 0.6]);
    }
}

module rail(n = 5, top = false) {
    L = n * H;
    difference() {
        union() {
            cube([R_w, R_t, L]);
            for (i = [0 : n - 1]) translate([0, 0, i*H + H/2]) peg();
            if (!top) dovetail(L);
        }
        dovetail(0, clearance);                                       // socket for the segment below
        translate([cable_x, R_t - cable_t, -e]) cube([cable_w, cable_t + e, L + 2*e]);   // cable channel
        for (i = [1 : max(1, n - 1)])                                // countersunk screw holes between slots
            let(z = (n == 1) ? H/2 + 9 : i*H)
            translate([R_w - 6, 0, z]) {
                rotate([-90,0,0]) translate([0,0,-e]) cylinder(d = 3.6, h = R_t + 2*e);
                rotate([-90,0,0]) translate([0,0,-e]) cylinder(d1 = 7.2, d2 = 3.6, h = 1.8);
            }
    }
}

// short rail piece for the end cap: dovetail at the top (into the lowest rail segment),
// socket at the bottom (so it also fits onto the desk foot), one peg for the cap
module rail_end() {
    difference() {
        union() {
            cube([R_w, R_t, cap_h]);
            translate([0, 0, cap_pz]) peg();
            dovetail(cap_h);
        }
        dovetail(0, clearance);
        translate([cable_x, R_t - cable_t, -e]) cube([cable_w, cable_t + e, cap_h + 2*e]);
        // countersunk hole for a 3 mm screw (head up to 6 mm), keeps the piece on the wall when the cap is pulled off
        translate([dove_x, 0, 16.7]) rotate([-90, 0, 0]) {
            translate([0, 0, -e]) cylinder(d = 3.4, h = R_t + 2*e);
            translate([0, 0, -e]) cylinder(d1 = 6.3, d2 = 3.4, h = 1.5);
        }
    }
}

// ======================================================================
// desk foot
// ======================================================================
foot_w = 120;
foot_d = 95;
foot_h = 10;
tilt = 10;
module foot() {
    stub = H;               // blank slot below the first module
    sy = 38;                // front edge -> front of the rail
    difference() {
        union() {
            hull() for (x = [6, foot_w - 6], y = [6, foot_d - 6]) translate([x, y, 0]) cylinder(r = 6, h = foot_h);
            translate([foot_w/2 - R_w/2, sy, foot_h - 2]) rotate([-tilt, 0, 0]) {
                cube([R_w, R_t, stub + 2]);
                dovetail(stub + 2);
                translate([0, R_t - e, 0]) hull() { cube([R_w, e, stub]); cube([R_w, 14, e]); }   // support wedge
            }
        }
        translate([12, 8, -e]) cube([foot_w - 24, 26, foot_h - 2]);                          // weight pocket
        translate([foot_w/2 - R_w/2 + cable_x, sy, foot_h - 2])                              // cable channel
            rotate([-tilt, 0, 0]) translate([0, R_t - cable_t, -10]) cube([cable_w, cable_t + 20, stub + 20]);
        translate([foot_w/2 - R_w/2 + cable_x, sy, foot_h - cable_t - 1]) cube([cable_w, foot_d, cable_t + 2]);
        translate([-50, -50, -50]) cube([foot_w + 100, foot_d + 100, 50]);
    }
}

// left part of a module: label channel, LED window, pogo cut-outs, rail channel and peg pocket.
// Print it with a 1-slot rail and a label to check the fit with little filament.
module test_piece() {
    intersection() { status_module(); translate([-1, -1, -1]) cube([64, D + 2, H + 2]); }
}

// ======================================================================
// output in print orientation
// ======================================================================
if (part == "module") rotate([90, 0, 0]) status_module();          // front down: smooth front, no supports
else if (part == "head") rotate([90, 0, 0]) head();
else if (part == "end_cap") rotate([90, 0, 0]) end_cap();
else if (part == "rail") rotate([-90, 0, 0]) translate([0, -R_t, 0]) rail(slots, false);   // back down
else if (part == "rail_top") rotate([-90, 0, 0]) translate([0, -R_t, 0]) rail(slots, true);
else if (part == "rail_end") rotate([-90, 0, 0]) translate([0, -R_t, 0]) rail_end();
else if (part == "foot") foot();
else if (part == "test_piece") rotate([90, 0, 0]) test_piece();
