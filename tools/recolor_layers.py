"""Variantes de color de las capas de Laura sin dibujar de nuevo (no gasta créditos de IA).
Cambia solo la tela: el contorno oscuro y los detalles de otro color (botones, estrella) se quedan.
Uso: python3 tools/recolor_layers.py art/doll/front [salida ...]"""
import colorsys, sys
import numpy as np
from PIL import Image

# salida: (capa original, color nuevo, cómo encontrar la tela: "hue" = mismo tono, "light" = tela clara,
#          y opcional cuánto puede variar el tono en "hue": más bajo para no pintar la piel junto a la tela)
VARIANTS = {
    "jeans_blancos": ("jeans_turquesa", "#eeeef0", "hue"),
    "shorts_blancos": ("shorts_mezclilla", "#f4f1ea", "hue"),
    "top_tirantes_turquesa": ("top_tirantes_coral", "#1fc4c9", "hue"),
    "top_tirantes_verde": ("top_tirantes_coral", "#2fbf71", "hue"),
    "top_sueter_lila": ("top_sueter_crema", "#c7b2ff", "light"),
    "top_hombros_rojo": ("top_hombros_blanco", "#d7263d", "light"),
    "cargo_arena": ("cargo_oliva", "#cdb48a", "hue"),
    "falda_plisada_lila": ("falda_plisada_rosa", "#9a72b8", "hue"),
    "falda_negra": ("falda_blanca", "#26222b", "light"),
    "tacones_rojos": ("tacones_negros", "#b5122b", "dark"),
    "tacones_dorados": ("tacones_negros", "#d9a63a", "dark"),
    "tacones_plateados": ("tacones_negros", "#a9a7b8", "dark"),
    "sandalias_doradas": ("sandalias", "#e2ad3c", "hue"),
    "palazzo_negro": ("palazzo_blanco", "#26222b", "light"),
    "top_halter_turquesa": ("top_halter_dorado", "#1fc4c9", "hue"),
    "sandalias_tacon_plateadas": ("sandalias_tacon_doradas", "#c9c6d6", "hue"),
    "vestido_satin_lila": ("vestido_satin_champan", "#b79cff", "hue"),
    "vestido_ajustado_negro": ("vestido_ajustado_fucsia", "#26222b", "hue"),
    "vestido_ajustado_blanco": ("vestido_ajustado_fucsia", "#f6f4f8", "hue"),
    "mini_dorada": ("mini_lentejuelas", "#e7b84a", "hue"),
    "camiseta_neon": ("camiseta_estrella", "#c6ff3d", "light"),
    "blusa_negra": ("top_blusa_seda", "#2b2530", "hue"),
    "vestido_plateado": ("vestido_ajustado_fucsia", "#c9c6d6", "hue"),
    "vestido_tropical_naranja": ("vestido_playa_flores", "#ff8a3d", "hue"),
    "vestido_gala_verde": ("vestido_rojo", "#1f9d6b", "hue", 0.035),
    "vestido_gala_rosa": ("vestido_rojo", "#ff8fbf", "hue", 0.035),
    "vestido_gala_blanco": ("vestido_rojo", "#fbfbff", "hue", 0.035),
    "vestido_gala_dorado": ("vestido_rojo", "#e7b84a", "hue", 0.035),
    "tenis_rosa": ("tenis_blancos", "#ff5c8a", "light"),
    "tenis_plataforma_lila": ("tenis_blancos", "#c7b2ff", "light"),
    # hojas 4 y 5
    "blazer_blanco": ("blazer_rosa", "#f7f4ef", "hue"),
    "cuero_negro": ("cuero_vino", "#2a2630", "hue"),
    "mezclilla_blanca": ("mezclilla_azul", "#f2f2f2", "hue"),
    "abrigo_negro": ("abrigo_camel", "#2b2530", "hue"),
    "estola_blanca": ("estola_rosa", "#f7f4ef", "hue"),
    "deportiva_azul_marino": ("deportiva_rosa", "#2c3e66", "hue"),
    "plataformas_negras": ("plataformas_rosas", "#2b2530", "hue"),
    "bailarinas_nude": ("bailarinas_rojas", "#e8c4a8", "hue"),
    "botines_blancos": ("botines_cafe", "#f7f4ef", "hue"),
    # hoja 6: accesorios
    "gafas_negras": ("gafas_rosas", "#2b2530", "hue"),
    "gafas_deportivas_azules": ("gafas_rosas", "#3fa7ff", "hue"),
    "gafas_gato_negras": ("gafas_gato_blancas", "#2b2530", "light"),
    "boina_negra": ("boina_roja", "#2b2530", "hue"),
    "aros_plateados": ("aros_dorados", "#d9d6e6", "hue"),
    "gargantilla_negra": ("gargantilla_dorada", "#2b2530", "hue"),
    "bolso_dorado": ("bolso_rosa", "#e7b84a", "hue"),
    "bolso_verde": ("bolso_rosa", "#2fbf71", "hue"),
    "bolso_cafe": ("bolso_paja", "#8a5a3c", "hue"),
    "reloj_plateado": ("reloj_dorado", "#d9d6e6", "hue"),
    "cinturon_negro": ("cinturon_dorado", "#2b2530", "hue"),
    "cinturon_blanco": ("cinturon_dorado", "#f7f4ef", "hue"),
}

# el pelo largo en otros colores (las dos capas: atrás y adelante)
for _color_name, _hex in (
    ("negro", "#2a1f1c"),
    ("caramelo", "#a8652e"),
    ("rosa", "#ff7eb6"),
    ("rubio", "#e9c67a"),
    ("rojo", "#a8322a"),
    ("azul", "#3a6fd8"),
):
    for _side in ("atras", "adelante"):
        VARIANTS[f"pelo_largo_{_color_name}_{_side}"] = (f"pelo_largo_{_side}", _hex, "hue")


# hoja 8: peinados en los colores de la tienda (las dos capas)
for _shape, _color_name, _hex in (
    ("bob", "rubio", "#e9c67a"), ("bob", "plateado", "#c9c6d6"),
    ("cola", "rubio", "#e9c67a"), ("cola", "lila", "#b79cff"),
    ("mono", "negro", "#2a1f1c"), ("mono", "rubio", "#e9c67a"),
    ("rizos", "rojo", "#a8322a"), ("rizos", "negro", "#2a1f1c"),
    ("colitas", "rosa", "#ff7eb6"),
    ("colmena", "rubio", "#e9c67a"), ("ondas", "caramelo", "#a8652e"),
):
    for _side in ("atras", "adelante"):
        VARIANTS[f"{_shape}_{_color_name}_{_side}"] = (f"{_shape}_{_side}", _hex, "hue")


def recolor(src: Image.Image, hex_color: str, mode: str, hue_tol: float = 0.07) -> Image.Image:
    a = np.asarray(src.convert("RGBA")).astype(np.float32) / 255
    rgb, alpha = a[..., :3], a[..., 3]
    L = rgb @ np.array([0.299, 0.587, 0.114])
    mx, mn = rgb.max(-1), rgb.min(-1)
    sat = (mx - mn) / np.maximum(mx, 1e-4)
    hue = np.vectorize(lambda r, g, b: colorsys.rgb_to_hsv(r, g, b)[0])(*[rgb[..., i] for i in range(3)]) if mode == "hue" else None
    solid = alpha > 0.5
    if mode == "dark":
        # fuente negra (charol): el brillo se vuelve el color nuevo, las luces quedan claras
        cloth = solid & (sat < 0.35) & (L < 0.9)
        target = np.array([int(hex_color[i:i + 2], 16) / 255 for i in (1, 3, 5)])
        shaded = np.clip(target[None, None, :] * (0.35 + 1.9 * L[..., None]) + np.maximum(L - 0.55, 0)[..., None] * 0.9, 0, 1)
        w = cloth.astype(np.float32)
        out = rgb * (1 - w[..., None]) + shaded * w[..., None]
        return Image.fromarray((np.dstack([out, alpha]) * 255).astype(np.uint8), "RGBA")
    if mode == "hue":
        cloth0 = solid & (sat > 0.18) & (L > 0.12)
        h0 = np.median(hue[cloth0])
        dh = np.abs(((hue - h0) + 0.5) % 1.0 - 0.5)
        cloth = solid & (dh < hue_tol) & (sat > 0.12) & (L > 0.1)
    else:
        cloth = solid & (L > 0.38) & (sat < 0.35)
    med = np.median(L[cloth])
    target = np.array([int(hex_color[i:i + 2], 16) / 255 for i in (1, 3, 5)])
    tl = target @ np.array([0.299, 0.587, 0.114])
    k = 0.9 if tl > 0.25 else 0.55
    shaded = np.clip(target[None, None, :] + (L - med)[..., None] * k, 0, 1)
    # borde suave entre tela y contorno
    w = cloth.astype(np.float32)
    out = rgb * (1 - w[..., None]) + shaded * w[..., None]
    return Image.fromarray((np.dstack([out, alpha]) * 255).astype(np.uint8), "RGBA")


if __name__ == "__main__":
    folder = sys.argv[1].rstrip("/") + "/"
    only = set(sys.argv[2:])  # opcional: solo estas salidas
    for name, (src, color, mode, *tol) in VARIANTS.items():
        if only and name not in only:
            continue
        recolor(Image.open(folder + src + ".png"), color, mode, *tol).save(folder + name + ".png")
        print(name)
