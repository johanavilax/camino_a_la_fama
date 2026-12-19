from PIL import ImageDraw
# ---------- hoja 11: accesorios que faltaban y la blusa negra dibujada de verdad ----------
def top_center(c):
    ys, xs = np.where(lab == c); return ((xs.min() + xs.max()) / 2, ys.min())


def center(c):
    ys, xs = np.where(lab == c); return ((xs.min() + xs.max()) / 2, (ys.min() + ys.max()) / 2)


def width_k(c, w):
    xs = np.where((lab == c).any(0))[0]; return w / (xs.max() - xs.min())


def put(c, src, dst, k, name):
    save(uniform(c, src, dst, k), name)


def pair(cl, cr, name, h, ears=((194, 130), (269, 130))):
    """Aretes de botón: uno en cada lóbulo, centrados."""
    out = Image.new('RGBA', (W, H))
    for c, dst in ((cl, ears[0]), (cr, ears[1])):
        ys = np.where((lab == c).any(1))[0]
        out.alpha_composite(uniform(c, center(c), dst, h / (ys.max() - ys.min())))
    save(out, name)


put(1, top_center(1), (232, 184), width_k(1, 70), 'collar_diamantes')
pair(4, 5, 'aretes_rosa', 11)
put(3, center(3), (117, 436), width_k(3, 30), 'pulsera_cuentas')
put(2, center(2), (117, 436), width_k(2, 22), 'reloj_deportivo')
put(12, center(12), (348, 482), width_k(12, 96), 'clutch_dorado')

# blusa negra (11): puntos de la hoja -> los mismos lugares que la camiseta en el cuerpo
save(tps([((1150, 400), (206, 182)), ((1300, 400), (258, 182)), ((1225, 560), (231, 232)),
          ((1030, 455), (150, 200)), ((1415, 455), (312, 200)),
          ((1110, 428), (180, 190)), ((1340, 428), (282, 190)), ((1065, 440), (162, 194)), ((1385, 440), (300, 194)),
          ((950, 680), (127, 283)), ((1497, 680), (335, 283)),
          ((1060, 715), (161, 286)), ((1390, 715), (301, 286)),
          ((1080, 600), (180, 262)), ((1370, 600), (284, 262)),
          ((1110, 790), (188, 335)), ((1350, 790), (276, 335)),
          ((1075, 875), (176, 392)), ((1380, 875), (289, 392)), ((1225, 895), (231, 398))], [11]), 'blusa_negra')


def open_collar(name, poly=((204, 176), (259, 176), (242, 226), (231, 238), (220, 226))):
    """El cuello por dentro (negro) taparía el cuello de Laura: se borra para que se vea la piel."""
    path = f'{OUT}/{name}.png'
    im = Image.open(path).convert('RGBA'); a = np.asarray(im).copy()
    m = Image.new('L', (W, H), 0); ImageDraw.Draw(m).polygon(poly, fill=255)
    L = a[..., :3].astype(float) @ np.array([0.299, 0.587, 0.114]) / 255
    a[(np.asarray(m) > 0) & (L < 0.14), 3] = 0
    a[:187, 204:260, 3] = 0   # la línea de atrás del cuello
    Image.fromarray(a, 'RGBA').save(path)


import subprocess
# primero se sube la tela hasta el hombro y después se abre el cuello (si no, el relleno lo tapa)
subprocess.run([sys.executable, 'tools/fill_shoulder_gaps.py', BASE, f'{OUT}/blusa_negra.png'], check=True)
open_collar('blusa_negra')
