# ---------- hoja 7: sombreros de frente (reemplazan la gorra y el sombrero de la hoja 6) ----------
HAT_LIFT = 120  # igual que LayeredFigure.HAT_LIFT: la capa se guarda más abajo para que quepa la copa


def hat(c, bottom_y, width, name):
    ys, xs = np.where(lab == c)
    k = width / (xs.max() - xs.min())
    save(uniform(c, ((xs.min() + xs.max()) / 2, ys.max()), (232, bottom_y + HAT_LIFT), k), name)


hat(1, 90, 148, 'gorra_rosa')
hat(2, 90, 148, 'gorra_blanca')
hat(4, 94, 232, 'sombrero_playa')
hat(3, 90, 214, 'sombrero_negro')
