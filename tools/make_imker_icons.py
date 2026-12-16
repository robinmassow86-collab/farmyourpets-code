# Symbole für Imkerhut und Imkeranzug: aus Leder-Helm/-Brust abgeleitet, cremeweiß gefärbt,
# der Hut bekommt ein dunkles Schleiernetz. Ausgabe: assets/items/helm_imker.png, brust_imker.png
import os
from PIL import Image

D = os.path.join(os.path.dirname(__file__), "..", "assets", "items")


def recolor(src, dst, veil=False):
    im = Image.open(os.path.join(D, src)).convert("RGBA")
    px = im.load()
    w, h = im.size
    for y in range(h):
        for x in range(w):
            r, g, b, a = px[x, y]
            if a == 0:
                continue
            lum = (r * 0.3 + g * 0.59 + b * 0.11) / 255.0
            if lum < 0.16:
                continue  # Kontur bleibt
            v = 0.55 + lum * 0.6
            px[x, y] = (min(255, int(250 * v)), min(255, int(244 * v)), min(255, int(214 * v)), a)
    if veil:
        # Netz unten am Hut
        for y in range(int(h * 0.55), int(h * 0.85)):
            for x in range(int(w * 0.25), int(w * 0.75)):
                if (x + y) % 3 == 0 and px[x, y][3] == 0:
                    px[x, y] = (70, 70, 64, 200)
    im.save(os.path.join(D, dst))


recolor("helm_leder.png", "helm_imker.png", True)
recolor("brust_leder.png", "brust_imker.png")
print("ok")
