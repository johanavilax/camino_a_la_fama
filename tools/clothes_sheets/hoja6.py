# ---------- hoja 6: accesorios (cada uno escalado entero a su lugar del cuerpo) ----------
# put(componente, punto de la hoja, punto del cuerpo, escala)
def top_center(c):
    ys, xs = np.where(lab == c); return ((xs.min() + xs.max()) / 2, ys.min())


def bottom_center(c):
    ys, xs = np.where(lab == c); return ((xs.min() + xs.max()) / 2, ys.max())


def center(c):
    ys, xs = np.where(lab == c); return ((xs.min() + xs.max()) / 2, (ys.min() + ys.max()) / 2)


def width_k(c, w):
    xs = np.where((lab == c).any(0))[0]; return w / (xs.max() - xs.min())


def put(c, src, dst, k, name):
    save(uniform(c, src, dst, k), name)


def pair(cl, cr, name, h=22, ears=((194, 128), (269, 128))):
    """Aretes: uno en cada oreja, colgando desde arriba."""
    out = Image.new('RGBA', (W, H))
    for c, dst in ((cl, ears[0]), (cr, ears[1])):
        ys = np.where((lab == c).any(1))[0]
        out.alpha_composite(uniform(c, top_center(c), dst, h / (ys.max() - ys.min())))
    save(out, name)


# cabeza: lentes a la altura de los ojos (y 110), sombreros sobre la frente
for c, name in ((5, 'gafas_rosas'), (6, 'gafas_gato_blancas'), (7, 'gafas_redondas')):
    put(c, center(c), (232, 110), width_k(c, 84), name)
# Los sombreros se guardan HAT_LIFT px más abajo (LayeredFigure los sube al dibujar),
# así la copa cabe aunque pase por arriba de la imagen.
HAT_LIFT = 120
put(1, bottom_center(1), (234, 96 + HAT_LIFT), width_k(1, 240), 'sombrero_playa')
put(2, bottom_center(2), (240, 90 + HAT_LIFT), width_k(2, 178), 'gorra_rosa')
put(4, bottom_center(4), (234, 66 + HAT_LIFT), width_k(4, 160), 'boina_roja')
put(3, bottom_center(3), (232, 60 + HAT_LIFT), width_k(3, 84), 'tiara')
# orejas
pair(14, 15, 'aretes_perla')
pair(10, 11, 'aros_dorados', 26)
pair(12, 13, 'aretes_diamante', 24)
# cuello
put(8, top_center(8), (232, 186), width_k(8, 64), 'collar_dorado')
put(9, top_center(9), (232, 188), width_k(9, 62), 'collar_perlas')
put(16, center(16), (232, 183), width_k(16, 46), 'gargantilla_dorada')
# muñeca izquierda y bolso en la mano derecha
put(17, center(17), (117, 436), width_k(17, 26), 'pulsera_dorada')
put(21, center(21), (117, 434), width_k(21, 28), 'brazaletes_dorados')
put(20, center(20), (117, 436), width_k(20, 24), 'reloj_dorado')
put(19, top_center(19), (350, 452), width_k(19, 72), 'bolso_rosa')
put(18, top_center(18), (352, 446), width_k(18, 86), 'bolso_paja')
put(23, center(23), (354, 482), width_k(23, 70), 'clutch_plateado')
# cintura
put(24, center(24), (231, 336), width_k(24, 100), 'cinturon_dorado')
put(22, top_center(22), (231, 326), width_k(22, 100), 'cinturon_cadena')
