# Bauanleitung

*English: [assembly.md](../en/assembly.md)*

Pro Modul: 1 Gehäuse, 1 Label, 1 Stück LED-Streifen, 1 Paar Pogo-Stecker (Buchse + Stecker), 6 kurze Drähte = 12 Lötstellen. Zeitaufwand nach etwas Übung: ca. 10–15 Minuten pro Modul.

## Begriffe

- **Buchse** = Pogo-Teil mit flachen Kontaktflächen. Sitzt **oben** im Modul (Eingang).
- **Stecker** = Pogo-Teil mit Federstiften. Sitzt **unten** im Modul (Ausgang) und unten im Kopf.
- **5V / Daten / GND** = die drei Leitungen, die durch alle Module laufen.

Die feste Regel für alle Module und den Kopf:

> **Von vorne gesehen: links 5V, Mitte Daten, rechts GND** – oben wie unten.

![Schaltplan eines Moduls](../images/build/module-wiring.svg)

1. **Buchse** oben im Modul (Punkt links)
2. **Stecker** unten im Modul (Punkt links)
3. **LED-Stück**, der Pfeil auf dem Streifen zeigt nach unten (Daten fließen von oben nach unten)

Rot = 5V, Gelb = Daten, Schwarz = GND. Jeder graue Punkt ist eine Lötstelle.

![Kette: Kopf und Module](../images/build/chain.svg)

Die Daten laufen vom ESP32 im Kopf durch alle Module nach unten, 5V und GND laufen mit.

Die Reihenfolge der Lötflächen auf dem Streifen kann je nach Hersteller anders sein (z. B. GND links) – immer nach der Beschriftung auf dem Streifen gehen, nicht nach der Lage.

Etwas genauer: Oben gehen drei Drähte von der Buchse zu den Lötpunkten **5V, DIN, GND** am Anfang des LED-Stücks. Unten gehen drei Drähte von **5V, DO (bzw. DOUT), GND** am Ende des LED-Stücks zum Stecker.

## 0. Kurz: Löten für Einsteiger

- Lötkolben auf ca. 330 °C (bleihaltiges Lot) bzw. 350–370 °C (bleifrei).
- **Erst verzinnen:** Drahtende abisolieren (3 mm), Lötkolben dranhalten, etwas Lot zuführen, bis der Draht silbern glänzt. Genauso die Lötfläche am LED-Streifen und den Anschluss am Stecker mit etwas Lot versehen.
- **Dann verbinden:** Verzinnten Draht auf die verzinnte Fläche legen, kurz (1–2 Sekunden) mit dem Lötkolben drücken, bis beides verläuft, wegnehmen, nicht wackeln, bis es erstarrt ist.
- Zu lange heizen schadet der LED. Lieber kurz absetzen und neu ansetzen.
- Gute Lötstelle: glänzend, leicht kegelförmig. Kugel oder matt-krümelig = noch mal erhitzen.

Zum Üben eignen sich die ersten Zentimeter des Streifens und ein Stück Draht.

## 1. LED-Stücke abschneiden

![LED-Streifen schneiden](../images/build/strip-cut.svg)

1. Hier schneiden: genau mittig durch die Kupferflächen
2. Ein Stück = eine LED = ein Modul
3. Pfeil auf dem Streifen: Datenrichtung von DIN nach DO

Der Streifen hat zwischen den LEDs Kupferflächen mit Schnittmarke. Mit einer Schere **genau mittig durch die Kupferflächen** schneiden. Jedes Stück hat dann eine LED und an jedem Ende drei Lötflächen (5V, DIN/DO, GND). Der kleine **Pfeil** auf dem Streifen zeigt die Datenrichtung: von DIN nach DO.

Die Klebefolie auf der Rückseite kann dranbleiben.

## 2. Pogo-Stecker vorbereiten – Polarität prüfen

Die Paare halten nur in einer Richtung magnetisch zusammen. Damit später jedes Modul an jedes andere passt:

![Pogo-Stecker markieren](../images/build/pogo-marking.svg)


1. Ein Paar zusammenstecken (es schnappt in der richtigen Lage zu).
2. Mit Edding auf beiden Teilen dieselbe Seite markieren, z. B. einen Punkt auf der **linken** Seite (= 5V).
3. Alle Paare gleich markieren. Beim Einbau zeigt der Punkt immer **nach links**, wenn man von vorne auf das Modul schaut (Bild, Nr. 2: oben die Buchse, unten der Stecker, das Auge = Blick von vorne).

## 3. Modul verdrahten

1. Sechs Drähte von ca. 4–5 cm abschneiden, an beiden Enden abisolieren und verzinnen. Farben z. B.: rot = 5V, gelb = Daten, schwarz = GND.
2. An das LED-Stück löten: oben (Eingang, DIN-Seite) drei Drähte, unten (Ausgang, DO-Seite) drei Drähte. Die Lötflächen liegen auf der LED-Seite. Die Drähte **flach aufliegend und vom Stück weg** (in Längsrichtung nach außen) anlöten, nicht senkrecht nach oben – sie laufen später durch die Schlitze der Tasche.
3. Die oberen drei Drähte an die **Buchse** löten, die unteren drei an den **Stecker** – Reihenfolge laut Schema oben (links 5V, Mitte Daten, rechts GND, Punkt links).

## 4. Ins Gehäuse einsetzen

![Modul von hinten: was wohin kommt](../images/build/assembly-module-back.png)

1. Buchse von oben in den oberen Ausschnitt
2. Stecker von unten in den unteren Ausschnitt
3. LED-Stück von hinten in die Tasche hinter dem LED-Fenster

1. **Buchse** von innen in den Ausschnitt oben stecken, **Stecker** unten. Die Stirnflächen sollen bündig mit der Gehäuse-Ober- bzw. -Unterseite sein.
2. **Probe:** Zwei Module (oder Modul und Kopf) übereinanderhalten – sie müssen sich anziehen, nicht abstoßen. Erst dann die Stecker mit einem Tropfen Sekunden- oder Heißkleber im Kragen fixieren.
3. LED-Stück **von hinten** in die kleine Tasche hinter dem LED-Fenster schieben, die LED zeigt nach vorne in die Öffnung. Die Lötstellen liegen dabei in den Vertiefungen an beiden Enden der Tasche, die Drähte laufen durch die Schlitze oben und unten zu Buchse und Stecker. Mit einem Streifen Klebeband oder einem Klecks Heißkleber sichern.
4. Drähte so legen, dass sie nicht in den Kanal für die Schiene (Mitte der Rückseite) ragen und nicht hinten herausstehen – die Rückseite liegt flach an der Wand.

## 5. Kopf verdrahten

![Kopf von hinten](../images/head_back.png)

Der ESP32-C3 Super Mini wird über drei Drähte mit dem **Stecker** unten im Kopf verbunden:

![Kopf verdrahten](../images/build/head-wiring.svg)

Der ESP ist von der Bauteilseite gezeigt, USB-C oben. Die Beschriftung der Pins steht auf der Platine – im Zweifel danach gehen. (1) ist der Stecker unten im Kopf, Punkt links.

| ESP32-C3 Pin | Stecker |
|---|---|
| **5V** | links (Punkt) |
| **4** (GPIO 4) | Mitte (Daten) |
| **G** (GND) | rechts |

1. Drähte (ca. 6 cm) an die drei Pins des ESP löten. Auf der glatten Seite dürfen die Lötstellen höchstens 1 mm überstehen, sonst passt die Platine nicht durch die Öffnung.
2. Stecker unten in den Kopf einsetzen, wie bei den Modulen – Punkt links von vorne gesehen.
3. Den ESP **von oben** durch die Öffnung in die beiden Führungen schieben, **Bauteilseite mit USB-Buchse nach hinten**. Die USB-C-Buchse schaut oben aus dem Kopf.
4. Probe mit einem Modul (anziehen, nicht abstoßen), dann Stecker festkleben, ESP mit einem Klecks Heißkleber sichern.

Wer einen anderen Pin für die Daten nutzt, stellt ihn später in der Weboberfläche unter *Passwort & Erweitert → LED-Datenpin* ein.

## 6. Testen

1. Firmware installieren – siehe [Einrichtung](einrichtung.md).
2. Kopf per USB-C anschließen, ein Modul unten anhalten. Beim Start laufen die LEDs nacheinander kurz weiß, danach „atmen“ sie weiß, bis das WLAN eingerichtet ist.
3. Weitere Module unten anhalten.

Leuchtet ab einem Modul nichts mehr: Lötstellen von dessen **Daten**-Draht und vom Modul darüber prüfen, und ob der Pfeil auf dem LED-Stück nach unten zeigt.

## 7. Label einschieben

![Label einschieben](../images/build/assembly-module-front.png)

4. Label von rechts in den Kanal schieben
5. LED-Fenster – der Kreis auf dem Label sitzt genau davor

Label (siehe [Drucken](drucken.md#4-labels)) **von rechts** in den Kanal vorne schieben, Schrift zeigt nach vorne, LED-Kreis links. Es steht rechts 1 mm über, daran zieht man es zum Wechseln wieder heraus – das Modul kann dabei an der Wand bleiben.

## 8. Montieren

### An der Wand

![Montage an der Wand, Seitenansicht](../images/build/assembly-mount.png)

Seitenansicht, die Wand ist rechts:
1. Schiene an der Wand (liegt später unsichtbar im Kanal der Module)
2. Zapfen der Schiene, einer pro Platz
3. Modul von vorne auf den Zapfen drücken, bis es klickt
4. Weiteres Schienenstück von unten ansetzen

![Rückseite: die Schiene liegt im Kanal der Module](../images/back_side.png)

1. Schienenstücke zusammenstecken: Der Zapfen oben am unteren Stück greift in die Aussparung unten am Stück darüber. Das Stück ohne Zapfen oben (`rail_top_…`) kommt ganz nach oben.
2. Mit Wasserwaage an die Wand kleben (Montageklebeband auf die Rückseite) oder schrauben. Der Kabelkanal liegt hinten an der Wand – das USB-Kabel kann darin nach unten laufen.
3. **Kopf** auf den obersten Platz drücken – die Schiene verschwindet im Kanal auf seiner Rückseite, der Zapfen klickt in die Tasche.
4. **Module** darunter aufdrücken. Die Magnet-Stecker verbinden sich dabei von selbst. Am Ende liegt alles flach an der Wand (22 mm).
5. **Abschluss:** Das kurze Schienenstück `rail_end` unten an die Schiene stecken, mit einer Senkkopfschraube (3 mm, Kopf bis 6 mm) oder Montageklebeband an der Wand befestigen und die **Abschlusskappe** darauf drücken. In die Kappe kommt oben die übrige **Buchse** vom Pogo-Paar des Kopfs (der Kopf braucht nur den Stecker) – ohne Drähte, Punkt links, mit einem Tropfen Kleber fixieren. Sie hält magnetisch am untersten Modul und deckt dessen Federstifte ab, auf denen 5V liegen.

### Auf dem Schreibtisch

![Standfuß, Seitenansicht](../images/build/assembly-foot.png)

1. Schiene mit Kopf und Modulen auf den Zapfen des Fußes stecken
2. Fach für Gewichte unter dem Fuß (vorne)
3. Kabelkanal: das USB-Kabel kommt hinten heraus

1. Einige Muttern oder Münzen in das Fach unten im Fuß legen (gegen Kippen), ggf. mit Klebeband sichern.
2. `rail_end` mit der Abschlusskappe auf den Zapfen des Fußes stecken, darauf das unterste Schienenstück. Die Steckverbindungen jeweils mit einem Tropfen Kleber sichern, damit sie beim Abziehen eines Moduls nicht nach vorne herausrutschen.
3. Kopf und Module wie oben aufklicken. Das USB-Kabel im Kabelkanal hinten nach unten führen, es kommt hinten aus dem Fuß.

Auf dem Tisch empfehlen wir bis ca. 8 Module; darüber lieber an die Wand.

## 9. Später erweitern

1. Neues Modul bauen (Schritte 3–4), Label mit dem Label-Generator erzeugen und drucken.
2. Falls kein Platz frei ist: passendes Schienenstück unten ansetzen.
3. Modul unten aufklicken.
4. In der Weboberfläche **„+ Modul hinzufügen“** – es ist dann das unterste. Prüfart wählen, speichern.

Ein Modul aus der Mitte tauschen: nach vorne abziehen, anderes aufklicken. Die Module darunter sind solange dunkel, weil die Kette unterbrochen ist.
