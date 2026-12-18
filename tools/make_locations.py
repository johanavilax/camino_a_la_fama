"""Genera escenas adicionales de lugares con SDXL-Turbo.

Ojo: el modelo solo lee unas 77 piezas de texto (tokens) del prompt; lo que pasa de ahí se corta.
Por eso "empty" y "nobody" van al principio: si "no people" queda al final, puede perderse
y la escena sale con gente dibujada. Revisa siempre cada imagen.

Uso:
  python3 tools/make_locations.py cafe
  python3 tools/make_locations.py cafe 2
"""
import os
import sys


ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "art", "bg")

PROMPTS = {
    "cafe": [
        "2d fashion game illustration, glamorous original cafe interior, long coffee counter, espresso machine, pink and gold decor, warm daylight, wide cinematic view, bold clean outlines, flat vector colors, soft cel shading, no people, no photorealism, no 3d, no text",
        "2d fashion game illustration, glamorous original cafe interior, cozy tables and chairs, velvet seats, star lamps, city window, warm daylight, wide cinematic view, bold clean outlines, flat vector colors, soft cel shading, no people, no photorealism, no 3d, no text",
        "2d fashion game illustration, glamorous original cafe terrace, outdoor tables, umbrellas, flowers, elegant sunset, city street, wide cinematic view, bold clean outlines, flat vector colors, soft cel shading, no people, no photorealism, no 3d, no text",
    ],
    "estudio": [
        "2d fashion game illustration, glamorous original photo studio, pink cyclorama and gold cameras, professional softboxes, wide cinematic view, bold clean outlines, flat vector colors, soft cel shading, no people, no photorealism, no 3d, no text",
        "2d fashion game illustration, empty glamorous original portrait studio, velvet backdrop, empty vanity table with lit mirror, star lights, nobody, wide cinematic view, bold clean outlines, flat vector colors, soft cel shading, no people, no humans, no mannequins, no text",
        "2d fashion game illustration, empty glamorous original fashion set, white backdrop, empty clothing racks with hanging dresses, neon stars, nobody, wide cinematic view, bold clean outlines, flat vector colors, soft cel shading, no people, no humans, no mannequins, no text",
    ],
    "playa": [
        "2d fashion game illustration, glamorous original tropical beach, golden sand, turquoise sea, pink umbrellas, wide cinematic view, bold clean outlines, flat vector colors, soft cel shading, no people, no photorealism, no 3d, no text",
        "2d fashion game illustration, glamorous original beach photoshoot set, palm trees, pink sand, cameras and flower arch, wide cinematic view, bold clean outlines, flat vector colors, soft cel shading, no people, no photorealism, no 3d, no text",
        "2d fashion game illustration, glamorous original beach volleyball court, nets, palms, sunset, turquoise sea, wide cinematic view, bold clean outlines, flat vector colors, soft cel shading, no people, no photorealism, no 3d, no text",
    ],
    "club": [
        "2d fashion game illustration, glamorous original nightclub, pink and gold stage, star neon lights, disco ball, wide cinematic view, bold clean outlines, flat vector colors, soft cel shading, no people, no photorealism, no 3d, no text",
        "2d fashion game illustration, glamorous original club VIP lounge, velvet sofas, gold tables, pink neon, wide cinematic view, bold clean outlines, flat vector colors, soft cel shading, no people, no photorealism, no 3d, no text",
        "2d fashion game illustration, glamorous original club dance floor, glowing tiles, lasers, glitter ceiling, wide cinematic view, bold clean outlines, flat vector colors, soft cel shading, no people, no photorealism, no 3d, no text",
    ],
}


## Semilla por escena cuando la de siempre (el número de escena) dio una mala imagen.
## estudio_2 y estudio_3 se hicieron en la CPU de Linux; en la Mac (mps) saldrían distintas.
SEEDS = {"estudio_2": 12, "estudio_3": 11}


def main() -> None:
    import torch
    from diffusers import AutoPipelineForText2Image

    if len(sys.argv) < 2:
        raise SystemExit("Uso: python3 tools/make_locations.py <lugar> [escena]")
    location = sys.argv[1]
    if location not in PROMPTS:
        raise SystemExit("Lugar sin prompt configurado: " + location)
    prompts = PROMPTS[location]
    scene_arg = int(sys.argv[2]) if len(sys.argv) > 2 else 0
    scenes = [(scene_arg, prompts[scene_arg - 1])] if scene_arg else list(enumerate(prompts, 1))

    os.makedirs(OUT, exist_ok=True)
    device = "mps" if torch.backends.mps.is_available() else "cpu"
    dtype = torch.float32
    pipe = AutoPipelineForText2Image.from_pretrained(
        "stabilityai/sdxl-turbo",
        torch_dtype=dtype,
    )
    pipe.to(device)

    for scene, prompt in scenes:
        seed = SEEDS.get("%s_%d" % (location, scene), scene)
        image = pipe(
            prompt=prompt,
            num_inference_steps=2,
            guidance_scale=0.0,
            width=1024,
            height=576,
            generator=torch.Generator(device=device).manual_seed(seed),
        ).images[0]
        path = os.path.join(OUT, "%s_%d.png" % (location, scene))
        image.save(path)
        print(path)


if __name__ == "__main__":
    main()
