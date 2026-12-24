# Drucken

*English: [printing.md](../en/printing.md)*

Die Bauteile liegen in `hardware/stl/` und sind schon richtig ausgerichtet – im Slicer **nicht drehen**. Labels erzeugst du mit dem **Label-Generator** (siehe unten).

## 1. Erst messen, dann das Testteil drucken

Die Pogo-Stecker gibt es in leicht unterschiedlichen Größen. Bevor du alles druckst:

1. Stirnfläche eines Pogo-Steckers messen (lange und kurze Seite).
2. Weichen die Werte von **12,0 × 4,6 mm** ab: `hardware/statuswall.scad` in [OpenSCAD](https://openscad.org) öffnen, im Customizer unter „Purchased parts“ `pogo_w` und `pogo_d` anpassen und die STLs neu erzeugen (`hardware/render_all.sh` oder im Customizer Teil wählen → F6 → Exportieren).
3. **`stl/test_piece.stl`** drucken (der linke Teil eines Moduls), dazu **`stl/rail_top_1.stl`** und ein Label.
4. Prüfen:
   - Lässt sich das Label von rechts einschieben und hält es? Eine kleine Klemmstelle am linken Ende hält es auf den letzten 2–3 mm fest. Klemmt es nur dort → `label_grip` in `statuswall.scad` verringern (0 = aus); klemmt es schon vorher → `label_depth_play` erhöhen (z. B. 0,45; mehr Platz hinter dem Label); zu locker → `label_grip` erhöhen.
   - Sitzt das Testteil auf der Schiene und hält der Zapfen? Zu stramm/locker → `peg_grip` verringern/erhöhen.
   - Passt der Pogo-Stecker in seinen Ausschnitt?

## 2. Druckeinstellungen (Elegoo Centauri Carbon und ähnliche)

| | Gehäuse, Kopf, Schiene, Fuß | Labels |
|---|---|---|
| Material | PLA oder PETG, matt | PLA in Schwarz und Weiß |
| Schichthöhe | 0,2 mm | **0,2 mm** (wichtig für die Pause) |
| Wände | 3 | 2 |
| Füllung | 20 % | 100 % |
| Stützstrukturen | **keine** | keine |
| Ausrichtung | wie in der Datei: Module und Kopf mit der Vorderseite nach unten, Schiene mit der Rückseite nach unten | Schrift nach unten |
| Düsentemperatur | PLA 200–205 °C, PETG 230–235 °C | wie links |
| Wände beim Verfahren meiden | **an** | an |
| Z-Hop | 0,2 mm, Typ „Schräg“ (Slope) | wie links |

Alle Teile passen auf ein 256 × 256 mm Druckbett. Mehrere Module lassen sich nebeneinander in einem Durchgang drucken.

Die Teile sind so gebaut, dass in dieser Ausrichtung nichts in der Luft beginnt. Wo eine Öffnung in einer überbrückten Wand liegt (LED-Fenster, LED-Anschlag), ist sie in zwei Brückenschichten aufgeteilt, damit jede Bahn an beiden Enden aufliegt. Das ist auf 0,2 mm Schichthöhe ausgelegt; wer anders druckt, stellt `layer_h` in `statuswall.scad` passend ein.

Die erste Schicht wird auf dem Bett etwas breiter („Elefantenfuß“). Damit die Module trotzdem bündig aufeinandersitzen, haben die vorderen Kanten eine kleine 45°-Fase (`front_chamfer`, 0,6 mm), und zwischen den Blöcken bleiben 0,2 mm Luft (`block_gap`). Klemmt das Label, hilft zusätzlich im Slicer *Qualität → Elefantenfuß-Kompensation* auf 0,15–0,2 mm.

### Fäden (Stringing)

Die Module haben viele kleine, getrennte Bereiche (Lichtkammer, Pogo-Rahmen, Zapfentasche), zwischen denen die Düse hin und her springt. Dabei entstehen leicht feine Fäden. Was hilft, vom Wirksamsten an:

1. **Wände beim Verfahren meiden** einschalten (OrcaSlicer/ElegooSlicer: *Qualität → Wände beim Verfahren meiden*). Die Düse fährt dann innerhalb des Teils statt quer über offene Stellen.
2. **Temperatur senken:** PLA 200–205 °C statt 210–220 °C. Am besten einen Temperaturturm drucken (*Kalibrierung → Temperatur*).
3. **Filament trocknen**, wenn es knistert oder schon länger offen liegt (PLA 4–6 h bei 50 °C, PETG bei 65 °C).
4. **Z-Hop klein halten** (0,2 mm, „Schräg“) – ein großer Z-Hop zieht eher Fäden.
5. **Rückzug** ist beim Centauri Carbon mit 0,8 mm bei 30–40 mm/s schon passend; feinabstimmen mit *Kalibrierung → Retraktionstest*. Nicht über ca. 2 mm gehen.

Ein paar feine Haare sind normal und lassen sich mit einem Heißluftfön kurz wegschmelzen. Wichtig: Label-Kanal, Pogo-Ausschnitte und Zapfentasche müssen frei sein.

### Schwarz oder Weiß?

Gehäuse und Labels gibt es in zwei Farbvarianten – passend zur Wand:

- **Schwarz:** schwarzes Gehäuse, Label schwarz mit weißer Schrift.
- **Weiß:** weißes Gehäuse, Label weiß mit schwarzer Schrift. Gut für weiße Wände.
- **Einfarbig – ohne Diffusor:** Label in einer Farbe, ohne Pause. Der LED-Kreis ist ein offenes Loch, die LED leuchtet direkt als heller Punkt statt als gleichmäßige Fläche. Die vertiefte Schrift lässt sich mit einem Lackstift ausmalen (siehe unten). Praktisch für Testdrucke oder wenn man nur eine Farbe hat.

Bei weißen Gehäusen scheint die LED etwas durch den Kunststoff. Dagegen hilft: in `statuswall.scad` `chamber_wall = 2.4` setzen und die Lichtkammer innen mit einem schwarzen Edding anmalen (oder mit einem Stück schwarzem Klebeband auskleiden).

## 3. Welche Teile?

| Datei | Anzahl |
|---|---|
| `head.stl` | 1 (Kopf mit ESP32) |
| `module.stl` | 1 pro Modul |
| `rail_top_N.stl` | 1 – das oberste Schienenstück (ohne Zapfen oben), N = Anzahl Plätze |
| `rail_N.stl` | weitere Schienenstücke darunter, N = 1–5 Plätze |
| `rail_end.stl` + `end_cap.stl` | je 1 – Abschluss ganz unten (deckt die Federstifte des untersten Moduls ab) |
| `foot.stl` | nur für den Schreibtisch |
| `test_piece.stl` | Passungstest, siehe oben |

**Plätze zählen:** Der Kopf belegt auch einen Platz. Kopf + 7 Module = 8 Plätze, z. B. `rail_top_5.stl` + `rail_3.stl`.

Die Schiene verschwindet komplett in einem Kanal auf der Rückseite von Kopf und Modulen – die StatusWall liegt flach an der Wand (22 mm tief). Die Schienenstücke stecken per Schwalbenschwanz zusammen: Der Zapfen oben am unteren Stück greift in die Aussparung unten am Stück darüber.

## 4. Labels

### Label-Generator (empfohlen)

Der Label-Generator läuft im Browser – in der Weboberfläche deiner StatusWall (oben „Labels“ bzw. im Modul „Label erstellen“) oder auf der Projektseite. Namen eintippen (einen pro Zeile), Farbe wählen, **STL herunterladen**. Bis zu 20 Labels passen in eine Datei und werden zusammen gedruckt.

Ohne Internet und ohne StatusWall geht es mit OpenSCAD: `hardware/labels.scad` öffnen, Text und Variante im Customizer eintragen, exportieren. Oder per Kommandozeile:

```bash
openscad -D 'label_text="Drucker"' -D 'variant="white"' -o Drucker.stl hardware/labels.scad
```

### Drucken mit Farbwechsel

Das Label ist gleichzeitig der Diffusor für die LED. Es wird mit der Schrift nach unten gedruckt:

1. Label-STL in den Slicer laden. Der Slicer zeigt es **einfarbig** an – das ist richtig so: Eine STL-Datei enthält keine Farben, die zweite Farbe entsteht erst durch den Filamentwechsel bei der Pause. Auch nach dem Einfügen der Pause bleibt die Vorschau einfarbig.
2. **Pause bei 0,4 mm** einfügen (vor Schicht 3):
   - **ElegooSlicer / OrcaSlicer:** In der Vorschau den Schieberegler rechts auf Schicht 3 ziehen (Anzeige 0,6 mm), Rechtsklick → **„Pause hinzufügen“**. Nicht „Farbwechsel (M600)“ verwenden – das schneidet beim Centauri Carbon das Filament ab.
   - **PrusaSlicer / Bambu Studio:** ebenfalls Rechtsklick auf die Schicht → Pause.
3. Mit der **ersten Farbe** starten: Variante Schwarz → schwarzes Filament, Variante Weiß → weißes Filament.
4. Bei der Pause auf die **zweite Farbe** wechseln (Weiß bzw. Schwarz):
   - Altes Filament entladen, neues laden und so lange extrudieren, bis die **neue Farbe sauber** aus der Düse kommt. Beim Centauri Carbon geht das über das Display (Filament laden/extrudieren); das Material landet im Abfallschacht. Von Schwarz auf Weiß braucht es deutlich mehr als umgekehrt, bis kein Grauschleier mehr kommt.
   - Den Faden an der Düse vor dem Fortsetzen mit einer Pinzette entfernen, sonst landet er auf dem Label.
   - Druck fortsetzen.

**Tipp:** Im Slicer einen **Skirt mit mehreren Schichten** einstellen (OrcaSlicer: „Skirt-Höhe“ z. B. 4 Schichten). Dann druckt der Drucker nach der Pause zuerst den Skirt und spült dabei die letzten Reste der alten Farbe heraus, bevor er an die Labels geht.

Falls die Pause nicht greift: Der Centauri Carbon nutzt Klipper, dann als eigenen G-Code an dieser Schicht `PAUSE` eintragen.

### Einfarbig – ohne Diffusor

Im Label-Generator „Einfarbig – ohne Diffusor“ wählen (bzw. `variant = "mono"` in `labels.scad`) und ganz normal in einer Farbe drucken, ohne Pause.

- **Schrift ausmalen:** mit einem Lackstift, z. B. weißer Posca oder Edding 750. Überstand abwischen, solange die Farbe feucht ist (Tuch mit etwas Spiritus/Isopropanol). Eine Schrifthöhe von 9–10 mm lässt sich leichter ausmalen als 8 mm.
- **Weicheres Licht:** ein Stück Butterbrotpapier oder weißes Klebeband hinter den LED-Kreis kleben. Ohne das sieht man die LED als hellen Punkt.

Die Schrift sitzt dadurch 0,4 mm vertieft. Bei der weißen Variante ist hinter dem LED-Kreis nur die dünne weiße Schicht – dort leuchtet die LED durch.
