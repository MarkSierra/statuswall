<h1>
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/images/logo/statuswall-logo-dark.svg">
    <img src="docs/images/logo/statuswall-logo.svg" alt="StatusWall" height="64">
  </picture>
</h1>

*English: [README.md](README.md)*

Eine kleine, modulare Statusanzeige für die Wand oder den Schreibtisch. Auf einen Blick sieht man, ob **WLAN, Internet, Home Assistant, Kameras, NAS & Co.** funktionieren – eine LED pro Dienst, mit gedrucktem Label daneben.

![StatusWall mit Kopf und vier Modulen](docs/images/assembly.png)

- **Grün** – läuft
- **Gelb** – eingeschränkt (langsam, oder z. B. eine von vier Kameras weg)
- **Rot, blinkend** – ausgefallen
- **Grau** – Folgefehler: Das Modul hängt von einem ausgefallenen Modul ab. So leuchtet immer nur die **Ursache** rot.

Gedacht auch für Verwandte: Am Telefon reicht die Frage „Welche Lampe ist rot?“.

> **Stand:** Version 0.1, noch nicht als Ganzes nachgebaut. Firmware und Weboberfläche kompilieren und sind getestet (die Weboberfläche gegen eine simulierte StatusWall), die 3D-Teile sind konstruiert, aber noch nicht gedruckt. Maße der gekauften Teile bitte vor dem Druck nachmessen, siehe [Drucken](docs/de/drucken.md).

## Ausprobieren

Auf der Projektseite (GitHub Pages, siehe [Einrichtung](docs/de/einrichtung.md)) gibt es:

- **Demo** – die echte Weboberfläche mit einer virtuellen StatusWall; Module anklicken und Störungen simulieren. Ganz ohne Hardware.
- **Label-Generator** – Namen eintippen, schwarz oder weiß wählen, 3D-Druckdatei herunterladen. Läuft im Browser.
- **Installer** – Firmware mit einem Klick aus Chrome oder Edge auf den ESP32-C3 spielen.

## So funktioniert es

```
 ┌───────────────┐
 │ KOPF  ESP32   │◄── USB-C (5 V)
 ├───────────────┤   ▲
 │ ● WLAN        │   │ Magnet-Pogo-Stecker zwischen den Modulen:
 ├───────────────┤   │ 5 V, Daten, GND laufen automatisch durch
 │ ● Internet    │   │
 ├───────────────┤   │
 │ ● Kameras     │   ▼
 └───────────────┘
   ║ Schiene in der Rückseite der Module: trägt jedes Modul einzeln
```

- **Kopf:** ESP32-C3 Super Mini. Prüft selbst per Ping, Webseite, Port oder über Home Assistant – funktioniert also auch, wenn Home Assistant ausfällt.
- **Module:** zwei Druckteile (Gehäuse + Label-Einschub, der gleichzeitig Diffusor ist), darin ein Stück LED-Streifen (WS2812B) und zwei magnetische Pogo-Stecker.
- **Schiene:** gedruckt in Stücken mit 1–5 Plätzen, mit Montageklebeband oder Schrauben an der Wand. Sie liegt in einem Kanal auf der Rückseite der Module – alles sitzt flach an der Wand (22 mm). Module werden vorne aufgeklickt und lassen sich einzeln abziehen – auch aus der Mitte.
- **Standfuß:** dieselbe Schiene steckt alternativ in einem Fuß für den Schreibtisch.
- **Farben:** schwarzes Gehäuse mit schwarz/weißen Labels oder weißes Gehäuse mit weiß/schwarzen Labels für weiße Wände.
- **Weboberfläche** (Deutsch/Englisch): `http://statuswall.local` – Module anlegen, Prüfart wählen, Reihenfolge, Abhängigkeiten, Helligkeit, Nachtmodus, Labels, Firmware-Update.

## Nachbauen in vier Schritten

1. **[Einkaufen](docs/de/einkaufsliste.md)** – ESP32-C3, LED-Streifen, Pogo-Stecker, Kleinkram. Rund 25 € plus ca. 2–3 € pro Modul.
2. **[Drucken](docs/de/drucken.md)** – zuerst das Testteil, dann Kopf, Module, Schiene, Labels (mit Farbwechsel per Pause).
3. **[Bauen](docs/de/bauanleitung.md)** – pro Modul 6 Drähte löten, einsetzen, zusammenklicken.
4. **[Einrichten](docs/de/einrichtung.md)** – Firmware im Browser installieren, WLAN wählen, Module anlegen.

## Ordner

| Ordner | Inhalt |
|---|---|
| `hardware/` | OpenSCAD-Quellen (`statuswall.scad`, `labels.scad`), fertige STL-Dateien in `stl/` |
| `firmware/` | Firmware für den ESP32-C3 (PlatformIO, Arduino), Weboberfläche und Label-Generator in `web/` |
| `website/` | Projektseite mit Installer und Demo (wird per GitHub Pages veröffentlicht) |
| `docs/` | Anleitungen auf Deutsch (`de/`) und Englisch (`en/`) |

## Selbst bauen / weiterentwickeln

```bash
# Firmware bauen und flashen (PlatformIO)
cd firmware
pio run -t upload
```

```bash
# Alle STL-Dateien neu erzeugen (OpenSCAD)
hardware/render_all.sh
```

```bash
# Projektseite mit Demo und Label-Generator nach _site/ bauen
python firmware/tools/build_site.py
```

## Lizenz

MIT, siehe [LICENSE](LICENSE). Fremde Dateien des Label-Generators (opentype.js, earcut, Schrift Inter) stehen mit ihren Lizenzen in `firmware/web/vendor/LICENSES.txt`.
