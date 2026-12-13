// StatusWall – Label-Einschub (gleichzeitig Diffusor für die LED)
//
// Eigenes Label erzeugen:
//   1. Datei in OpenSCAD öffnen (kostenlos: https://openscad.org)
//   2. Rechts im "Customizer" den Text eintragen
//   3. F6 (Rendern), dann "Datei > Exportieren > STL"
// oder per Kommandozeile:
//   openscad -D 'text_label="Drucker"' -o Drucker.stl labels.scad
//
// Druck: Schrift liegt unten auf dem Druckbett (im Slicer nicht drehen).
//   Schicht 1–2 (0–0,4 mm) in Schwarz, dann Pause, auf Weiß wechseln, fertig drucken.
//   Schrift und LED-Kreis bleiben in den schwarzen Schichten frei und
//   werden von der weißen Schicht dahinter ausgefüllt.

/* [Label] */
// Text auf dem Label
text_label = "Internet";
// Schriftgröße (wird bei langen Texten automatisch verkleinert)
schrift = 8;
// Schriftart (Liberation Sans ist in OpenSCAD immer enthalten)
schriftart = "Liberation Sans:style=Bold";
// Tiefe der schwarzen Schicht = Höhe, bei der die Pause eingefügt wird
schwarz = 0.4;

/* [Passung] */
// Spiel im Label-Kanal (gleicher Wert wie in statuswall.scad)
spiel = 0.25;
// Zusätzliche Klemmung, falls Labels zu locker sitzen (z. B. 0.05)
klemmung = 0.0;

/* [Hidden] */
$fn = 48;
e = 0.01;
B = 100;
kanal_x = 5;
lab_d  = 1.2;
lab_h  = 20;
lab_hv = lab_h - 2*lab_d;
fen_d  = 11;
kreis_x = 10;          // Mitte des LED-Kreises vom linken Ende
ueberstand = 1;        // ragt rechts 1 mm heraus, damit man es greifen kann

L = B - kanal_x + ueberstand - spiel;

// Querschnitt: vorne (z=0) schmaler, hinten breiter -> hält im Schwalbenschwanz-Kanal
module rohling() {
    k = klemmung;
    rotate([90,0,90]) linear_extrude(L)
        polygon([[-lab_hv/2 - k, 0], [lab_hv/2 + k, 0], [lab_h/2 + k, lab_d], [-lab_h/2 - k, lab_d]]);
}

// Platz für den Text rechts vom LED-Kreis
max_b = L - 21 - 3;
// vorsichtige Breitenschätzung (fette Schrift); ist der Text zu lang, wird er auf max_b gestaucht
function breite(t, s) = len(t) * s * 0.75;
zu_lang = breite(text_label, schrift) > max_b;

module aussparung() {
    // LED-Kreis
    translate([kreis_x, 0, -e]) cylinder(d = fen_d, h = schwarz + e);
    // Text, von unten gelesen richtig herum -> gespiegelt, weil das Label mit der Schrift nach unten gedruckt wird
    translate([21, 0, -e]) mirror([0,1,0])
        linear_extrude(schwarz + e)
            if (zu_lang)
                resize([max_b, 0], auto = [true, true])
                    text(text_label, size = schrift, font = schriftart, halign = "left", valign = "center");
            else
                text(text_label, size = schrift, font = schriftart, halign = "left", valign = "center");
}

difference() {
    rohling();
    aussparung();
}
