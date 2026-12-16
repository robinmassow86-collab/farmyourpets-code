# Erzeugt nahtlose Acker-Kacheln (16x16) mit Furchen, Erdklumpen und Steinchen.
# Trocken und gegossen, je 4 Varianten. Ausgabe: assets/farm/field_dry_N.png, field_wet_N.png
import os, random
from PIL import Image

OUT = os.path.join(os.path.dirname(__file__), "..", "assets", "farm")
os.makedirs(OUT, exist_ok=True)

DRY = {"hi": (232, 172, 120), "lt": (214, 152, 108), "md": (194, 133, 105), "dk": (170, 104, 76), "dp": (138, 80, 58)}
WET = {"hi": (150, 98, 72), "lt": (132, 84, 62), "md": (116, 72, 54), "dk": (96, 58, 44), "dp": (72, 42, 34)}
# Profil einer Furche (8 Pixel hoch, 2 pro Kachel): Kamm oben hell, Graben unten dunkel
PROFILE = ["dp", "dk", "lt", "hi", "lt", "md", "md", "dk"]


def make(pal, seed, wet):
    rnd = random.Random(seed)
    im = Image.new("RGBA", (16, 16))
    px = im.load()
    for y in range(16):
        for x in range(16):
            k = PROFILE[y % 8]
            c = pal[k]
            # leichte Wellung der Furche, nahtlos in x (Periode 16)
            if rnd.random() < 0.08:
                c = pal["md"] if k in ("hi", "lt") else pal["lt"]
            px[x, y] = c + (255,)
    # Erdklumpen auf den Kämmen
    for _ in range(5):
        x = rnd.randrange(16)
        y = rnd.choice([2, 3, 10, 11])
        px[x, y] = pal["hi"] + (255,)
        px[(x + 1) % 16, y] = pal["lt"] + (255,)
        px[x, (y + 1) % 16] = pal["dk"] + (255,)
    # kleine Steinchen
    for _ in range(rnd.randint(0, 2)):
        x = rnd.randrange(16)
        y = rnd.choice([4, 5, 12, 13])
        px[x, y] = (178, 170, 160, 255) if not wet else (120, 116, 112, 255)
        px[x, (y + 1) % 16] = (120, 110, 104, 255) if not wet else (70, 66, 64, 255)
    # nass: Wasserglanz in den Gräben
    if wet:
        for _ in range(4):
            x = rnd.randrange(15)
            y = rnd.choice([0, 8])
            px[x, y] = (110, 120, 140, 255)
            px[x + 1, y] = (90, 96, 116, 255)
    return im


for n in range(4):
    make(DRY, 100 + n, False).save(os.path.join(OUT, "field_dry_%d.png" % n))
    make(WET, 100 + n, True).save(os.path.join(OUT, "field_wet_%d.png" % n))
print("ok")
