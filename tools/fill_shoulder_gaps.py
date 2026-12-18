"""Sube el borde de arriba de una capa de ropa hasta el hombro de Laura: con el pelo corto se
veía piel entre el hombro y la tela. En cada columna del hombro alarga la tela hacia arriba
(con su contorno) hasta la silueta del cuerpo. Uso: python3 tools/fill_shoulder_gaps.py base.png capa.png ..."""
import sys
import numpy as np
from PIL import Image
from scipy import ndimage

SPANS = ((136, 214), (250, 330))
OUTLINE = (52, 44, 50, 255)  # hombro izquierdo y derecho (sin el cuello)
MAX_GAP = 16
body = np.asarray(Image.open(sys.argv[1]).convert('RGBA'))[..., 3] > 128
for path in sys.argv[2:]:
    a = np.asarray(Image.open(path).convert('RGBA')).copy()
    solid = a[..., 3] > 128
    n = 0
    for x0, x1 in SPANS:
        for x in range(x0, x1):
            bt = np.where(body[150:260, x])[0]
            ct = np.where(solid[150:260, x])[0]
            if not len(bt) or not len(ct):
                continue
            btop, ctop = 150 + bt.min(), 150 + ct.min()
            gap = ctop - btop
            if 0 < gap <= MAX_GAP:
                fill = a[min(ctop + 6, a.shape[0] - 1), x]
                a[btop:ctop + 1, x] = fill
                a[btop:btop + 2, x] = OUTLINE   # contorno arriba
                n += gap
    # rendijas entre manga y cuerpo: cierre morfológico en la franja de los hombros
    solid = a[..., 3] > 128
    gap = ndimage.binary_closing(solid, np.ones((3, 3)), iterations=7) & ~solid & body
    gap[:195] = False; gap[250:] = False
    _, (iy, ix) = ndimage.distance_transform_edt(~solid, return_indices=True)
    a[gap] = a[iy[gap], ix[gap]]; a[gap, 3] = 255
    n += int(gap.sum())
    Image.fromarray(a, 'RGBA').save(path)
    print(path, n, 'px')
