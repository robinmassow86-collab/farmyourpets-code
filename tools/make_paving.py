# Ruhiges, versetztes Pflaster (128x128, kachelbar) fuer Marktplatz und Kirchweg
import random
from PIL import Image
random.seed(11)
def make(name, base, rows_h, stone_w, var):
    S = 128
    im = Image.new("RGB", (S, S), (0, 0, 0))
    px = im.load()
    mortar = tuple(int(c * 0.62) for c in base)
    y = 0
    r = 0
    while y < S:
        h = rows_h
        x = -(stone_w // 2 if r % 2 else 0)
        while x < S:
            w = stone_w + random.choice([-1, 0, 0, 1])
            v = random.uniform(-var, var)
            col = tuple(max(0, min(255, int(c + v))) for c in base)
            hi = tuple(min(255, c + 12) for c in col)
            lo = tuple(max(0, c - 14) for c in col)
            for yy in range(y, y + h):
                for xx in range(x, x + w):
                    X, Y = xx % S, yy % S
                    ly, lx = yy - y, xx - x
                    if ly >= h - 1 or lx >= w - 1:
                        c = mortar
                    elif ly == 0 or lx == 0:
                        c = hi
                    elif ly == h - 2:
                        c = lo
                    else:
                        c = col
                        if random.random() < 0.06:
                            c = lo
                    px[X, Y] = c
            x += w
        y += h
        r += 1
    im.save("assets/town/%s.png" % name)
make("tx_paving", (178, 170, 154), 8, 10, 8)
make("tx_paving_red", (172, 130, 112), 8, 10, 7)
