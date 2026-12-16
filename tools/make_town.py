"""Erzeugt die Stadt- und Hof-Grafiken aus den Paketen (Cute Fantasy, Super Retro Ranch) und eigenen Zeichnungen.
Aufruf: python3 tools/make_town.py <packs-ordner>"""
import sys, os, colorsys
from PIL import Image
import numpy as np

PACKS = sys.argv[1] if len(sys.argv) > 1 else "/home/claude/packs"
OUT = os.path.join(os.path.dirname(__file__), "..", "assets", "town")
os.makedirs(OUT, exist_ok=True)
CF = PACKS + "/Cute_Fantasy_Free/Cute_Fantasy_Free/Outdoor decoration/"
SRR = PACKS + "/SuperRetroRanch_FreeTier_v35/assets/objects/objects_01_16x16.png"


def trim(im):
    bb = im.getbbox()
    return im.crop(bb) if bb else im


def save(im, name):
    im.save(os.path.join(OUT, name + ".png"))


def crop(sheet, rect, name, do_trim=True):
    x, y, w, h = rect
    im = sheet.crop((x, y, x + w, y + h))
    save(trim(im) if do_trim else im, name)


decor = Image.open(CF + "Outdoor_Decor_Free.png").convert("RGBA")
objs = Image.open(SRR).convert("RGBA")
fences = Image.open(CF + "Fences.png").convert("RGBA")
house = Image.open(CF + "House_1_Wood_Base_Blue.png").convert("RGBA")

# Blumen: 4 Spalten x 4 Zeilen, jeweils 16 px
names = ["tulip_red", "tulip_yel", "pot_red", "pot_yel", "flower_red", "flower_yel", "pot2_red", "pot2_yel",
         "daisy_red", "daisy_yel", "pot3_red", "pot3_yel", "bush_red", "bush_yel", "pot4_red", "pot4_yel"]
for n in range(16):
    cx, cy = n % 4, n // 4
    crop(decor, (cx * 16, 128 + cy * 16, 16, 16), "fl_" + names[n])
crop(decor, (66, 71, 14, 41), "lamp")
crop(objs, (35, 58, 28, 21), "bench")
crop(objs, (1, 81, 14, 31), "mail_grey")
crop(objs, (17, 81, 13, 31), "mail_red")
crop(objs, (33, 81, 13, 31), "mail_blue")
crop(objs, (62, 80, 20, 32), "lamp_blue")
crop(objs, (0, 31, 16, 17), "crate_a")
crop(objs, (0, 14, 16, 17), "barrel_a")
# Zaun-Zellen (16x16)
for r in range(4):
    for c in range(4):
        save(fences.crop((c * 16, r * 16, c * 16 + 16, r * 16 + 16)), "fence_%d_%d" % (c, r))


def hue_shift(im, dh, only_hue=(0.40, 0.60)):
    a = np.array(im).astype(float) / 255.0
    out = a.copy()
    for y in range(a.shape[0]):
        for x in range(a.shape[1]):
            r, g, b, al = a[y, x]
            if al == 0:
                continue
            h, s, v = colorsys.rgb_to_hsv(r, g, b)
            if only_hue[0] <= h <= only_hue[1] and s > 0.25 and not (v > 0.9 and s < 0.5):
                # Fenster (hellblau) bleiben: Dach ist dunkler
                if v < 0.62:
                    h = (h + dh) % 1.0
                    out[y, x, :3] = colorsys.hsv_to_rgb(h, min(1.0, s * 1.15), min(1.0, v * 1.45))
    return Image.fromarray((out * 255).astype(np.uint8))


h0 = trim(house)
save(h0, "house_teal")
save(hue_shift(h0, 0.42), "house_red")      # teal -> rot
save(hue_shift(h0, 0.28), "house_purple")
save(hue_shift(h0, 0.55), "house_orange")
save(hue_shift(h0, 0.17), "house_blue")



# ------------------------------------------------------------ eigene Gebaeude (Pixel-Zeichnung)
OUTL = (66, 38, 38, 255)
WOOD = (150, 94, 58, 255)
WOOD_L = (190, 128, 78, 255)
WOOD_D = (112, 66, 44, 255)
RED = (176, 66, 56, 255)
RED_L = (204, 94, 74, 255)
RED_D = (132, 44, 44, 255)
WHITE = (240, 232, 214, 255)
SHADE = (0, 0, 0, 55)
ROOF = (98, 78, 92, 255)
ROOF_L = (122, 100, 112, 255)
ROOF_D = (72, 56, 70, 255)
STONE = (150, 150, 160, 255)
STONE_L = (182, 182, 192, 255)
STONE_D = (108, 108, 122, 255)


def canvas(w, h):
    im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    return im, im.load()


def R(px, x, y, w, h, c):
    for yy in range(y, y + h):
        for xx in range(x, x + w):
            if 0 <= yy < len(px[0]) if False else True:
                try:
                    px[xx, yy] = c
                except IndexError:
                    pass


def outline(im, col=OUTL):
    a = im.load()
    w, h = im.size
    out = im.copy()
    o = out.load()
    for y in range(h):
        for x in range(w):
            if a[x, y][3] == 0:
                for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                    nx, ny = x + dx, y + dy
                    if 0 <= nx < w and 0 <= ny < h and a[nx, ny][3] > 0 and a[nx, ny] != col:
                        o[x, y] = col
                        break
    return out


def shadow_under(im, hgt=4):
    w, h = im.size
    out = Image.new("RGBA", (w + 6, h + hgt), (0, 0, 0, 0))
    sh = Image.new("RGBA", (w, hgt * 2), (0, 0, 0, 0))
    spx = sh.load()
    for y in range(hgt * 2):
        for x in range(w):
            if (x - w / 2) ** 2 / (w / 2) ** 2 + (y - hgt) ** 2 / hgt ** 2 <= 1:
                spx[x, y] = SHADE
    out.paste(sh, (3, h - hgt), sh)
    out.paste(im, (3, 0), im)
    return out


def planks(px, x0, y0, w, h, base, light, dark, step=4):
    R(px, x0, y0, w, h, base)
    for x in range(x0, x0 + w, step):
        R(px, x, y0, 1, h, dark)
        R(px, x + 1, y0, 1, h, light)


def shingles(px, x0, y0, w, h, base, light, dark):
    for row in range(h // 3 + 1):
        y = y0 + row * 3
        off = 3 if row % 2 else 0
        R(px, x0, y, w, min(3, y0 + h - y), base)
        R(px, x0, y + 2, w, 1, dark)
        for x in range(x0 + off, x0 + w, 6):
            R(px, x, y, 1, 3, dark)
        R(px, x0, y, w, 1, light)


def barn():
    im, px = canvas(96, 80)
    # Dach (Walmdach, trapezfoermig)
    for y in range(4, 30):
        inset = max(0, int((30 - y) * 0.55))
        shingles_row = (y - 4) // 3
        for x in range(6 + inset, 90 - inset):
            c = ROOF if (shingles_row % 2 == 0) else ROOF_L
            if (y - 4) % 3 == 2:
                c = ROOF_D
            if (x + (3 if shingles_row % 2 else 0)) % 6 == 0:
                c = ROOF_D
            px[x, y] = c
    R(px, 6, 28, 84, 3, RED_D)
    # Wand
    planks(px, 8, 31, 80, 45, RED, RED_L, RED_D, 4)
    R(px, 8, 31, 80, 2, WHITE)
    R(px, 8, 74, 80, 2, WHITE)
    R(px, 8, 31, 2, 45, WHITE)
    R(px, 86, 31, 2, 45, WHITE)
    # Heuboden-Fenster
    R(px, 40, 14, 16, 13, WHITE)
    R(px, 42, 16, 12, 9, (60, 40, 40, 255))
    R(px, 47, 16, 2, 9, WHITE)
    R(px, 42, 20, 12, 1, WHITE)
    # Tor
    R(px, 30, 44, 36, 32, WHITE)
    planks(px, 32, 46, 32, 30, WOOD, WOOD_L, WOOD_D, 4)
    for k in range(32):
        y = 46 + int(k * 0.9)
        if y < 76:
            px[32 + k, y] = WHITE
            px[63 - k, y] = WHITE
    R(px, 47, 46, 2, 30, WHITE)
    # Fensterchen links/rechts
    for x0 in (14, 70):
        R(px, x0, 46, 12, 10, WHITE)
        R(px, x0 + 2, 48, 8, 6, (120, 190, 230, 255))
        R(px, x0 + 5, 48, 2, 6, WHITE)
    return shadow_under(outline(im))


def coop():
    im, px = canvas(48, 46)
    # Dach
    for y in range(2, 16):
        inset = max(0, int((16 - y) * 0.9))
        for x in range(4 + inset, 44 - inset):
            c = RED_L if (y // 3) % 2 == 0 else RED
            if y % 3 == 2:
                c = RED_D
            px[x, y] = c
    # Wand
    planks(px, 6, 16, 36, 24, WOOD, WOOD_L, WOOD_D, 4)
    R(px, 6, 16, 36, 2, WOOD_D)
    # Einflugloch + Rampe
    R(px, 28, 24, 10, 12, (50, 32, 32, 255))
    R(px, 27, 23, 12, 2, WHITE)
    for k in range(8):
        R(px, 26 - k, 36 + k // 2, 2, 2, WOOD_L)
    # Fenster
    R(px, 11, 22, 10, 9, WHITE)
    R(px, 13, 24, 6, 5, (120, 190, 230, 255))
    # Sockel
    R(px, 6, 38, 36, 3, STONE_D)
    return shadow_under(outline(im), 3)


def greenhouse():
    im, px = canvas(80, 60)
    GL = (176, 226, 232, 200)
    GL2 = (150, 208, 218, 200)
    FR = (226, 236, 232, 255)
    FRD = (150, 170, 170, 255)
    # Dach Pultform
    for y in range(2, 20):
        inset = max(0, int((20 - y) * 1.5))
        for x in range(4 + inset, 76 - inset):
            px[x, y] = GL if (x // 6 + y // 6) % 2 == 0 else GL2
    R(px, 4, 19, 72, 2, FR)
    # Waende aus Glas
    for y in range(21, 52):
        for x in range(4, 76):
            px[x, y] = GL if (x // 6 + y // 6) % 2 == 0 else GL2
    for x in range(4, 77, 12):
        R(px, x, 21, 2, 31, FR)
        R(px, x + 1, 21, 1, 31, FRD)
    R(px, 4, 36, 72, 2, FR)
    R(px, 4, 50, 72, 3, FR)
    # Pflanzen hinter dem Glas
    for x in range(10, 70, 9):
        h = 8 + (x * 7) % 9
        R(px, x, 50 - h, 2, h, (70, 150, 70, 255))
        R(px, x - 2, 50 - h, 6, 3, (96, 184, 84, 255))
        if x % 2 == 0:
            R(px, x - 1, 50 - h - 2, 4, 3, (232, 90, 90, 255))
    # Tuer
    R(px, 34, 34, 12, 18, FR)
    R(px, 36, 36, 8, 16, (176, 226, 232, 255))
    R(px, 39, 36, 2, 16, FR)
    # Dachglanz
    for k in range(5):
        R(px, 14 + k * 3, 8 + k, 2, 1, (255, 255, 255, 255))
    return shadow_under(outline(im, (84, 108, 112, 255)), 4)


def well():
    im, px = canvas(30, 40)
    # Dach
    for y in range(0, 9):
        for x in range(2 + (8 - y) // 2 * 0, 28):
            inset = (8 - y)
            if 2 + inset <= x <= 27 - inset + 0:
                px[x, y] = RED_L if y % 3 != 2 else RED_D
    R(px, 2, 8, 26, 2, RED_D)
    # Pfosten
    R(px, 4, 10, 3, 14, WOOD)
    R(px, 23, 10, 3, 14, WOOD)
    R(px, 4, 10, 1, 14, WOOD_L)
    R(px, 23, 10, 1, 14, WOOD_L)
    # Eimer am Seil
    R(px, 14, 10, 1, 6, (210, 190, 140, 255))
    R(px, 11, 16, 8, 6, WOOD_D)
    R(px, 11, 16, 8, 1, WOOD_L)
    # Steinring
    for y in range(24, 38):
        for x in range(3, 27):
            c = STONE if ((x // 4 + y // 4) % 2 == 0) else STONE_L
            if y % 4 == 3 or x % 4 == 3:
                c = STONE_D
            px[x, y] = c
    R(px, 3, 24, 24, 3, STONE_L)
    R(px, 6, 25, 18, 2, (60, 120, 190, 255))
    return shadow_under(outline(im), 3)


def fountain():
    im, px = canvas(48, 40)
    # Becken
    for y in range(18, 36):
        for x in range(2, 46):
            dx = (x - 24) / 22.0
            dy = (y - 27) / 9.0
            if dx * dx + dy * dy <= 1.0:
                c = STONE if ((x // 4 + y // 4) % 2 == 0) else STONE_L
                px[x, y] = c
    for y in range(18, 34):
        for x in range(5, 43):
            dx = (x - 24) / 19.0
            dy = (y - 25) / 6.0
            if dx * dx + dy * dy <= 1.0:
                px[x, y] = (80, 160, 220, 255) if (x + y) % 5 else (150, 210, 245, 255)
    # Saeule
    R(px, 21, 8, 6, 18, STONE_L)
    R(px, 21, 8, 1, 18, STONE)
    R(px, 26, 8, 1, 18, STONE_D)
    R(px, 17, 6, 14, 3, STONE)
    R(px, 17, 6, 14, 1, STONE_L)
    # Wasserstrahl
    for k in range(6):
        R(px, 23, 2 + k, 2, 1, (170, 225, 250, 255))
    R(px, 21, 1, 6, 2, (150, 210, 245, 255))
    return shadow_under(outline(im), 4)


def sign_post():
    im, px = canvas(40, 24)
    R(px, 18, 10, 3, 14, WOOD_D)
    R(px, 1, 2, 38, 9, WOOD_L)
    R(px, 1, 2, 38, 1, WHITE)
    R(px, 1, 10, 38, 1, WOOD_D)
    return outline(im)


def cave():
    im, px = canvas(60, 46)
    import random
    rnd = random.Random(5)
    for y in range(2, 44):
        for x in range(2, 58):
            dx = (x - 30) / 28.0
            dy = (y - 30) / 28.0
            if dx * dx + dy * dy <= 1.0 and y < 44:
                base = 120 + rnd.randint(-14, 14)
                if (x // 5 + y // 5) % 2 == 0:
                    base += 10
                px[x, y] = (base, base - 4, base + 8, 255)
    # Lichtkanten oben links
    for y in range(2, 20):
        for x in range(4, 40):
            if px[x, y][3] and (x + y) % 7 == 0:
                px[x, y] = (170, 170, 184, 255)
    # Eingang
    for y in range(18, 44):
        for x in range(18, 44):
            dx = (x - 31) / 13.0
            dy = (y - 40) / 22.0
            if dx * dx + dy * dy <= 1.0:
                px[x, y] = (22, 16, 30, 255) if y > 22 else (34, 26, 44, 255)
    R(px, 16, 20, 3, 24, WOOD)
    R(px, 43, 20, 3, 24, WOOD)
    R(px, 14, 17, 34, 4, WOOD_L)
    R(px, 14, 20, 34, 1, WOOD_D)
    # Glimmer
    for (gx, gy) in ((12, 12), (46, 14), (50, 30), (8, 30)):
        R(px, gx, gy, 2, 2, (130, 220, 255, 255))
    return shadow_under(outline(im), 4)


def arch():
    im, px = canvas(64, 52)
    for x0 in (2, 54):
        R(px, x0, 14, 8, 36, STONE)
        R(px, x0, 14, 2, 36, STONE_L)
        R(px, x0 + 6, 14, 2, 36, STONE_D)
        R(px, x0 - 1, 10, 10, 5, STONE_L)
    R(px, 2, 8, 60, 8, WOOD)
    R(px, 2, 8, 60, 2, WOOD_L)
    R(px, 2, 14, 60, 2, WOOD_D)
    for x in range(10, 54, 5):
        R(px, x, 17, 1, 3 + (x % 3), (60, 140, 70, 255))
        if x % 2:
            R(px, x - 1, 19, 3, 2, (240, 120, 150, 255))
    return shadow_under(outline(im), 3)


for name, fn in (("barn", barn), ("coop", coop), ("greenhouse", greenhouse), ("well", well),
                 ("fountain", fountain), ("signpost", sign_post), ("arch", arch), ("cave", cave)):
    save(fn(), name)
print("fertig")

import shutil
shutil.copy(PACKS + "/Cute_Fantasy_Free/Cute_Fantasy_Free/Enemies/Slime_Green.png", os.path.join(OUT, "slime.png"))
save(hue_shift(h0, 0.7), "house_green")
save(hue_shift(h0, 0.92), "house_jade")
