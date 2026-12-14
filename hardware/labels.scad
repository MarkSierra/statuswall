// StatusWall – label insert (also acts as diffuser for the LED)
//
// Easiest way: the label generator in the web UI of your StatusWall or on the website
// (creates the file in the browser). This OpenSCAD file is the offline alternative:
//   openscad -D 'label_text="Printer"' -D 'variant="white"' -o Printer.stl labels.scad
//
// Print with the text facing down (do not rotate):
//   layers 0–0.4 mm in the first colour, pause, switch filament, finish.
//   variant "black": start black, then white  -> white text on black
//   variant "white": start white, then black  -> black text on white
//   variant "mono":  one colour, no pause; the LED circle is an open hole (no diffuser),
//                    the recessed text can be filled with a paint marker
//
// DE: Am einfachsten mit dem Label-Generator in der Weboberfläche. Diese Datei ist die
//     Offline-Alternative. Anleitung: docs/de/drucken.md

/* [Label] */
label_text = "Internet";
// black = black label with white text, white = white label with black text,
// mono = single colour without diffuser (LED shines through an open hole)
variant = "black"; // [black, white, mono]
// cap height of the text in mm (long texts are scaled down automatically)
text_size = 8;
// Liberation Sans is always included with OpenSCAD
font = "Liberation Sans:style=Bold";
// thickness of the first colour = height of the pause
first_layer = 0.4;

/* [Fit] */
// same value as in statuswall.scad
clearance = 0.25;
// extra grip if labels are too loose (e.g. 0.05)
grip = 0.0;

/* [Hidden] */
$fn = 48;
e = 0.01;
W = 100;
chan_x = 5;
lab_t  = 1.2;
lab_h  = 20;
lab_hf = lab_h - 2*lab_t;
win_d  = 11;
circle_x = 10;
overhang = 1;        // sticks out 1 mm on the right so you can pull it out
L = W - chan_x + overhang - clearance;

module blank() {
    rotate([90,0,90]) linear_extrude(L)
        polygon([[-lab_hf/2 - grip, 0], [lab_hf/2 + grip, 0], [lab_h/2 + grip, lab_t], [-lab_h/2 - grip, lab_t]]);
}

max_w = L - 21 - 3;
// conservative width estimate (bold font); too long texts are squeezed to max_w
function est_width(t, s) = len(t) * s * 0.75;
too_long = est_width(label_text, text_size) > max_w;

module text_shape() {
    // mirrored, because the label is printed face down
    mirror([0,1,0])
        if (too_long)
            resize([max_w, 0], auto = [true, true])
                text(label_text, size = text_size, font = font, halign = "left", valign = "center");
        else
            text(label_text, size = text_size, font = font, halign = "left", valign = "center");
}

difference() {
    blank();
    // text recessed into the first colour layer
    translate([21, 0, -e]) linear_extrude(first_layer + e) text_shape();
    if (variant == "black")
        // LED circle open in the first (black) layer
        translate([circle_x, 0, -e]) cylinder(d = win_d, h = first_layer + e);
    else if (variant == "white")
        // LED circle open from the back down to the thin white front layer
        translate([circle_x, 0, first_layer]) cylinder(d = win_d, h = lab_t);
    else
        // mono: LED circle open through the whole label
        translate([circle_x, 0, -e]) cylinder(d = win_d, h = lab_t + 2*e);
}
