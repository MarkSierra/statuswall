"""Draws the wiring schematics for the build guide as SVG (no language-specific text).

Usage:  python docs/images/build/schematics.py docs/images/build
"""
import sys
OUT = sys.argv[1]
RED, YEL, BLK = '#e5484d', '#f5b400', '#2b2d31'
GOLD, PCB, COPPER = '#c9a227', '#f4f1e8', '#d39a4a'
INK, MUTED, BG = '#1d1d1f', '#6b6c72', '#ffffff'
FONT = "font-family='Inter, Segoe UI, Helvetica, Arial, sans-serif'"

def svg(w, h, body):
    return (f"<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 {w} {h}' width='{w}' height='{h}' {FONT}>\n"
            f"<rect width='{w}' height='{h}' rx='14' fill='{BG}'/>\n{body}\n</svg>\n")

def text(x, y, s, size=14, fill=INK, anchor='middle', weight=600):
    return f"<text x='{x}' y='{y}' font-size='{size}' fill='{fill}' text-anchor='{anchor}' font-weight='{weight}'>{s}</text>"

def badge(x, y, n, r=13):
    return (f"<circle cx='{x}' cy='{y}' r='{r}' fill='#2563eb'/>"
            + text(x, y + 5, n, 14, '#fff'))

def arrow(x1, y1, x2, y2, col=MUTED, w=2.5):
    return (f"<line x1='{x1}' y1='{y1}' x2='{x2}' y2='{y2}' stroke='{col}' stroke-width='{w}' marker-end='url(#ah)'/>")

DEFS = f"<defs><marker id='ah' viewBox='0 0 10 10' refX='8' refY='5' markerWidth='7' markerHeight='7' orient='auto-start-reverse'><path d='M0,0 L10,5 L0,10 z' fill='{MUTED}'/></marker></defs>"

def pads(x, y, labels, vertical=False):
    """three copper pads with labels"""
    out = []
    for i, l in enumerate(labels):
        px = x + i * 34
        out.append(f"<rect x='{px}' y='{y}' width='24' height='16' rx='2' fill='{COPPER}'/>")
        out.append(text(px + 12, y - 6, l, 11, MUTED))
    return ''.join(out)

def led(cx, cy, s=26):
    return (f"<rect x='{cx - s/2}' y='{cy - s/2}' width='{s}' height='{s}' rx='3' fill='#fff' stroke='#bdb8ae'/>"
            f"<circle cx='{cx}' cy='{cy}' r='{s*0.32}' fill='#f1e6b8'/>")

# ---------- 1. cutting the strip ----------
def strip():
    b = [DEFS]
    y0, h = 80, 70
    b.append(f"<rect x='30' y='{y0}' width='740' height='{h}' rx='6' fill='{PCB}' stroke='#cfcbc4'/>")
    for k, x in enumerate([130, 400, 670]):
        b.append(led(x, y0 + h/2))
        b.append(f"<path d='M{x-14},{y0+h-12} l28,0' stroke='{MUTED}' stroke-width='2' marker-end='url(#ah)'/>")
    # copper pad groups between LEDs = cut positions
    for cx in [265, 535]:
        for j, l in enumerate(['5V', 'D', 'GND']):
            py = y0 + 8 + j * 19
            b.append(f"<rect x='{cx - 26}' y='{py}' width='52' height='14' rx='2' fill='{COPPER}'/>")
        b.append(f"<line x1='{cx}' y1='{y0 - 22}' x2='{cx}' y2='{y0 + h + 22}' stroke='#e5484d' stroke-width='2.5' stroke-dasharray='7 5'/>")
        b.append(badge(cx, y0 - 38, '1'))
    # labels on pads of the middle piece
    b.append(text(229, y0 + 19, '5V', 11, MUTED, 'end')); b.append(text(229, y0 + 38, 'DO', 11, MUTED, 'end')); b.append(text(229, y0 + 57, 'GND', 11, MUTED, 'end'))
    b.append(text(301, y0 + 19, '5V', 11, MUTED, 'start')); b.append(text(301, y0 + 38, 'DIN', 11, MUTED, 'start')); b.append(text(301, y0 + 57, 'GND', 11, MUTED, 'start'))
    # highlight one piece
    b.append(f"<rect x='265' y='{y0 - 6}' width='270' height='{h + 12}' rx='8' fill='none' stroke='#2563eb' stroke-width='3'/>")
    b.append(badge(400, y0 + h + 34, '2'))
    b.append(badge(470, y0 + h + 34, '3'))
    b.append(f"<path d='M486,{y0 + h + 34} L{400 + 18},{y0 + h - 14}' stroke='{MUTED}' stroke-width='2' marker-end='url(#ah)'/>")
    return svg(800, 210, ''.join(b))

# ---------- 2. marking the pogo pairs ----------
def pogo_body(x, y, pins, mark=True, label=''):
    out = [f"<rect x='{x}' y='{y}' width='150' height='44' rx='10' fill='#3a3b40'/>"]
    for i in range(3):
        cx = x + 35 + i * 40
        if pins: out.append(f"<circle cx='{cx}' cy='{y + 22}' r='8' fill='{GOLD}'/><circle cx='{cx}' cy='{y + 22}' r='3.5' fill='#8a6d12'/>")
        else: out.append(f"<rect x='{cx - 11}' y='{y + 13}' width='22' height='18' rx='3' fill='{GOLD}'/>")
    if mark: out.append(f"<circle cx='{x - 14}' cy='{y + 22}' r='7' fill='#e5484d'/>")
    return ''.join(out)

def pogo():
    b = [DEFS]
    # pair snapped together (side view)
    b.append(badge(40, 50, '1'))
    b.append(f"<rect x='80' y='60' width='60' height='70' rx='8' fill='#3a3b40'/><rect x='140' y='60' width='12' height='70' fill='{GOLD}'/><rect x='152' y='60' width='60' height='70' rx='8' fill='#55565c'/>")
    b.append(f"<circle cx='110' cy='48' r='7' fill='#e5484d'/><circle cx='182' cy='48' r='7' fill='#e5484d'/>")
    # faces, seen from the front of the module
    b.append(badge(290, 50, '2'))
    b.append(pogo_body(340, 40, pins=False) + pogo_body(340, 110, pins=True))
    for i, l in enumerate(['5V', 'DATA', 'GND']):
        b.append(text(375 + i * 40, 178, l, 12, MUTED))
    b.append(f"<path d='M570,85 l-60,0' stroke='{MUTED}' stroke-width='2.5' marker-end='url(#ah)'/>")
    # eye = viewer in front
    b.append(f"<g transform='translate(600,85)'><path d='M-18,0 Q0,-14 18,0 Q0,14 -18,0 z' fill='none' stroke='{INK}' stroke-width='2.5'/><circle r='5' fill='{INK}'/></g>")
    return svg(660, 200, ''.join(b))

# ---------- 3. wiring a module ----------
def wire(points, col, w=5):
    d = 'M' + ' L'.join(f'{x},{y}' for x, y in points)
    return f"<path d='{d}' fill='none' stroke='{col}' stroke-width='{w}' stroke-linecap='round' stroke-linejoin='round'/>"

def joint(x, y):
    return f"<circle cx='{x}' cy='{y}' r='6' fill='#c0c4cc' stroke='{INK}' stroke-width='1.5'/>"

def module_wiring():
    b = [DEFS]
    # module outline (seen from the front, dashed)
    b.append(f"<rect x='60' y='40' width='480' height='520' rx='18' fill='none' stroke='#cfcbc4' stroke-width='2' stroke-dasharray='8 6'/>")
    # socket (top) and plug (bottom), dot on the left
    b.append(badge(30, 92, '1'))
    b.append(pogo_body(225, 70, pins=False))
    b.append(badge(30, 498, '2'))
    b.append(pogo_body(225, 476, pins=True))
    # LED piece (vertical) in the middle
    lx, ly = 210, 200
    b.append(f"<rect x='{lx}' y='{ly}' width='180' height='200' rx='8' fill='{PCB}' stroke='#cfcbc4'/>")
    b.append(led(lx + 90, ly + 100, 34))
    b.append(f"<path d='M{lx + 150},{ly + 80} l0,40' stroke='{MUTED}' stroke-width='2.5' marker-end='url(#ah)'/>")
    top_pads = [(lx + 30, ly + 14), (lx + 90, ly + 14), (lx + 150, ly + 14)]
    bot_pads = [(lx + 30, ly + 186), (lx + 90, ly + 186), (lx + 150, ly + 186)]
    for (x, y), l in zip(top_pads, ['5V', 'DIN', 'GND']):
        b.append(f"<rect x='{x - 16}' y='{y - 8}' width='32' height='16' rx='2' fill='{COPPER}'/>" + text(x, y + 28, l, 11, MUTED))
    for (x, y), l in zip(bot_pads, ['5V', 'DO', 'GND']):
        b.append(f"<rect x='{x - 16}' y='{y - 8}' width='32' height='16' rx='2' fill='{COPPER}'/>" + text(x, y - 16, l, 11, MUTED))
    sock = [(260, 114), (300, 114), (340, 114)]
    plug = [(260, 476), (300, 476), (340, 476)]
    for (sx, sy), (px, py), col in zip(sock, top_pads, [RED, YEL, BLK]):
        b.append(wire([(sx, sy), (sx, (sy + py) / 2), (px, (sy + py) / 2), (px, py)], col))
        b.append(joint(sx, sy) + joint(px, py))
    for (px, py), (gx, gy), col in zip(bot_pads, plug, [RED, YEL, BLK]):
        b.append(wire([(px, py), (px, (py + gy) / 2), (gx, (py + gy) / 2), (gx, gy)], col))
        b.append(joint(px, py) + joint(gx, gy))
    b.append(badge(450, 300, '3'))
    b.append(f"<path d='M432,300 L{lx + 196},300' stroke='{MUTED}' stroke-width='2.5' marker-end='url(#ah)'/>")
    # legend of wire colours
    for i, (col, l) in enumerate([(RED, '5V'), (YEL, 'DATA'), (BLK, 'GND')]):
        b.append(f"<line x1='{80 + i * 120}' y1='600' x2='{120 + i * 120}' y2='600' stroke='{col}' stroke-width='6' stroke-linecap='round'/>" + text(130 + i * 120, 605, l, 13, INK, 'start'))
    return svg(600, 630, ''.join(b))

# ---------- 4. wiring the head ----------
def head_wiring():
    b = [DEFS]
    # ESP32-C3 Super Mini, component side up, USB-C at the top
    x, y, w, h = 90, 70, 180, 230
    b.append(f"<rect x='{x}' y='{y}' width='{w}' height='{h}' rx='10' fill='#1f2a44'/>")
    b.append(f"<rect x='{x + w/2 - 32}' y='{y - 16}' width='64' height='30' rx='8' fill='#b9bcc3'/>")
    b.append(text(x + w/2, y - 26, 'USB-C', 12, MUTED))
    b.append(f"<rect x='{x + 55}' y='{y + 70}' width='70' height='70' rx='4' fill='#2b2d31'/>")
    b.append(text(x + w/2, y + 112, 'ESP32-C3', 11, '#c9cace'))
    left = ['5V', 'G', '3.3', '4', '3', '2', '1', '0']
    right = ['5', '6', '7', '8', '9', '10', '20', '21']
    used = {'5V': RED, 'G': BLK, '4': YEL}
    for i, (l, r) in enumerate(zip(left, right)):
        py = y + 34 + i * 25
        for px, lab, anchor, tx in [(x + 14, l, 'start', x + 26), (x + w - 14, r, 'end', x + w - 26)]:
            hot = lab in used and px == x + 14
            b.append(f"<circle cx='{px}' cy='{py}' r='{7 if hot else 6}' fill='{'#e8c25a' if hot else '#8d8f96'}' stroke='{'#1d1d1f' if hot else 'none'}' stroke-width='1.5'/>")
            b.append(text(tx, py + 4, lab, 11, '#ffffff' if hot else '#c9cace', anchor, 700 if hot else 500))
    # plug of the head below the board (contact side seen from the front: 5V left)
    b.append(pogo_body(380, 470, pins=True))
    plug = [(415, 470), (455, 470), (495, 470)]
    pins = {'5V': (x + 14, y + 34), 'G': (x + 14, y + 59), '4': (x + 14, y + 109)}
    # leftmost vertical / lowest horizontal for 5V; G and DATA swap sides once
    route = {'5V': (68, 440, 0), 'G': (54, 425, 2), '4': (40, 410, 1)}
    for lab, col in [('5V', RED), ('G', BLK), ('4', YEL)]:
        px, py = pins[lab]
        m, hy, k = route[lab]
        gx, gy = plug[k]
        b.append(wire([(px, py), (px - m, py), (px - m, hy), (gx, hy), (gx, gy)], col))
        b.append(joint(px, py) + joint(gx, gy))
    b.append(badge(560, 492, '1'))
    for i, l in enumerate(['5V', 'DATA', 'GND']):
        b.append(text(415 + i * 40, 536, l, 12, MUTED))
    return svg(620, 560, ''.join(b))

# ---------- 5. the chain ----------
def chain():
    b = [DEFS]
    blocks = [('ESP32', '#17181a'), ('', '#17181a'), ('', '#17181a'), ('', '#17181a')]
    leds = [None, '#22c55e', '#22c55e', '#f5a524']
    for i, (l, c) in enumerate(blocks):
        y = 30 + i * 74
        b.append(f"<rect x='60' y='{y}' width='260' height='64' rx='8' fill='{c}'/>")
        if leds[i]:
            b.append(f"<circle cx='92' cy='{y + 32}' r='10' fill='{leds[i]}'/><rect x='116' y='{y + 26}' width='120' height='12' rx='6' fill='#4b4d53'/>")
        else:
            b.append(text(190, y + 38, 'ESP32-C3 · USB-C', 15, '#d8d9dc'))
        if i < 3:
            b.append(f"<rect x='175' y='{y + 60}' width='30' height='14' rx='3' fill='{GOLD}'/>")
    b.append(f"<path d='M360,60 L360,280' stroke='{YEL}' stroke-width='4' marker-end='url(#ah)'/>")
    b.append(text(380, 175, 'DATA', 13, INK, 'start'))
    b.append(text(380, 195, '5V · GND', 13, MUTED, 'start'))
    return svg(480, 340, ''.join(b))

files = {'strip-cut.svg': strip(), 'pogo-marking.svg': pogo(), 'module-wiring.svg': module_wiring(),
         'head-wiring.svg': head_wiring(), 'chain.svg': chain()}
for n, c in files.items():
    open(f'{OUT}/{n}', 'w').write(c)
print(list(files))
