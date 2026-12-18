# ---------- hoja 8: peinados (cada uno en dos capas: atrás y adelante) ----------
# Cada peluca se escala para que el hueco de la cara calce con la cara de Laura:
# el borde de arriba del hueco (donde empieza la frente) va a HAIRLINE y su ancho a FACE_W.
# Adelante = lo que cae sobre el cuerpo de Laura (frente, flequillo, mechones sobre los hombros);
# atrás = el resto (moños, colas y lo que queda fuera de la silueta).
HAIRLINE = (230, 57)
FACE_W = 76


def hole_rows(c):
    m = (lab == c) & (A > 0.5)
    xs = np.where(m.any(0))[0]; xc = int((xs.min() + xs.max()) / 2)
    col = m[:, xc]; ys = np.where(col)[0]
    top = ys.min()
    hy = next(y for y in range(top, m.shape[0]) if not col[y])  # primera fila sin pelo bajo la coronilla
    return m, xc, hy


_B = np.asarray(Image.open(BASE).convert('RGBA')).astype(np.float32)
_L = _B[..., :3] @ np.array([0.299, 0.587, 0.114]) / 255
_skin = (_B[..., 3] > 128) & (_B[..., 0] > 200) & (_L > 0.55)
_yy, _xx = np.mgrid[0:BA.shape[0], 0:BA.shape[1]]
_face_oval = ((_xx - 230) / 39.0) ** 2 + ((_yy - 114) / 54.0) ** 2 < 1   # ojos, cejas y boca
BASE_HAIR = BA & (_yy < 170) & ~_skin & ~_face_oval


def base_hair_like(a):
    """El pelo pegado de la base, pintado del color de la peluca (si no, se asoma castaño)."""
    wig_px = a[..., 3] > 200
    med = np.median(a[wig_px][:, :3], axis=0)
    ml = np.median(_L[BASE_HAIR]) + 1e-3
    out = np.zeros_like(a)
    out[..., :3] = np.clip(med[None, None, :] * np.clip(_L / ml, 0.4, 1.15)[..., None], 0, 255)
    out[..., 3] = np.where(BASE_HAIR, _B[..., 3], 0)
    return out


def wig(c, name, dx=0, dy=0, face_w=FACE_W, k=None, hairline=None):
    m, xc, hy = hole_rows(c)
    if hairline is not None:  # los rizos tienen huecos: la frente se marca a mano
        xc, hy = hairline
    if k is None:
        widths = []
        for y in range(hy + 5, min(hy + 160, m.shape[0])):
            row = m[y]; l = xc
            while l > 0 and not row[l]: l -= 1
            r = xc
            while r < m.shape[1] - 1 and not row[r]: r += 1
            if l > 0 and r < m.shape[1] - 1: widths.append(r - l)
        k = face_w / max(widths)
    im = uniform(c, (xc, hy), (HAIRLINE[0] + dx, HAIRLINE[1] + dy), k)
    a = np.asarray(im).copy()
    rgb = a[..., :3].astype(int)
    a[..., 3] = np.where(rgb[..., 1] > np.maximum(rgb[..., 0], rgb[..., 2]) + 4, 0, a[..., 3])  # restos de verde
    over = ndimage.binary_erosion(BA, iterations=2)
    front = a.copy(); front[..., 3] = np.where(over, a[..., 3], 0)
    under = Image.fromarray(base_hair_like(a).astype(np.uint8), 'RGBA')
    under.alpha_composite(Image.fromarray(front, 'RGBA')); front = np.asarray(under).copy()
    back = a.copy(); back[..., 3] = np.where(over, 0, a[..., 3])
    Image.fromarray(front, 'RGBA').save(f'{OUT}/{name}_adelante.png')
    Image.fromarray(back, 'RGBA').save(f'{OUT}/{name}_atras.png')
    print(name, 'k=%.3f' % k)


wig(6, 'bob', face_w=84)
wig(2, 'cola')
wig(1, 'mono')
wig(7, 'rizos')
# el afro (componente 3) quedó fuera: a Johan no le gustó
wig(48, 'pixie')
wig(50, 'colitas')
wig(46, 'colmena')
wig(49, 'ondas')
wig(47, 'trenza')
