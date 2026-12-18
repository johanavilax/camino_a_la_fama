"""Quita el moño dibujado en la base de Laura (art/doll/front/base.png) para que los peinados
cortos no lo dejen asomar. Corta lo que sobresale de un círculo que sigue el cráneo y le pone
contorno oscuro. Uso: python3 tools/remove_base_bun.py art/doll/front/base.png"""
import sys
import numpy as np
from PIL import Image

CENTER, R, TOP_ONLY = (232, 100.3), 66.3, 60   # cráneo: círculo por (190,49), (232,34), (274,49)

path = sys.argv[1]
a = np.asarray(Image.open(path).convert('RGBA')).copy()
yy, xx = np.mgrid[0:a.shape[0], 0:a.shape[1]]
d = np.hypot(xx - CENTER[0], yy - CENTER[1])
cut = (d > R) & (yy < TOP_ONLY)
a[cut, 3] = 0
edge = (d > R - 2.2) & (d <= R) & (yy < TOP_ONLY) & (a[..., 3] > 0)
a[edge, :3] = (40, 20, 12)
Image.fromarray(a, 'RGBA').save(path)
