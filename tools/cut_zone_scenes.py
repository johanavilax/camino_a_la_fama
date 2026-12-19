"""Corta una hoja de escenas por zona (filas = lugares, columnas = zonas 1..3) y agranda cada una 4x
con Real-ESRGAN anime -> art/bg/<lugar>_<zona>.png (1920x1080). Las separaciones blancas se buscan solas.

Uso: python3 tools/cut_zone_scenes.py RealESRGAN_x4plus_anime_6B.pth HOJA.png art/bg lugar1 lugar2 ...
Ej.:  python3 tools/cut_zone_scenes.py anime.pth tools/scene_sheets/zonas_brillo.png art/bg boutique tv hotel
"""
import os
import sys

import numpy as np
from PIL import Image

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import upscale_scenes  # noqa: E402


def gutters(white, frac=0.97):
    """Tramos de líneas casi blancas -> lista de (inicio, fin) de los paneles entre ellas."""
    lines = np.where(white.mean(1 if white.ndim == 2 else 0) > frac)[0]
    cuts, start = [], None
    for i in lines:
        if start is None or i != prev + 1:
            if start is not None:
                cuts.append((start, prev))
            start = i
        prev = i
    cuts.append((start, prev))
    return [(cuts[k][1] + 1, cuts[k + 1][0]) for k in range(len(cuts) - 1)]


def panels(sheet):
    g = np.asarray(sheet.convert("L")) > 235
    rows = gutters(g)
    cols = gutters(g.T)
    return [[(x0, y0, x1, y1) for (x0, x1) in cols] for (y0, y1) in rows]


def to_16_9(t):
    w, h = t.size
    if w / h < 16 / 9:
        nh = int(w * 9 / 16)
        top = int((h - nh) * 0.45)
        return t.crop((0, top, w, top + nh))
    nw = int(h * 16 / 9)
    left = (w - nw) // 2
    return t.crop((left, 0, left + nw, h))


def main():
    weights, sheet_path, out = sys.argv[1:4]
    places = sys.argv[4:]
    upscale_scenes.load(weights)
    sheet = Image.open(sheet_path).convert("RGB")
    grid = panels(sheet)
    if len(grid) != len(places):
        sys.exit(f"la hoja tiene {len(grid)} filas y diste {len(places)} lugares")
    for place, row in zip(places, grid):
        for zone, (x0, y0, x1, y1) in enumerate(row, 1):
            t = to_16_9(sheet.crop((x0 + 3, y0 + 3, x1 - 3, y1 - 3)))
            upscale_scenes.up(t).resize((1920, 1080), Image.LANCZOS).save(f"{out}/{place}_{zone}.png")
            print(place, zone, t.size, flush=True)


if __name__ == "__main__":
    main()
