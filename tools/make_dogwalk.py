#!/usr/bin/env python3
"""Lauf-Animation für die Hunde (DogMegaPackFree hat nur Stehen/Schwanzwedeln):
Beine werden als zwei Paare (hinten/vorn) gegengleich gependelt, der Körper wippt.
Aufruf: python3 tools/make_dogwalk.py <assets/cats/dogs.png> <Ausgabe dogs_walk.png>"""
import sys
from PIL import Image

src = Image.open(sys.argv[1]).convert("RGBA")
ROWS = [0, 2, 3]          # dalmi, husky, rotti
PHASES = [0.0, 0.7, 1.0, 0.7, 0.0, -0.7, -1.0, -0.7]
AMP = 3.0
out = Image.new("RGBA", (64 * len(PHASES), 64 * len(ROWS)), (0, 0, 0, 0))


def runs(img, y, x0, x1):
    r, inside = 0, False
    for x in range(x0, x1):
        a = img.getpixel((x, y))[3] > 0
        if a and not inside:
            r += 1
        inside = a
    return r


for ri, row in enumerate(ROWS):
    fr = src.crop((0, row * 64, 64, row * 64 + 64))
    x0, y0, x1, y1 = fr.getbbox()
    # Beinansatz: oberste Zeile, ab der durchgehend getrennte Beine (>=2 Läufe) bis zum Boden kommen
    top = y1 - 1
    for y in range(y1 - 1, y0, -1):
        if runs(fr, y, x0, x1) >= 2:
            top = y
        else:
            break
    # Trennlinie zwischen Hinter- und Vorderbeinen: größte Lücke in der Beinmitte
    mid_y = (top + y1) // 2
    cols = [x for x in range(x0, x1) if fr.getpixel((x, mid_y))[3] > 0]
    gaps = [(cols[i + 1] - cols[i], (cols[i] + cols[i + 1]) // 2) for i in range(len(cols) - 1)]
    split = max(gaps)[1] if gaps else (x0 + x1) // 2
    h = max(1, y1 - top)
    for fi, ph in enumerate(PHASES):
        f = Image.new("RGBA", (64, 64), (0, 0, 0, 0))
        bob = -1 if abs(ph) > 0.9 else 0
        for y in range(64):
            for x in range(64):
                p = fr.getpixel((x, y))
                if p[3] == 0:
                    continue
                if y < top:
                    ny, nx = y + bob, x
                else:
                    k = (y - top + 1) / h
                    s = ph if x < split else -ph
                    nx, ny = x + int(round(s * AMP * k)), y
                if 0 <= nx < 64 and 0 <= ny < 64:
                    f.putpixel((nx, ny), p)
        out.paste(f, (fi * 64, ri * 64))
out.save(sys.argv[2])
print("Laufbilder:", len(ROWS), "Hunde x", len(PHASES))
