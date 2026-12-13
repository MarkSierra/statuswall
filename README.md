# StatusWall

Eine kleine, modulare Statusanzeige für die Wand oder den Schreibtisch. Auf einen Blick sieht man, ob **WLAN, Internet, Home Assistant, Kameras, NAS & Co.** funktionieren – eine LED pro Dienst, mit gedrucktem Label daneben.

![StatusWall mit Kopf und vier Modulen](docs/bilder/aufbau.png)

- **Grün** – läuft
- **Gelb** – eingeschränkt (langsam, oder z. B. eine von vier Kameras weg)
- **Rot, blinkend** – ausgefallen
- **Grau** – Folgefehler: Das Modul hängt von einem ausgefallenen Modul ab. So leuchtet immer nur die **Ursache** rot.

Gedacht auch für Verwandte: Am Telefon reicht die Frage „Welche Lampe ist rot?“.

> **Stand:** Version 0.1, noch nicht als Ganzes nachgebaut. Firmware und Weboberfläche kompilieren und sind getestet (die Weboberfläche gegen eine simulierte StatusWall), die 3D-Teile sind konstruiert, aber noch nicht gedruckt. Maße der gekauften Teile bitte vor dem Druck nachmessen, siehe [Drucken](docs/drucken.md).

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
   ║ Wandschiene (oder Standfuß): trägt die Module, jedes einzeln aufgeklickt
```

- **Kopf:** ESP32-C3 Super Mini. Prüft selbst per Ping, Webseite, Port oder über Home Assistant – funktioniert also auch, wenn Home Assistant ausfällt.
- **Module:** zwei Druckteile (Gehäuse + Label-Einschub, der gleichzeitig Diffusor ist), darin ein Stück LED-Streifen (WS2812B) und zwei magnetische Pogo-Stecker.
- **Schiene:** gedruckt in Stücken mit 1–5 Plätzen, mit Montageklebeband oder Schrauben an der Wand. Module werden vorne aufgeklickt und lassen sich einzeln abziehen – auch aus der Mitte.
- **Standfuß:** dieselbe Schiene steckt alternativ in einem Fuß für den Schreibtisch.
- **Weboberfläche:** `http://statuswall.local` – Module anlegen, Prüfart wählen, Reihenfolge, Abhängigkeiten, Helligkeit, Nachtmodus, Firmware-Update.

## Nachbauen in vier Schritten

1. **[Einkaufen](docs/einkaufsliste.md)** – ESP32-C3, LED-Streifen, Pogo-Stecker, Kleinkram. Rund 25 € plus ca. 2–3 € pro Modul.
2. **[Drucken](docs/drucken.md)** – zuerst das Testteil, dann Kopf, Module, Schiene, Labels (mit Filamentwechsel per Pause).
3. **[Bauen](docs/bauanleitung.md)** – pro Modul 6 Drähte löten, einsetzen, zusammenklicken.
4. **[Einrichten](docs/einrichtung.md)** – Firmware im Browser installieren, WLAN wählen, Module anlegen.

## Ordner

| Ordner | Inhalt |
|---|---|
| `hardware/` | OpenSCAD-Quellen (`statuswall.scad`, `labels.scad`), fertige STL-Dateien in `stl/` und `labels/` |
| `firmware/` | Firmware für den ESP32-C3 (PlatformIO, Arduino), Weboberfläche in `web/` |
| `installer/` | Seite zum Installieren der Firmware aus dem Browser (wird per GitHub Pages veröffentlicht) |
| `docs/` | Anleitungen |

## Selbst bauen / weiterentwickeln

```bash
# Firmware bauen und flashen (PlatformIO)
cd firmware
pio run -t upload
```

```bash
# Alle STL-Dateien und Labels neu erzeugen (OpenSCAD)
hardware/render_all.sh
```

## Lizenz

MIT, siehe [LICENSE](LICENSE).
