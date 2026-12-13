// StatusWall – alle Druckteile außer den Labels (siehe labels.scad)
//
// Teil auswählen: in OpenSCAD oben unter "Customizer" oder per Kommandozeile:
//   openscad -D 'part="modul"' -o modul.stl statuswall.scad
//
// Alle Maße in Millimetern. Die Werte unter "Gekaufte Teile" bitte mit den
// eigenen Teilen nachmessen – vor allem die Magnet-Pogo-Stecker gibt es in
// leicht unterschiedlichen Größen.

/* [Teil] */
// Welches Teil soll erzeugt werden?
part = "modul"; // [modul, kopf, schiene, schiene_oben, fuss, testteil]
// Anzahl Plätze bei der Schiene (1–5)
plaetze = 5; // [1:1:5]

/* [Gekaufte Teile – nachmessen!] */
// Pogo-Stecker: Breite der Stirnfläche (lange Seite)
pogo_b = 12.0;
// Pogo-Stecker: Tiefe der Stirnfläche (kurze Seite)
pogo_t = 4.6;
// Pogo-Stecker: wie weit die Stirnfläche über das Gehäuse hinausstehen darf (0 = bündig)
pogo_ueberstand = 0.0;
// ESP32-C3 Super Mini: Breite der Platine
esp_b = 18.0;
// ESP32-C3 Super Mini: Länge der Platine (ohne USB-Buchse)
esp_l = 22.6;
// ESP32-C3 Super Mini: Dicke der Platine
esp_d = 1.0;
// LED-Streifen: Breite
streifen_b = 10.0;
// LED-Streifen: Länge eines Stücks mit einer LED (60 LEDs/m = 16,7 mm)
streifen_l = 16.7;

/* [Passung] */
// Spiel für Schiebe- und Steckverbindungen (bei zu strammen Teilen erhöhen)
spiel = 0.25;
// Klemmung des Steckzapfens (größer = fester)
klemmung = 0.15;

/* [Hidden] */
$fn = 48;
e = 0.01;

// ---------- Grundmaße ----------
B  = 100;      // Breite eines Moduls
H  = 30;       // Höhe eines Moduls = Rastermaß der Schiene
T  = 22;       // Tiefe eines Moduls (ohne Schiene)
w  = 1.6;      // Wandstärke

// Label-Kanal (Schwalbenschwanz, Label wird von rechts eingeschoben)
lab_d   = 1.2;             // Dicke des Labels
lab_h   = 20;              // Höhe des Labels (hinten)
lab_hv  = lab_h - 2*lab_d; // Höhe des Labels vorne (45°-Fasen)
kanal_x = 5;               // linker Anschlag
front_w = 1.2;             // Frontwand hinter dem Label
y_in    = lab_d + spiel + front_w; // ab hier beginnt der Innenraum

// LED-Fenster und Lichtkammer
fen_x  = kanal_x + 10;     // Mitte des LED-Fensters (passt zum Kreis auf dem Label)
fen_d  = 11;               // Fensterdurchmesser
kam_i  = 11.5;             // Lichtkammer innen
kam_l  = 6;                // Länge der Lichtkammer bis zum Anschlag
led_l  = 7;                // Öffnung im Anschlag für die LED (5x5 mm)

// Pogo-Stecker-Position (gleich bei Kopf und Modulen, damit alles fluchtet)
pogo_x = 34;
pogo_y = 11;

// Rückensteg mit Tasche für den Steckzapfen der Schiene
steg_b = 20;
steg_x = B/2 - steg_b/2;
zap_b  = 12;               // Steckzapfen Breite
zap_h  = 6;                // Steckzapfen Höhe
zap_l  = 5.5;              // Steckzapfen Länge
tasche_tiefe = 7;

// Schiene
S_b = steg_b;              // Breite
S_t = 7;                   // Dicke
kabel_b = 4.6;             // Kabelkanal hinten (für USB-Kabel)
kabel_t = 4.2;
kabel_x = 1.2;
schwalbe_hals = 6;
schwalbe_kopf = 10;
schwalbe_l = 7;

// ======================================================================
// Hilfsformen
// ======================================================================

// Trapez-Prisma für den Label-Kanal: entlang X, Querschnitt in Y/Z
module label_profil(laenge, zusatz=0) {
    hv = lab_hv + 2*zusatz;
    hh = lab_h  + 2*zusatz;
    d  = lab_d + zusatz;
    rotate([90,0,90])
        linear_extrude(laenge)
            polygon([[0, H/2-hv/2], [0, H/2+hv/2], [d, H/2+hh/2], [d, H/2-hh/2]]);
}

// Durchbruch + Kragen für einen Pogo-Stecker in Boden oder Decke
module pogo_loch(z0, nach_oben) {
    translate([pogo_x - pogo_b/2 - spiel, pogo_y - pogo_t/2 - spiel, z0 - e])
        cube([pogo_b + 2*spiel, pogo_t + 2*spiel, w + 2*e + (nach_oben ? 0 : 0)]);
}
module pogo_kragen(z0, nach_oben) {
    k = 1.2; hk = 4;
    translate([pogo_x - pogo_b/2 - spiel - k, pogo_y - pogo_t/2 - spiel - k,
               nach_oben ? z0 - hk : z0])
        difference() {
            cube([pogo_b + 2*spiel + 2*k, pogo_t + 2*spiel + 2*k, hk + w]);
            translate([k, k, -e]) cube([pogo_b + 2*spiel, pogo_t + 2*spiel, hk + w + 2*e]);
        }
}

// Grundkörper, der bei Kopf und Modul gleich ist
module gehaeuse_grund(pogo_oben = true) {
    difference() {
        union() {
            difference() {
                cube([B, T, H]);
                // Innenraum, hinten offen
                translate([w, y_in, w]) cube([B - 2*w, T, H - 2*w]);
            }
            // Rückensteg
            translate([steg_x, T - 2, 0]) cube([steg_b, 2, H]);
            // Hülse für die Steckzapfen-Tasche
            translate([B/2 - zap_b/2 - spiel - 1.2, T - tasche_tiefe, H/2 - zap_h/2 - spiel - 1.2])
                cube([zap_b + 2*spiel + 2.4, tasche_tiefe, zap_h + 2*spiel + 2.4]);
            // Kragen der Pogo-Stecker
            pogo_kragen(0, false);
            if (pogo_oben) pogo_kragen(H - w, true);
        }
        // Tasche für den Steckzapfen
        translate([B/2 - zap_b/2 - spiel/2 + klemmung, T - tasche_tiefe - e, H/2 - zap_h/2 - spiel/2 + klemmung])
            cube([zap_b + spiel - 2*klemmung, tasche_tiefe + 2*e, zap_h + spiel - 2*klemmung]);
        // Pogo-Durchbrüche unten und oben
        pogo_loch(0, false);
        if (pogo_oben) pogo_loch(H - w, true);
    }
}

// ======================================================================
// Modul
// ======================================================================
module modul() {
    difference() {
        union() {
            gehaeuse_grund();
            // Lichtkammer: Rohr vom Fenster nach hinten, dann Anschlag, dann Tasche für das Streifenstück
            translate([fen_x - kam_i/2 - w, y_in - e, H/2 - kam_i/2 - w])
                cube([kam_i + 2*w, kam_l + e, kam_i + 2*w]);
            translate([fen_x - streifen_b/2 - spiel - w, y_in + kam_l - e, H/2 - streifen_l/2 - spiel - w])
                cube([streifen_b + 2*spiel + 2*w, 1.2 + 3 + e, streifen_l + 2*spiel + 2*w]);
        }
        // Label-Kanal
        translate([kanal_x, -e, 0]) label_profil(B, spiel);
        // LED-Fenster durch die Frontwand
        translate([fen_x, lab_d - e, H/2]) rotate([-90,0,0]) cylinder(d = fen_d, h = front_w + 3*e + spiel);
        // Innenraum der Lichtkammer
        translate([fen_x - kam_i/2, y_in - 2*e, H/2 - kam_i/2]) cube([kam_i, kam_l + 3*e, kam_i]);
        // Öffnung im Anschlag für die LED
        translate([fen_x - led_l/2, y_in + kam_l - 2*e, H/2 - led_l/2]) cube([led_l, 1.2 + 4*e, led_l]);
        // Tasche für das Streifenstück (wird von hinten eingesetzt)
        translate([fen_x - streifen_b/2 - spiel, y_in + kam_l + 1.2, H/2 - streifen_l/2 - spiel])
            cube([streifen_b + 2*spiel, 3 + e, streifen_l + 2*spiel]);
    }
}

// ======================================================================
// Kopf (ESP32-C3 Super Mini, USB-C oben)
// ======================================================================
esp_x = 70;        // Mitte der Platine
esp_y = 9;         // Vorderkante der Platine
module kopf() {
    nut = esp_d + 0.4;
    pfosten = 3;
    unten = H - w - 0.3 - esp_l;     // Unterkante der Platine
    difference() {
        union() {
            gehaeuse_grund(pogo_oben = false);
            // Front ohne Label-Kanal: volle Front
            cube([B, y_in, H]);
            // zwei Pfosten mit Nut, in die die Platine von hinten-oben eingeschoben wird
            for (s = [-1, 1])
                translate([esp_x + s*(esp_b/2 + pfosten/2 - 0.6) - pfosten/2, esp_y - 1.5, w - e])
                    cube([pfosten, nut + 3, H - 2*w + 2*e]);
            // Auflage unter der Platine
            translate([esp_x - esp_b/2, esp_y - 1.5, w - e]) cube([esp_b, nut + 3, unten - w + e]);
        }
        // Nut in den Pfosten (Platine wird von oben eingeschoben)
        translate([esp_x - esp_b/2 - 0.2, esp_y, unten]) cube([esp_b + 0.4, nut, H]);
        // Öffnung in der Decke: Platine von oben einsetzen, USB-C-Buchse schaut oben heraus.
        // Bauteilseite (mit USB-Buchse) zeigt nach hinten.
        translate([esp_x - esp_b/2 - 0.2, esp_y, H - w - 1]) cube([esp_b + 0.4, esp_d + 3.6, w + 2]);
        // Schriftzug vorne, 0,6 mm tief
        translate([B/2, -e, H/2]) rotate([90,0,0])
            translate([0,0,-0.6 - e]) linear_extrude(0.6 + 2*e)
                text("STATUSWALL", size = 5.5, font = "Liberation Sans:style=Bold",
                     halign = "center", valign = "center", spacing = 1.25);
    }
}

// ======================================================================
// Schiene (Plätze 1–5), steckbar per Schwalbenschwanz
// ======================================================================
module schwalbe(z0, zusatz=0) {
    // Zapfen in der X/Z-Ebene, durch die ganze Dicke
    translate([0, -e, 0]) rotate([90,0,0]) mirror([0,0,1])
        linear_extrude(S_t + 2*e)
            polygon([[S_b/2 - schwalbe_hals/2 - zusatz, z0 - e],
                     [S_b/2 + schwalbe_hals/2 + zusatz, z0 - e],
                     [S_b/2 + schwalbe_kopf/2 + zusatz, z0 + schwalbe_l + zusatz],
                     [S_b/2 - schwalbe_kopf/2 - zusatz, z0 + schwalbe_l + zusatz]]);
}

module steckzapfen() {
    // Zapfen ragt nach vorne (-Y) aus der Schiene, leicht keilförmig für Klemmung
    hull() {
        translate([S_b/2 - zap_b/2, -e, -zap_h/2]) cube([zap_b, e, zap_h]);
        translate([S_b/2 - zap_b/2 + 0.3, -zap_l, -zap_h/2 + 0.3]) cube([zap_b - 0.6, e, zap_h - 0.6]);
    }
}

module schiene(n = 5, oben = false) {
    L = n * H;
    difference() {
        union() {
            cube([S_b, S_t, L]);
            for (i = [0 : n - 1]) translate([0, 0, i*H + H/2]) steckzapfen();
            if (!oben) schwalbe(L);
        }
        // Aufnahme für den Schwalbenschwanz des nächsten Stücks oben drüber (unten am Teil)
        schwalbe(0, spiel);
        // Kabelkanal hinten
        translate([kabel_x, S_t - kabel_t, -e]) cube([kabel_b, kabel_t + e, L + 2*e]);
        // Schraublöcher mit Senkung vorne (zwischen den Plätzen)
        for (i = [1 : max(1, n - 1)])
            let(z = (n == 1) ? H/2 + 9 : i*H)
            translate([S_b - 6, 0, z]) {
                rotate([-90,0,0]) translate([0,0,-e]) cylinder(d = 3.6, h = S_t + 2*e);
                rotate([-90,0,0]) translate([0,0,-e]) cylinder(d1 = 7.2, d2 = 3.6, h = 1.8);
            }
    }
}

// ======================================================================
// Standfuß für den Schreibtisch
// ======================================================================
fuss_b = 120;
fuss_t = 95;
fuss_h = 10;
neigung = 10;
module fuss() {
    stummel = H;            // Fußstück unter dem ersten Modul
    sy = 38;                // Abstand Vorderkante -> Vorderseite Schiene
    difference() {
        union() {
            // Grundplatte mit runden Ecken
            hull() for (x = [6, fuss_b - 6], y = [6, fuss_t - 6])
                translate([x, y, 0]) cylinder(r = 6, h = fuss_h);
            // geneigtes Schienenstück mit Schwalbenschwanz oben
            translate([fuss_b/2 - S_b/2, sy, fuss_h - 2])
                rotate([-neigung, 0, 0]) {
                    cube([S_b, S_t, stummel + 2]);
                    schwalbe(stummel + 2);
                    // Stützkeil hinten
                    translate([0, S_t - e, 0]) hull() {
                        cube([S_b, e, stummel]);
                        cube([S_b, 14, e]);
                    }
                }
        }
        // Gewichtsfach von unten (z. B. Muttern, Münzen)
        translate([12, 8, -e]) cube([fuss_b - 24, 26, fuss_h - 2]);
        // Kabelkanal: hinten an der Schiene herunter und nach hinten raus
        translate([fuss_b/2 - S_b/2 + kabel_x, sy, fuss_h - 2])
            rotate([-neigung, 0, 0]) translate([0, S_t - kabel_t, -10]) cube([kabel_b, kabel_t + 20, stummel + 20]);
        translate([fuss_b/2 - S_b/2 + kabel_x, sy, fuss_h - kabel_t - 1]) cube([kabel_b, fuss_t, kabel_t + 2]);
        // Unterseite plan schneiden
        translate([-50, -50, -50]) cube([fuss_b + 100, fuss_t + 100, 50]);
    }
}

// ======================================================================
// Testteil: prüft Label-Kanal, Steckzapfen und Pogo-Ausschnitt mit wenig Filament
// ======================================================================
// Linker Teil eines Moduls (Label-Kanal, LED-Fenster, Pogo-Ausschnitte, Zapfen-Tasche).
// Zusammen mit einem Schienenstück mit 1 Platz und einem Label lässt sich die Passung prüfen.
module testteil() {
    intersection() {
        modul();
        translate([-1, -1, -1]) cube([62, T + 2, H + 2]);
    }
}

// ======================================================================
// Ausgabe in Druckausrichtung
// ======================================================================
if (part == "modul") {
    // Front nach unten: glatte Vorderseite, Label-Kanal ohne Stützen
    rotate([90, 0, 0]) modul();
} else if (part == "kopf") {
    rotate([90, 0, 0]) kopf();
} else if (part == "schiene") {
    // Rückseite nach unten, Zapfen zeigen nach oben
    rotate([-90, 0, 0]) translate([0, -S_t, 0]) schiene(plaetze, false);
} else if (part == "schiene_oben") {
    rotate([-90, 0, 0]) translate([0, -S_t, 0]) schiene(plaetze, true);
} else if (part == "fuss") {
    fuss();
} else if (part == "testteil") {
    rotate([90, 0, 0]) testteil();
}
