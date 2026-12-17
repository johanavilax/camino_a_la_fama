"""Dibuja a las personas del juego con un modelo de IA gratis y les quita el fondo.

Modelo: SDXL-Turbo (stabilityai/sdxl-turbo, pesos abiertos, corre en CPU en ~35 s por imagen).
Cada persona se dibuja sobre fondo verde liso; luego se recorta el fondo (el color del borde)
y se guarda solo la figura más grande en art/people/<id>.png.

Uso (necesita: pip install torch diffusers transformers accelerate scipy pillow):
    python3 tools/make_people.py            # todas
    python3 tools/make_people.py rosa vera  # solo algunas
    SEED=3 python3 tools/make_people.py leo # otra versión
    python3 tools/make_people.py --pets zeus  # mascotas (art/pets)
"""
import os
import sys

import numpy as np
from PIL import Image, ImageFilter
from scipy import ndimage

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "art", "people")
PROMPT = "full body cartoon character on plain bright green background, {desc}, head to toe, 2d fashion doll style, bold outlines, flat colors"

LAURA = "a glamorous young woman with long brown hair, big brown eyes, gold star hair clip, "   ## la protagonista, una versión por estilo

PEOPLE = {
    "johan": "a sweet nerdy young man with light tan skin, short messy dark brown hair, black rectangular glasses, navy cardigan over a white star t-shirt, beige chinos, white sneakers",
    "mafe": "a cheerful young latina woman with light tan skin, long wavy dark brown hair with a pink bow, pink heart sweater, white mini skirt, white sneakers",
    "isabela": "an elegant young latina woman with fair skin, long straight black hair, gold earrings, lilac silk blouse, white wide trousers, nude heels",
    "andrea": "a sporty young woman with tan skin, curly brown ponytail, yellow crop top, denim jacket, black leggings, white sneakers",
    "alejandra": "a chic young woman with fair skin, long honey blonde hair, red lipstick, black leather jacket, red mini dress, black boots",
    "alejandra_s": "a sweet young woman with light tan skin, shoulder length auburn hair, round glasses, sky blue floral dress, white cardigan, white flats",
    "sam": "a cool alternative young man with pale skin, messy black hair with a purple streak, eyeliner, silver lip ring, black band t-shirt, ripped black jeans, studded belt, black combat boots",
    "valen": "a glamorous young woman with brown skin, long dark curly hair, gold hoop earrings, coral off-shoulder dress, gold sandals",
    "laura_casual": LAURA + "white t-shirt, blue jeans, white sneakers",
    "laura_elegante": LAURA + "elegant red satin evening gown, gold heels, gold earrings",
    "laura_fiesta": LAURA + "sparkly pink sequin mini dress, silver heels",
    "laura_playa": LAURA + "floral bikini top, sarong skirt, sandals, sunglasses on head",
    "laura_deportivo": LAURA + "pink crop hoodie, black leggings, white sneakers",
    "laura_novia": LAURA + "white wedding gown with veil, holding a bouquet",
    "marco": "a charming young man chef with tan skin, wavy dark brown hair, cream button shirt with rolled sleeves, brown trousers, brown loafers",
    "leo": "a sunny young man photographer with tan skin, shoulder length blonde hair, black sunglasses, light blue tank top, yellow shorts, white sneakers, standing, empty hands",
    "nico": "a handsome young male DJ with fair skin, black quiff hair, black leather jacket, dark t-shirt, dark jeans, black boots, headphones around his neck",
    "adrian": "an elegant mysterious young man movie actor with fair skin, dark brown hair in a man bun, navy blue suit, brown shoes",
    "mateo": "a young man yacht captain with brown skin, short black hair, navy captain cap, brown sunglasses, white shirt, teal shorts, beige boat shoes",
    "rafael": "a young black man singer with dark brown skin, afro hair, coral red t-shirt, dark jeans, yellow sneakers, guitar on his back",
    "ethan": "a shy young tech founder man with pale skin, blonde quiff, round black glasses, lilac jacket, cream trousers, white sneakers",
    "dante": "an athletic young man soccer star with brown skin, black buzz cut, green t-shirt, dark navy shorts, pink sneakers",
    "julien": "a stylish young man fashion designer with fair skin, long black hair, black beret, black suit, gold necklace, black shoes",
    "luca": "a romantic young nobleman with fair skin, wavy light brown hair, cream white suit, brown loafers",
    "dex": "a confident male talent manager in his thirties with tan skin, short black hair, black sunglasses, purple suit, black shoes, holding a smartphone",
    "valentina": "an elegant fashion legend woman in her sixties with fair skin, white beehive hair, pearl necklace, black blouse, black pencil skirt, gold heels",
    "sienna": "a glamorous young influencer woman with fair skin, long golden blonde hair, pink cat-eye sunglasses, black corset top, pink mini skirt, black platform shoes, gold clutch",
    "vera": "a cheerful young black woman stylist with brown skin, big afro hair, gold hoop earrings, yellow off-shoulder top, blue jeans, white sneakers",
    "rosa": "a kind elderly woman with tan skin, grey hair bun, round gold glasses, raspberry pink sweater, brown skirt, brown flats",
    "sofia": "a professional young woman news reporter with light tan skin, short brown pixie hair, navy blazer, white blouse, navy pencil skirt, black heels, holding a microphone",
    "iris": "a cute shy young pop singer girl with fair skin, lilac twin tails hair, lilac crop top, black pleated skirt, white knee boots, black choker",
    "nina": "a fit young black woman fitness coach with dark skin, black high ponytail, white cap, green tank top, black leggings, pink sneakers",
    "coco": "a flamboyant young man hairdresser with fair skin, pink quiff hair, white shirt, black trousers, pink loafers, gold necklace, holding a comb",
    "olivia": "a sharp woman film producer in her forties with fair skin, black bob haircut, round black glasses, black turtleneck sweater, wide black trousers, red flats, brown tote bag",
    "lupe": "a sweet young woman superfan with tan skin, wavy brown hair, pink t-shirt, denim shorts, white sneakers, pink bag, holding a photo album",
    "client_casual_a": "a friendly young woman with curly red hair, denim jacket, striped top, white jeans, sneakers",
    "client_casual_b": "a friendly young man with short brown hair, green hoodie, beige chinos, sneakers",
    "client_casual_c": "a young woman with black braids and brown skin, yellow sweater, mom jeans, sneakers",
    "client_casual_d": "a young man with tan skin and curly hair, white t-shirt, denim jacket, jeans",
    "client_elegante_b": "a distinguished man with grey hair, black tuxedo, bow tie",
    "client_elegante_c": "an elegant black woman with sleek bun, white pantsuit, gold earrings",
    "client_elegante_d": "a young man with tan skin, burgundy suit, white shirt",
    "client_fiesta_a": "a party girl with pink wavy hair, sequin silver mini dress, heels",
    "client_fiesta_b": "a party guy with bleached hair, shiny bomber jacket, black jeans",
    "client_fiesta_c": "a glamorous woman with brown skin and long curls, red sequin dress",
    "client_fiesta_d": "a young man with fair skin, neon pink shirt, white trousers",
    "client_playa_a": "a beach girl with sun-kissed skin, straw hat, floral sundress, sandals",
    "client_playa_b": "a beach guy with tan skin, hawaiian shirt, shorts, flip flops",
    "client_playa_c": "a young woman with blonde ponytail, white crop top, denim shorts, sandals",
    "client_playa_d": "a young man with brown skin, tank top, swim shorts, sunglasses",
    "client_deportivo_a": "a sporty young woman with high ponytail, pink tracksuit, sneakers",
    "client_deportivo_b": "a sporty young man with buzz cut, basketball jersey, shorts, sneakers",
    "client_deportivo_c": "a young black woman athlete, sports bra and joggers, sneakers",
    "client_deportivo_d": "a young man runner with headband, track jacket, joggers"
}
SEEDS = {name: 2 for name in ("adrian", "dante", "dex", "ethan", "iris", "nico", "nina", "olivia", "rafael", "sienna", "sofia", "valentina")}
SEEDS.update(vera=4, rosa=4, leo=6, mafe=2, isabela=2, andrea=2, valen=2, sam=2, laura_deportivo=2, laura_elegante=2, laura_playa=2)
NO_PROPS = {"vera", "rosa", "johan", "mafe", "isabela", "andrea", "alejandra", "alejandra_s", "sam", "valen"} | {n for n in PEOPLE if n.startswith("laura_")}  ## se les pide "no props" (sin objetos alrededor)
SOLID = {"dante", "ethan", "mateo", "nina", "iris", "client_casual_c", "client_casual_d", "client_playa_d", "andrea", "alejandra_s"}  ## ropa verde: no abrir huecos


def cut_background(img, solid=False):
    """Quita el fondo liso (el color de los bordes) y deja solo la figura más grande.

    - fondo: píxeles parecidos al color del borde y conectados con el borde,
      más su sombra (mismo matiz, más oscuro) y unos pocos píxeles verdosos pegados a él;
    - huecos cerrados del color del fondo (entre piernas y brazos) también se quitan,
      salvo con solid=True (personajes con ropa verde, que si no quedarían agujereados);
    - al final se le baja el verde que rebota en los bordes (despill).
    """
    im = np.array(img.convert("RGB")).astype(np.int16)
    border = np.concatenate([im[0], im[-1], im[:, 0], im[:, -1]])
    bgcol = np.median(border, axis=0)
    dist = np.sqrt(((im - bgcol) ** 2).sum(-1))
    r, g, b = im[..., 0], im[..., 1], im[..., 2]
    lum = im.sum(-1) + 1
    chroma = np.abs(im / lum[..., None] - bgcol / (bgcol.sum() + 1)).sum(-1)
    rel = lum / (bgcol.sum() + 1)
    shadow = (chroma < 0.06) & (rel > 0.3) & (rel < 1.0)
    lab, _ = ndimage.label((dist < 62) | shadow)
    edge = set(np.unique(np.concatenate([lab[0], lab[-1], lab[:, 0], lab[:, -1]]))) - {0}
    bg = np.isin(lab, list(edge))
    greenish = (g - np.maximum(r, b) > 18) & (bgcol[1] - max(bgcol[0], bgcol[2]) > 30)
    bg |= ndimage.binary_dilation(bg, iterations=5) & greenish
    bg = ndimage.binary_opening(bg, iterations=1)
    fg, n = ndimage.label(~bg)
    if n > 1:
        sizes = ndimage.sum(np.ones_like(fg), fg, range(1, n + 1))
        fg = fg == (1 + int(np.argmax(sizes)))
    else:
        fg = fg > 0
    fg = ndimage.binary_fill_holes(fg)
    holes, nh = ndimage.label(fg & (dist < 40))
    if nh and not solid:
        sizes = ndimage.sum(np.ones_like(holes), holes, range(1, nh + 1))
        fg &= ~np.isin(holes, 1 + np.nonzero(sizes > 150)[0])
    fg = ndimage.binary_erosion(fg, iterations=1)
    rgb = im.copy()
    rgb[..., 1] = np.where(g - np.maximum(r, b) > 15, np.maximum(r, b) + 8, g)
    out = Image.fromarray(np.clip(rgb, 0, 255).astype(np.uint8)).convert("RGBA")
    out.putalpha(Image.fromarray(fg.astype(np.uint8) * 255).filter(ImageFilter.GaussianBlur(0.8)))
    return out.crop(out.getbbox())


## Mascotas (art/pets/<art>.png, cuadradas). Las 4 primeras ya están dibujadas así;
## las 5 viejas (cat, bunny, dog, parrot, pig) siguen con el dibujo plano de make_home.py.
PET_PROMPT = "cute cartoon {desc}, sitting, full body, on plain bright green background, 2d sticker style, bold outlines, flat colors, big shiny eyes"
PETS = {
    "zeus": "grey and silver miniature schnauzer puppy with bushy beard and eyebrows, red collar",
    "panelita": "fluffy caramel orange tabby kitten with a pink bow",
    "madrigal": "elegant grey and white tuxedo cat with green eyes and a gold bell collar",
    "sara": "sweet calico cat with white, orange and black patches and a lilac collar",
    "cat": "fluffy white cat",
    "bunny": "white bunny with pink ears",
    "dog": "orange fluffy pomeranian dog",
    "parrot": "bright red and yellow parrot",
    "pig": "small pink mini pig",
}
PET_SEEDS = {"madrigal": 2}


def main():
    import torch
    from diffusers import AutoPipelineForText2Image
    pipe = AutoPipelineForText2Image.from_pretrained("stabilityai/sdxl-turbo", torch_dtype=torch.float32)
    os.makedirs(OUT, exist_ok=True)
    args = sys.argv[1:]
    if args[:1] == ["--pets"]:
        # python3 tools/make_people.py --pets cat bunny
        for name in args[1:] or list(PETS):
            seed = int(os.environ.get("SEED", PET_SEEDS.get(name, 1)))
            img = pipe(prompt=PET_PROMPT.format(desc=PETS[name]), num_inference_steps=2, guidance_scale=0.0,
                       width=512, height=512, generator=torch.manual_seed(seed)).images[0]
            cut_background(img).save(os.path.join(ROOT, "art", "pets", name + ".png"))
            print("art/pets/%s.png" % name)
        return
    for name in args or list(PEOPLE):
        seed = int(os.environ.get("SEED", SEEDS.get(name, 1)))
        img = pipe(prompt=PROMPT.format(desc=PEOPLE[name]) + (", no props" if name in NO_PROPS else ""), num_inference_steps=2, guidance_scale=0.0,
                   width=512, height=896, generator=torch.manual_seed(seed)).images[0]
        cut_background(img, name in SOLID).save(os.path.join(OUT, name + ".png"))
        print("art/people/%s.png" % name)


if __name__ == "__main__":
    main()
