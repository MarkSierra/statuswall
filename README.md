<h1>
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/images/logo/statuswall-logo-dark.svg">
    <img src="docs/images/logo/statuswall-logo.svg" alt="StatusWall" height="64">
  </picture>
</h1>

*Deutsch: [README.de.md](README.de.md)*

A small, modular status display for your wall or desk. At a glance you see whether **WiFi, internet, Home Assistant, cameras, NAS & co.** are working – one LED per service, with a printed label next to it.

![StatusWall with head and four modules](docs/images/assembly.png)

- **Green** – running
- **Yellow** – limited (slow, or e.g. one of four cameras down)
- **Red, blinking** – down
- **Grey** – follow-up error: the module depends on a failed module. So only the **cause** lights up red.

Made for relatives too: on the phone, "Which light is red?" is all you need to ask.

> **Status:** version 0.1, not yet built as a whole. Firmware and web interface compile and are tested (the web interface against a simulated StatusWall), the 3D parts are designed but not printed yet. Please measure your purchased parts before printing, see [Printing](docs/en/printing.md).

## Try it

The project website (GitHub Pages, see [Setup](docs/en/setup.md)) has:

- **Demo** – the real web interface with a virtual StatusWall; click modules to simulate outages. No hardware needed.
- **Label generator** – type names, choose black or white, download the 3D print file. Runs in the browser.
- **Installer** – install the firmware on the ESP32-C3 with one click from Chrome or Edge.

## How it works

```
 ┌───────────────┐
 │ HEAD  ESP32   │◄── USB-C (5 V)
 ├───────────────┤   ▲
 │ ● WiFi        │   │ magnetic pogo connectors between the modules:
 ├───────────────┤   │ 5 V, data and GND pass through automatically
 │ ● Internet    │   │
 ├───────────────┤   │
 │ ● Cameras     │   ▼
 └───────────────┘
   ║ rail inside the back of the modules: carries every module individually
```

- **Head:** ESP32-C3 Super Mini. It checks by itself – ping, website, port or via Home Assistant – so it also works when Home Assistant is down.
- **Modules:** two printed parts (housing + label insert, which is also the diffuser), with a piece of LED strip (WS2812B) and two magnetic pogo connectors inside.
- **Rail:** printed in segments of 1–5 slots, attached with mounting tape or screws. It sits in a channel in the back of the modules, so everything is flat on the wall (22 mm). Modules click on from the front and can be pulled off individually – also from the middle.
- **Desk foot:** the same rail also fits into a foot for the desk.
- **Colours:** black housing with black/white labels, or white housing with white/black labels for white walls.
- **Web interface** (German/English): `http://statuswall.local` – add modules, choose the check type, order, dependencies, brightness, night mode, labels, firmware update.

## Build it in four steps

1. **[Shopping list](docs/en/shopping-list.md)** – ESP32-C3, LED strip, pogo connectors, small parts. Around €25 plus about €2–3 per module.
2. **[Printing](docs/en/printing.md)** – test piece first, then head, modules, rail, labels (colour change via a pause).
3. **[Assembly](docs/en/assembly.md)** – solder 6 wires per module, fit them in, click everything together.
4. **[Setup](docs/en/setup.md)** – install the firmware from the browser, choose WiFi, add modules.

## Folders

| Folder | Contents |
|---|---|
| `hardware/` | OpenSCAD sources (`statuswall.scad`, `labels.scad`) and ready-made STL files in `stl/` |
| `firmware/` | firmware for the ESP32-C3 (PlatformIO, Arduino); web interface and label generator in `web/` |
| `website/` | project website with installer and demo (published via GitHub Pages) |
| `docs/` | guides in English (`en/`) and German (`de/`) |

## Developing

```bash
# build and flash the firmware (PlatformIO)
cd firmware
pio run -t upload
```

```bash
# render all STL files again (OpenSCAD)
hardware/render_all.sh
```

```bash
# build the website with demo and label generator into _site/
python firmware/tools/build_site.py
```

## License

MIT, see [LICENSE](LICENSE). Third-party files used by the label generator (opentype.js, earcut, Inter font) are listed with their licenses in `firmware/web/vendor/LICENSES.txt`.
