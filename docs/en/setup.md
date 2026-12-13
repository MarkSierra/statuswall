# Setup

*Deutsch: [einrichtung.md](../de/einrichtung.md)*

## 0. Try it without hardware

The project website has a **demo**: the real web interface with a virtual StatusWall. Click modules on the virtual wall to simulate outages (OK → yellow → down). Locally: `python firmware/tools/build_site.py`, then open `_site/demo.html` through a small web server (e.g. `python -m http.server -d _site`).

## 1. Install the firmware (from the browser)

On the project website (GitHub Pages), on a computer with **Chrome or Edge**: connect the head via USB-C, click **Install**.

The website is published automatically once *Settings → Pages → Source* is set to "GitHub Actions" in the repository. Address: `https://<github-name>.github.io/statuswall/`. For private repositories GitHub Pages requires a paid plan.

Without the website:
- download the firmware files of the latest run under *Actions → Firmware & website → Artifacts* and write `statuswall-factory.bin` to address `0x0` with [Espressif's ESP web flasher](https://espressif.github.io/esptool-js/), or
- build and flash it yourself, see "For developers" below.

## 2. Set up WiFi

1. After installing, all LEDs slowly "breathe" white.
2. On your phone, join the WiFi **StatusWall-Setup**. The setup page usually opens by itself, otherwise open `http://192.168.4.1`.
3. Choose the language, your home WiFi, enter the password and a name (e.g. "StatusWall Grandma") and tap **Connect**.
4. Switch the phone back to your normal WiFi and open `http://statuswall.local` (or `http://statuswall-grandma.local`). If `.local` doesn't work (some Android devices): look up the IP address in your router.

If the WiFi password changes later: after 2 minutes without a connection the StatusWall also opens the hotspot **StatusWall-Setup** again. The WiFi LED blinks red meanwhile.

## 3. Add modules

The list in the web interface follows the order on the wall (top → bottom). **WiFi** and **Internet** are there from the start.

For every module on the wall:

1. **"+ Add module"** (the new one is the lowest)
2. Enter the **name** (as on the label)
3. Choose the **check type** and enter the address
4. **"Test now"** – shows the result right away
5. **"Blink LED on the wall"** – shows which module on the wall you are editing
6. **"Create label"** – opens the label generator with the module's name
7. **Save**

### Check types

| Check type | Entry | Green | Yellow | Red |
|---|---|---|---|---|
| **WiFi** | – | connected, router replies | router does not reply or weak signal | no WiFi connection |
| **Ping** | address(es), one per line, e.g. `1.1.1.1` and `8.8.8.8` | one address replies | slower than 150 ms | none replies |
| **Website** | URL, e.g. `http://homeassistant.local:8123` | page responds | slower than 2 s | unreachable / server error |
| **Port** | `address:port`, e.g. `192.168.1.20:445` (NAS) | port open | – | closed |
| **Home Assistant** | entity, e.g. `binary_sensor.printer_online` | state from "Green when state is" (default: on, home, online, ok …) | state from "Yellow when state is" | anything else |
| **Several devices** | one address per line, e.g. all cameras | all reachable | at least one down | all down |

The limits for yellow can be changed per module ("Yellow above … ms").

### Dependencies: only the cause lights up red

**"Depends on"** names the module that is a prerequisite. If it fails, the dependent module turns **grey** instead of red. Example: if WiFi fails, only "WiFi" is red, everything below is grey.

The firmware sets sensible defaults: everything depends on WiFi, Home Assistant checks on the Home Assistant module. Change it only in special cases, e.g. "E-mail" depends on "Internet".

### Connect Home Assistant

Only needed for the check type "Home Assistant":

1. In Home Assistant, ideally create a separate user without admin rights (e.g. "statuswall").
2. As that user: **Profile → Security → Long-lived access tokens → Create token**.
3. In the StatusWall under **Settings → Home Assistant** enter the address (`http://homeassistant.local:8123`) and the token, save.

The token is stored on the StatusWall and not shown again in the web interface.

## 4. Settings

- **Language:** automatic (from the browser), German or English.
- **Brightness (day)** and **dim at night** (default 22:00–07:00; the StatusWall gets the time from the internet).
- **Check every … seconds** (default 30).
- **Red only after … failures** (default 2) – prevents flickering on short drop-outs. The WiFi LED reacts immediately.
- **Password** for the web interface (user `admin`). Recommended if others in your WiFi shouldn't change anything.

## 5. Updates

New firmware: download `statuswall-update.bin` from the project website and upload it in the web interface under **System → Update firmware**. Settings are kept.

## Understanding the LEDs

| LED | Meaning |
|---|---|
| all light up white one after the other | start-up |
| all breathe slowly in white | WiFi not set up yet – hotspot "StatusWall-Setup" is open |
| one breathes faintly in white | being checked for the first time |
| one blinks fast in white | "Blink LED on the wall" from the web interface |
| green / yellow / red blinking / grey | status, see above |

## Setting it up for relatives

- Order from top to bottom along the way to the internet: **WiFi → Internet → services** (e-mail, bank, TV …). Then the topmost red light is always the cause.
- Set a password for the web interface.
- Give it a name (e.g. "StatusWall Grandma"), then it is reachable at `http://statuswall-grandma.local`.
- On the phone, all you need to ask: "Which light is red?"

## Troubleshooting

| Problem | Solution |
|---|---|
| Browser finds no device when installing | another USB cable (some can only charge); hold BOOT, press RESET, release BOOT |
| `statuswall.local` doesn't work | look up the IP address in your router (device name = name of the StatusWall) |
| Everything from one module downwards stays dark | check the data solder joint of this module or the one above; the arrow on the LED piece must point down |
| Wrong colours (e.g. red instead of green) | different LED type; change the colour order `NEO_GRB` to `NEO_RGB` in `firmware/src/leds.cpp` |
| Home Assistant: "token invalid" | create a new token and enter it |
| Home Assistant: "entity unknown" | copy the entity ID in Home Assistant under Settings → Entities |

## For developers

```bash
cd firmware
pio run -t upload          # build and flash via USB
pio device monitor         # serial output
tools/build_release.sh     # files for the browser installer (firmware/dist)
python tools/build_site.py # website with demo and label generator (_site)
```

The web interface consists of plain HTML files in `firmware/web/`; they are compressed and embedded into the firmware at build time. Texts in both languages live directly in the pages (`T = { en: …, de: … }`); the firmware itself only returns language-neutral codes.

API (JSON): `GET /api/status`, `GET/POST /api/config`, `POST /api/test`, `POST /api/identify`, `POST /api/check`, `POST /api/update` (firmware file), `POST /api/restart`, `POST /api/wifi/reset`. Pages: `/` (web interface), `/labels.html` (label generator).
