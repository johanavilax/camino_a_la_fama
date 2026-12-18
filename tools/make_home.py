"""Dibuja el arte de "Mi vida": casas (art/home), muebles (art/decor) y mascotas (art/pets).

Todo es SVG propio (estilo ilustración plana con brillo glam) renderizado con cairosvg.
- Casas: 1280x720. Cada una deja libres los lugares donde van los muebles
  (los puntos están en data/life.json -> homes[].spots).
- Muebles y mascotas: PNG con fondo transparente, pegados al suelo por abajo.

Uso: python3 tools/make_home.py
"""
import math
import os
import random

import cairosvg

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LINE = "#3a1a40"
GOLD_DEFS = ('<linearGradient id="gold" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#fff2b0"/>'
             '<stop offset="0.5" stop-color="#ffc94d"/><stop offset="1" stop-color="#c98a1c"/></linearGradient>'
             '<radialGradient id="glow" cx="0.5" cy="0.5" r="0.5"><stop offset="0" stop-color="#fff6d8" stop-opacity="0.85"/>'
             '<stop offset="1" stop-color="#fff6d8" stop-opacity="0"/></radialGradient>')


def mix(a, b, t):
    a = [int(a[i:i + 2], 16) for i in (1, 3, 5)]
    b = [int(b[i:i + 2], 16) for i in (1, 3, 5)]
    return "#" + "".join("%02x" % round(x + (y - x) * t) for x, y in zip(a, b))


def lt(c, t):
    return mix(c, "#ffffff", t)


def dk(c, t):
    return mix(c, "#000000", t)


def star(cx, cy, r, inner=0.45, points=5, rot=-90):
    pts = []
    for i in range(points * 2):
        rr = r if i % 2 == 0 else r * inner
        a = math.radians(rot + i * 180 / points)
        pts.append("%.1f,%.1f" % (cx + rr * math.cos(a), cy + rr * math.sin(a)))
    return " ".join(pts)


def svg(w, h, body, defs=""):
    return (f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}">'
            f'<defs>{GOLD_DEFS}{defs}</defs>{body}</svg>')


def save(text, path, height=None, width=None):
    full = os.path.join(ROOT, path)
    os.makedirs(os.path.dirname(full), exist_ok=True)
    cairosvg.svg2png(bytestring=text.encode(), write_to=full, output_height=height, output_width=width)
    print(path)


# ---------------------------------------------------------------- casas

def skyline(x, y, w, h, rng, night=True, lit="#ffe08a"):
    """Edificios con ventanas encendidas dentro de una ventana (x, y, w, h)."""
    out = []
    bx = x - 10
    while bx < x + w:
        bw = rng.randint(30, 70)
        bh = rng.randint(int(h * 0.3), int(h * 0.85))
        col = "#2a1d4a" if night else "#9fb8d8"
        out.append(f'<rect x="{bx}" y="{y + h - bh}" width="{bw}" height="{bh}" fill="{col}"/>')
        for wy in range(int(y + h - bh + 8), int(y + h - 6), 14):
            for wx in range(bx + 6, bx + bw - 6, 12):
                if rng.random() < (0.45 if night else 0.2):
                    out.append(f'<rect x="{wx}" y="{wy}" width="5" height="7" fill="{lit if night else "#e8f2ff"}" opacity="0.9"/>')
        bx += bw + rng.randint(2, 10)
    return "".join(out)


def window_frame(x, y, w, h, frame, inner, rng, night=True, bars=1, arch=False):
    clip = f'win{x}{y}'
    shape = (f'<path d="M{x} {y + h} V{y + w / 2} A{w / 2} {w / 2} 0 0 1 {x + w} {y + w / 2} V{y + h} Z"/>' if arch
             else f'<rect x="{x}" y="{y}" width="{w}" height="{h}"/>')
    out = [f'<clipPath id="{clip}">{shape}</clipPath>', f'<g clip-path="url(#{clip})">',
           f'<rect x="{x}" y="{y}" width="{w}" height="{h}" fill="url(#sky)"/>']
    if night:
        for _ in range(int(w * h / 2500)):
            out.append(f'<circle cx="{rng.uniform(x, x + w):.0f}" cy="{rng.uniform(y, y + h * 0.5):.0f}" r="{rng.uniform(0.8, 2):.1f}" fill="#fff" opacity="0.8"/>')
    out.append(inner)
    out.append('</g>')
    out.append(shape.replace('/>', f' fill="none" stroke="{frame}" stroke-width="10"/>'))
    for i in range(1, bars + 1):
        bx = x + w * i / (bars + 1)
        out.append(f'<rect x="{bx - 3}" y="{y}" width="6" height="{h}" fill="{frame}"/>')
    if not arch:
        out.append(f'<rect x="{x - 12}" y="{y + h}" width="{w + 24}" height="12" rx="4" fill="{frame}"/>')
    return "".join(out)


def floor_planks(y, color, step=60):
    out = [f'<rect x="0" y="{y}" width="960" height="{540 - y}" fill="{color}"/>']
    for i in range(-8, 26):
        x0 = 480 + (i * step - 480) * 0.55
        x1 = 480 + (i * step - 480) * 1.6
        out.append(f'<line x1="{x0:.0f}" y1="{y}" x2="{x1:.0f}" y2="540" stroke="{dk(color, 0.12)}" stroke-width="2"/>')
    for k in range(1, 5):
        yy = y + (540 - y) * (k / 5) ** 1.3
        out.append(f'<line x1="0" y1="{yy:.0f}" x2="960" y2="{yy:.0f}" stroke="{dk(color, 0.08)}" stroke-width="1.5"/>')
    return "".join(out)


def tiles(y, a, b):
    out = [f'<rect x="0" y="{y}" width="960" height="{540 - y}" fill="{a}"/>']
    rows = 6
    for r in range(rows):
        y0 = y + (540 - y) * (r / rows) ** 1.25
        y1 = y + (540 - y) * ((r + 1) / rows) ** 1.25
        n = 14
        for c in range(-4, n + 4):
            if (r + c) % 2:
                continue
            def px(cc, yy):
                t = (yy - y) / (540 - y)
                return 480 + (cc * 960 / n - 480) * (0.6 + t)
            pts = f"{px(c, y0):.0f},{y0:.0f} {px(c + 1, y0):.0f},{y0:.0f} {px(c + 1, y1):.0f},{y1:.0f} {px(c, y1):.0f},{y1:.0f}"
            out.append(f'<polygon points="{pts}" fill="{b}"/>')
    return "".join(out)


def baseboard(y, color):
    return f'<rect x="0" y="{y - 10}" width="960" height="12" fill="{color}"/><rect x="0" y="{y - 10}" width="960" height="3" fill="#ffffff" opacity="0.3"/>'


def sparkle_dots(rng, n, color, area=(0, 0, 960, 360)):
    out = []
    for _ in range(n):
        x = rng.uniform(area[0], area[2])
        y = rng.uniform(area[1], area[3])
        out.append(f'<polygon points="{star(x, y, rng.uniform(3, 6), 0.3, 4)}" fill="{color}" opacity="0.5"/>')
    return "".join(out)


def home_studio():
    rng = random.Random(1)
    sky = '<linearGradient id="sky" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#2b1a5c"/><stop offset="1" stop-color="#ff8fb8"/></linearGradient>'
    wall = '<linearGradient id="wall" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#ffd3e4"/><stop offset="1" stop-color="#f7a9c9"/></linearGradient>'
    b = ['<rect width="960" height="540" fill="url(#wall)"/>']
    for yy in range(20, 380, 40):
        for xx in range(20 + (yy // 40 % 2) * 20, 960, 40):
            b.append(f'<circle cx="{xx}" cy="{yy}" r="3" fill="#ffffff" opacity="0.45"/>')
    b.append(window_frame(520, 70, 220, 200, "#ffffff", skyline(520, 70, 220, 200, rng), rng, bars=1))
    b.append('<rect x="500" y="60" width="30" height="230" rx="10" fill="#ff6fa8" opacity="0.85"/><rect x="730" y="60" width="30" height="230" rx="10" fill="#ff6fa8" opacity="0.85"/>')
    b.append('<rect x="490" y="52" width="280" height="10" rx="5" fill="url(#gold)"/>')
    # repisa con libros
    b.append('<rect x="70" y="150" width="170" height="10" rx="3" fill="#c98a5c"/>')
    for i, c in enumerate(["#b05cff", "#5fc6e0", "#ffc94d", "#ff4f9a", "#2fbf71"]):
        b.append(f'<rect x="{80 + i * 18}" y="{112 + (i % 2) * 6}" width="14" height="{38 - (i % 2) * 6}" fill="{c}"/>')
    b.append(f'<polygon points="{star(205, 128, 18)}" fill="url(#gold)"/>')
    b.append(floor_planks(380, "#d9a77a"))
    b.append(baseboard(382, "#ffffff"))
    b.append(sparkle_dots(rng, 14, "#ffffff"))
    return svg(960, 540, "".join(b), sky + wall)


def home_loft():
    rng = random.Random(2)
    sky = '<linearGradient id="sky" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#7ec8f0"/><stop offset="1" stop-color="#ffe2b8"/></linearGradient>'
    b = ['<rect width="960" height="540" fill="#b5593f"/>']
    for r in range(0, 20):
        y = r * 20
        off = 0 if r % 2 else 30
        for x in range(-30 + off, 960, 60):
            shade = mix("#c4664a", "#9e4a34", rng.random() * 0.6)
            b.append(f'<rect x="{x + 2}" y="{y + 2}" width="56" height="16" rx="2" fill="{shade}"/>')
    b.append(window_frame(330, 40, 420, 270, "#2b2b33", skyline(330, 40, 420, 270, rng, night=False), rng, night=False, bars=3))
    b.append('<rect x="330" y="170" width="420" height="6" fill="#2b2b33"/>')
    # tuberías y lámpara colgante
    b.append('<rect x="0" y="18" width="960" height="10" fill="#4a4a55"/><rect x="120" y="18" width="4" height="70" fill="#2b2b33"/>')
    b.append('<path d="M100 88 h44 l-8 -14 h-28 z" fill="#2b2b33"/><circle cx="122" cy="94" r="30" fill="url(#glow)"/>')
    b.append(tiles(390, "#8e8a96", "#9c98a4"))
    b.append(baseboard(392, "#4a4a55"))
    b.append(sparkle_dots(rng, 6, "#fff2b0", (330, 40, 750, 300)))
    return svg(960, 540, "".join(b), sky)


def home_villa():
    rng = random.Random(3)
    sky = ('<linearGradient id="sky" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#5fc6e0"/><stop offset="0.6" stop-color="#bdf0f5"/>'
           '<stop offset="0.62" stop-color="#1fa3b8"/><stop offset="1" stop-color="#2fbfcf"/></linearGradient>')
    wall = '<linearGradient id="wall" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#fffaf0"/><stop offset="1" stop-color="#f3e6d2"/></linearGradient>'
    b = ['<rect width="960" height="540" fill="url(#wall)"/>']

    def palms(x, y, w, h):
        out = [f'<ellipse cx="{x + w * 0.5}" cy="{y + h * 0.62}" rx="{w * 0.6}" ry="6" fill="#ffffff" opacity="0.5"/>']
        for px in (x + w * 0.2, x + w * 0.8):
            out.append(f'<path d="M{px} {y + h} Q{px + 8} {y + h * 0.6} {px - 4} {y + h * 0.35}" stroke="#8a5a3c" stroke-width="7" fill="none"/>')
            for a in range(0, 360, 60):
                ex = px - 4 + 40 * math.cos(math.radians(a))
                ey = y + h * 0.35 + 22 * math.sin(math.radians(a)) + 10
                out.append(f'<path d="M{px - 4} {y + h * 0.35} Q{(px - 4 + ex) / 2} {ey - 18} {ex:.0f} {ey:.0f}" stroke="#2fbf71" stroke-width="7" fill="none" stroke-linecap="round"/>')
        return "".join(out)

    for x in (150, 400, 650):
        b.append(window_frame(x, 50, 160, 300, "#ffffff", palms(x, 50, 160, 300), rng, night=False, arch=True))
        b.append(f'<path d="M{x - 8} 350 h176" stroke="#e6d6bd" stroke-width="12"/>')
    b.append(tiles(380, "#f2e0c4", "#e7cfa8"))
    b.append(baseboard(382, "#d8c3a0"))
    b.append('<path d="M0 0 h960 v16 h-960z" fill="#1fa3b8" opacity="0.6"/>')
    return svg(960, 540, "".join(b), sky + wall)


def home_penthouse():
    rng = random.Random(4)
    sky = '<linearGradient id="sky" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#0d0624"/><stop offset="1" stop-color="#5a2a8a"/></linearGradient>'
    marble = '<linearGradient id="marble" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#f4f0fa"/><stop offset="1" stop-color="#d9d0e8"/></linearGradient>'
    b = ['<rect width="960" height="540" fill="#24123a"/>']
    b.append(window_frame(40, 20, 880, 350, "#ffc94d", skyline(40, 20, 880, 350, rng, lit="#ffd6f0"), rng, bars=4))
    b.append('<circle cx="760" cy="80" r="28" fill="#fff6d8"/><circle cx="770" cy="74" r="26" fill="#130a2c" opacity="0.0"/>')
    b.append(f'<rect x="0" y="372" width="960" height="168" fill="url(#marble)"/>')
    for i in range(9):
        x = rng.uniform(0, 960)
        b.append(f'<path d="M{x:.0f} 380 q30 40 -10 80 t20 80" stroke="#c7bcd9" stroke-width="2" fill="none" opacity="0.7"/>')
    b.append('<rect x="0" y="372" width="960" height="6" fill="url(#gold)"/>')
    b.append('<ellipse cx="480" cy="470" rx="380" ry="50" fill="#ffffff" opacity="0.25"/>')
    # candelabro
    b.append('<rect x="477" y="0" width="6" height="40" fill="url(#gold)"/><ellipse cx="480" cy="52" rx="60" ry="14" fill="url(#gold)"/>')
    for i in range(-3, 4):
        b.append(f'<path d="M{480 + i * 16} 62 v{18 - abs(i) * 3}" stroke="#ffffff" stroke-width="3"/><circle cx="{480 + i * 16}" cy="{82 - abs(i) * 3}" r="4" fill="#e8f6ff"/>')
    b.append('<circle cx="480" cy="64" r="70" fill="url(#glow)" opacity="0.6"/>')
    b.append(sparkle_dots(rng, 20, "#fff2b0", (40, 20, 920, 200)))
    return svg(960, 540, "".join(b), sky + marble)


# ---------------------------------------------------------------- muebles

def sofa(color, legs="url(#gold)", w=300):
    c, d, l = color, dk(color, 0.22), lt(color, 0.25)
    b = f'''
<rect x="38" y="22" width="224" height="80" rx="30" fill="{c}" stroke="{LINE}" stroke-width="4"/>
<rect x="60" y="30" width="80" height="62" rx="20" fill="{l}" opacity="0.6"/><rect x="160" y="30" width="80" height="62" rx="20" fill="{l}" opacity="0.6"/>
<rect x="30" y="86" width="240" height="44" rx="16" fill="{c}" stroke="{LINE}" stroke-width="4"/>
<rect x="40" y="90" width="220" height="12" rx="6" fill="{l}" opacity="0.7"/>
<rect x="8" y="58" width="52" height="84" rx="24" fill="{d}" stroke="{LINE}" stroke-width="4"/>
<rect x="240" y="58" width="52" height="84" rx="24" fill="{d}" stroke="{LINE}" stroke-width="4"/>
<polygon points="{star(110, 70, 22)}" fill="url(#gold)" stroke="{LINE}" stroke-width="3"/>
<rect x="28" y="140" width="12" height="22" rx="3" fill="{legs}"/><rect x="260" y="140" width="12" height="22" rx="3" fill="{legs}"/>'''
    return svg(w, 166, b)


def rug_round(color):
    b = f'''<ellipse cx="150" cy="50" rx="146" ry="44" fill="{dk(color, 0.15)}"/>
<ellipse cx="150" cy="46" rx="140" ry="40" fill="{color}"/>
<ellipse cx="150" cy="46" rx="104" ry="29" fill="none" stroke="{lt(color, 0.5)}" stroke-width="6"/>
<ellipse cx="150" cy="46" rx="62" ry="17" fill="{lt(color, 0.3)}"/>'''
    return svg(300, 96, b)


def rug_star():
    b = f'''<ellipse cx="150" cy="50" rx="146" ry="44" fill="#4a2160"/>
<ellipse cx="150" cy="46" rx="140" ry="40" fill="#6a2f8a"/>
<g transform="translate(150 46) scale(1 0.3)"><polygon points="{star(0, 0, 120)}" fill="url(#gold)"/></g>
<ellipse cx="150" cy="46" rx="140" ry="40" fill="none" stroke="#ffc94d" stroke-width="4" stroke-dasharray="6 8"/>'''
    return svg(300, 96, b)


def pot(x, y, w, h, color="url(#gold)"):
    return f'<path d="M{x} {y} h{w} l-{w * 0.12} {h} h-{w * 0.76} z" fill="{color}" stroke="{LINE}" stroke-width="4" stroke-linejoin="round"/><rect x="{x - 4}" y="{y - 8}" width="{w + 8}" height="12" rx="4" fill="{color}" stroke="{LINE}" stroke-width="4"/>'


def plant_monstera():
    leaves = []
    for (cx, cy, rx, ry, rot) in [(60, 120, 46, 30, -40), (140, 110, 50, 32, 35), (100, 70, 44, 34, 0), (50, 60, 36, 26, -60), (150, 55, 36, 26, 55)]:
        leaves.append(f'<ellipse cx="{cx}" cy="{cy}" rx="{rx}" ry="{ry}" transform="rotate({rot} {cx} {cy})" fill="#2fbf71" stroke="{LINE}" stroke-width="4"/>')
        leaves.append(f'<path d="M{cx - rx * 0.6} {cy} L{cx + rx * 0.6} {cy}" transform="rotate({rot} {cx} {cy})" stroke="#1e8a50" stroke-width="3"/>')
    b = '<path d="M100 200 V100 M100 170 L60 120 M100 160 L140 110 M100 140 L50 60 M100 140 L150 55" stroke="#1e8a50" stroke-width="5"/>' + "".join(leaves) + pot(62, 190, 76, 70, "#ffffff")
    return svg(200, 264, b)


def plant_palm():
    b = ['<path d="M100 230 C96 170 104 120 100 60" stroke="#8a5a3c" stroke-width="10" fill="none"/>']
    for a in range(-150, 40, 30):
        ex = 100 + 90 * math.cos(math.radians(a))
        ey = 60 + 60 * math.sin(math.radians(a)) + 30
        b.append(f'<path d="M100 60 Q{(100 + ex) / 2:.0f} {ey - 50:.0f} {ex:.0f} {ey:.0f}" stroke="#2fbf71" stroke-width="12" fill="none" stroke-linecap="round"/>')
        b.append(f'<path d="M100 60 Q{(100 + ex) / 2:.0f} {ey - 50:.0f} {ex:.0f} {ey:.0f}" stroke="#7ee0a3" stroke-width="3" fill="none" stroke-linecap="round"/>')
    b.append(pot(58, 226, 84, 80))
    return svg(200, 310, "".join(b))


def lamp_floor():
    b = f'''<circle cx="70" cy="60" r="70" fill="url(#glow)"/>
<rect x="66" y="70" width="8" height="250" fill="url(#gold)" stroke="{LINE}" stroke-width="2"/>
<path d="M30 80 L50 20 H90 L110 80 Z" fill="#fff4e0" stroke="{LINE}" stroke-width="4" stroke-linejoin="round"/>
<ellipse cx="70" cy="324" rx="36" ry="9" fill="url(#gold)" stroke="{LINE}" stroke-width="3"/>'''
    return svg(140, 336, b)


def lamp_star():
    b = f'''<circle cx="80" cy="80" r="80" fill="url(#glow)"/>
<polygon points="{star(80, 80, 62)}" fill="none" stroke="#ff4f9a" stroke-width="16" stroke-linejoin="round" opacity="0.35"/>
<polygon points="{star(80, 80, 62)}" fill="none" stroke="#ffd0e6" stroke-width="6" stroke-linejoin="round"/>
<rect x="76" y="140" width="8" height="170" fill="#2b2b33"/>
<ellipse cx="80" cy="312" rx="34" ry="9" fill="#2b2b33"/>'''
    return svg(160, 324, b)


def art_poster():
    b = f'''<rect x="4" y="4" width="152" height="192" rx="6" fill="url(#gold)" stroke="{LINE}" stroke-width="4"/>
<rect x="18" y="18" width="124" height="164" fill="#ff8fb8"/>
<circle cx="80" cy="80" r="30" fill="#4a2160"/><path d="M30 182 Q80 100 130 182 Z" fill="#4a2160"/>
<polygon points="{star(118, 44, 16)}" fill="#fff2b0"/><polygon points="{star(40, 140, 8, 0.3, 4)}" fill="#fff"/>'''
    return svg(160, 200, b)


def art_mirror():
    b = f'''<ellipse cx="80" cy="110" rx="76" ry="106" fill="url(#gold)" stroke="{LINE}" stroke-width="4"/>
<ellipse cx="80" cy="110" rx="60" ry="88" fill="#d8f1ff"/>
<path d="M40 70 L70 40 M45 100 L95 50" stroke="#ffffff" stroke-width="8" stroke-linecap="round" opacity="0.8"/>
<polygon points="{star(80, 10, 14)}" fill="url(#gold)" stroke="{LINE}" stroke-width="2"/>'''
    return svg(160, 220, b)


def art_neon():
    heart = "M80 140 C10 90 20 30 60 30 C72 30 80 40 80 50 C80 40 88 30 100 30 C140 30 150 90 80 140 Z"
    b = f'''<rect x="4" y="4" width="152" height="152" rx="18" fill="#1a0b2a" stroke="{LINE}" stroke-width="4"/>
<path d="{heart}" fill="none" stroke="#ff4f9a" stroke-width="16" opacity="0.35"/>
<path d="{heart}" fill="none" stroke="#ffd0e6" stroke-width="5"/>'''
    return svg(160, 160, b)


def vanity():
    bulbs = "".join(f'<circle cx="{110 + 70 * math.cos(math.radians(a))}" cy="{90 + 76 * math.sin(math.radians(a))}" r="7" fill="#fff6d8" stroke="{LINE}" stroke-width="2"/>' for a in range(180, 361, 30))
    b = f'''<rect x="40" y="20" width="140" height="150" rx="66" fill="url(#gold)" stroke="{LINE}" stroke-width="4"/>
<rect x="54" y="34" width="112" height="128" rx="54" fill="#d8f1ff"/>
<path d="M80 70 L110 44" stroke="#fff" stroke-width="7" stroke-linecap="round"/>{bulbs}
<rect x="10" y="168" width="200" height="40" rx="10" fill="#ff8fb8" stroke="{LINE}" stroke-width="4"/>
<rect x="20" y="206" width="12" height="70" fill="url(#gold)"/><rect x="188" y="206" width="12" height="70" fill="url(#gold)"/>
<rect x="34" y="150" width="14" height="20" rx="3" fill="#b05cff"/><rect x="54" y="156" width="10" height="14" rx="3" fill="#ff4f9a"/>
<circle cx="170" cy="160" r="10" fill="#5fc6e0"/>'''
    return svg(220, 280, b)


def piano():
    b = f'''<path d="M20 60 Q20 20 80 20 H200 Q260 20 270 80 Q280 120 240 130 H20 Z" fill="#fbfbff" stroke="{LINE}" stroke-width="4"/>
<path d="M40 40 L220 30" stroke="#e8e4f2" stroke-width="10" stroke-linecap="round"/>
<rect x="20" y="126" width="230" height="26" fill="#ffffff" stroke="{LINE}" stroke-width="4"/>
{"".join(f'<rect x="{26 + i * 14}" y="128" width="8" height="14" fill="#25202e"/>' for i in range(16))}
<rect x="36" y="150" width="12" height="70" fill="url(#gold)"/><rect x="220" y="150" width="12" height="70" fill="url(#gold)"/>
<path d="M120 60 L190 8" stroke="{LINE}" stroke-width="4"/>
<polygon points="{star(250, 40, 14)}" fill="url(#gold)"/>'''
    return svg(290, 224, b)


def aquarium():
    fish = "".join(f'<path d="M{x} {y} q14 -10 28 0 q-14 10 -28 0 z M{x + 28} {y} l10 -7 v14 z" fill="{c}"/>' for x, y, c in [(50, 60, "#ff9f43"), (130, 90, "#ff4f9a"), (90, 120, "#ffc94d")])
    b = f'''<rect x="10" y="10" width="220" height="150" rx="10" fill="#7fd8f0" stroke="{LINE}" stroke-width="5"/>
<rect x="10" y="10" width="220" height="24" fill="#bff0ff"/>
{fish}
<path d="M40 160 q10 -50 0 -80 M60 160 q-10 -40 6 -70 M190 160 q12 -40 -2 -70" stroke="#2fbf71" stroke-width="6" fill="none"/>
<circle cx="170" cy="70" r="5" fill="#fff" opacity="0.8"/><circle cx="176" cy="50" r="3" fill="#fff" opacity="0.8"/>
<rect x="0" y="160" width="240" height="18" rx="4" fill="url(#gold)" stroke="{LINE}" stroke-width="4"/>
<rect x="16" y="176" width="208" height="70" fill="#4a2160" stroke="{LINE}" stroke-width="4"/>
<polygon points="{star(120, 210, 16)}" fill="url(#gold)"/>'''
    return svg(240, 250, b)


# ---------------------------------------------------------------- mascotas

def eyes(lx, rx, y, r=11):
    out = []
    for x in (lx, rx):
        out.append(f'<ellipse cx="{x}" cy="{y}" rx="{r}" ry="{r * 1.15}" fill="#2a1630"/>')
        out.append(f'<circle cx="{x + r * 0.35}" cy="{y - r * 0.4}" r="{r * 0.38}" fill="#ffffff"/>')
        out.append(f'<circle cx="{x - r * 0.35}" cy="{y + r * 0.4}" r="{r * 0.18}" fill="#ffffff"/>')
    return "".join(out)


def blush(lx, rx, y):
    return f'<ellipse cx="{lx}" cy="{y}" rx="12" ry="7" fill="#ff8fb8" opacity="0.7"/><ellipse cx="{rx}" cy="{y}" rx="12" ry="7" fill="#ff8fb8" opacity="0.7"/>'


def pet_cat():
    c, d = "#f2f2f6", "#c9c6d6"
    b = f'''<ellipse cx="120" cy="250" rx="80" ry="10" fill="#000" opacity="0.18"/>
<path d="M190 210 Q240 180 220 120" stroke="{LINE}" stroke-width="22" fill="none" stroke-linecap="round"/>
<path d="M190 210 Q240 180 220 120" stroke="{c}" stroke-width="14" fill="none" stroke-linecap="round"/>
<ellipse cx="130" cy="200" rx="70" ry="52" fill="{c}" stroke="{LINE}" stroke-width="4"/>
<ellipse cx="95" cy="244" rx="18" ry="10" fill="{c}" stroke="{LINE}" stroke-width="4"/><ellipse cx="150" cy="246" rx="18" ry="10" fill="{c}" stroke="{LINE}" stroke-width="4"/>
<polygon points="48,70 62,20 96,56" fill="{c}" stroke="{LINE}" stroke-width="4" stroke-linejoin="round"/><polygon points="60,58 66,34 84,54" fill="#ffb3cf"/>
<polygon points="152,56 186,20 196,70" fill="{c}" stroke="{LINE}" stroke-width="4" stroke-linejoin="round"/><polygon points="160,54 180,34 186,60" fill="#ffb3cf"/>
<ellipse cx="122" cy="104" rx="80" ry="66" fill="{c}" stroke="{LINE}" stroke-width="4"/>
<path d="M110 50 q12 10 24 0" stroke="{d}" stroke-width="5" fill="none"/>
{eyes(92, 152, 104, 13)}{blush(74, 170, 128)}
<path d="M116 122 l6 6 l6 -6 z" fill="#ff8fb8"/><path d="M110 134 q12 10 24 0" stroke="{LINE}" stroke-width="3" fill="none"/>
<path d="M60 124 h-28 M62 134 l-26 8 M184 124 h28 M182 134 l26 8" stroke="{LINE}" stroke-width="2"/>
<path d="M90 160 q32 14 64 0" stroke="#ff4f9a" stroke-width="8" fill="none"/><polygon points="{star(122, 172, 10)}" fill="url(#gold)"/>'''
    return svg(250, 264, b)


def pet_dog():
    c, d = "#f4c27a", "#d9974a"
    fluff = "".join(f'<circle cx="{120 + 78 * math.cos(math.radians(a)):.0f}" cy="{112 + 70 * math.sin(math.radians(a)):.0f}" r="20" fill="{c}" stroke="{LINE}" stroke-width="4"/>' for a in range(0, 360, 30))
    b = f'''<ellipse cx="125" cy="252" rx="82" ry="10" fill="#000" opacity="0.18"/>
<ellipse cx="128" cy="205" rx="70" ry="50" fill="{c}" stroke="{LINE}" stroke-width="4"/>
<circle cx="196" cy="170" r="22" fill="{c}" stroke="{LINE}" stroke-width="4"/>
<ellipse cx="95" cy="248" rx="18" ry="10" fill="{c}" stroke="{LINE}" stroke-width="4"/><ellipse cx="155" cy="248" rx="18" ry="10" fill="{c}" stroke="{LINE}" stroke-width="4"/>
{fluff}
<circle cx="120" cy="112" r="74" fill="{c}"/>
<path d="M60 60 Q50 20 80 36 Q90 50 88 64 Z" fill="{d}" stroke="{LINE}" stroke-width="4"/><path d="M180 60 Q190 20 160 36 Q150 50 152 64 Z" fill="{d}" stroke="{LINE}" stroke-width="4"/>
<ellipse cx="120" cy="132" rx="34" ry="24" fill="#fff4e0"/>
{eyes(90, 150, 104, 13)}{blush(70, 170, 130)}
<ellipse cx="120" cy="122" rx="10" ry="7" fill="#2a1630"/><path d="M106 136 q14 12 28 0" stroke="{LINE}" stroke-width="3" fill="none"/>
<path d="M114 140 q6 14 12 0" fill="#ff6f8f"/>
<path d="M96 40 l12 10 l12 -10 l12 10 l12 -10" stroke="none"/><polygon points="{star(160, 50, 14)}" fill="#ff4f9a" stroke="{LINE}" stroke-width="2"/>'''
    return svg(250, 266, b)


def pet_bunny():
    c = "#ffffff"
    b = f'''<ellipse cx="120" cy="256" rx="70" ry="9" fill="#000" opacity="0.18"/>
<ellipse cx="80" cy="60" rx="20" ry="58" transform="rotate(-12 80 60)" fill="{c}" stroke="{LINE}" stroke-width="4"/><ellipse cx="80" cy="64" rx="9" ry="42" transform="rotate(-12 80 64)" fill="#ffb3cf"/>
<ellipse cx="158" cy="60" rx="20" ry="58" transform="rotate(14 158 60)" fill="{c}" stroke="{LINE}" stroke-width="4"/><ellipse cx="158" cy="64" rx="9" ry="42" transform="rotate(14 158 64)" fill="#ffb3cf"/>
<ellipse cx="124" cy="210" rx="66" ry="50" fill="{c}" stroke="{LINE}" stroke-width="4"/>
<circle cx="186" cy="226" r="16" fill="{c}" stroke="{LINE}" stroke-width="4"/>
<ellipse cx="120" cy="140" rx="64" ry="54" fill="{c}" stroke="{LINE}" stroke-width="4"/>
{eyes(96, 146, 138, 11)}{blush(80, 162, 160)}
<path d="M114 156 l7 6 l7 -6 z" fill="#ff8fb8"/><path d="M121 162 v8 M108 172 q13 8 26 0" stroke="{LINE}" stroke-width="3" fill="none"/>
<polygon points="{star(170, 100, 14)}" fill="url(#gold)" stroke="{LINE}" stroke-width="2"/>'''
    return svg(240, 268, b)


def pet_parrot():
    b = f'''<rect x="40" y="226" width="160" height="12" rx="6" fill="#8a5a3c"/>
<path d="M110 200 L90 260 L120 262 L130 206 Z" fill="#1fa3b8" stroke="{LINE}" stroke-width="4"/>
<ellipse cx="120" cy="160" rx="54" ry="66" fill="#ff4f4f" stroke="{LINE}" stroke-width="4"/>
<path d="M82 150 Q60 200 100 214 Q110 180 104 150 Z" fill="#ffc94d" stroke="{LINE}" stroke-width="4"/>
<path d="M86 176 Q74 200 100 210" stroke="#1fa3b8" stroke-width="8" fill="none"/>
<circle cx="120" cy="84" r="48" fill="#ff4f4f" stroke="{LINE}" stroke-width="4"/>
<path d="M120 40 q-6 -26 10 -34 q-2 20 6 30" fill="#ffc94d" stroke="{LINE}" stroke-width="3"/>
<ellipse cx="108" cy="84" rx="22" ry="20" fill="#ffffff"/>
{eyes(108, 108, 82, 9)}
<path d="M146 76 Q182 84 160 116 Q150 106 140 104 Z" fill="#3a2a2a" stroke="{LINE}" stroke-width="3"/>
<path d="M104 228 l-6 12 M116 228 l4 12" stroke="{LINE}" stroke-width="4"/>'''
    return svg(240, 268, b)


def pet_pig():
    c, d = "#ffb3cf", "#ff8fb8"
    b = f'''<ellipse cx="124" cy="250" rx="80" ry="10" fill="#000" opacity="0.18"/>
<ellipse cx="128" cy="196" rx="80" ry="56" fill="{c}" stroke="{LINE}" stroke-width="4"/>
<path d="M206 190 q20 -6 12 -20 q-10 -6 -6 8" stroke="{LINE}" stroke-width="4" fill="none"/>
<rect x="76" y="232" width="22" height="22" rx="8" fill="{d}" stroke="{LINE}" stroke-width="4"/><rect x="156" y="232" width="22" height="22" rx="8" fill="{d}" stroke="{LINE}" stroke-width="4"/>
<polygon points="58,74 70,30 102,62" fill="{d}" stroke="{LINE}" stroke-width="4" stroke-linejoin="round"/><polygon points="146,62 178,30 190,74" fill="{d}" stroke="{LINE}" stroke-width="4" stroke-linejoin="round"/>
<ellipse cx="124" cy="112" rx="72" ry="62" fill="{c}" stroke="{LINE}" stroke-width="4"/>
{eyes(94, 154, 100, 11)}{blush(72, 176, 128)}
<ellipse cx="124" cy="134" rx="26" ry="18" fill="{d}" stroke="{LINE}" stroke-width="4"/>
<ellipse cx="116" cy="134" rx="5" ry="7" fill="{LINE}"/><ellipse cx="132" cy="134" rx="5" ry="7" fill="{LINE}"/>
<path d="M96 64 l28 -18 l28 18" stroke="none"/><polygon points="{star(124, 52, 16)}" fill="url(#gold)" stroke="{LINE}" stroke-width="2"/>'''
    return svg(250, 264, b)


def main():
    for name, fn in [("studio", home_studio), ("loft", home_loft), ("villa", home_villa), ("penthouse", home_penthouse)]:
        save(fn(), f"art/home/{name}.png", width=1280)
    decor = {
        "sofa_pink": sofa("#ff6fa8"), "sofa_teal": sofa("#1fa3b8"), "sofa_velvet": sofa("#7a2fa0"),
        "rug_pink": rug_round("#ff8fb8"), "rug_star": rug_star(),
        "plant_monstera": plant_monstera(), "plant_palm": plant_palm(),
        "lamp_floor": lamp_floor(), "lamp_star": lamp_star(),
        "art_poster": art_poster(), "art_mirror": art_mirror(), "art_neon": art_neon(),
        "special_vanity": vanity(), "special_piano": piano(), "special_aquarium": aquarium(),
    }
    for name, text in decor.items():
        save(text, f"art/decor/{name}.png", height=400)
    for name, fn in [("cat", pet_cat), ("dog", pet_dog), ("bunny", pet_bunny), ("parrot", pet_parrot), ("pig", pet_pig)]:
        save(fn(), f"art/pets/{name}.png", height=360)


if __name__ == "__main__":
    main()
