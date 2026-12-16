# Riesengemüse: reife Feldfrucht-Sprites mit Scale3x (AdvMAME3x) glatt verdreifacht,
# dazu dunkle Kontur, Glanzlicht und Bodenschatten. Ausgabe: assets/farm/giant_<file>.png
import os
from PIL import Image

ROOT = os.path.join(os.path.dirname(__file__), "..")
SRC = os.path.join(ROOT, "assets", "sunnyside", "crops")
OUT = os.path.join(ROOT, "assets", "farm")
os.makedirs(OUT, exist_ok=True)


def scale3x(im):
    w, h = im.size
    p = im.load()
    out = Image.new("RGBA", (w * 3, h * 3))
    o = out.load()

    def g(x, y):
        x = min(max(x, 0), w - 1)
        y = min(max(y, 0), h - 1)
        return p[x, y]

    for y in range(h):
        for x in range(w):
            A, B, C = g(x - 1, y - 1), g(x, y - 1), g(x + 1, y - 1)
            D, E, F = g(x - 1, y), g(x, y), g(x + 1, y)
            G, H, I = g(x - 1, y + 1), g(x, y + 1), g(x + 1, y + 1)
            e = [E] * 9
            if B != H and D != F:
                e[0] = D if D == B else E
                e[1] = B if (D == B and E != C) or (B == F and E != A) else E
                e[2] = F if B == F else E
                e[3] = D if (D == B and E != G) or (D == H and E != A) else E
                e[5] = F if (B == F and E != I) or (H == F and E != C) else E
                e[6] = D if D == H else E
                e[7] = H if (D == H and E != I) or (H == F and E != G) else E
                e[8] = F if H == F else E
            for k in range(9):
                o[x * 3 + k % 3, y * 3 + k // 3] = e[k]
    return out


def finish(im):
    w, h = im.size
    pad = 2
    out = Image.new("RGBA", (w + pad * 2, h + pad * 2 + 2))
    # Bodenschatten
    sh = out.load()
    cx, cy = (w + pad * 2) / 2, h + pad + 1
    for y in range(out.height):
        for x in range(out.width):
            dx, dy = (x - cx) / (w * 0.48), (y - cy) / 3.0
            if dx * dx + dy * dy < 1.0:
                sh[x, y] = (20, 30, 15, 90)
    out.alpha_composite(im, (pad, pad))
    # Kontur
    px = out.load()
    src = [[px[x, y][3] > 40 for x in range(out.width)] for y in range(out.height)]
    for y in range(out.height):
        for x in range(out.width):
            if px[x, y][3] > 100:
                continue
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                xx, yy = x + dx, y + dy
                if 0 <= xx < out.width and 0 <= yy < out.height and src[yy][xx] and px[xx, yy][3] > 200:
                    px[x, y] = (34, 22, 20, 255)
                    break
    return out


for f in ["pumpkin", "cabbage", "cauliflower"]:
    im = Image.open(os.path.join(SRC, f + "_04.png")).convert("RGBA")
    big = finish(scale3x(im))
    big.save(os.path.join(OUT, "giant_%s.png" % f))
    print(f, big.size)
