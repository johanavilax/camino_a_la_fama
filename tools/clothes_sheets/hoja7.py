# ---------- hoja 7: sombreros de frente (reemplazan la gorra y el sombrero de la hoja 6) ----------
HAT_LIFT = 120  # igual que LayeredFigure.HAT_LIFT: la capa se guarda más abajo para que quepa la copa


def hat(c, bottom_y, width, name, squash=1.0):
    """squash < 1 baja la copa (las gorras de la hoja son muy altas para la cabeza de Laura)."""
    ys, xs = np.where(lab == c)
    k = width / (xs.max() - xs.min())
    sx, sy = (xs.min() + xs.max()) / 2, ys.max()
    yy, xx = np.mgrid[0:H, 0:W].astype(float)
    save(sample(sx + (xx - 232) / k, sy + (yy - bottom_y - HAT_LIFT) / (k * squash), [c]), name)


hat(1, 88, 132, 'gorra_rosa', 0.85)
hat(2, 88, 132, 'gorra_blanca', 0.85)
hat(4, 94, 232, 'sombrero_playa')
hat(3, 90, 214, 'sombrero_negro')
