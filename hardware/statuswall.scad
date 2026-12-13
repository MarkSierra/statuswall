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
part = "module"; // [module, head, rail, rail_top, foot, test_piece]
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
// Grip of the rail peg in the module (larger = tighter)
peg_grip = 0.15;
// Wall thickness of the light chamber (white housings: 2.4 or more, see docs)
chamber_wall = 1.6;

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
y_in    = lab_t + clearance + front_t;  // interior starts here

// LED window and light chamber
win_x   = chan_x + 10;       // centre of the LED window (matches the circle on the label)
win_d   = 11;
cham_i  = 11.5;              // light chamber inside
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
    hf = lab_hf + 2*extra;
    hb = lab_h  + 2*extra;
    t  = lab_t + extra;
    rotate([90,0,90]) linear_extrude(len)
        polygon([[0, H/2-hf/2], [0, H/2+hf/2], [t, H/2+hb/2], [t, H/2-hb/2]]);
}

// cut-out and collar for a pogo connector in the floor (top=false) or ceiling (top=true)
module pogo_hole(z0) {
    translate([pogo_x - pogo_w/2 - clearance, pogo_y - pogo_d/2 - clearance, z0 - e])
        cube([pogo_w + 2*clearance, pogo_d + 2*clearance, wall + 2*e]);
}
module pogo_collar(z0, top) {
    k = 1.2; hk = 4;
    translate([pogo_x - pogo_w/2 - clearance - k, pogo_y - pogo_d/2 - clearance - k, top ? z0 - hk : z0])
        difference() {
            cube([pogo_w + 2*clearance + 2*k, pogo_d + 2*clearance + 2*k, hk + wall]);
            translate([k, k, -e]) cube([pogo_w + 2*clearance, pogo_d + 2*clearance, hk + wall + 2*e]);
        }
}

// shell shared by head and module: open at the back, with a channel for the rail
module housing(pogo_top = true) {
    cx0 = W/2 - ch_w/2;              // channel
    floor_y = D - ch_d;              // face the rail rests on
    difference() {
        union() {
            difference() {
                cube([W, D, H]);
                translate([wall, y_in, wall]) cube([W - 2*wall, D, H - 2*wall]);
            }
            // channel: two side walls and a floor plate
            translate([cx0 - wall, floor_y - wall, 0]) cube([ch_w + 2*wall, wall, H]);
            for (x = [cx0 - wall, cx0 + ch_w]) translate([x, floor_y - wall, 0]) cube([wall, ch_d + wall, H]);
            // sleeve for the peg pocket
            translate([W/2 - peg_w/2 - clearance - 1.2, floor_y - pocket_depth - 1.2, H/2 - peg_h/2 - clearance - 1.2])
                cube([peg_w + 2*clearance + 2.4, pocket_depth + 1.2, peg_h + 2*clearance + 2.4]);
            pogo_collar(0, false);
            if (pogo_top) pogo_collar(H - wall, true);
        }
        // the channel itself (open at the back, top and bottom)
        translate([cx0, floor_y, -e]) cube([ch_w, ch_d + e, H + 2*e]);
        // peg pocket
        translate([W/2 - peg_w/2 - clearance/2 + peg_grip, floor_y - pocket_depth, H/2 - peg_h/2 - clearance/2 + peg_grip])
            cube([peg_w + clearance - 2*peg_grip, pocket_depth + e, peg_h + clearance - 2*peg_grip]);
        pogo_hole(0);
        if (pogo_top) pogo_hole(H - wall);
    }
}

// ======================================================================
// module
// ======================================================================
module status_module() {
    difference() {
        union() {
            housing();
            // light chamber: tube from the window to the LED stop, then a pocket for the strip piece
            translate([win_x - cham_i/2 - chamber_wall, y_in - e, H/2 - cham_i/2 - chamber_wall])
                cube([cham_i + 2*chamber_wall, cham_l + e, cham_i + 2*chamber_wall]);
            translate([win_x - strip_w/2 - clearance - chamber_wall, y_in + cham_l - e, H/2 - strip_l/2 - clearance - chamber_wall])
                cube([strip_w + 2*clearance + 2*chamber_wall, 1.2 + 3 + e, strip_l + 2*clearance + 2*chamber_wall]);
        }
        translate([chan_x, -e, 0]) label_profile(W, clearance);
        translate([win_x, lab_t - e, H/2]) rotate([-90,0,0]) cylinder(d = win_d, h = front_t + 3*e + clearance);
        translate([win_x - cham_i/2, y_in - 2*e, H/2 - cham_i/2]) cube([cham_i, cham_l + 3*e, cham_i]);
        translate([win_x - led_o/2, y_in + cham_l - 2*e, H/2 - led_o/2]) cube([led_o, 1.2 + 4*e, led_o]);
        // pocket for the strip piece, inserted from the back
        translate([win_x - strip_w/2 - clearance, y_in + cham_l + 1.2, H/2 - strip_l/2 - clearance])
            cube([strip_w + 2*clearance, 3 + e, strip_l + 2*clearance]);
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
    bottom = H - wall - 0.3 - esp_l;     // lower edge of the board
    difference() {
        union() {
            housing(pogo_top = false);
            cube([W, y_in, H]);           // plain front, no label channel
            for (s = [-1, 1])
                translate([esp_x + s*(esp_w/2 + post/2 - 0.6) - post/2, esp_y - 1.5, wall - e])
                    cube([post, slot + 3, H - 2*wall + 2*e]);
            translate([esp_x - esp_w/2, esp_y - 1.5, wall - e]) cube([esp_w, slot + 3, bottom - wall + e]);
        }
        // slot in the posts: the board is pushed in from the top
        translate([esp_x - esp_w/2 - 0.2, esp_y, bottom]) cube([esp_w + 0.4, slot, H]);
        // opening in the ceiling; component side (with the USB socket) faces the back
        translate([esp_x - esp_w/2 - 0.2, esp_y, H - wall - 1]) cube([esp_w + 0.4, esp_t + 3.6, wall + 2]);
        // engraved text on the front, 0.6 mm deep
        translate([W/2, -e, H/2]) rotate([90,0,0]) translate([0,0,-0.6 - e]) linear_extrude(0.6 + 2*e)
            text(head_text, size = 5.5, font = "Liberation Sans:style=Bold", halign = "center", valign = "center", spacing = 1.25);
    }
}

// ======================================================================
// rail segment (1–5 slots), joined by a dovetail
// ======================================================================
module dovetail(z0, extra=0) {
    translate([0, -e, 0]) rotate([90,0,0]) mirror([0,0,1])
        linear_extrude(R_t + 2*e)
            polygon([[R_w/2 - dove_neck/2 - extra, z0 - e], [R_w/2 + dove_neck/2 + extra, z0 - e],
                     [R_w/2 + dove_head/2 + extra, z0 + dove_l + extra], [R_w/2 - dove_head/2 - extra, z0 + dove_l + extra]]);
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
else if (part == "rail") rotate([-90, 0, 0]) translate([0, -R_t, 0]) rail(slots, false);   // back down
else if (part == "rail_top") rotate([-90, 0, 0]) translate([0, -R_t, 0]) rail(slots, true);
else if (part == "foot") foot();
else if (part == "test_piece") rotate([90, 0, 0]) test_piece();
