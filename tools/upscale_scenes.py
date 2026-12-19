"""Corta la hoja de escenarios (22 lugares) y agranda cada uno 4x con Real-ESRGAN anime (RRDBNet 6 bloques).
Uso: python3 tools/upscale_scenes.py RealESRGAN_x4plus_anime_6B.pth hoja_escenarios.png art/bg [ids...]
Pesos: github.com/xinntao/Real-ESRGAN/releases (v0.2.2.4). Necesita torch."""
import sys, torch, torch.nn as nn, torch.nn.functional as F
import numpy as np
from PIL import Image

class RDB(nn.Module):
    def __init__(s, nf=64, gc=32):
        super().__init__()
        s.conv1 = nn.Conv2d(nf, gc, 3, 1, 1); s.conv2 = nn.Conv2d(nf + gc, gc, 3, 1, 1)
        s.conv3 = nn.Conv2d(nf + 2 * gc, gc, 3, 1, 1); s.conv4 = nn.Conv2d(nf + 3 * gc, gc, 3, 1, 1)
        s.conv5 = nn.Conv2d(nf + 4 * gc, nf, 3, 1, 1); s.l = nn.LeakyReLU(0.2, True)
    def forward(s, x):
        x1 = s.l(s.conv1(x)); x2 = s.l(s.conv2(torch.cat((x, x1), 1)))
        x3 = s.l(s.conv3(torch.cat((x, x1, x2), 1))); x4 = s.l(s.conv4(torch.cat((x, x1, x2, x3), 1)))
        return s.conv5(torch.cat((x, x1, x2, x3, x4), 1)) * 0.2 + x

class RRDB(nn.Module):
    def __init__(s, nf=64):
        super().__init__(); s.rdb1 = RDB(nf); s.rdb2 = RDB(nf); s.rdb3 = RDB(nf)
    def forward(s, x): return s.rdb3(s.rdb2(s.rdb1(x))) * 0.2 + x

class Net(nn.Module):
    def __init__(s, nb=6, nf=64):
        super().__init__()
        s.conv_first = nn.Conv2d(3, nf, 3, 1, 1); s.body = nn.Sequential(*[RRDB(nf) for _ in range(nb)])
        s.conv_body = nn.Conv2d(nf, nf, 3, 1, 1); s.conv_up1 = nn.Conv2d(nf, nf, 3, 1, 1)
        s.conv_up2 = nn.Conv2d(nf, nf, 3, 1, 1); s.conv_hr = nn.Conv2d(nf, nf, 3, 1, 1)
        s.conv_last = nn.Conv2d(nf, 3, 3, 1, 1); s.l = nn.LeakyReLU(0.2, True)
    def forward(s, x):
        f = s.conv_first(x); f = f + s.conv_body(s.body(f))
        f = s.l(s.conv_up1(F.interpolate(f, scale_factor=2, mode='nearest')))
        f = s.l(s.conv_up2(F.interpolate(f, scale_factor=2, mode='nearest')))
        return s.conv_last(s.l(s.conv_hr(f)))

net = None


def load(path):
    global net
    net = Net(); sd = torch.load(path, map_location='cpu'); net.load_state_dict(sd.get('params_ema', sd.get('params', sd))); net.eval()
    torch.set_num_threads(4)


def up(img):
    x = torch.from_numpy(np.asarray(img.convert('RGB')).astype(np.float32) / 255).permute(2, 0, 1)[None]
    with torch.no_grad(): y = net(x).clamp(0, 1)[0].permute(1, 2, 0).numpy()
    return Image.fromarray((y * 255).round().astype(np.uint8))

if __name__ == '__main__':
    load(sys.argv[1])
    sheet = Image.open(sys.argv[2]).convert('RGB'); out = sys.argv[3]
    xs6 = [(2, 275), (282, 554), (561, 833), (840, 1113), (1121, 1391), (1398, 1671)]
    rows = [(2, 232), (239, 467), (473, 699)]
    xs4 = [(2, 367), (374, 753), (759, 1157), (1164, 1671)]
    ids = ["cafe", "estudio", "playa", "club", "boutique", "tv", "hotel", "yate", "resort", "mercado", "faro", "festival",
           "plaza", "rooftop", "estadio", "museo", "cine", "pasarela", "castillo", "bistro", "galeria", "cinemar"]
    boxes = [(x0, y0, x1, y1) for (y0, y1) in rows for (x0, x1) in xs6] + [(x0, 706, x1, 934) for (x0, x1) in xs4]
    only = sys.argv[4:] or ids
    for i, b in zip(ids, boxes):
        if i not in only: continue
        t = sheet.crop((b[0] + 2, b[1] + 2, b[2] - 2, b[3] - 2))
        w, h = t.size  # recorte 16:9 dejando el piso
        if w / h < 16 / 9:
            nh = int(w * 9 / 16); top = int((h - nh) * 0.45); t = t.crop((0, top, w, top + nh))
        else:
            nw = int(h * 16 / 9); left = (w - nw) // 2; t = t.crop((left, 0, left + nw, h))
        u = up(t)
        u.resize((1920, 1080), Image.LANCZOS).save(f"{out}/{i}.png")
        print(i, t.size, flush=True)
