"""Caras nuevas para la Laura por piezas, de una hoja de IA con 8 cabezas de frente sobre verde
(tools/clothes_sheets/hoja9_caras.png). Cada cara se escala y se mueve para que sus ojos caigan donde
están los de base.png, se iguala el tono de piel al de la base y se corta en el cuello (con un
degradé) para que siga el cuerpo de la base. Escribe art/doll/front/cara_1.png ... cara_8.png.
Uso: python3 tools/make_faces.py tools/clothes_sheets/hoja9_caras.png art/doll/front"""
import sys

import numpy as np
from PIL import Image
from scipy import ndimage

SHEET, FOLDER = sys.argv[1], sys.argv[2].rstrip("/")
W, H = 460, 960
NECK_CUT = (170, 184)   # de dónde a dónde se desvanece la cara hacia el cuello de la base


def eye_centers(rgb, alpha, box):
    """Los dos manchones oscuros más grandes de la franja de los ojos (pupila + delineado)."""
    x0, y0, x1, y1 = box
    L = rgb[..., :3].astype(float) @ [0.299, 0.587, 0.114]
    dark = (L[y0:y1, x0:x1] < 70) & (alpha[y0:y1, x0:x1] > 0)
    lab, n = ndimage.label(dark)
    sizes = ndimage.sum(dark, lab, range(1, n + 1))
    best = np.argsort(sizes)[::-1][:2] + 1
    pts = sorted((c[1] + x0, c[0] + y0) for c in (ndimage.center_of_mass(dark, lab, i) for i in best))
    return np.array(pts)


def cheek(rgb):
    """Tono de piel en la frente y el cuello (sin rubor), en coordenadas de la capa."""
    zones = np.concatenate([rgb[72:80, 220:240, :3].reshape(-1, 3), rgb[160:168, 222:238, :3].reshape(-1, 3)])
    return np.median(zones.astype(float), axis=0)


base = np.asarray(Image.open(f"{FOLDER}/base.png").convert("RGBA"))
base_eyes = eye_centers(base, base[..., 3], (185, 100, 275, 118))
base_skin = cheek(base)

S = np.asarray(Image.open(SHEET).convert("RGB")).astype(np.float32)
r, g, b = S[..., 0], S[..., 1], S[..., 2]
gr = g - np.maximum(r, b)
alpha_sheet = np.clip((150 - gr) / 90, 0, 1)
Sd = S.copy()
Sd[..., 1] = np.minimum(g, np.maximum(r, b) + 10)   # quita el verde de los bordes
lab, _ = ndimage.label(ndimage.binary_closing(gr < 100, iterations=2))
boxes = [(i + 1, sl) for i, sl in enumerate(ndimage.find_objects(lab)) if (lab[sl] == i + 1).sum() > 20000]
# orden de lectura: fila de arriba y luego la de abajo, de izquierda a derecha
boxes.sort(key=lambda t: (t[1][0].start > S.shape[0] / 2, t[1][1].start))

yy, xx = np.mgrid[0:H, 0:W].astype(float)
for n, (cid, sl) in enumerate(boxes, 1):
    y0, y1, x0, x1 = sl[0].start, sl[0].stop, sl[1].start, sl[1].stop
    h = y1 - y0
    eyes = eye_centers(Sd, (lab == cid).astype(float), (x0 + 30, int(y0 + 0.38 * h), x1 - 30, int(y0 + 0.5 * h)))
    k = np.linalg.norm(base_eyes[1] - base_eyes[0]) / np.linalg.norm(eyes[1] - eyes[0])
    mid_b, mid_s = base_eyes.mean(0), eyes.mean(0)
    sx = mid_s[0] + (xx - mid_b[0]) / k
    sy = mid_s[1] + (yy - mid_b[1]) / k
    ok = (sx >= 0) & (sx < S.shape[1] - 1) & (sy >= 0) & (sy < S.shape[0] - 1)
    out = np.zeros((H, W, 4), np.float32)
    own = (lab == cid).astype(np.float32)
    for c in range(3):
        out[..., c] = ndimage.map_coordinates(Sd[..., c], [sy, sx], order=1, mode="constant")
    a = ndimage.map_coordinates(alpha_sheet * own, [sy, sx], order=1)
    a[yy > 150] *= base[..., 3][yy > 150] / 255.0   # el cuello no se sale del cuerpo de la base
    a[~ok] = 0
    # fundido hacia el cuello de la base
    fade = np.clip((NECK_CUT[1] - yy) / (NECK_CUT[1] - NECK_CUT[0]), 0, 1)
    out[..., 3] = a * fade * 255
    # mismo tono de piel que la base (mejilla izquierda)
    face_skin = cheek(out)
    gain = base_skin / np.maximum(face_skin, 1)
    out[..., :3] = np.clip(out[..., :3] * gain, 0, 255)
    Image.fromarray(out.astype(np.uint8), "RGBA").save(f"{FOLDER}/cara_{n}.png")
    print(f"cara_{n}: escala {k:.3f}, piel x{gain.round(2)}")
