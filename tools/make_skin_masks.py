"""Capas de piel en gris para cambiar el tono de piel de la Laura por piezas sin redibujarla.
De base.png y de cada cara_N.png saca los píxeles de piel (sin labios, ojos, pelo ni contorno)
con su sombreado en gris: gris = brillo / brillo típico de la piel * GRAY. LayeredFigure la dibuja
encima teñida con Look.skin / GRAY, así la piel queda del tono nuevo con las mismas luces y sombras.
Escribe art/doll/front/mascaras/piel_base.png y piel_cara_N.png.
Uso: python3 tools/make_skin_masks.py art/doll/front"""
import glob
import os
import sys

import numpy as np
from PIL import Image, ImageFilter

GRAY = 0.75   # tiene que ser el mismo número que LayeredFigure.SKIN_GRAY
folder = sys.argv[1].rstrip("/")
out = os.path.join(folder, "mascaras")
os.makedirs(out, exist_ok=True)
for f in [f"{folder}/base.png"] + sorted(glob.glob(f"{folder}/cara_*.png")):
    a = np.asarray(Image.open(f).convert("RGBA")).astype(np.float32)
    r, g, b, al = a[..., 0], a[..., 1], a[..., 2], a[..., 3]
    L = 0.299 * r + 0.587 * g + 0.114 * b
    lips = (r > 140) & (r > g * 1.9)
    white = (L > 215) & (r - b < 30)            # lo blanco de los ojos y los brillos
    # piel = todo lo cálido y claro (incluye sombra y rubor pintados, que se tiñen con la piel)
    skin = (al > 200) & (r > g + 12) & (L > 82) & ~lips & ~white
    ref = float(np.median(L[skin]))
    gray = np.clip(L / ref * GRAY * 255, 0, 255).astype(np.uint8)
    alpha = Image.fromarray((skin * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(0.7))
    alpha = Image.fromarray(np.minimum(np.asarray(alpha), al.astype(np.uint8)))
    name = "piel_" + os.path.basename(f)
    Image.merge("RGBA", [Image.fromarray(gray)] * 3 + [alpha]).save(os.path.join(out, name))
    print(name, int(skin.sum()), "px, brillo típico", round(ref))
