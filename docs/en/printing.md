# Printing

*Deutsch: [drucken.md](../de/drucken.md)*

The parts are in `hardware/stl/` and already oriented for printing – **do not rotate** them in the slicer. Labels are made with the **label generator** (see below).

## 1. Measure first, then print the test piece

Magnetic pogo connectors come in slightly different sizes. Before printing everything:

1. Measure the contact face of a pogo connector (long and short side).
2. If it differs from **12.0 × 4.6 mm**: open `hardware/statuswall.scad` in [OpenSCAD](https://openscad.org), change `pogo_w` and `pogo_d` under "Purchased parts" in the Customizer and export the STLs again (`hardware/render_all.sh`, or choose the part in the Customizer → F6 → Export).
3. Print **`stl/test_piece.stl`** (the left part of a module), plus **`stl/rail_top_1.stl`** and one label.
4. Check:
   - Does the label slide in from the right and stay in place? A small grip at the left end holds it on the last 2–3 mm. Tight only there → decrease `label_grip` in `statuswall.scad` (0 = off); tight before that → increase `label_depth_play` (e.g. 0.45; more room behind the label); too loose → increase `label_grip`.
   - Does the test piece sit on the rail and does the peg hold? Too tight/loose → decrease/increase `peg_grip`.
   - Does the pogo connector fit its cut-out?

## 2. Print settings (Elegoo Centauri Carbon and similar)

| | Housings, head, rail, foot | Labels |
|---|---|---|
| Material | PLA or PETG, matte | PLA in black and white |
| Layer height | 0.2 mm | **0.2 mm** (important for the pause) |
| Walls | 3 | 2 |
| Infill | 20 % | 100 % |
| Supports | **none** | none |
| Orientation | as in the file: modules and head front face down, rail back face down | text face down |
| Nozzle temperature | PLA 200–205 °C, PETG 230–235 °C | same |
| Avoid crossing walls | **on** | on |
| Z hop | 0.2 mm, type "Slope" | same |

All parts fit on a 256 × 256 mm bed. Several modules can be printed side by side in one go.

The parts are designed so that nothing starts in mid-air in this orientation. Where an opening sits in a bridged wall (LED window, LED stop), it is split into two bridge layers so every line rests on both ends. This assumes a 0.2 mm layer height; if you print with another one, set `layer_h` in `statuswall.scad` to match.

The first layer gets a little wider on the bed ("elephant foot"). So that the modules still sit flush on each other, the front edges have a small 45° chamfer (`front_chamfer`, 0.6 mm), and there is a 0.2 mm gap between the blocks (`block_gap`). If the label is tight, also set *Quality → Elephant foot compensation* in the slicer to 0.15–0.2 mm.

### Strings (stringing)

The modules have many small, separate areas (light chamber, pogo collars, peg pocket) and the nozzle keeps jumping between them, which easily leaves fine strings. What helps, most effective first:

1. Turn on **avoid crossing walls** (OrcaSlicer/ElegooSlicer: *Quality → Avoid crossing walls*). The nozzle then travels inside the part instead of across open gaps.
2. **Lower the temperature:** PLA 200–205 °C instead of 210–220 °C. Best print a temperature tower (*Calibration → Temperature*).
3. **Dry the filament** if it crackles or has been open for a while (PLA 4–6 h at 50 °C, PETG at 65 °C).
4. **Keep Z hop small** (0.2 mm, "Slope") – a large Z hop tends to pull strings.
5. **Retraction** on the Centauri Carbon is already fine at 0.8 mm and 30–40 mm/s; fine-tune with *Calibration → Retraction test*. Don't go above about 2 mm.

A few fine hairs are normal and can be melted away with a quick pass of a heat gun. What matters: the label channel, pogo cut-outs and peg pocket must be clear.

### Black or white?

Housings and labels come in two colour variants – to match your wall:

- **Black:** black housing, black label with white text.
- **White:** white housing, white label with black text. Good for white walls.
- **Single colour – no diffuser:** label in one colour, no pause. The LED circle is an open hole, so the LED shines directly as a bright dot instead of an even area. The recessed text can be filled with a paint marker (see below). Handy for test prints or if you only have one colour.

With white housings the LED shines a little through the plastic. To prevent that: set `chamber_wall = 2.4` in `statuswall.scad` and colour the inside of the light chamber with a black marker (or line it with a piece of black tape).

## 3. Which parts?

| File | Qty |
|---|---|
| `head.stl` | 1 (head with the ESP32) |
| `module.stl` | 1 per module |
| `rail_top_N.stl` | 1 – the top rail segment (no dovetail on top), N = number of slots |
| `rail_N.stl` | further rail segments below, N = 1–5 slots |
| `rail_end.stl` + `end_cap.stl` | 1 each – end piece at the very bottom (covers the spring pins of the lowest module) |
| `foot.stl` | desk version only |
| `test_piece.stl` | fit test, see above |

**Counting slots:** the head also takes a slot. Head + 7 modules = 8 slots, e.g. `rail_top_5.stl` + `rail_3.stl`.

The rail disappears completely in a channel in the back of the head and the modules – the StatusWall sits flat on the wall (22 mm deep). Rail segments join with a dovetail: the tab on top of the lower segment goes into the slot at the bottom of the segment above.

## 4. Labels

### Label generator (recommended)

The label generator runs in your browser – in the web interface of your StatusWall ("Labels" at the top, or "Create label" in a module) or on the project website. Type the names (one per line), choose the colour, **Download STL**. Up to 20 labels fit into one file and are printed together.

Without internet and without a StatusWall, use OpenSCAD: open `hardware/labels.scad`, enter text and variant in the Customizer, export. Or on the command line:

```bash
openscad -D 'label_text="Printer"' -D 'variant="white"' -o Printer.stl hardware/labels.scad
```

### Printing with a colour change

The label is also the diffuser for the LED. It is printed text face down:

1. Load the label STL into the slicer. The slicer shows it in **one colour** – that is expected: an STL file contains no colours, the second colour only comes from the filament change at the pause. The preview stays single-coloured even after adding the pause.
2. Add a **pause at 0.4 mm** (before layer 3):
   - **ElegooSlicer / OrcaSlicer:** in the preview, move the slider on the right to layer 3 (shown as 0.6 mm), right-click → **"Add pause"**. Do not use "color change (M600)" – on the Centauri Carbon it cuts the filament.
   - **PrusaSlicer / Bambu Studio:** right-click the layer → pause as well.
3. Start with the **first colour**: black variant → black filament, white variant → white filament.
4. At the pause, switch to the **second colour** (white or black):
   - Unload the old filament, load the new one and extrude until the **new colour comes out clean**. On the Centauri Carbon this is done from the display (load/extrude filament); the material goes into the waste chute. Black to white needs a lot more than the other way round before no grey tint is left.
   - Remove the strand at the nozzle with tweezers before resuming, otherwise it ends up on the label.
   - Resume the print.

**Tip:** set a **skirt with several layers** in the slicer (OrcaSlicer: "skirt height", e.g. 4 layers). After the pause the printer prints the skirt first and purges the last remains of the old colour before it continues on the labels.

If the pause does not work: the Centauri Carbon runs Klipper, so add `PAUSE` as custom G-code at that layer.

### Single colour – no diffuser

Choose "Single colour – no diffuser" in the label generator (or `variant = "mono"` in `labels.scad`) and print normally in one colour, no pause.

- **Fill the text:** with a paint marker, e.g. a white Posca or Edding 750. Wipe off the excess while it is wet (cloth with a little alcohol). A text height of 9–10 mm is easier to fill than 8 mm.
- **Softer light:** stick a piece of baking paper or white tape behind the LED circle. Without it you see the LED as a bright dot.

The text ends up 0.4 mm recessed. In the white variant only the thin white layer sits behind the LED circle – that is where the LED shines through.
