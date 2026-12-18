"""Dibuja las piezas glam de la interfaz (art/ui/*.png) con SVG + cairosvg.

- Botones tipo pastilla brillante con borde dorado y estrellitas en las puntas,
  uno por color y estado (normal, hover, pressed) + uno apagado (disabled).
- Marcos de tarjeta: crema con doble borde dorado y estrellas en las esquinas,
  y vidrio ciruela con borde dorado.
- Íconos sueltos: estrella dorada y destello.

Las piezas son "9-patch": las esquinas (con las estrellas) no se estiran;
UI.gd usa los mismos márgenes (BTN_MARGIN, FRAME_MARGIN).

Uso: python3 tools/make_ui.py
"""
import math
import os

import cairosvg

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "art", "ui")

# Colores de los botones (deben coincidir con UI.BUTTON_TEXTURES)
BUTTONS = {
    "pink": "#ff4f9a",
    "purple": "#b05cff",
    "teal": "#1fa3b8",
    "green": "#2fbf71",
    "plum": "#4a2160",
    "gold": "#f0a326",
}
GOLD_HI, GOLD, GOLD_LO = "#fff2b0", "#ffc94d", "#c98a1c"

BTN_W, BTN_H = 180, 78
FRAME = 120


def mix(a, b, t):
    a = [int(a[i:i + 2], 16) for i in (1, 3, 5)]
    b = [int(b[i:i + 2], 16) for i in (1, 3, 5)]
    return "#" + "".join("%02x" % round(x + (y - x) * t) for x, y in zip(a, b))


def lighter(c, t):
    return mix(c, "#ffffff", t)


def darker(c, t):
    return mix(c, "#000000", t)


def star(cx, cy, r, inner=0.28, points=4, rot=-90):
    """Estrella de `points` puntas (4 = destello)."""
    pts = []
    for i in range(points * 2):
        rr = r if i % 2 == 0 else r * inner
        a = math.radians(rot + i * 180 / points)
        pts.append("%.2f,%.2f" % (cx + rr * math.cos(a), cy + rr * math.sin(a)))
    return " ".join(pts)


def gold_defs():
    return f"""
    <linearGradient id="gold" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0" stop-color="{GOLD_HI}"/><stop offset="0.45" stop-color="{GOLD}"/>
      <stop offset="1" stop-color="{GOLD_LO}"/></linearGradient>
    <radialGradient id="glow"><stop offset="0" stop-color="#fffbe6" stop-opacity="0.95"/>
      <stop offset="1" stop-color="#fff3b0" stop-opacity="0"/></radialGradient>"""


def sparkle(cx, cy, r, color="url(#gold)"):
    return (f'<circle cx="{cx}" cy="{cy}" r="{r * 1.1:.1f}" fill="url(#glow)"/>'
            f'<polygon points="{star(cx, cy, r)}" fill="{color}" stroke="#fff8d8" stroke-width="0.8"/>')


def button_svg(base, state):
    """Pastilla: cuerpo con degradado, banda 3D abajo, brillo arriba, borde dorado y estrellas."""
    disabled = state == "disabled"
    if disabled:
        base = "#9c86a8"
    if state == "hover":
        base = lighter(base, 0.12)
    drop = 0 if state == "pressed" else 6        # banda 3D (se hunde al apretar)
    top = 4 + (6 - drop)
    x0, x1 = 4, BTN_W - 4
    y0, y1 = top, top + 62
    r = (y1 - y0) / 2
    hi, lo = lighter(base, 0.3), darker(base, 0.08)
    if state == "pressed":
        hi, lo = base, darker(base, 0.3)
    edge = "#d9cfe0" if disabled else "url(#gold)"
    stars = ""
    if not disabled:
        stars = (sparkle(x0 + 20, (y0 + y1) / 2 - 3, 8.5) + sparkle(x0 + 31, y1 - 13, 3.6)
                 + sparkle(x1 - 20, (y0 + y1) / 2 - 3, 8.5) + sparkle(x1 - 31, y0 + 14, 3.6))
    return f"""<svg xmlns="http://www.w3.org/2000/svg" width="{BTN_W}" height="{BTN_H}">
  <defs>{gold_defs()}
    <linearGradient id="body" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0" stop-color="{hi}"/><stop offset="1" stop-color="{lo}"/></linearGradient>
    <linearGradient id="gloss" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0" stop-color="#ffffff" stop-opacity="0.55"/>
      <stop offset="1" stop-color="#ffffff" stop-opacity="0.04"/></linearGradient>
  </defs>
  <rect x="{x0 + 1}" y="{y0 + drop + 1}" width="{x1 - x0 - 2}" height="{y1 - y0}" rx="{r}" fill="#000" opacity="0.28"/>
  <rect x="{x0}" y="{y0 + drop * 0.5}" width="{x1 - x0}" height="{y1 - y0 + drop * 0.5}" rx="{r}" fill="{darker(base, 0.42)}"/>
  <rect x="{x0}" y="{y0}" width="{x1 - x0}" height="{y1 - y0}" rx="{r}" fill="url(#body)"/>
  <rect x="{x0 + 10}" y="{y0 + 5}" width="{x1 - x0 - 20}" height="{(y1 - y0) * 0.42:.1f}" rx="{r * 0.42:.1f}" fill="url(#gloss)"/>
  <rect x="{x0 + 4}" y="{y0 + 4}" width="{x1 - x0 - 8}" height="{y1 - y0 - 8}" rx="{r - 4}" fill="none" stroke="#ffffff" stroke-opacity="0.45" stroke-width="1.2"/>
  <rect x="{x0 + 1.5}" y="{y0 + 1.5}" width="{x1 - x0 - 3}" height="{y1 - y0 - 3}" rx="{r - 1.5}" fill="none" stroke="{edge}" stroke-width="3"/>
  {stars}
</svg>"""


def frame_svg(kind):
    """Marco 9-patch: crema con doble borde dorado o vidrio ciruela; estrella en cada esquina."""
    s = FRAME
    if kind == "cream":
        fill = '<linearGradient id="fill" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#fffaf3"/><stop offset="1" stop-color="#ffeef6"/></linearGradient>'
        inner = "#f3b8d2"
    else:
        fill = '<linearGradient id="fill" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#4a1d5e"/><stop offset="1" stop-color="#2a0e3a"/></linearGradient>'
        inner = "#ff8fc4"
    stars = "".join(sparkle(x, y, 11) for x, y in [(15, 15), (s - 15, 15), (15, s - 15), (s - 15, s - 15)])
    return f"""<svg xmlns="http://www.w3.org/2000/svg" width="{s}" height="{s}">
  <defs>{gold_defs()}{fill}</defs>
  <rect x="9" y="12" width="{s - 18}" height="{s - 18}" rx="26" fill="#000" opacity="0.3"/>
  <rect x="8" y="8" width="{s - 16}" height="{s - 16}" rx="26" fill="url(#fill)"/>
  <rect x="9.5" y="9.5" width="{s - 19}" height="{s - 19}" rx="24.5" fill="none" stroke="url(#gold)" stroke-width="3.5"/>
  <rect x="16" y="16" width="{s - 32}" height="{s - 32}" rx="18" fill="none" stroke="{inner}" stroke-width="1.6" stroke-opacity="0.8"/>
  {stars}
</svg>"""


def icon_svg(kind, size=64):
    c = size / 2
    if kind == "star":
        body = f'<polygon points="{star(c, c + 2, c - 4, 0.45, 5)}" fill="url(#gold)" stroke="{GOLD_LO}" stroke-width="2" stroke-linejoin="round"/>'
        body += f'<polygon points="{star(c - 6, c - 5, 6, 0.3)}" fill="#ffffff" opacity="0.8"/>'
    else:
        body = f'<circle cx="{c}" cy="{c}" r="{c * 0.7}" fill="url(#glow)"/>'
        body += f'<polygon points="{star(c, c, c - 2, 0.18)}" fill="#ffffff"/>'
    return f'<svg xmlns="http://www.w3.org/2000/svg" width="{size}" height="{size}"><defs>{gold_defs()}</defs>{body}</svg>'


# Íconos del menú (dorados, 44 px): una figura simple y clara por sección.
NAV_ICONS = {
    "map": '<path d="M22 4c-7 0-12 5-12 12 0 9 12 22 12 22s12-13 12-22c0-7-5-12-12-12z" {f}/><circle cx="22" cy="16" r="4.5" fill="#4a2160"/>',
    "story": '<path d="M5 9c6-2 12-1 17 3 5-4 11-5 17-3v26c-6-2-12-1-17 3-5-4-11-5-17-3z" {f}/><path d="M22 12v26" stroke="#4a2160" stroke-width="2"/>',
    "contest": '<path d="M12 5h20v8c0 7-4 12-10 12S12 20 12 13z" {f}/><path d="M12 8H5c0 7 3 10 8 10M32 8h7c0 7-3 10-8 10" fill="none" stroke="url(#gold)" stroke-width="3"/><rect x="19" y="25" width="6" height="7" {f}/><rect x="12" y="32" width="20" height="6" rx="2" {f}/>',
    "wardrobe": '<path d="M22 6a4 4 0 1 1 4 4c-2 1-4 2-4 4l17 12c2 2 1 5-2 5H7c-3 0-4-3-2-5l17-12" fill="none" stroke="url(#gold)" stroke-width="3.5" stroke-linecap="round" stroke-linejoin="round"/>',
    "shop": '<path d="M8 15h28l-3 24H11z" {f}/><path d="M15 17v-5a7 7 0 0 1 14 0v5" fill="none" stroke="url(#gold)" stroke-width="3"/>',
    "dates": '<path d="M22 38S5 27 5 15a8.5 8.5 0 0 1 17-3 8.5 8.5 0 0 1 17 3c0 12-17 23-17 23z" {f}/>',
    "ranking": '<path d="M5 34l3-22 8 9 6-14 6 14 8-9 3 22z" {f}/><rect x="5" y="34" width="34" height="5" rx="2" {f}/>',
    "profile": '<polygon points="{star}" {f}/>',
    "life": '<path d="M22 5L4 21h5v17h10V28h6v10h10V21h5z" {f}/><path d="M22 14l1.6 3.3 3.6.5-2.6 2.5.6 3.6-3.2-1.7-3.2 1.7.6-3.6-2.6-2.5 3.6-.5z" fill="#4a2160"/>',
    "feed": '<rect x="11" y="3" width="22" height="38" rx="5" {f}/><rect x="14" y="8" width="16" height="26" rx="2" fill="#4a2160"/><path d="M22 29s-6-3.6-6-7.5a3 3 0 0 1 6-1 3 3 0 0 1 6 1c0 3.9-6 7.5-6 7.5z" fill="#ff8fb8"/>',
}


def nav_icon_svg(kind):
    f = 'fill="url(#gold)" stroke="#fff3c4" stroke-width="1" stroke-linejoin="round"'
    body = NAV_ICONS[kind].replace("{f}", f).replace("{star}", star(22, 23, 19, 0.45, 5))
    return f'<svg xmlns="http://www.w3.org/2000/svg" width="44" height="44"><defs>{gold_defs()}</defs>{body}</svg>'


def save(svg, name):
    cairosvg.svg2png(bytestring=svg.encode(), write_to=os.path.join(OUT, name))
    print("art/ui/" + name)


def main():
    os.makedirs(OUT, exist_ok=True)
    for name, color in BUTTONS.items():
        for state in ("normal", "hover", "pressed"):
            save(button_svg(color, state), f"btn_{name}_{state}.png")
    save(button_svg("#9c86a8", "disabled"), "btn_disabled.png")
    save(frame_svg("cream"), "frame_cream.png")
    save(frame_svg("plum"), "frame_plum.png")
    save(icon_svg("star"), "star.png")
    save(icon_svg("sparkle", 48), "sparkle.png")
    for kind in NAV_ICONS:
        save(nav_icon_svg(kind), f"nav_{kind}.png")


if __name__ == "__main__":
    main()
