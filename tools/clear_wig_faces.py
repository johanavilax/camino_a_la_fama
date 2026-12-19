"""Quita del pelo de adelante lo que tapa las mejillas y la mandíbula (de los ojos para abajo).
En las hojas de pelucas, por el hueco de la cara se veía el pelo de adentro; al ponerlo
adelante quedaban manchas oscuras sobre la cara, peor con las caras nuevas (cara_N.png).
La zona es la piel de la base y de todas las caras, rellena (labios incluidos).
Uso: python3 tools/clear_wig_faces.py art/doll/front"""
import glob
import sys

import numpy as np
from PIL import Image
from scipy import ndimage

folder = sys.argv[1].rstrip("/")
Y0, Y1, X0, X1 = 100, 176, 192, 269   # de los ojos a la barbilla, sin las orejas
mask = np.zeros((960, 460), bool)
for f in [f"{folder}/base.png"] + sorted(glob.glob(f"{folder}/cara_*.png")):
    a = np.asarray(Image.open(f).convert("RGBA")).astype(float)
    r, g, b, al = a[..., 0], a[..., 1], a[..., 2], a[..., 3]
    L = 0.299 * r + 0.587 * g + 0.114 * b
    skin = (al > 128) & (r > g) & (g > b) & (L > 110) & (r - b > 40)
    mask |= skin
band = np.zeros_like(mask)
band[Y0:Y1, X0:X1] = True
mask = ndimage.binary_fill_holes(mask & band)
mask = ndimage.binary_erosion(mask, iterations=1)   # deja el contorno de la cara
# Los pelos largos de la primera hoja (pelo_largo*) no tienen el problema: no se tocan.
for f in sorted(g for g in glob.glob(f"{folder}/*_adelante.png") if "/pelo_largo" not in g):
    a = np.asarray(Image.open(f).convert("RGBA")).copy()
    n = int((a[..., 3][mask] > 0).sum())
    a[mask, 3] = 0
    Image.fromarray(a, "RGBA").save(f)
    print(f, n, "px")
