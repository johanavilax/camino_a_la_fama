# ---------- hoja 5: chaquetas (capa "outer", abiertas al centro) ----------
# Las mangas van a puntos fijos del brazo de Laura; el torso (cuello, abertura, ruedo)
# sigue la forma de la hoja escalada desde los hombros.
ARM = {  # destino en el cuerpo
    'sh_l': (145, 201), 'lo1_l': (141, 268), 'lo2_l': (124, 335), 'lo3_l': (111, 405), 'cuff_lo': (104, 440),
    'pit_l': (177, 282), 'mid_l': (159, 365), 'cuff_li': (128, 445),
    'sh_r': (317, 201), 'lo1_r': (321, 268), 'lo2_r': (337, 335), 'lo3_r': (348, 405), 'cuff_ro': (360, 440),
    'pit_r': (286, 282), 'mid_r': (303, 365), 'cuff_ri': (334, 445),
}


def open_neck(im):
    """Quita la parte de atrás del cuello (en la hoja se ve por dentro y aquí parecería un collar)."""
    a = np.asarray(im).copy()
    a[:216, 207:258, 3] = 0
    return Image.fromarray(a, 'RGBA')


def jacket(comp, p, name):
    """p: puntos de la hoja. Llaves de ARM + collar, neck_l/r, hem_l/r, open_l/r (lista)."""
    k = (ARM['sh_r'][0] - ARM['sh_l'][0]) / (p['sh_r'][0] - p['sh_l'][0])
    cx = (p['sh_l'][0] + p['sh_r'][0]) / 2; cy = (p['sh_l'][1] + p['sh_r'][1]) / 2
    def body(q): return (231 + (q[0] - cx) * k, 206 + (q[1] - cy) * k)
    pairs = [(p[key], ARM[key]) for key in ARM]
    for key in ('collar', 'neck_l', 'neck_r'):
        pairs.append((p[key], body(p[key])))
    for key, side in (('hem_l', -1), ('hem_r', 1)):
        x, y = body(p[key])
        if y > 380:  # que el ruedo no apriete la cadera
            x = min(x, 150) if side < 0 else max(x, 312)
        pairs.append((p[key], (x, y)))
    for key in ('open_l', 'open_r'):
        pairs += [(q, body(q)) for q in p[key]]
    # línea del hombro: el borde de arriba de la chaqueta entre cuello y hombro va pegado al
    # hombro de Laura (si no, con pelo corto se ve piel encima de la chaqueta)
    m = lab == comp
    for side in ('l', 'r'):
        n, sh = p['neck_' + side], p['sh_' + side]
        bn, bsh = body(n), ARM['sh_' + side]
        for t in (0.35, 0.7):
            sx = int(round(n[0] + (sh[0] - n[0]) * t))
            ys = np.where(m[:, sx])[0]
            sy = ys[ys >= min(n[1], sh[1]) - 5].min()
            bx = bn[0] + (bsh[0] - bn[0]) * t
            pairs.append(((sx, sy), (bx, 195 + 4 * t)))
    save(open_neck(tps(pairs, [comp])), name)


jacket(1, {'collar': (315, 10), 'neck_l': (247, 40), 'neck_r': (381, 40), 'sh_l': (187, 55), 'sh_r': (443, 55),
           'lo1_l': (164, 150), 'lo2_l': (141, 250), 'lo3_l': (112, 350), 'cuff_lo': (95, 400),
           'pit_l': (200, 275), 'mid_l': (172, 346), 'cuff_li': (145, 417),
           'lo1_r': (459, 150), 'lo2_r': (481, 250), 'lo3_r': (512, 350), 'cuff_ro': (534, 400),
           'pit_r': (412, 275), 'mid_r': (450, 346), 'cuff_ri': (487, 417),
           'hem_l': (178, 381), 'hem_r': (450, 381),
           'open_l': [(275, 60), (275, 250), (256, 420)], 'open_r': [(347, 60), (347, 250), (378, 420)]}, 'blazer_rosa')
jacket(2, {'collar': (837, 10), 'neck_l': (759, 28), 'neck_r': (919, 28), 'sh_l': (700, 59), 'sh_r': (975, 59),
           'lo1_l': (675, 150), 'lo2_l': (659, 250), 'lo3_l': (637, 350), 'cuff_lo': (619, 425),
           'pit_l': (725, 215), 'mid_l': (700, 330), 'cuff_li': (666, 434),
           'lo1_r': (1006, 150), 'lo2_r': (1019, 250), 'lo3_r': (1041, 350), 'cuff_ro': (1062, 425),
           'pit_r': (941, 212), 'mid_r': (959, 337), 'cuff_ri': (1012, 434),
           'hem_l': (725, 300), 'hem_r': (953, 300),
           'open_l': [(800, 62), (822, 187), (805, 330)], 'open_r': [(875, 62), (856, 187), (880, 320)]}, 'cuero_vino')
jacket(3, {'collar': (1373, 8), 'neck_l': (1297, 43), 'neck_r': (1447, 43), 'sh_l': (1233, 63), 'sh_r': (1507, 63),
           'lo1_l': (1213, 150), 'lo2_l': (1190, 250), 'lo3_l': (1163, 350), 'cuff_lo': (1140, 427),
           'pit_l': (1257, 220), 'mid_l': (1220, 347), 'cuff_li': (1197, 440),
           'lo1_r': (1530, 150), 'lo2_r': (1553, 250), 'lo3_r': (1580, 350), 'cuff_ro': (1601, 413),
           'pit_r': (1483, 220), 'mid_r': (1520, 347), 'cuff_ri': (1547, 440),
           'hem_l': (1250, 347), 'hem_r': (1493, 347),
           'open_l': [(1340, 60), (1350, 250), (1327, 367)], 'open_r': [(1390, 60), (1390, 250), (1413, 367)]}, 'mezclilla_azul')
jacket(4, {'collar': (311, 434), 'neck_l': (222, 471), 'neck_r': (399, 471), 'sh_l': (195, 479), 'sh_r': (434, 479),
           'lo1_l': (172, 567), 'lo2_l': (145, 665), 'lo3_l': (115, 760), 'cuff_lo': (97, 794),
           'pit_l': (217, 640), 'mid_l': (195, 748), 'cuff_li': (168, 813),
           'lo1_r': (457, 567), 'lo2_r': (484, 665), 'lo3_r': (511, 760), 'cuff_ro': (530, 794),
           'pit_r': (411, 640), 'mid_r': (434, 748), 'cuff_ri': (461, 813),
           'hem_l': (153, 898), 'hem_r': (472, 898),
           'open_l': [(288, 480), (288, 700), (272, 929)], 'open_r': [(345, 480), (345, 700), (357, 929)]}, 'abrigo_camel')
jacket(5, {'collar': (1370, 441), 'neck_l': (1306, 491), 'neck_r': (1456, 491), 'sh_l': (1249, 501), 'sh_r': (1491, 501),
           'lo1_l': (1216, 594), 'lo2_l': (1181, 723), 'lo3_l': (1152, 819), 'cuff_lo': (1141, 866),
           'pit_l': (1266, 644), 'mid_l': (1238, 773), 'cuff_li': (1191, 859),
           'lo1_r': (1524, 594), 'lo2_r': (1556, 723), 'lo3_r': (1584, 819), 'cuff_ro': (1599, 851),
           'pit_r': (1477, 644), 'mid_r': (1499, 773), 'cuff_ri': (1549, 873),
           'hem_l': (1249, 826), 'hem_r': (1491, 826),
           'open_l': [(1334, 520), (1334, 700), (1331, 844)], 'open_r': [(1402, 520), (1402, 700), (1409, 844)]}, 'deportiva_rosa')
# estola de piel: sin mangas, misma forma escalada alrededor del cuello
save(open_neck(uniform(6, (839, 540), (231, 205), 0.6)), 'estola_rosa')
