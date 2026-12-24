# Shopping list

*Deutsch: [einkaufsliste.md](../de/einkaufsliste.md)*

Prices are rough estimates (late 2026) and vary between shops. Quantities for a StatusWall with **8 modules**.

## Electronics

| Part | Qty | What to look for | Rough price |
|---|---|---|---|
| **ESP32-C3 Super Mini** | 1 | with USB-C socket; often cheaper in packs of 3 | €3–5 (3-pack approx. €12–15) |
| **WS2812B LED strip** | 1 m | **5 V** (not 12 V), **60 LEDs/m**, **10 mm** wide; 1 m is enough for up to 60 modules | €5–10 |
| **Magnetic pogo connectors, 3-pin** | number of modules **+ 1** pairs | pair = plug (spring pins) + socket (flat contacts); the spare socket of the head's pair goes into the end cap; pitch usually 2.54 mm. Search term: "magnetic pogo pin connector 3 pin" | approx. €1–3 per pair |
| **Thin stranded wire** | approx. 2 m | 0.14–0.25 mm² (AWG 26–24), ideally silicone wire in 3 colours (red = 5 V, black = GND, a third one = data) | €5 |
| USB-C cable and 5 V USB power supply, 1 A or more | 1 | an old phone charger is fine | usually at hand |

The connector dimensions differ slightly between manufacturers – measure them after buying and enter them in `hardware/statuswall.scad` (see [Printing](printing.md)).

## Mounting and small parts

| Part | Used for | Rough price |
|---|---|---|
| Mounting tape (e.g. tesa Powerstrips, Command strips) | rail on the wall, no drilling | €5 |
| *or* countersunk screws 3–3.5 mm + wall plugs | rail on the wall, 2 per rail segment; for `rail_end` one 3 mm screw (head up to 6 mm) | usually at hand |
| Superglue or hot glue gun | fixing pogo connectors and the LED piece in the housing | usually at hand |
| a few M8/M10 nuts or coins | desk foot only: weight in the foot | – |

## Filament

| Colour | Used for | Rough amount |
|---|---|---|
| Black *or* white, matte (PLA or PETG) | housings, head, rail, foot – colour to match your wall | approx. 20–25 g per module + rail (estimate) |
| Black **and** white (PLA) | labels (two colours via a pause) | a few grams |

## Tools

| Tool | Note | Rough price |
|---|---|---|
| Soldering iron | e.g. a USB-C pen iron (Pinecil or similar) or a simple soldering station | €15–35 |
| Solder with flux core, 0.8 mm | leaded solder is easier, lead-free works too | €5 |
| Side cutter, wire stripper | a stripper helps a lot with thin wire | €5–15 |
| Scissors | to cut the LED strip | – |
| optional: "helping hands" | holds wires and parts while soldering | €10 |

## Total (8 modules)

ESP32 approx. €4 + strip approx. €8 + 9 pairs of connectors approx. €18 + wire approx. €5 + tape approx. €5 = **around €40** without tools and filament. Every additional module costs about €2–3 (one pair of connectors and some filament).
