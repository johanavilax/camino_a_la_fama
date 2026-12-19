"""Recorta personas de una hoja de IA sobre fondo verde (una por figura, de izquierda a derecha)
y las guarda como PNG con transparencia, del mismo alto que art/people (887 px).
Uso: python3 tools/cut_people_sheet.py hoja.png art/people nombre_1 nombre_2 ..."""
import sys

import numpy as np
from PIL import Image
from scipy import ndimage

H_OUT = 887
sheet, folder, names = sys.argv[1], sys.argv[2].rstrip("/"), sys.argv[3:]
S = np.asarray(Image.open(sheet).convert("RGB")).astype(np.float32)
r, g, b = S[..., 0], S[..., 1], S[..., 2]
gr = g - np.maximum(r, b)
alpha = np.clip((150 - gr) / 90, 0, 1)
S[..., 1] = np.minimum(g, np.maximum(r, b) + 10)   # sin verde en los bordes
lab, _ = ndimage.label(ndimage.binary_closing(gr < 100, iterations=2))
objs = [(i + 1, sl) for i, sl in enumerate(ndimage.find_objects(lab)) if (lab[sl] == i + 1).sum() > 20000]
objs.sort(key=lambda t: t[1][1].start)
for name, (cid, sl) in zip(names, objs):
    a = alpha * ndimage.binary_fill_holes(lab == cid)
    rgba = np.dstack([S, a * 255])[sl].astype(np.uint8)
    im = Image.fromarray(rgba, "RGBA")
    k = H_OUT / im.height
    im.resize((round(im.width * k), H_OUT), Image.LANCZOS).save(f"{folder}/{name}.png")
    print(name, im.size)
