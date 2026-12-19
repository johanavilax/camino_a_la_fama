"""Acomoda la hoja de Lauras con otro tono de piel y otra cara (fondo verde, 6 en fila) al cuerpo
base, para que la ropa ya ajustada les quede igual. Cada figura se deforma con thin-plate-spline
desde puntos del cuerpo (cuello, hombros, cintura, cadera, rodillas, tobillos, manos) y la cabeza
se escala aparte para que los ojos caigan donde los de la base. Después se quita el moño como en
tools/remove_base_bun.py.

Uso: python3 tools/fit_skin_sheet.py tools/clothes_sheets/hoja12_pieles.png art/doll/front/base.png art/doll/front
Escribe art/doll/front/base_piel_1..6.png (460x960)."""
import os
import subprocess
import sys

import numpy as np
from PIL import Image
from scipy import ndimage
from scipy.interpolate import RBFInterpolator

SHEET, BASE, OUT = sys.argv[1:4]
W, H = 460, 960
CUTS = [0, 298, 570, 839, 1108, 1380, 1672]   # columnas entre figuras (las manos casi se tocan)
REF = 2                                         # figura medida a mano; las demás se corren en x
HEAD_S = 0.9                                    # la cabeza de la hoja es ~10 % más grande
FIG_EYES, BASE_EYES = (699.0, 104.1), (226.2, 106.5)

SHIFT = (476, 9)   # la figura de referencia cae casi encima de la base corrida así (se buscó el mejor solape)


def segs(row):
    idx = np.where(row)[0]
    if len(idx) == 0:
        return []
    out = [[idx[0], idx[0]]]
    for i in idx[1:]:
        if i == out[-1][1] + 1:
            out[-1][1] = i
        else:
            out.append([i, i])
    return [s for s in out if s[1] - s[0] > 2]


def figure_mask(sheet, k):
    s = sheet.astype(int)
    fg = (s[..., 1] - np.maximum(s[..., 0], s[..., 2])) < 100
    fg[:, :CUTS[k]] = False
    fg[:, CUTS[k + 1]:] = False
    lab, n = ndimage.label(fg)
    return lab == 1 + int(np.argmax(ndimage.sum(fg, lab, range(1, n + 1))))


def head_cx(m):
    ys, xs = np.where(m)
    return xs[ys < ys.min() + 120].mean()


def pairs(m, base, dx):
    """Bordes de brazos, torso y piernas fila por fila: el de la base y el de la figura (corrida)."""
    src, dst = [], []
    ox = int(round(SHIFT[0] + dx))
    pad = np.pad(m, ((0, 0), (W, W)))
    win = pad[:, ox + W:ox + 2 * W]
    for by in range(160, 900, 12):
        b = segs(base[by])
        f = segs(win[by + SHIFT[1]])
        if len(b) != len(f) or not b:
            continue
        for (b0, b1), (f0, f1) in zip(b, f):
            for bx, fx in ((b0, f0), (b1, f1)):
                dst.append((bx, by))
                src.append((fx + ox, by + SHIFT[1]))
    # plantas de los pies: la figura de la hoja tiene las piernas un poco más cortas
    for half in (slice(0, W // 2), slice(W // 2, W)):
        bys, bxs = np.where(base[:, half])
        fys, fxs = np.where(win[:, half])
        bx0 = half.start
        for q in (0.2, 0.5, 0.8):
            bsel = bys > bys.max() - 6
            fsel = fys > fys.max() - 6
            dst.append((bx0 + np.quantile(bxs[bsel], q), bys.max()))
            src.append((ox + bx0 + np.quantile(fxs[fsel], q), fys.max()))
    # cabeza: anillo alrededor de la cara, escalado desde los ojos
    for ang in np.linspace(0, 2 * np.pi, 16, endpoint=False):
        for r in (20, 45, 62):
            bx, by = 231 + r * np.cos(ang), 95 + r * 0.95 * np.sin(ang)
            if by > 150:
                continue
            dst.append((bx, by))
            src.append((FIG_EYES[0] + dx + (bx - BASE_EYES[0]) / HEAD_S, FIG_EYES[1] + (by - BASE_EYES[1]) / HEAD_S))
    for p in [(BASE_EYES[0], BASE_EYES[1]), (231, 140)]:
        dst.append(p)
        src.append((FIG_EYES[0] + dx + (p[0] - BASE_EYES[0]) / HEAD_S, FIG_EYES[1] + (p[1] - BASE_EYES[1]) / HEAD_S))
    return np.array(dst, float), np.array(src, float)


def despill(rgb, a):
    r, g, b = rgb[..., 0], rgb[..., 1], rgb[..., 2]
    lim = np.maximum(r, b)
    rgb[..., 1] = np.where(g > lim, lim, g)
    return rgb


def main():
    sheet = np.asarray(Image.open(SHEET).convert('RGB'))
    base_a = np.asarray(Image.open(BASE).convert('RGBA'))[..., 3]
    keep = ndimage.binary_dilation(base_a > 128, iterations=1)
    keep[:150] = True   # la cabeza puede ser un poco distinta
    ref_cx = head_cx(figure_mask(sheet, REF))
    yy, xx = np.mgrid[0:H, 0:W]
    grid = np.stack([xx.ravel(), yy.ravel()], 1).astype(float)
    for k in range(6):
        m = figure_mask(sheet, k)
        dx = head_cx(m) - ref_cx
        dst, src = pairs(m, base_a > 128, dx)
        f = RBFInterpolator(dst, src, kernel='thin_plate_spline', smoothing=0.5)
        sxy = np.concatenate([f(grid[i:i + 60000]) for i in range(0, len(grid), 60000)])
        sx, sy = sxy[:, 0].reshape(H, W), sxy[:, 1].reshape(H, W)
        rgba = np.dstack([sheet, (m * 255).astype(np.uint8)]).astype(np.float32)
        out = np.dstack([ndimage.map_coordinates(rgba[..., c], [sy, sx], order=1, mode='constant') for c in range(4)])
        out[..., :3] = despill(out[..., :3], out[..., 3])
        out[..., 3] *= keep
        out = np.clip(out, 0, 255).astype(np.uint8)
        path = os.path.join(OUT, f'base_piel_{k + 1}.png')
        Image.fromarray(out, 'RGBA').save(path)
        subprocess.run([sys.executable, os.path.join(os.path.dirname(__file__), 'remove_base_bun.py'), path], check=True)
        print(path, 'dx', round(dx, 1))


if __name__ == '__main__':
    main()
