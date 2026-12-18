"""Acomoda la ropa de una hoja de IA (fondo verde) al cuerpo de Laura: capas 460x960.
Uso: python3 tools/fit_clothes_sheet.py hoja.png art/doll/front/base.png art/doll/front tools/clothes_sheets/hoja3.py
El último archivo dice qué pieza de la hoja es cada prenda y dónde cae en el cuerpo."""
import sys, numpy as np
from PIL import Image
from scipy import ndimage
from scipy.interpolate import RBFInterpolator

SHEET = sys.argv[1]; BASE = sys.argv[2]; OUT = sys.argv[3]; PIECES = sys.argv[4]
S = np.asarray(Image.open(SHEET).convert('RGB')).astype(np.float32)
r, g, b = S[..., 0], S[..., 1], S[..., 2]
gr = g - np.maximum(r, b)
A = np.clip((150 - gr) / 90, 0, 1)
Sd = S.copy(); Sd[..., 1] = np.minimum(g, np.maximum(r, b) + 10)
lab, _ = ndimage.label(ndimage.binary_closing(gr < 100, iterations=2))
lab = ndimage.grey_dilation(lab, size=3)  # incluye el borde suave
W, H = 460, 960
BA = np.asarray(Image.open(BASE))[..., 3] > 128


def sample(sx, sy, comps):
    mask = np.isin(lab, comps).astype(np.float32) * A
    out = np.zeros((H, W, 4), np.float32)
    for c in range(3):
        out[..., c] = ndimage.map_coordinates(Sd[..., c], [sy, sx], order=1, mode='constant')
    out[..., 3] = ndimage.map_coordinates(mask, [sy, sx], order=1, mode='constant') * 255
    return Image.fromarray(np.clip(out, 0, 255).astype(np.uint8), 'RGBA')


def tps(pairs, comps, smooth=0.0):
    src = np.array([p[0] for p in pairs], float); dst = np.array([p[1] for p in pairs], float)
    M = np.linalg.lstsq(np.c_[dst, np.ones(len(dst))], src, rcond=None)[0]
    corners = np.array([[-200, -200], [W + 200, -200], [-200, H + 200], [W + 200, H + 200]], float)
    f = RBFInterpolator(np.r_[dst, corners], np.r_[src, np.c_[corners, np.ones(4)] @ M], kernel='thin_plate_spline', smoothing=smooth)
    yy, xx = np.mgrid[0:H, 0:W]
    sp = f(np.c_[xx.ravel(), yy.ravel()].astype(float))
    return sample(sp[:, 0].reshape(H, W), sp[:, 1].reshape(H, W), comps)


def segs(row, lo=0, hi=10**6, minw=3):
    xs = np.where(row)[0]
    if len(xs) == 0: return []
    br = np.where(np.diff(xs) > 1)[0]
    out = [(int(s), int(e)) for s, e in zip([xs[0]] + list(xs[br + 1]), list(xs[br]) + [xs[-1]]) if e - s >= minw]
    return [s for s in out if lo <= (s[0] + s[1]) / 2 <= hi]


def body_segs(y):
    """Tronco o piernas en la fila y (sin los brazos)."""
    s = segs(BA[y], 140, 322)
    if y < 445 and s:
        mid = [x for x in s if x[0] <= 232 <= x[1]]
        if not mid:
            legs = [x for x in s if 160 <= (x[0] + x[1]) / 2 <= 300]
            mid = [(min(a for a, _ in legs), max(b for _, b in legs))] if legs else []
        s = mid
    return s


def pants(comp, src_ys, dst_ys, mode, margin=2.0):
    comps = comp if isinstance(comp, list) else [comp]
    """Pantalón por pierna: cada fila del destino toma la fila que le toca del original
    y la estira para cubrir la pierna (tight) o con su holgura (loose)."""
    m = np.isin(lab, comps) & (A > 0.5)
    sx = np.full((H, W), -10.0); sy = np.full((H, W), -10.0)
    ys_all = np.where(m.any(1))[0]
    hip_src = max(e - s for y in ys_all[:40] for s, e in segs(m[y]))
    k = (310 - 150) / hip_src
    for y in range(int(dst_ys[0]), int(dst_ys[-1]) + 1):
        syy = float(np.interp(y, dst_ys, src_ys))
        ss = segs(m[int(round(syy))])
        ts = body_segs(min(y, 935))
        if not ss or not ts: continue
        if len(ss) != len(ts):
            if len(ss) == 1 and len(ts) == 2: ts = [(ts[0][0], ts[1][1])]
            elif len(ss) == 2 and len(ts) == 1:
                c = (ts[0][0] + ts[0][1]) / 2; ts = [(ts[0][0], c - 1), (c + 1, ts[0][1])]
            else: continue
        for (a, bb), (c, d) in zip(ss, ts):
            mid = (c + d) / 2; half = (d - c) / 2 + margin
            if mode == 'loose': half = max(half + 4, (bb - a) / 2 * k)
            x0, x1 = int(np.floor(mid - half)), int(np.ceil(mid + half))
            for x in range(max(0, x0), min(W, x1 + 1)):
                t = (x - (mid - half)) / (2 * half)
                sx[y, x] = a + t * (bb - a); sy[y, x] = syy
    return sample(sx, sy, comps)


def uniform(comp, src_pt, dst_pt, scale, comps=None):
    yy, xx = np.mgrid[0:H, 0:W].astype(float)
    return sample(src_pt[0] + (xx - dst_pt[0]) / scale, src_pt[1] + (yy - dst_pt[1]) / scale, comps or [comp])


def save(im, name):
    im.save(f'{OUT}/{name}.png')



def dress(comp, marks, name):
    """Vestido por filas: marks = [(fila hoja, fila cuerpo, ancho en el cuerpo o None)].
    Cada fila se escala para que el ancho calce con el cuerpo; None = sigue la escala anterior
    (así la falda mantiene su vuelo)."""
    m = np.isin(lab, [comp]) & (A > 0.5)
    def width(y):
        xs = np.where(m[int(y)])[0]; return (xs.max() - xs.min()) if len(xs) else 1
    ks = []; k = None
    for sy_, dy_, dw in marks:
        if dw is not None: k = dw / width(sy_)
        ks.append(k)
    first = next(k for k in ks if k is not None)
    ks = [first if k is None else k for k in ks]
    sys_ = [mk[0] for mk in marks]; dys = [mk[1] for mk in marks]
    wy = [mk[0] for mk in marks if mk[2] is not None]
    xs = np.where(m[int(np.median(wy))])[0]; cs = (xs.min() + xs.max()) / 2
    yy, xx = np.mgrid[0:H, 0:W].astype(float)
    sy = np.interp(yy, dys, sys_, left=-1e4, right=-1e4)
    kk = np.interp(yy, dys, ks)
    save(sample(cs + (xx - 231) / kk, sy, [comp]), name)


def ys_of(c):
    m = lab == c; ys = np.where(m.any(1))[0]; return ys.min(), ys.max(), m


def crotch(c):
    m = (lab == c) & (A > 0.5); y0 = np.where(m.any(1))[0].min()
    for y in range(y0 + 10, m.shape[0]):
        if len(segs(m[y])) >= 2: return y


def waist_fit(c, name, top_y, width):
    m = (lab == c) & (A > 0.5); ys = np.where(m.any(1))[0]; y0 = ys.min() + 3
    s = segs(m[y0]); a, bb = s[0][0], s[-1][1]
    k = width / (bb - a)
    save(uniform(c, ((a + bb) / 2, y0), (231, top_y), k), name)


def shoe(cl, cr, name, width_extra=8, lift=0):
    out = Image.new('RGBA', (W, H))
    for c, (fx0, fx1) in ((cl, (124, 164)), (cr, (292, 333))):
        m = (lab == c) & (A > 0.5); ys, xs = np.where(m)
        k = (fx1 - fx0 + width_extra) / (xs.max() - xs.min())
        out.alpha_composite(uniform(c, ((xs.min() + xs.max()) / 2, ys.max()), ((fx0 + fx1) / 2, 949 - lift), k))
    save(out, name)



if __name__ == "__main__":
    exec(open(PIECES).read())
