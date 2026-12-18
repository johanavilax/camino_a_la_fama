# ---------- hoja 4: novia, sirenas y ropa que faltaba ----------
# vestidos (fila hoja, fila cuerpo, ancho en el cuerpo o None)
dress(3, [(57, 228, None), (75, 244, 139), (129, 322, 86), (537, 900, 440), (612, 948, None)], 'vestido_novia')
dress(1, [(52, 228, None), (70, 244, 139), (124, 322, 86), (214, 425, 165), (265, 510, 160), (316, 600, 168), (396, 700, 210), (556, 900, 430), (618, 948, None)], 'vestido_sirena_rojo')
dress(2, [(53, 228, None), (71, 244, 139), (131, 322, 86), (215, 425, 165), (275, 510, 160), (329, 600, 168), (409, 700, 210), (581, 915, 430), (622, 948, None)], 'vestido_sirena_estrellas')
# partes de arriba
dress(6, [(693, 200, None), (705, 206, 85), (765, 240, None), (789, 252, 142), (885, 322, 90), (906, 338, None)], 'crop_dorado')
dress(7, [(738, 236, None), (774, 250, 142), (864, 322, 88), (930, 385, None)], 'corset_rosa')
# partes de abajo
y0, y1, _ = ys_of(4); cy = crotch(4)
save(pants(4, [y0, cy, y1], [334, 446, 846], 'tight', 1.5), 'leggings_rosas')
waist_fit(5, 'falda_lapiz_roja', 345, 132)
# zapatos
y0 = int(np.where((lab == 8).any(1))[0].min()); y1 = int(np.where((lab == 8).any(1))[0].max())
save(pants([8, 9], [y0, y1], [618, 950], 'tight', 3.5), 'botas_altas_blancas')
shoe(10, 11, 'botines_cafe', 8)
shoe(12, 13, 'plataformas_rosas', 8)
shoe(14, 15, 'bailarinas_rojas', 6)


def no_green(name, gmax, sheer=1.0):
    """El tul transparente deja ver el verde de la hoja: baja el verde a gmax(r, b)
    y deja más transparente (sheer < 1) lo que todavía era verdoso."""
    p = f'{OUT}/{name}.png'; a = np.asarray(Image.open(p)).astype(np.float32)
    greenish = a[..., 1] > np.maximum(a[..., 0], a[..., 2]) * 0.98
    a[..., 3] = np.where(greenish, a[..., 3] * sheer, a[..., 3])
    a[..., 1] = np.where(greenish, np.minimum(a[..., 1], gmax(a[..., 0], a[..., 2])), a[..., 1])
    Image.fromarray(a.astype(np.uint8), 'RGBA').save(p)


no_green('vestido_novia', lambda r, b: np.maximum(r, b))
no_green('vestido_sirena_estrellas', lambda r, b: 0.8 * r, 0.0)
