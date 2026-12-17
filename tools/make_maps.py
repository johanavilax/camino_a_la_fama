"""Genera los mapas ilustrados de cada ciudad (art/src/map_*.svg -> art/map/*.png)
y guarda la posición de cada lugar en data/locations.json (campo "map": [x, y] en 0..1).

Uso: python3 tools/make_maps.py
"""
import json
import math
import os
import random

import cairosvg

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
W, H = 1920, 1080

SEA_TOP, SEA_BOT = "#8fdbe9", "#4fb0d0"
SAND = "#f6dfaa"
LAND = "#e8f0cf"
PARK = "#bfe0a0"
PARK_DARK = "#a8d28a"
ROAD_EDGE = "#e2cfb4"
ROAD = "#fffaf1"
BUILD = ["#f9c6d6", "#dccbf3", "#fde0b6", "#c8e7f2", "#f6d2e4", "#e7d9f7", "#ffe9c9"]


# ---------------------------------------------------------------- geometry
def catmull(points, closed=True, samples=10):
    pts = list(points)
    n = len(pts)
    out = []
    rng = range(n) if closed else range(n - 1)
    for i in rng:
        p0 = pts[(i - 1) % n] if closed or i > 0 else pts[0]
        p1 = pts[i]
        p2 = pts[(i + 1) % n]
        p3 = pts[(i + 2) % n] if closed or i + 2 < n else pts[-1]
        for s in range(samples):
            t = s / samples
            t2, t3 = t * t, t * t * t
            x = 0.5 * ((2 * p1[0]) + (-p0[0] + p2[0]) * t + (2 * p0[0] - 5 * p1[0] + 4 * p2[0] - p3[0]) * t2 + (-p0[0] + 3 * p1[0] - 3 * p2[0] + p3[0]) * t3)
            y = 0.5 * ((2 * p1[1]) + (-p0[1] + p2[1]) * t + (2 * p0[1] - 5 * p1[1] + 4 * p2[1] - p3[1]) * t2 + (-p0[1] + 3 * p1[1] - 3 * p2[1] + p3[1]) * t3)
            out.append((x, y))
    if not closed:
        out.append(pts[-1])
    return out


def path_d(pts, closed=True):
    d = "M%.1f,%.1f " % pts[0] + " ".join("L%.1f,%.1f" % p for p in pts[1:])
    return d + (" Z" if closed else "")


def inside(pt, poly):
    x, y = pt
    c = False
    j = len(poly) - 1
    for i in range(len(poly)):
        xi, yi = poly[i]
        xj, yj = poly[j]
        if (yi > y) != (yj > y) and x < (xj - xi) * (y - yi) / (yj - yi + 1e-9) + xi:
            c = not c
        j = i
    return c


def dist_to_pts(pt, pts):
    return min(math.hypot(pt[0] - p[0], pt[1] - p[1]) for p in pts)


# ---------------------------------------------------------------- pieces
def tree(x, y, r, col="#7cc26f", dark="#5aa457"):
    return (f'<ellipse cx="{x:.0f}" cy="{y + r * 0.85:.0f}" rx="{r * 0.9:.0f}" ry="{r * 0.35:.0f}" fill="#000" opacity="0.10"/>'
            f'<circle cx="{x:.0f}" cy="{y:.0f}" r="{r:.0f}" fill="{dark}"/>'
            f'<circle cx="{x - r * 0.18:.0f}" cy="{y - r * 0.2:.0f}" r="{r * 0.78:.0f}" fill="{col}"/>'
            f'<circle cx="{x - r * 0.35:.0f}" cy="{y - r * 0.4:.0f}" r="{r * 0.28:.0f}" fill="#fff" opacity="0.25"/>')


def palm(x, y, s=1.0):
    g = f'<g transform="translate({x:.0f},{y:.0f}) scale({s:.2f})">'
    g += '<ellipse cx="6" cy="4" rx="22" ry="7" fill="#000" opacity="0.10"/>'
    g += '<path d="M0,0 C-2,-20 2,-40 8,-56" stroke="#a07850" stroke-width="6" fill="none" stroke-linecap="round"/>'
    for a in (-160, -120, -60, -20, 20):
        r = math.radians(a)
        ex, ey = 8 + math.cos(r) * 34, -56 + math.sin(r) * 18 + 10
        g += f'<path d="M8,-56 Q{8 + math.cos(r) * 20:.0f},{-70 + math.sin(r) * 10:.0f} {ex:.0f},{ey:.0f}" stroke="#4fae5f" stroke-width="9" fill="none" stroke-linecap="round"/>'
    return g + "</g>"


def block(x, y, w, h, col, floors=1):
    """Edificio pequeño en 2.5D: techo claro y fachada más oscura."""
    depth = 10 + floors * 6
    g = f'<rect x="{x + 4:.0f}" y="{y + 6:.0f}" width="{w:.0f}" height="{h + depth:.0f}" rx="6" fill="#000" opacity="0.10"/>'
    g += f'<rect x="{x:.0f}" y="{y + h - 6:.0f}" width="{w:.0f}" height="{depth + 6:.0f}" rx="5" fill="{shade(col, 0.78)}"/>'
    for i in range(int(w // 14)):
        wx = x + 7 + i * 14
        if wx + 6 < x + w - 4:
            g += f'<rect x="{wx:.0f}" y="{y + h + 2:.0f}" width="6" height="{max(4, depth - 10):.0f}" rx="1.5" fill="#fff" opacity="0.55"/>'
    g += f'<rect x="{x:.0f}" y="{y:.0f}" width="{w:.0f}" height="{h:.0f}" rx="6" fill="{col}"/>'
    g += f'<rect x="{x + 5:.0f}" y="{y + 5:.0f}" width="{w - 10:.0f}" height="{h - 10:.0f}" rx="4" fill="#fff" opacity="0.22"/>'
    return g


def shade(hexcol, f):
    h = hexcol.lstrip("#")
    r, g, b = (int(h[i:i + 2], 16) for i in (0, 2, 4))
    return "#%02x%02x%02x" % (int(r * f), int(g * f), int(b * f))


def waves(rng, poly_land, count=70, extra_avoid=()):
    g = ""
    n = 0
    tries = 0
    while n < count and tries < 4000:
        tries += 1
        x, y = rng.uniform(20, W - 20), rng.uniform(20, H - 20)
        if any(inside((x, y), p) for p in poly_land):
            continue
        if any(dist_to_pts((x, y), p) < 50 for p in poly_land):
            continue
        if any(math.hypot(x - a[0], y - a[1]) < a[2] for a in extra_avoid):
            continue
        w = rng.uniform(16, 30)
        g += f'<path d="M{x:.0f},{y:.0f} q{w / 4:.0f},-7 {w / 2:.0f},0 q{w / 4:.0f},7 {w / 2:.0f},0" stroke="#ffffff" stroke-width="3.5" fill="none" stroke-linecap="round" opacity="0.55"/>'
        n += 1
    return g


def land(poly, sand_w=34):
    d = path_d(poly)
    g = f'<path d="{d}" transform="translate(0,14)" fill="#2b8fb3" opacity="0.35"/>'
    g += f'<path d="{d}" fill="none" stroke="#bfeaf2" stroke-width="{sand_w + 26}" stroke-linejoin="round" opacity="0.7"/>'
    g += f'<path d="{d}" fill="{SAND}" stroke="{SAND}" stroke-width="{sand_w}" stroke-linejoin="round"/>'
    g += f'<path d="{d}" fill="{LAND}"/>'
    return g


def road(pts, w=22, closed=False):
    sm = catmull(pts, closed=closed, samples=12)
    d = path_d(sm, closed)
    return (f'<path d="{d}" fill="none" stroke="{ROAD_EDGE}" stroke-width="{w + 8}" stroke-linecap="round" stroke-linejoin="round"/>'
            f'<path d="{d}" fill="none" stroke="{ROAD}" stroke-width="{w}" stroke-linecap="round" stroke-linejoin="round"/>'
            f'<path d="{d}" fill="none" stroke="#f1dfc6" stroke-width="2.5" stroke-dasharray="14 14" stroke-linecap="round"/>'), sm


def river(pts, w=90):
    sm = catmull(pts, closed=False, samples=12)
    d = path_d(sm, False)
    return (f'<path d="{d}" fill="none" stroke="{SAND}" stroke-width="{w + 26}" stroke-linecap="round"/>'
            f'<path d="{d}" fill="none" stroke="#6cc4df" stroke-width="{w}" stroke-linecap="round"/>'
            f'<path d="{d}" fill="none" stroke="#fff" stroke-width="3" stroke-dasharray="20 40" opacity="0.5"/>'), sm


def park(poly):
    sm = catmull(poly, samples=8)
    return f'<path d="{path_d(sm)}" fill="{PARK}" stroke="{PARK_DARK}" stroke-width="4"/>', sm


def compass(x, y):
    g = f'<g transform="translate({x},{y})">'
    g += '<circle r="62" fill="#fffaf1" opacity="0.92" stroke="#d9b56a" stroke-width="4"/>'
    g += '<circle r="50" fill="none" stroke="#e8cf98" stroke-width="2" stroke-dasharray="4 6"/>'
    g += '<path d="M0,-52 L11,0 L0,52 L-11,0 Z" fill="#ff4f9a"/><path d="M0,-52 L11,0 L0,0 Z" fill="#c22f72"/>'
    g += '<path d="M-52,0 L0,-9 L52,0 L0,9 Z" fill="#c9a2d9"/>'
    g += '<circle r="7" fill="#ffc94d"/>'
    g += '<text y="-66" text-anchor="middle" font-family="Poppins" font-weight="bold" font-size="24" fill="#8a5a1f">N</text>'
    return g + "</g>"


def boat(x, y, s=1.0, flip=False):
    sx = -s if flip else s
    return (f'<g transform="translate({x},{y}) scale({sx},{s})">'
            '<path d="M-40,10 Q50,10 60,0" stroke="#fff" stroke-width="4" fill="none" opacity="0.6"/>'
            '<path d="M-30,0 L34,0 L24,14 L-22,14 Z" fill="#fffaf1" stroke="#c9b28c" stroke-width="2"/>'
            '<path d="M0,-2 L0,-46 L26,-6 Z" fill="#ff8fb8"/><path d="M-3,-40 L-3,-4 L-22,-6 Z" fill="#fff"/></g>')


def cloud(x, y, s=1.0, op=0.75):
    return (f'<g transform="translate({x},{y}) scale({s})" opacity="{op}">'
            '<ellipse cx="0" cy="8" rx="70" ry="18" fill="#000" opacity="0.06"/>'
            '<circle cx="-30" cy="0" r="24" fill="#fff"/><circle cx="4" cy="-12" r="32" fill="#fff"/>'
            '<circle cx="38" cy="2" r="22" fill="#fff"/><rect x="-54" y="0" width="114" height="22" rx="11" fill="#fff"/></g>')


# ---------------------------------------------------------------- landmarks
def shadow(w, d=0):
    return f'<ellipse cx="0" cy="{d + 8}" rx="{w}" ry="{w * 0.28:.0f}" fill="#000" opacity="0.14"/>'


def lm_building(col, w=110, h=90, roof="flat", sign=None, awning=None, floors=3, tower=None):
    c2 = shade(col, 0.8)
    g = shadow(w * 0.7)
    g += f'<rect x="{-w / 2}" y="{-h}" width="{w}" height="{h}" rx="8" fill="{col}"/>'
    g += f'<rect x="{-w / 2}" y="{-h}" width="{w * 0.18}" height="{h}" rx="8" fill="{c2}" opacity="0.6"/>'
    rows = floors
    for r in range(rows):
        for cx in range(3):
            wx = -w / 2 + 20 + cx * (w - 30) / 3
            wy = -h + 16 + r * (h - 40) / max(1, rows)
            g += f'<rect x="{wx:.0f}" y="{wy:.0f}" width="{(w - 50) / 3:.0f}" height="{(h - 50) / max(1, rows) * 0.8:.0f}" rx="3" fill="#fffaf1" opacity="0.85"/>'
    g += f'<rect x="-12" y="-26" width="24" height="26" rx="4" fill="{shade(col, 0.6)}"/>'
    if roof == "flat":
        g += f'<rect x="{-w / 2 - 6}" y="{-h - 10}" width="{w + 12}" height="14" rx="6" fill="{shade(col, 0.7)}"/>'
    elif roof == "gable":
        g += f'<path d="M{-w / 2 - 10},{-h + 2} L0,{-h - 46} L{w / 2 + 10},{-h + 2} Z" fill="{shade(col, 0.65)}"/>'
    elif roof == "dome":
        g += f'<path d="M{-w / 3},{-h} A{w / 3},{w / 3} 0 0 1 {w / 3},{-h} Z" fill="{shade(col, 0.7)}"/>'
    if awning:
        n = 6
        sw = (w + 16) / n
        for i in range(n):
            g += f'<path d="M{-w / 2 - 8 + i * sw:.1f},-40 h{sw:.1f} v16 q{-sw / 2:.1f},10 {-sw:.1f},0 Z" fill="{awning if i % 2 == 0 else "#fff"}"/>'
    if tower:
        g += f'<path d="M0,{-h - 10} L0,{-h - 80}" stroke="#7a6a8a" stroke-width="5"/>'
        g += f'<path d="M-18,{-h - 10} L0,{-h - 70} L18,{-h - 10}" stroke="#7a6a8a" stroke-width="3" fill="none"/>'
        g += f'<circle cx="0" cy="{-h - 84}" r="8" fill="#ff4f9a"/>'
    if sign:
        g += f'<rect x="{-w * 0.36}" y="{-h - 36}" width="{w * 0.72}" height="26" rx="13" fill="{sign}"/>'
        g += f'<circle cx="{-w * 0.36 + 13}" cy="{-h - 23}" r="5" fill="#fff"/>'
    return g


def lm_tall(col, w=70, h=210, garden=False, crown=False):
    g = shadow(w * 0.9)
    g += f'<rect x="{-w / 2}" y="{-h}" width="{w}" height="{h}" rx="6" fill="{col}"/>'
    g += f'<rect x="{w / 2 - w * 0.3}" y="{-h}" width="{w * 0.3}" height="{h}" rx="6" fill="{shade(col, 0.82)}"/>'
    for r in range(int((h - 30) // 22)):
        for c in range(2):
            g += f'<rect x="{-w / 2 + 10 + c * (w / 2 - 6):.0f}" y="{-h + 14 + r * 22}" width="{w / 2 - 16:.0f}" height="12" rx="2" fill="#fffaf1" opacity="0.8"/>'
    if garden:
        for i in range(4):
            g += tree(-w / 2 + 10 + i * (w - 20) / 3, -h - 6, 12)
    if crown:
        g += f'<path d="M{-w / 2},{-h} L{-w / 2},{-h - 26} L{-w / 4},{-h - 12} L0,{-h - 34} L{w / 4},{-h - 12} L{w / 2},{-h - 26} L{w / 2},{-h} Z" fill="#ffc94d"/>'
    return g


def lm_cafe(col):
    g = lm_building(col, 120, 80, roof="flat", awning="#ff6fa8", floors=1)
    for i, x in enumerate((-80, 80)):
        g += f'<ellipse cx="{x}" cy="4" rx="16" ry="6" fill="#fff" stroke="#d9b56a" stroke-width="2"/>'
        g += f'<path d="M{x - 22},-30 h44 l-22,-14 Z" fill="#ffc94d"/><path d="M{x},-30 v30" stroke="#a07850" stroke-width="3"/>'
    return g


def lm_beach(col):
    g = '<ellipse cx="0" cy="0" rx="130" ry="46" fill="#ffeec4"/>'
    for i, (x, c) in enumerate(((-60, "#ff6fa8"), (40, "#5fc6e0"))):
        g += f'<rect x="{x - 26}" y="{-6 + i * 10}" width="52" height="20" rx="6" fill="{c}" opacity="0.85"/>'
        g += f'<path d="M{x + 10},{4 + i * 10} L{x + 10},-70" stroke="#a07850" stroke-width="4"/>'
        g += f'<path d="M{x - 40},-60 Q{x + 10},-110 {x + 60},-60 Z" fill="{c}"/>'
        g += f'<path d="M{x - 10},-60 Q{x + 10},-104 {x + 30},-60 Z" fill="#fff" opacity="0.6"/>'
    g += palm(100, -6, 1.1)
    return g


def lm_club(col):
    g = lm_building("#5b2a7a", 120, 100, roof="flat", floors=2)
    g += '<rect x="-56" y="-142" width="112" height="34" rx="17" fill="#1b0726" stroke="#ff4f9a" stroke-width="4"/>'
    for i, c in enumerate(("#ff4f9a", "#5fe3f0", "#ffc94d", "#b98bff")):
        g += f'<circle cx="{-36 + i * 24}" cy="-125" r="7" fill="{c}"/>'
    g += '<path d="M-60,-108 L-120,-200 M60,-108 L120,-200" stroke="#5fe3f0" stroke-width="6" opacity="0.35" stroke-linecap="round"/>'
    return g


def lm_yacht(col):
    g = '<ellipse cx="0" cy="10" rx="150" ry="22" fill="#fff" opacity="0.35"/>'
    g += '<path d="M-130,-10 L130,-10 L100,26 L-110,26 Z" fill="#fffaf1" stroke="#b9a68a" stroke-width="3"/>'
    g += '<path d="M-110,14 L104,14" stroke="#1fa3b8" stroke-width="6"/>'
    g += '<path d="M-80,-10 L-60,-50 L70,-50 L90,-10 Z" fill="#fff" stroke="#b9a68a" stroke-width="3"/>'
    for i in range(5):
        g += f'<rect x="{-54 + i * 26}" y="-42" width="18" height="12" rx="3" fill="#5fc6e0"/>'
    g += '<path d="M-40,-50 L-30,-80 L40,-80 L48,-50 Z" fill="#fff" stroke="#b9a68a" stroke-width="3"/>'
    g += '<path d="M10,-80 L10,-120" stroke="#9a8a9a" stroke-width="4"/><path d="M10,-120 L40,-110 L10,-100 Z" fill="#ff4f9a"/>'
    return g


def lm_resort(col):
    g = '<rect x="-130" y="-30" width="160" height="70" rx="34" fill="#5fd0e6" stroke="#fff" stroke-width="8"/>'
    g += '<path d="M-110,0 q20,-8 40,0 t40,0 t40,0" stroke="#fff" stroke-width="3" fill="none" opacity="0.7"/>'
    g += '<g transform="translate(70,0)">' + lm_building(col, 100, 90, roof="flat", floors=3) + "</g>"
    g += palm(-140, -20) + palm(10, 44, 0.9)
    for x in (-90, -40):
        g += f'<rect x="{x}" y="50" width="34" height="12" rx="4" fill="#fff" stroke="#e2cfb4" stroke-width="2"/>'
    return g


def lm_market(col):
    g = shadow(120)
    for i, c in enumerate(("#ff6fa8", "#ffc94d", "#5fc6e0", "#8fd27a")):
        x = -105 + i * 70
        g += f'<rect x="{x}" y="-40" width="60" height="40" rx="4" fill="#f1dcc0"/>'
        g += f'<path d="M{x - 6},-40 L{x + 30},-78 L{x + 66},-40 Z" fill="{c}"/>'
        g += f'<path d="M{x + 12},-40 L{x + 30},-60 L{x + 48},-40 Z" fill="#fff" opacity="0.4"/>'
        for j in range(3):
            g += f'<circle cx="{x + 14 + j * 16}" cy="-12" r="6" fill="{("#ff8a5c", "#ffd25c", "#9be07a")[j]}"/>'
    return g


def lm_lighthouse(col):
    g = shadow(50)
    g += '<path d="M-40,0 L-30,-30 L30,-30 L40,0 Z" fill="#c9b6a0"/>'
    g += '<path d="M-26,-30 L-16,-190 L16,-190 L26,-30 Z" fill="#fff"/>'
    for y in (-70, -130):
        g += f'<path d="M{-23 + (-30 - y) * 0.06:.0f},{y} L{23 - (-30 - y) * 0.06:.0f},{y} L{22 - (-30 - y - 30) * 0.06:.0f},{y - 30} L{-22 + (-30 - y - 30) * 0.06:.0f},{y - 30} Z" fill="#ff4f9a"/>'
    g += '<rect x="-24" y="-200" width="48" height="12" rx="4" fill="#3a1440"/>'
    g += '<rect x="-16" y="-232" width="32" height="32" rx="6" fill="#ffe27a"/>'
    g += '<path d="M-14,-246 Q0,-268 14,-246 Z" fill="#3a1440"/>'
    g += '<path d="M16,-216 L170,-260 L170,-176 Z" fill="#fff6b0" opacity="0.45"/>'
    return g


def lm_stage(col):
    g = shadow(140)
    g += '<rect x="-130" y="-20" width="260" height="30" rx="6" fill="#4a2a5a"/>'
    g += '<path d="M-130,-20 L-130,-130 Q0,-190 130,-130 L130,-20 Z" fill="#2b0f3a"/>'
    g += '<path d="M-110,-24 L-110,-120 Q0,-170 110,-120 L110,-24 Z" fill="#ff4f9a" opacity="0.85"/>'
    for i, c in enumerate(("#5fe3f0", "#ffc94d", "#ffffff", "#ffc94d", "#5fe3f0")):
        g += f'<circle cx="{-80 + i * 40}" cy="-140" r="8" fill="{c}"/>'
    for i in range(9):
        g += f'<circle cx="{-120 + i * 30}" cy="{40 + (i % 2) * 10}" r="10" fill="{BUILD[i % len(BUILD)]}" stroke="#fff" stroke-width="2"/>'
    return g


def lm_fountain(col):
    g = '<circle r="120" fill="#f3e3cc"/><circle r="120" fill="none" stroke="#e2cfb4" stroke-width="6" stroke-dasharray="2 18"/>'
    g += '<ellipse cx="0" cy="0" rx="72" ry="44" fill="#fff" /><ellipse cx="0" cy="0" rx="62" ry="36" fill="#6cc4df"/>'
    g += '<rect x="-8" y="-60" width="16" height="60" rx="6" fill="#fff"/>'
    g += '<path d="M0,-60 Q-40,-90 -50,-20 M0,-60 Q40,-90 50,-20 M0,-62 L0,-100" stroke="#bfeaf2" stroke-width="6" fill="none" stroke-linecap="round"/>'
    for a in range(0, 360, 45):
        r = math.radians(a)
        g += tree(math.cos(r) * 100, math.sin(r) * 80, 14, "#f7a8c8", "#e07aa6")
    return g


def lm_stadium(col):
    g = '<ellipse cx="0" cy="12" rx="190" ry="96" fill="#000" opacity="0.12"/>'
    g += f'<ellipse cx="0" cy="0" rx="185" ry="92" fill="{col}"/>'
    g += '<ellipse cx="0" cy="-6" rx="165" ry="78" fill="#fffaf1"/>'
    g += '<ellipse cx="0" cy="-6" rx="130" ry="56" fill="#6fca6a"/>'
    g += '<rect x="-80" y="-40" width="160" height="68" fill="none" stroke="#fff" stroke-width="3"/>'
    g += '<path d="M0,-40 v68" stroke="#fff" stroke-width="3"/><circle cy="-6" r="16" fill="none" stroke="#fff" stroke-width="3"/>'
    for a in range(0, 360, 30):
        r = math.radians(a)
        g += f'<circle cx="{math.cos(r) * 176:.0f}" cy="{math.sin(r) * 86:.0f}" r="5" fill="#ffe27a"/>'
    return g


def lm_museum(col):
    w, h = 170, 90
    g = shadow(100)
    g += f'<rect x="{-w / 2 - 10}" y="-14" width="{w + 20}" height="14" fill="#e6dccd"/>'
    g += f'<rect x="{-w / 2}" y="{-h}" width="{w}" height="{h - 14}" fill="#fffaf1"/>'
    for i in range(6):
        x = -w / 2 + 12 + i * (w - 24) / 5
        g += f'<rect x="{x - 7:.0f}" y="{-h + 6}" width="14" height="{h - 26}" fill="#e9e0d4"/>'
    g += f'<path d="M{-w / 2 - 14},{-h} L0,{-h - 50} L{w / 2 + 14},{-h} Z" fill="{col}"/>'
    g += f'<path d="M{-w / 2 + 20},{-h - 6} L0,{-h - 36} L{w / 2 - 20},{-h - 6} Z" fill="#fff" opacity="0.4"/>'
    return g


def lm_cinema(col):
    g = lm_building(col, 160, 110, roof="flat", floors=2)
    g += '<rect x="-70" y="-160" width="140" height="40" rx="8" fill="#3a1440"/>'
    for i in range(10):
        g += f'<circle cx="{-60 + i * 13.3:.0f}" cy="-166" r="4" fill="#ffe27a"/><circle cx="{-60 + i * 13.3:.0f}" cy="-114" r="4" fill="#ffe27a"/>'
    g += '<circle cx="0" cy="-140" r="13" fill="none" stroke="#ffc94d" stroke-width="4"/>'
    g += '<path d="M-30,0 L-50,60 L50,60 L30,0 Z" fill="#e8264f"/>'
    return g


def lm_runway(col):
    g = '<path d="M-150,-40 L150,-40 L150,0 L20,0 L20,50 L-20,50 L-20,0 L-150,0 Z" fill="#000" opacity="0.12" transform="translate(6,8)"/>'
    g += '<path d="M-150,-40 L150,-40 L150,0 L20,0 L20,50 L-20,50 L-20,0 L-150,0 Z" fill="#fffaf1" stroke="#e2cfb4" stroke-width="4"/>'
    g += '<rect x="-150" y="-80" width="300" height="42" rx="6" fill="#3a1440"/>'
    g += f'<rect x="-120" y="-74" width="240" height="30" rx="4" fill="{col}"/>'
    g += '<path d="M0,-2 L0,44" stroke="#ff4f9a" stroke-width="10" stroke-linecap="round"/>'
    for i in range(3):
        for side in (-1, 1):
            g += f'<circle cx="{side * 42}" cy="{10 + i * 16}" r="7" fill="{BUILD[(i + side) % len(BUILD)]}" stroke="#fff" stroke-width="2"/>'
    return g


def lm_castle(col):
    g = shadow(140)
    g += f'<rect x="-110" y="-90" width="220" height="90" fill="#fff4ec"/>'
    for x in (-130, 90):
        g += f'<rect x="{x}" y="-140" width="40" height="140" fill="#fff4ec"/>'
        g += f'<path d="M{x - 8},-140 L{x + 20},-200 L{x + 48},-140 Z" fill="{col}"/>'
        g += f'<rect x="{x + 12}" y="-110" width="16" height="24" rx="8" fill="#9fd2ec"/>'
    g += '<rect x="-30" y="-170" width="60" height="80" fill="#fff4ec"/>'
    g += f'<path d="M-40,-170 L0,-240 L40,-170 Z" fill="{col}"/>'
    g += '<path d="M0,-240 L0,-268" stroke="#9a8a9a" stroke-width="3"/><path d="M0,-268 L24,-260 L0,-252 Z" fill="#ffc94d"/>'
    g += '<path d="M-22,0 L-22,-40 A22,22 0 0 1 22,-40 L22,0 Z" fill="#c9a2d9"/>'
    for i in range(5):
        g += f'<rect x="{-90 + i * 40}" y="-70" width="16" height="26" rx="8" fill="#9fd2ec"/>'
    return g


def lm_gallery(col):
    g = shadow(110)
    g += '<rect x="-120" y="-100" width="240" height="100" rx="6" fill="#ffffff"/>'
    g += f'<rect x="-120" y="-100" width="240" height="18" rx="6" fill="{col}"/>'
    for i in range(4):
        g += f'<rect x="{-104 + i * 54}" y="-70" width="44" height="56" rx="2" fill="#bfe6f2" stroke="#d6eaf0" stroke-width="3"/>'
        g += f'<rect x="{-98 + i * 54}" y="-64" width="32" height="24" fill="{BUILD[i]}"/>'
    g += '<path d="M60,-100 L60,-150 L100,-150" stroke="#ffc94d" stroke-width="8" fill="none"/>'
    return g


def lm_palace(col):
    g = lm_building("#fff4ec", 220, 100, roof="flat", floors=2)
    g += f'<path d="M-50,-110 A50,50 0 0 1 50,-110 Z" fill="{col}"/>'
    g += '<path d="M-40,0 L-80,90 L80,90 L40,0 Z" fill="#e8264f"/>'
    for i in range(4):
        g += f'<path d="M{-100 + i * 10},{90 - i * 22} l-6,-24 M{100 - i * 10},{90 - i * 22} l6,-24" stroke="#ffc94d" stroke-width="5" stroke-linecap="round"/>'
    return g


LANDMARKS = {
    "cafe": lambda c: lm_cafe(c), "estudio": lambda c: lm_building(c, 140, 110, sign="#ff4f9a", floors=2),
    "playa": lm_beach, "club": lm_club, "boutique": lambda c: lm_building(c, 120, 90, awning="#ff4f9a", sign="#3a1440", floors=2),
    "tv": lambda c: lm_building(c, 130, 120, tower=True, floors=3), "hotel": lambda c: lm_tall(c, 90, 220, crown=True),
    "yate": lm_yacht, "resort": lm_resort, "mercado": lm_market, "faro": lm_lighthouse, "festival": lm_stage,
    "plaza": lm_fountain, "rooftop": lambda c: lm_tall(c, 90, 250, garden=True), "estadio": lm_stadium,
    "museo": lm_museum, "cine": lm_cinema, "pasarela": lm_runway, "castillo": lm_castle,
    "bistro": lambda c: lm_cafe(c), "galeria": lm_gallery, "cinemar": lm_palace,
}


# ---------------------------------------------------------------- cities
def city_brillo():
    coast = [(-60, -60), (1980, -60), (1980, 330), (1760, 400), (1620, 520), (1540, 700), (1420, 860), (1200, 940), (930, 990), (620, 1140), (-60, 1140)]
    places = {"cafe": (380, 560), "estudio": (760, 300), "playa": (1300, 850), "club": (1080, 560),
              "boutique": (560, 830), "tv": (1340, 230), "hotel": (1500, 520)}
    roads = [[(-40, 700), (300, 660), (640, 600), (900, 470), (1200, 400), (1500, 300), (1980, 240)],
             [(620, -40), (660, 260), (700, 520), (760, 760), (840, 1100)],
             [(260, -40), (240, 300), (380, 700), (300, 1100)],
             [(980, 900), (1160, 760), (1360, 680), (1500, 640)]]
    parks = [[(140, 150), (420, 110), (480, 300), (280, 380), (120, 300)], [(940, 640), (1060, 660), (1080, 760), (940, 790), (880, 720)]]
    deco = boat(1720, 800, 1.3) + boat(1640, 980, 1.0, True) + boat(1820, 560, 0.9)
    return dict(lands=[coast], places=places, roads=roads, parks=parks, deco=deco, rivers=[], seed=1)


def city_esmeralda():
    isl = [(-60, -60), (1300, -60), (1250, 160), (1100, 260), (1160, 460), (1000, 640), (900, 840), (640, 960), (360, 1000), (-60, 1080)]
    head = [(1420, 140), (1600, 100), (1760, 180), (1740, 340), (1580, 380), (1440, 300)]
    islet = [(1260, 980), (1360, 920), (1460, 960), (1420, 1040), (1300, 1050)]
    places = {"yate": (1500, 700), "resort": (620, 760), "mercado": (300, 420), "faro": (1620, 280), "festival": (900, 300)}
    roads = [[(-40, 560), (300, 560), (560, 520), (780, 420), (1000, 360), (1120, 300)],
             [(420, -40), (440, 300), (520, 600), (600, 900)]]
    parks = [[(80, 700), (300, 680), (320, 880), (120, 920)]]
    deco = boat(1300, 520, 1.1) + boat(1780, 900, 1.2, True) + boat(1100, 860, 0.8)
    deco += '<path d="M1480,700 Q1300,600 1150,520" stroke="#fff" stroke-width="4" stroke-dasharray="10 12" fill="none" opacity="0.7"/>'
    # muelle del yate
    deco_under = '<rect x="1020" y="640" width="420" height="22" rx="6" fill="#c9a47a"/><rect x="1020" y="636" width="420" height="8" rx="4" fill="#dcbb92"/>'
    return dict(lands=[isl, head, islet], places=places, roads=roads, parks=parks, deco=deco, deco_under=deco_under, rivers=[], seed=2, palms=True)


def city_aurora():
    land_poly = [(-60, -60), (1980, -60), (1980, 1140), (-60, 1140)]
    places = {"plaza": (920, 560), "rooftop": (560, 330), "estadio": (1480, 780), "museo": (1300, 300), "cine": (420, 860)}
    rivers = [[(-80, 980), (300, 1010), (700, 940), (1000, 760), (1200, 560), (1500, 470), (2000, 420)]]
    roads = [[(-40, 560), (1980, 560)], [(920, -40), (920, 1120)], [(-40, 200), (1980, 200)], [(300, -40), (300, 1120)],
             [(1600, -40), (1600, 1120)], [(-40, 760), (700, 760)]]
    parks = [[(1040, 640), (1180, 640), (1200, 720), (1080, 760)], [(60, 260), (240, 260), (250, 470), (60, 480)]]
    deco = boat(600, 980, 0.8) + boat(1700, 440, 0.9, True)
    return dict(lands=[land_poly], places=places, roads=roads, parks=parks, deco=deco, rivers=rivers, seed=3, dense=True, straight=True)


def city_lumiere():
    isl = [(160, 140), (700, 60), (1300, 80), (1760, 200), (1800, 520), (1660, 860), (1200, 980), (700, 1000), (260, 880), (120, 520)]
    places = {"pasarela": (960, 520), "castillo": (1460, 360), "bistro": (560, 360), "galeria": (720, 780), "cinemar": (1380, 820)}
    rivers = [[(500, 40), (620, 300), (820, 420), (1100, 640), (1240, 1020)]]
    roads = [[(200, 560), (600, 560), (960, 600), (1300, 560), (1760, 500)], [(900, 100), (960, 500), (980, 960)],
             [(400, 300), (700, 260), (1100, 240), (1500, 260)]]
    parks = [[(1180, 360), (1300, 260), (1640, 300), (1660, 480), (1300, 480)], [(300, 640), (460, 640), (480, 800), (320, 800)]]
    deco = boat(1820, 900, 1.2) + boat(120, 980, 1.0, True) + boat(1860, 120, 0.9)
    return dict(lands=[isl], places=places, roads=roads, parks=parks, deco=deco, rivers=rivers, seed=4, bridges=True)


def build(cid, cfg, locs):
    rng = random.Random(cfg["seed"])
    lands = [catmull(p, samples=10) if cid != "aurora" else p for p in cfg["lands"]]
    out = [f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" viewBox="0 0 {W} {H}">']
    out.append('<defs><linearGradient id="sea" x1="0" y1="0" x2="0.3" y2="1">'
               f'<stop offset="0" stop-color="{SEA_TOP}"/><stop offset="1" stop-color="{SEA_BOT}"/></linearGradient>'
               '<radialGradient id="vig" cx="0.5" cy="0.5" r="0.75"><stop offset="0.6" stop-color="#000" stop-opacity="0"/>'
               '<stop offset="1" stop-color="#2b0f3a" stop-opacity="0.35"/></radialGradient>'
               '<pattern id="paper" width="6" height="6" patternUnits="userSpaceOnUse"><circle cx="1" cy="1" r="0.8" fill="#000" opacity="0.025"/></pattern></defs>')
    out.append(f'<rect width="{W}" height="{H}" fill="url(#sea)"/>')
    avoid_water = [(p[0], p[1], 170) for p in cfg["places"].values()]
    out.append(waves(rng, lands, 90, avoid_water))
    out.append(cfg.get("deco_under", ""))
    for poly in lands:
        out.append(land(poly))
    road_pts = []
    river_pts = []
    for rv in cfg["rivers"]:
        s, pts = river(rv)
        out.append(s)
        river_pts += pts
    park_polys = []
    for pk in cfg["parks"]:
        s, pts = park(pk)
        out.append(s)
        park_polys.append(pts)
    for rd in cfg["roads"]:
        if cfg.get("straight"):
            pts = []
            (x0, y0), (x1, y1) = rd
            for i in range(60):
                pts.append((x0 + (x1 - x0) * i / 59, y0 + (y1 - y0) * i / 59))
            d = path_d([rd[0], rd[1]], False)
            out.append(f'<path d="{d}" stroke="{ROAD_EDGE}" stroke-width="34" stroke-linecap="round"/>'
                       f'<path d="{d}" stroke="{ROAD}" stroke-width="26" stroke-linecap="round"/>'
                       f'<path d="{d}" stroke="#f1dfc6" stroke-width="2.5" stroke-dasharray="14 14"/>')
        else:
            s, pts = road(rd)
            out.append(s)
        road_pts += pts
    if cfg.get("bridges") or cfg["rivers"]:
        # puentes donde las calles cruzan el río
        for p in road_pts[::3]:
            if river_pts and dist_to_pts(p, river_pts) < 14:
                out.append(f'<circle cx="{p[0]:.0f}" cy="{p[1]:.0f}" r="22" fill="{ROAD}"/>')
    land_main = lands

    def ok(pt, margin_road=36, margin_place=150):
        if not any(inside(pt, l) for l in land_main):
            return False
        if any(dist_to_pts(pt, l) < 40 for l in land_main if cid != "aurora"):
            return False
        if road_pts and dist_to_pts(pt, road_pts) < margin_road:
            return False
        if river_pts and dist_to_pts(pt, river_pts) < 80:
            return False
        if any(math.hypot(pt[0] - p[0], pt[1] - p[1]) < margin_place for p in cfg["places"].values()):
            return False
        return True

    # edificios del barrio (se ordenan por y para que se tapen bien)
    items = []
    n_blocks = 120 if cfg.get("dense") else 55
    tries = 0
    placed = []
    while len(placed) < n_blocks and tries < 9000:
        tries += 1
        x, y = rng.uniform(30, W - 30), rng.uniform(30, H - 30)
        w, h = rng.uniform(46, 90), rng.uniform(36, 60)
        corners = [(x, y), (x + w, y), (x, y + h + 30), (x + w, y + h + 30), (x + w / 2, y + h / 2)]
        if not all(ok(c, 22, 140) for c in corners):
            continue
        if any(inside(c, pp) for pp in park_polys for c in corners):
            continue
        if any(abs(x - px) < (w + pw) / 2 + 30 and abs(y - py) < (h + ph) / 2 + 40 for px, py, pw, ph in placed):
            continue
        placed.append((x + w / 2, y + h / 2, w, h))
        floors = rng.randint(1, 4 if cfg.get("dense") else 2)
        items.append((y + h, block(x, y, w, h, rng.choice(BUILD), floors)))
    # árboles en parques y sueltos
    for pp in park_polys:
        xs = [p[0] for p in pp]
        ys = [p[1] for p in pp]
        for _ in range(60):
            pt = (rng.uniform(min(xs), max(xs)), rng.uniform(min(ys), max(ys)))
            if inside(pt, pp) and dist_to_pts(pt, pp) > 18 and (not road_pts or dist_to_pts(pt, road_pts) > 30):
                items.append((pt[1], tree(pt[0], pt[1], rng.uniform(13, 20))))
    for _ in range(160 if not cfg.get("dense") else 60):
        pt = (rng.uniform(0, W), rng.uniform(0, H))
        if ok(pt, 30, 120) and not any(math.hypot(pt[0] - p[0], pt[1] - p[1]) < 60 for p in placed):
            if cfg.get("palms") and rng.random() < 0.5:
                items.append((pt[1], palm(pt[0], pt[1], rng.uniform(0.7, 1.0))))
            else:
                items.append((pt[1], tree(pt[0], pt[1], rng.uniform(11, 17))))
    # lugares emblemáticos
    for lid, (x, y) in cfg["places"].items():
        col = locs[lid]["color"]
        g = f'<g transform="translate({x},{y + 50})">'
        if lid not in ("yate", "plaza", "estadio"):
            g += f'<ellipse cx="0" cy="6" rx="150" ry="52" fill="{PARK}" opacity="0.6"/>'
        g += LANDMARKS[lid](col) + "</g>"
        items.append((y + 50, g))
    items.sort(key=lambda t: t[0])
    out += [s for _, s in items]
    out.append(cfg["deco"])
    for (x, y, s) in ((260, 90, 1.0), (1500, 980, 0.8), (1760, 120, 1.1)):
        out.append(cloud(x, y, s, 0.55))
    out.append(compass(1820, 960) if cid != "esmeralda" else compass(1830, 520))
    out.append(f'<rect width="{W}" height="{H}" fill="url(#paper)"/>')
    out.append(f'<rect width="{W}" height="{H}" fill="url(#vig)"/>')
    out.append(f'<rect x="10" y="10" width="{W - 20}" height="{H - 20}" rx="26" fill="none" stroke="#fffaf1" stroke-width="8" opacity="0.8"/>')
    out.append("</svg>")
    return "\n".join(out), cfg["places"]


def main():
    data_path = os.path.join(ROOT, "data", "locations.json")
    with open(data_path, encoding="utf-8") as f:
        locations = json.load(f)
    locs = {l["id"]: l for l in locations}
    os.makedirs(os.path.join(ROOT, "art", "map"), exist_ok=True)
    for cid, fn in (("brillo", city_brillo), ("esmeralda", city_esmeralda), ("aurora", city_aurora), ("lumiere", city_lumiere)):
        svg, places = build(cid, fn(), locs)
        src = os.path.join(ROOT, "art", "src", f"map_{cid}.svg")
        with open(src, "w", encoding="utf-8") as f:
            f.write(svg)
        cairosvg.svg2png(bytestring=svg.encode(), write_to=os.path.join(ROOT, "art", "map", f"{cid}.png"), output_width=W, output_height=H)
        for lid, (x, y) in places.items():
            locs[lid]["map"] = [round(x / W, 4), round(y / H, 4)]
        print("ok", cid)
    with open(data_path, "w", encoding="utf-8") as f:
        json.dump(locations, f, ensure_ascii=False, indent=1)
        f.write("\n")


if __name__ == "__main__":
    main()
