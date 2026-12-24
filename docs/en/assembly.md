# Assembly

*Deutsch: [bauanleitung.md](../de/bauanleitung.md)*

Per module: 1 housing, 1 label, 1 piece of LED strip, 1 pair of pogo connectors (socket + plug), 6 short wires = 12 solder joints. Time with a bit of practice: about 10–15 minutes per module.

## Terms

- **Socket** = pogo part with flat contacts. Sits at the **top** of the module (input).
- **Plug** = pogo part with spring pins. Sits at the **bottom** of the module (output) and at the bottom of the head.
- **5V / Data / GND** = the three lines running through all modules.

The fixed rule for all modules and the head:

> **Seen from the front: 5V left, data in the middle, GND right** – at the top and at the bottom.

![Wiring of a module](../images/build/module-wiring.svg)

1. **Socket** at the top of the module (dot on the left)
2. **Plug** at the bottom of the module (dot on the left)
3. **LED piece**, the arrow on the strip points down (data flows from top to bottom)

Red = 5V, yellow = data, black = GND. Every grey dot is a solder joint.

![Chain: head and modules](../images/build/chain.svg)

Data runs from the ESP32 in the head down through all modules; 5V and GND run along.

The order of the pads on the strip can differ between manufacturers (e.g. GND on the left) – always follow the printing on the strip, not the position.

In detail: at the top, three wires go from the socket to the pads **5V, DIN, GND** at the start of the LED piece. At the bottom, three wires go from **5V, DO (or DOUT), GND** at the end of the LED piece to the plug.

## 0. Soldering for beginners

- Iron at about 330 °C (leaded solder) or 350–370 °C (lead-free).
- **Tin first:** strip 3 mm of the wire, hold the iron to it and add a little solder until the wire is shiny silver. Put a little solder on the pad of the LED strip and on the connector pin the same way.
- **Then join:** place the tinned wire on the tinned pad, press with the iron for 1–2 seconds until both flow together, remove the iron and don't move anything until it has solidified.
- Heating too long damages the LED. Better stop and try again.
- A good joint is shiny and slightly cone-shaped. A ball or a dull, grainy look = heat it again.

The first centimetres of the strip and a piece of wire are good for practising.

## 1. Cut the LED pieces

![Cutting the LED strip](../images/build/strip-cut.svg)

1. Cut here: right through the middle of the copper pads
2. One piece = one LED = one module
3. Arrow on the strip: data direction from DIN to DO

Between the LEDs the strip has copper pads with a cut mark. Cut with scissors **right through the middle of the copper pads**. Each piece then has one LED and three pads at each end (5V, DIN/DO, GND). The small **arrow** on the strip shows the data direction: from DIN to DO.

The adhesive backing can stay on.

## 2. Prepare the pogo connectors – check the polarity

The pairs only snap together magnetically in one orientation. So that every module fits every other one later:

![Marking the pogo connectors](../images/build/pogo-marking.svg)


1. Snap a pair together (it snaps into the right position).
2. Mark the same side on both parts with a marker, e.g. a dot on the **left** side (= 5V).
3. Mark all pairs the same way. When mounting, the dot always points **to the left** when you look at the module from the front (picture, no. 2: socket at the top, plug at the bottom, the eye = view from the front).

## 3. Wire a module

1. Cut six wires of about 4–5 cm, strip and tin both ends. Colours e.g.: red = 5V, yellow = data, black = GND.
2. Solder to the LED piece: three wires at the top (input, DIN side), three at the bottom (output, DO side). The pads are on the LED side. Solder the wires **lying flat and pointing away from the piece** (outwards along its length), not straight up – they later run through the slots of the pocket.
3. Solder the top three wires to the **socket** and the bottom three to the **plug** – order as in the diagram above (5V left, data middle, GND right, dot on the left).

## 4. Fit into the housing

![Module from the back: what goes where](../images/build/assembly-module-back.png)

1. Socket from above into the top cut-out
2. Plug from below into the bottom cut-out
3. LED piece from the back into the pocket behind the LED window

1. Push the **socket** into the cut-out at the top from the inside, the **plug** into the one at the bottom. The contact faces should be flush with the top and bottom of the housing.
2. **Test:** hold two modules (or module and head) on top of each other – they must attract, not repel. Only then fix the connectors in their collars with a drop of superglue or hot glue.
3. Slide the LED piece **from the back** into the small pocket behind the LED window, LED facing forward into the opening. The solder joints sit in the recesses at both ends of the pocket, the wires run through the slots at the top and bottom to the socket and plug. Secure it with a strip of tape or a blob of hot glue.
4. Route the wires so they don't reach into the channel for the rail (centre of the back) and don't stick out at the back – the back sits flat on the wall.

## 5. Wire the head

![Head from the back](../images/head_back.png)

The ESP32-C3 Super Mini is connected to the **plug** at the bottom of the head with three wires:

![Wiring the head](../images/build/head-wiring.svg)

The ESP is shown from the component side, USB-C at the top. The pin names are printed on the board – when in doubt, follow them. (1) is the plug at the bottom of the head, dot on the left.

| ESP32-C3 pin | Plug |
|---|---|
| **5V** | left (dot) |
| **4** (GPIO 4) | middle (data) |
| **G** (GND) | right |

1. Solder wires (about 6 cm) to the three pins of the ESP. On the plain side the solder joints may stick out 1 mm at most, otherwise the board does not fit through the opening.
2. Fit the plug into the bottom of the head like on the modules – dot on the left seen from the front.
3. Slide the ESP **from the top** through the opening into the two guides, **component side with the USB socket facing the back**. The USB-C socket sticks out at the top of the head.
4. Test with a module (attract, not repel), then glue the plug and secure the ESP with a blob of hot glue.

If you use a different data pin, set it later in the web interface under *Password & advanced → LED data pin*.

## 6. Test

1. Install the firmware – see [Setup](setup.md).
2. Connect the head via USB-C and hold a module to its bottom. At start-up the LEDs light up white one after the other, then they "breathe" white until WiFi is set up.
3. Add more modules at the bottom.

If everything from one module downwards stays dark: check the solder joints of that module's **data** wire and of the module above, and that the arrow on the LED piece points down.

## 7. Insert the label

![Inserting the label](../images/build/assembly-module-front.png)

4. Slide the label into the channel from the right
5. LED window – the circle on the label sits right in front of it

Slide the label (see [Printing](printing.md#4-labels)) **from the right** into the channel at the front, text facing forward, LED circle on the left. It sticks out 1 mm on the right – pull it there to change it; the module can stay on the wall.

## 8. Mount

### On the wall

![Mounting on the wall, side view](../images/build/assembly-mount.png)

Side view, the wall is on the right:
1. Rail on the wall (later hidden in the channel of the modules)
2. Peg of the rail, one per slot
3. Press the module onto the peg from the front until it clicks
4. Add another rail segment from below

![Back: the rail sits in the channel of the modules](../images/back_side.png)

1. Join the rail segments: the tab on top of the lower segment goes into the slot at the bottom of the segment above. The segment without a tab on top (`rail_top_…`) goes at the very top.
2. Stick it to the wall with a spirit level (mounting tape on the back) or screw it on. The cable channel is at the back against the wall – the USB cable can run down in it.
3. Press the **head** onto the top slot – the rail disappears in the channel in its back and the peg clicks into the pocket.
4. Press the **modules** on below it. The magnetic connectors connect by themselves. In the end everything sits flat on the wall (22 mm).
5. **End piece:** plug the short rail piece `rail_end` onto the bottom of the rail, fix it to the wall with a countersunk screw (3 mm, head up to 6 mm) or mounting tape, and press the **end cap** onto it. The spare **socket** of the head's pogo pair goes into the top of the cap (the head only needs the plug) – no wires, dot on the left, fixed with a drop of glue. It holds magnetically to the lowest module and covers its spring pins, which carry 5V.

### On the desk

![Desk foot, side view](../images/build/assembly-foot.png)

1. Put the rail with head and modules onto the tab of the foot
2. Pocket for weights under the foot (front)
3. Cable channel: the USB cable comes out at the back

1. Put a few nuts or coins into the pocket under the foot (against tipping), secure them with tape if needed.
2. Put `rail_end` with the end cap onto the tab of the foot, then the lowest rail segment on top. Secure each joint with a drop of glue so it does not slide out to the front when you pull off a module.
3. Click on the head and modules as above. Run the USB cable down the cable channel at the back; it comes out at the back of the foot.

On the desk we recommend up to about 8 modules; more is better on the wall.

## 9. Extend later

1. Build a new module (steps 3–4), make and print a label with the label generator.
2. If there is no free slot: add a rail segment at the bottom.
3. Click the module on at the bottom.
4. In the web interface click **"+ Add module"** – it becomes the lowest one. Choose the check type, save.

Swapping a module in the middle: pull it off forward, click another one on. The modules below stay dark in the meantime because the chain is interrupted.
