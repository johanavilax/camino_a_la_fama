"""Tacones de frente para la Laura por piezas (460x960). Uso: python3 tools/make_front_heels.py art/doll/front/base.png art/doll/front/tacones_rojos.png"""
import sys
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

S = 4  # dibujo a 4x y se reduce: bordes suaves
W, H = 460, 960
AXIS = 228.0  # eje entre los dos pies (pie izquierdo centrado en 144, derecho en 312)


def bez(p0, p1, p2, p3, n=24):
    t = np.linspace(0, 1, n)[:, None]
    p0, p1, p2, p3 = map(np.array, (p0, p1, p2, p3))
    return ((1 - t) ** 3 * p0 + 3 * (1 - t) ** 2 * t * p1 + 3 * (1 - t) * t ** 2 * p2 + t ** 3 * p3).tolist()


def left_shoe():
    """Contorno del zapato del pie izquierdo de la imagen (dedo gordo hacia la derecha)."""
    outer = bez((129.5, 896), (127, 906), (124, 916), (127, 932))
    toe = bez((127, 932), (133, 946), (143, 955), (149, 957))
    toe2 = bez((149, 957), (158, 951), (165, 938), (165, 922))
    inner = bez((165, 922), (165, 910), (164.5, 902), (164, 894))
    vamp = bez((164, 894), (160, 924), (136, 926), (129.5, 896))  # escote en U del empeine
    return outer + toe[1:] + toe2[1:] + inner[1:] + vamp[1:]


def heel():
    """Tacón fino que asoma por fuera, detrás del pie."""
    return [(131, 893), (126, 897), (121.5, 920), (120.2, 949), (122.4, 949), (125.5, 924), (130, 906)]


def mirror(pts):
    return [(2 * AXIS - x, y) for x, y in pts]


def draw(pts, flip):
    big = Image.new("RGBA", (W * S, H * S))
    d = ImageDraw.Draw(big)
    P = [(x * S, y * S) for x, y in pts]
    # relleno con degradado: rojo vivo arriba, más oscuro abajo y en los lados
    mask = Image.new("L", big.size)
    ImageDraw.Draw(mask).polygon(P, fill=255)
    ys, xs = np.mgrid[0:H * S, 0:W * S].astype(np.float32)
    cx = (2 * AXIS - 145) * S if flip else 145 * S
    t = np.clip((ys / S - 885) / 72, 0, 1)
    side = np.clip(np.abs(xs - cx) / (22 * S), 0, 1)
    shade = 1.0 - 0.28 * t - 0.35 * side ** 2
    col = np.zeros((H * S, W * S, 4), np.float32)
    col[..., 0] = 205 * shade
    col[..., 1] = 22 * shade
    col[..., 2] = 34 * shade
    col[..., 3] = np.asarray(mask, np.float32)
    big = Image.fromarray(np.clip(col, 0, 255).astype(np.uint8), "RGBA")
    d = ImageDraw.Draw(big)
    # forro del escote
    vamp = pts[-24:]
    d.line([(x * S, (y + 1.6) * S) for x, y in vamp], fill=(120, 10, 20, 255), width=int(2.2 * S))
    # brillo
    hx = (2 * AXIS - 136) if flip else 136
    hl = Image.new("RGBA", big.size)
    ImageDraw.Draw(hl).ellipse([(hx - 2) * S, 922 * S, (hx + 1.5) * S, 942 * S], fill=(255, 235, 235, 170))
    hl = hl.filter(ImageFilter.GaussianBlur(1.6 * S))
    hl.putalpha(Image.fromarray(np.minimum(np.asarray(hl)[..., 3], np.asarray(mask)).astype(np.uint8)))
    big.alpha_composite(hl)
    # contorno como el del dibujo
    d = ImageDraw.Draw(big)
    d.line(P + [P[0]], fill=(55, 18, 16, 255), width=int(1.6 * S), joint="curve")
    return big.resize((W, H), Image.LANCZOS)


def main(base_path, out_path):
    base = Image.open(base_path).convert("RGBA")
    out = Image.new("RGBA", (W, H))
    shoe = left_shoe()
    for flip in (False, True):
        hp = mirror(heel()) if flip else heel()
        hb = Image.new("RGBA", (W * S, H * S))
        ImageDraw.Draw(hb).polygon([(x * S, y * S) for x, y in hp], fill=(120, 12, 22, 255), outline=(55, 18, 16, 255), width=S)
        out.alpha_composite(hb.resize((W, H), Image.LANCZOS))
        out.alpha_composite(draw(mirror(shoe) if flip else shoe, flip))
    out.save(out_path)
    prev = base.copy(); prev.alpha_composite(out)
    bg = Image.new("RGBA", (W, H), (200, 180, 220, 255)); bg.alpha_composite(prev)
    bg.crop((100, 780, 360, 960)).resize((780, 540), Image.LANCZOS).save("/tmp/tacones_zoom.png")


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2])
