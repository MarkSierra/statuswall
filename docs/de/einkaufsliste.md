# Einkaufsliste

*English: [shopping-list.md](../en/shopping-list.md)*

Preise sind grobe Schätzungen (Stand Ende 2026) und schwanken je nach Shop. Mengen für eine StatusWall mit **8 Modulen**.

## Elektronik

| Teil | Menge | Worauf achten | Preis grob |
|---|---|---|---|
| **ESP32-C3 Super Mini** | 1 | mit USB-C-Buchse; oft im 3er-Pack günstiger | 3–5 € (3er-Pack ca. 12–15 €) |
| **LED-Streifen WS2812B** | 1 m | **5 V** (nicht 12 V), **60 LEDs/m**, **10 mm** breit; 1 m reicht für bis zu 60 Module | 5–10 € |
| **Magnetische Pogo-Stecker, 3-polig** | Anzahl Module **+ 1** Paar | Paar = Stecker (Federstifte) + Buchse (Kontaktflächen); die übrige Buchse vom Kopf-Paar kommt in die Abschlusskappe; Rastermaß meist 2,54 mm. Suchbegriff: „magnetic pogo pin connector 3 pin“ | ca. 1–3 € pro Paar |
| **Dünne Litze** | ca. 2 m | 0,14–0,25 mm² (AWG 26–24), am besten Silikonlitze in 3 Farben (rot = 5 V, schwarz = GND, eine dritte = Daten) | 5 € |
| USB-C-Kabel und USB-Netzteil 5 V, ab 1 A | 1 | altes Handy-Netzteil reicht | meist vorhanden |

Bezugsquellen für die Pogo-Stecker in Deutschland: z. B. BerryBase, eBay (auf den Versandort achten), Amazon. Die Maße unterscheiden sich je nach Hersteller leicht – nach dem Kauf nachmessen und in `hardware/statuswall.scad` eintragen (siehe [Drucken](drucken.md)).

## Befestigung und Kleinkram

| Teil | Wofür | Preis grob |
|---|---|---|
| Montageklebeband (z. B. tesa Powerstrips) | Schiene an der Wand, ohne Bohren | 5 € |
| *oder* Senkkopfschrauben 3–3,5 mm + Dübel | Schiene an der Wand, je Schienenstück 2 Stück; für `rail_end` 1 Stück mit 3 mm (Kopf bis 6 mm) | meist vorhanden |
| Sekundenkleber oder Heißklebepistole | Pogo-Stecker und LED-Stück im Gehäuse fixieren | meist vorhanden |
| einige Muttern M8/M10 oder Münzen | nur für den Standfuß: Gewicht im Fuß | – |

## Filament

| Farbe | Wofür | Menge grob |
|---|---|---|
| Schwarz *oder* Weiß, matt (PLA oder PETG) | Gehäuse, Kopf, Schiene, Fuß – Farbe passend zur Wand | ca. 20–25 g pro Modul + Schiene (geschätzt) |
| Schwarz **und** Weiß (PLA) | Labels (zweifarbig per Pause gedruckt) | wenige Gramm |

## Werkzeug

| Werkzeug | Hinweis | Preis grob |
|---|---|---|
| Lötkolben | z. B. ein USB-C-Lötkolben (Pinecil o. ä.) oder eine einfache Lötstation | 15–35 € |
| Lötzinn mit Flussmittelkern, 0,8 mm | bleihaltiges lässt sich leichter löten, bleifreies geht auch | 5 € |
| Seitenschneider, Abisolierzange | Abisolierzange ist bei dünner Litze sehr hilfreich | 5–15 € |
| Schere | zum Schneiden des LED-Streifens | – |
| optional: „Dritte Hand“ (Halter mit Klemmen) | hält Kabel und Teile beim Löten | 10 € |

## Summe (8 Module)

ESP32 ca. 4 € + Streifen ca. 8 € + 9 Paar Pogo-Stecker ca. 18 € + Litze ca. 5 € + Klebeband ca. 5 € = **rund 40 €** ohne Werkzeug und Filament. Jedes weitere Modul kostet danach etwa 2–3 € (ein Paar Stecker und etwas Filament).
