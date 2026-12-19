"""Máscaras de maquillaje para la cara de la Laura por piezas (base.png, 460x960).
Escribe en art/doll/front/mascaras/:
  labios.png  -> la forma de los labios con su sombreado en gris (LayeredFigure la tiñe del color elegido)
  sombra.png  -> los párpados (sombra de ojos), blanca con bordes suaves
  rubor.png   -> las mejillas, blanca con bordes suaves
Uso: python3 tools/make_face_masks.py art/doll/front"""
import os
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

folder = sys.argv[1]
base = np.asarray(Image.open(os.path.join(folder, "base.png")).convert("RGBA")).astype(np.float32) / 255
W, H = base.shape[1], base.shape[0]
out = os.path.join(folder, "mascaras")
os.makedirs(out, exist_ok=True)

# Labios: los píxeles rojos de la boca.
r, g, b, a = base[..., 0], base[..., 1], base[..., 2], base[..., 3]
box = np.zeros((H, W), bool)
box[134:154, 212:250] = True
lip = box & (a > 0.5) & (r > 0.45) & (r > g * 1.8) & (r > b * 1.4)
L = 0.299 * r + 0.587 * g + 0.114 * b
med = float(np.median(L[lip]))
shade = np.clip(L / med * 0.82, 0, 1)
alpha = Image.fromarray((lip * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(0.6))
gray = (shade * 255).astype(np.uint8)
im = Image.merge("RGBA", [Image.fromarray(gray)] * 3 + [alpha])
im.save(os.path.join(out, "labios.png"))
print("labios:", int(lip.sum()), "píxeles")


# Solo sobre piel: el delineado, las pestañas y las cejas quedan encima del color.
skin = (a > 0.5) & (L > 0.45) & (r > g) & (g > b)


def soft(ellipses, blur, name):
    m = Image.new("L", (W, H), 0)
    d = ImageDraw.Draw(m)
    for cx, cy, rx, ry in ellipses:
        d.ellipse([cx - rx, cy - ry, cx + rx, cy + ry], fill=255)
    m = m.filter(ImageFilter.GaussianBlur(blur))
    m = Image.fromarray((np.asarray(m) * skin).astype(np.uint8))
    im = Image.new("RGBA", (W, H), (255, 255, 255, 0))
    im.putalpha(m)
    im.save(os.path.join(out, name))
    print(name)


# Párpados entre la ceja y las pestañas; mejillas bajo los ojos.
soft([(206, 101, 11, 4), (252, 101, 11, 4)], 1.6, "sombra.png")
soft([(199, 127, 9, 5), (259, 127, 9, 5)], 3.0, "rubor.png")
