"""Máscaras de los brazos de la Laura por piezas (460x960), para que pueda levantarlos al celebrar.
Escribe art/doll/front/mascaras/brazo_izq.png, brazo_der.png y cuerpo.png (alfa = dónde va cada parte).
"izq" es el brazo a la izquierda de la imagen. LayeredFigure corta con ellas la base, la parte de arriba,
la chaqueta, las pulseras y el bolso, y gira los brazos desde el hombro (ARM_PIVOT_L / ARM_PIVOT_R).
Uso: python3 tools/make_arm_masks.py art/doll/front"""
import os
import sys

from PIL import Image, ImageDraw

W, H = 460, 960
# Del sobaco al hombro, afuera del brazo, y de vuelta por el hueco entre el brazo y la cintura.
LEFT = [(186, 276), (168, 190), (110, 170), (40, 580), (140, 580), (134, 500), (137, 440), (146, 400),
        (155, 380), (162, 360), (173, 340), (178, 320), (179, 300), (178, 280)]
RIGHT = [(W - x, y) for x, y in LEFT]


def mask(polys):
    m = Image.new("L", (W, H), 0)
    for p in polys:
        ImageDraw.Draw(m).polygon(p, fill=255)
    return m


def save(m, path):
    im = Image.new("RGBA", (W, H), (255, 255, 255, 0))
    im.putalpha(m)
    im.save(path)
    print(path)


out = os.path.join(sys.argv[1], "mascaras")
os.makedirs(out, exist_ok=True)
save(mask([LEFT]), os.path.join(out, "brazo_izq.png"))
save(mask([RIGHT]), os.path.join(out, "brazo_der.png"))
save(Image.eval(mask([LEFT, RIGHT]), lambda v: 255 - v), os.path.join(out, "cuerpo.png"))
