# Drucken

Alle Dateien liegen in `hardware/stl/` (Bauteile) und `hardware/labels/` (fertige Labels). Sie sind schon richtig ausgerichtet – im Slicer **nicht drehen**.

## 1. Erst messen, dann das Testteil drucken

Die Pogo-Stecker gibt es in leicht unterschiedlichen Größen. Bevor du alles druckst:

1. Stirnfläche eines Pogo-Steckers messen (lange und kurze Seite).
2. Weichen die Werte von **12,0 × 4,6 mm** ab: `hardware/statuswall.scad` in [OpenSCAD](https://openscad.org) öffnen, im Customizer unter „Gekaufte Teile“ `pogo_b` und `pogo_t` anpassen und die STLs neu erzeugen (`hardware/render_all.sh` oder im Customizer Teil wählen → F6 → Exportieren).
3. **`stl/testteil.stl`** drucken (der linke Teil eines Moduls), dazu **`stl/schiene_oben_1.stl`** und ein Label.
4. Prüfen:
   - Lässt sich das Label von rechts einschieben und hält es? Zu stramm → `spiel` erhöhen; zu locker → in `labels.scad` `klemmung` auf 0.05 setzen.
   - Klickt das Testteil auf den Zapfen der Schiene und hält es? Zu stramm/locker → `klemmung` in `statuswall.scad` verringern/erhöhen.
   - Passt der Pogo-Stecker in seinen Ausschnitt?

## 2. Druckeinstellungen (Elegoo Centauri Carbon und ähnliche)

| | Gehäuse, Kopf, Schiene, Fuß | Labels |
|---|---|---|
| Material | PLA oder PETG, schwarz matt | PLA schwarz + weiß |
| Schichthöhe | 0,2 mm | **0,2 mm** (wichtig für die Pause) |
| Wände | 3 | 2 |
| Füllung | 20 % | 100 % |
| Stützstrukturen | **keine** | keine |
| Ausrichtung | wie in der Datei: Module und Kopf mit der Vorderseite nach unten, Schiene mit der Rückseite nach unten | Schrift nach unten |

Alle Teile passen auf ein 256 × 256 mm Druckbett. Mehrere Module lassen sich nebeneinander in einem Durchgang drucken.

## 3. Welche Teile?

| Datei | Anzahl |
|---|---|
| `kopf.stl` | 1 |
| `modul.stl` | 1 pro Modul |
| `schiene_oben_N.stl` | 1 – das oberste Schienenstück (ohne Zapfen oben), N = Anzahl Plätze |
| `schiene_N.stl` | weitere Schienenstücke darunter, N = 1–5 Plätze |
| `fuss.stl` | nur für den Schreibtisch |

**Plätze zählen:** Der Kopf belegt auch einen Platz. Kopf + 7 Module = 8 Plätze, z. B. `schiene_oben_5.stl` + `schiene_3.stl`.

Die Schienenstücke stecken per Schwalbenschwanz zusammen: Der Zapfen eines Stücks greift oben in die Aussparung des Stücks darüber.

## 4. Labels mit Farbwechsel

Das Label ist gleichzeitig der Diffusor für die LED. Es wird mit der Schrift nach unten gedruckt:

1. Label-STL laden (z. B. `labels/Internet.stl`). Eigene Namen: siehe unten.
2. Im Slicer **Pause bei 0,4 mm** einfügen, also vor Schicht 3:
   - **ElegooSlicer / OrcaSlicer:** In der Vorschau den Schieberegler rechts auf Schicht 3 ziehen (Anzeige 0,6 mm), Rechtsklick → **„Pause hinzufügen“**. Die Pause kommt dann vor dieser Schicht, also nach 0,4 mm. Nicht „Farbwechsel (M600)“ verwenden – das schneidet beim Centauri Carbon das Filament ab.
   - **PrusaSlicer / Bambu Studio:** ebenfalls Rechtsklick auf die Schicht → Pause.
3. Mit **schwarzem** Filament starten. Der Drucker druckt die ersten zwei Schichten (Schrift und LED-Kreis bleiben frei) und hält an.
4. Filament entladen, **weißes** laden, Druck fortsetzen.

Falls die Pause nicht greift: Der Centauri Carbon nutzt Klipper, dann als eigenen G-Code an dieser Schicht `PAUSE` eintragen.

Die Schrift sitzt dadurch 0,4 mm vertieft. Wer sie flacher möchte, setzt in `labels.scad` `schwarz = 0.2` und pausiert bei 0,2 mm (dann scheint das Weiß aber eventuell leicht durch das Schwarz).

Viele Labels in einem Druck: alle nebeneinander aufs Bett legen – die Pause gilt für alle gleichzeitig.

### Eigene Labels

- **Mit OpenSCAD (kostenlos):** `hardware/labels.scad` öffnen, rechts im Customizer den Text eintragen, F6, „Datei → Exportieren → STL“. Lange Texte werden automatisch schmaler gemacht.
- **Kommandozeile:** `openscad -D 'text_label="Drucker"' -o Drucker.stl hardware/labels.scad`
