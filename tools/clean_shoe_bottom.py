"""Quita el fondo oscuro que quedó pegado bajo la suela de una capa de zapatos (460x960).
Deja solo un contorno fino junto a la parte clara del zapato.
Uso: python3 tools/clean_shoe_bottom.py art/doll/front/botas_altas_blancas.png [desde_y=925]"""
import sys

import numpy as np
from PIL import Image
from scipy import ndimage

path = sys.argv[1]
y0 = int(sys.argv[2]) if len(sys.argv) > 2 else 925
a = np.asarray(Image.open(path).convert("RGBA")).copy()
rgb = a[..., :3].astype(np.float32) / 255
L = rgb @ np.array([0.299, 0.587, 0.114])
solid = a[..., 3] > 0
light = solid & (L >= 0.5)
near = ndimage.binary_dilation(light, iterations=2)
bad = solid & ~light & ~near
bad[:y0] = False
a[bad, 3] = 0
Image.fromarray(a, "RGBA").save(path)
print(path, "píxeles quitados:", int(bad.sum()))
