"""Hoja de contacto: junta varios dibujos recortados en una sola imagen para elegir el mejor.

Uso: python3 tools/contact_sheet.py salida.jpg art/people/*.png
El fondo es magenta para que se noten los restos de verde o los huecos del recorte.
"""
import sys
from PIL import Image, ImageDraw

W, H, COLS = 180, 300, 10


def main(out, files):
    rows = (len(files) + COLS - 1) // COLS
    sheet = Image.new("RGB", (W * COLS, (H + 18) * rows), (230, 40, 200))
    d = ImageDraw.Draw(sheet)
    for i, f in enumerate(files):
        im = Image.open(f).convert("RGBA")
        im.thumbnail((W - 6, H - 6))
        x, y = (i % COLS) * W, (i // COLS) * (H + 18)
        sheet.paste(im, (x + (W - im.width) // 2, y + H - im.height), im)
        d.text((x + 4, y + H + 2), f.split("/")[-1].rsplit(".", 1)[0], fill=(255, 255, 255))
    sheet.save(out, quality=85)


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2:])
