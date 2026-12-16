# Requisiten für die begehbaren Ställe (Hühnerstall, Scheune) im Sunnyside-Stil.
# Ausgabe: assets/stall/<name>.png
import os, random
from PIL import Image, ImageDraw

OUT = os.path.join(os.path.dirname(__file__), "..", "assets", "stall")
os.makedirs(OUT, exist_ok=True)
R = random.Random(7)

OUTL = (52, 32, 28, 255)
HAY = [(250, 214, 120), (232, 188, 92), (206, 154, 70), (170, 116, 52)]
WOOD = [(196, 132, 84), (170, 108, 66), (138, 84, 52), (104, 62, 40)]
METAL = [(222, 226, 232), (178, 186, 198), (130, 140, 156), (86, 94, 110)]


def img(w, h):
    return Image.new("RGBA", (w, h), (0, 0, 0, 0))


def outline(im):
    px = im.load()
    w, h = im.size
    src = [[px[x, y][3] > 0 for x in range(w)] for y in range(h)]
    for y in range(h):
        for x in range(w):
            if src[y][x]:
                continue
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                xx, yy = x + dx, y + dy
                if 0 <= xx < w and 0 <= yy < h and src[yy][xx]:
                    px[x, y] = OUTL
                    break
    return im


def hay_fill(px, x0, y0, x1, y1, top_y=None):
    for y in range(y0, y1):
        for x in range(x0, x1):
            t = (y - y0) / max(1, (y1 - y0))
            c = HAY[0] if t < 0.2 else (HAY[1] if t < 0.65 else HAY[2])
            if R.random() < 0.18:
                c = HAY[min(3, HAY.index(c) + 1)] if R.random() < 0.6 else HAY[max(0, HAY.index(c) - 1)]
            px[x, y] = c + (255,)


def hay_bale():
    im = img(26, 18)
    px = im.load()
    hay_fill(px, 1, 4, 25, 17)
    # Oberseite heller
    for x in range(1, 25):
        for y in range(1, 5):
            px[x, y] = (HAY[0] if R.random() < 0.7 else HAY[1]) + (255,)
    # Halme
    for _ in range(18):
        x = R.randrange(2, 23)
        y = R.randrange(5, 15)
        px[x, y] = HAY[3] + (255,)
        px[x + 1, y] = HAY[2] + (255,)
    # Schnüre
    for bx in (7, 18):
        for y in range(1, 17):
            px[bx, y] = (120, 72, 40, 255) if y > 4 else (150, 96, 56, 255)
    return outline(im)


def hay_pile():
    im = img(36, 22)
    px = im.load()
    for y in range(22):
        for x in range(36):
            dx = (x - 17.5) / 17.0
            dy = (y - 21.0) / 19.0
            if dx * dx + dy * dy < 1.0 and y > 1:
                t = y / 21.0
                c = HAY[0] if t < 0.35 else (HAY[1] if t < 0.75 else HAY[2])
                if R.random() < 0.22:
                    c = HAY[min(3, HAY.index(c) + 1)]
                px[x, y] = c + (255,)
    for _ in range(14):
        x = R.randrange(4, 32)
        y = R.randrange(5, 20)
        if px[x, y][3]:
            px[x, y] = (255, 236, 160, 255)
    return outline(im)


def trough(water=False):
    im = img(38, 16)
    px = im.load()
    d = ImageDraw.Draw(im)
    d.rectangle((1, 4, 36, 14), fill=WOOD[1] + (255,))
    d.rectangle((1, 4, 36, 5), fill=WOOD[0] + (255,))
    d.rectangle((1, 13, 36, 14), fill=WOOD[3] + (255,))
    d.rectangle((3, 6, 34, 9), fill=((80, 140, 200, 255) if water else HAY[1] + (255,)))
    if water:
        for x in range(4, 34, 5):
            px[x, 7] = (190, 230, 255, 255)
            px[x + 1, 7] = (150, 200, 240, 255)
    else:
        for _ in range(26):
            x = R.randrange(3, 35)
            y = R.randrange(2, 8)
            px[x, y] = R.choice(HAY) + (255,)
    for x in (2, 35):
        d.rectangle((x - 1, 12, x, 15), fill=WOOD[3] + (255,))
    for x in range(4, 34, 6):
        px[x, 11] = WOOD[2] + (255,)
    return outline(im)


def nest_row():
    im = img(56, 30)
    px = im.load()
    d = ImageDraw.Draw(im)
    # Holzregal mit drei Fächern
    d.rectangle((1, 1, 54, 28), fill=WOOD[2] + (255,))
    d.rectangle((1, 1, 54, 3), fill=WOOD[0] + (255,))
    for k in range(3):
        x0 = 3 + k * 17
        d.rectangle((x0, 6, x0 + 15, 25), fill=(70, 42, 30, 255))
        for y in range(16, 26):
            for x in range(x0, x0 + 16):
                if y > 22 - abs(x - (x0 + 7.5)) * 0.4:
                    px[x, y] = R.choice(HAY[:3]) + (255,)
    for x in range(1, 55):
        px[x, 27] = WOOD[3] + (255,)
    return outline(im)


def milk_can():
    im = img(12, 18)
    d = ImageDraw.Draw(im)
    d.rectangle((2, 5, 9, 16), fill=METAL[1] + (255,))
    d.rectangle((3, 2, 8, 5), fill=METAL[2] + (255,))
    d.rectangle((2, 1, 9, 2), fill=METAL[3] + (255,))
    d.rectangle((3, 6, 4, 15), fill=METAL[0] + (255,))
    d.rectangle((8, 6, 9, 15), fill=METAL[2] + (255,))
    d.rectangle((2, 9, 9, 9), fill=METAL[3] + (255,))
    return outline(im)


def bucket():
    im = img(12, 12)
    d = ImageDraw.Draw(im)
    d.polygon([(1, 3), (10, 3), (9, 10), (2, 10)], fill=WOOD[1] + (255,))
    d.rectangle((2, 3, 9, 4), fill=(90, 160, 220, 255))
    d.rectangle((1, 6, 10, 6), fill=METAL[2] + (255,))
    d.arc((2, -3, 9, 6), 180, 360, fill=METAL[3] + (255,))
    return outline(im)


def sack():
    im = img(14, 16)
    px = im.load()
    for y in range(16):
        for x in range(14):
            dx = (x - 6.5) / 6.2
            dy = (y - 9.5) / 6.0
            if dx * dx + dy * dy < 1.0 or (4 <= x <= 9 and 1 <= y <= 4):
                c = (214, 190, 150) if x < 6 else (186, 160, 120)
                px[x, y] = c + (255,)
    for x in range(4, 10):
        px[x, 4] = (120, 90, 60, 255)
    return outline(im)


def lantern():
    im = img(9, 14)
    d = ImageDraw.Draw(im)
    d.rectangle((3, 0, 5, 1), fill=METAL[3] + (255,))
    d.rectangle((1, 2, 7, 3), fill=(60, 50, 50, 255))
    d.rectangle((2, 4, 6, 10), fill=(255, 214, 120, 255))
    d.rectangle((3, 5, 5, 8), fill=(255, 250, 210, 255))
    d.rectangle((1, 11, 7, 12), fill=(60, 50, 50, 255))
    return outline(im)


def window():
    im = img(30, 24)
    d = ImageDraw.Draw(im)
    d.rectangle((0, 0, 29, 23), fill=WOOD[2] + (255,))
    d.rectangle((3, 3, 26, 20), fill=(150, 205, 240, 255))
    d.rectangle((3, 14, 26, 20), fill=(110, 170, 90, 255))
    d.rectangle((14, 3, 15, 20), fill=WOOD[1] + (255,))
    d.rectangle((3, 11, 26, 12), fill=WOOD[1] + (255,))
    d.line((5, 5, 9, 9), fill=(230, 245, 255, 255))
    d.rectangle((0, 21, 29, 23), fill=WOOD[0] + (255,))
    return outline(im)


def pitchfork():
    im = img(10, 32)
    d = ImageDraw.Draw(im)
    d.rectangle((4, 8, 5, 31), fill=WOOD[1] + (255,))
    d.rectangle((1, 6, 8, 7), fill=METAL[2] + (255,))
    for x in (1, 4, 7):
        d.rectangle((x, 0, x + 1 if x != 4 else x + 1, 6), fill=METAL[1] + (255,))
    return outline(im)


def beam():
    im = img(16, 8)
    d = ImageDraw.Draw(im)
    d.rectangle((0, 0, 15, 7), fill=WOOD[2] + (255,))
    d.rectangle((0, 0, 15, 1), fill=WOOD[1] + (255,))
    d.rectangle((0, 6, 15, 7), fill=WOOD[3] + (255,))
    return im


for name, fn in [("hay_bale", hay_bale), ("hay_pile", hay_pile), ("trough", lambda: trough(False)),
                 ("water_trough", lambda: trough(True)), ("nest_row", nest_row), ("milk_can", milk_can),
                 ("bucket", bucket), ("sack", sack), ("lantern", lantern), ("window", window),
                 ("pitchfork", pitchfork)]:
    fn().save(os.path.join(OUT, name + ".png"))
print("ok")
