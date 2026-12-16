#!/usr/bin/env python3
"""Fantasy-Pets (Tiny Creatures, CC0) als 4-Bild-Streifen 16x16 und Fantasy-Eier (Fantasy Eggs) als 16x16.
Aufruf: python3 tools/make_fpets.py <tiny-creatures/Tiles> <Fantasy_Eggs/images> <Projektordner>"""
import sys
from PIL import Image

tiles, eggs, proj = sys.argv[1:4]
# id -> Kachelnummer im Tilemap (10 Spalten, 1-basiert)
PETS = {"wasserelf": 47, "eisdrache": 32, "blattdrache": 35, "fee": 13, "einhorn": 52, "pegasus": 53, "feuerdrache": 34, "goldgreif": 105}
for pid, n in PETS.items():
    im = Image.open(f"{tiles}/tile_{n:04d}.png").convert("RGBA")
    # schwarzen Kachelhintergrund vom Rand aus freistellen (Augen bleiben schwarz)
    px = im.load()
    todo = [(x, y) for x in range(16) for y in (0, 15)] + [(x, y) for y in range(16) for x in (0, 15)]
    while todo:
        x, y = todo.pop()
        if 0 <= x < 16 and 0 <= y < 16 and px[x, y] == (0, 0, 0, 255):
            px[x, y] = (0, 0, 0, 0)
            todo += [(x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)]
    sheet = Image.new("RGBA", (64, 16), (0, 0, 0, 0))
    for f in range(4):
        fr = Image.new("RGBA", (16, 16), (0, 0, 0, 0))
        if f == 1:      # etwas gestaucht
            sq = im.resize((16, 15), Image.NEAREST)
            fr.paste(sq, (0, 1), sq)
        elif f == 3:    # etwas gestreckt
            st = im.resize((16, 16), Image.NEAREST).crop((0, 1, 16, 16))
            fr.paste(st, (0, 0), st)
        else:
            fr.paste(im, (0, 0), im)
        sheet.paste(fr, (f * 16, 0))
    sheet.save(f"{proj}/assets/pets/fp_{pid}.png")
# 8 Eier: je Pet eines, passend gefärbt
EGGS = {"wasserelf": 5, "eisdrache": 18, "blattdrache": 24, "fee": 21, "einhorn": 1, "pegasus": 48, "feuerdrache": 17, "goldgreif": 45}
for pid, n in EGGS.items():
    im = Image.open(f"{eggs}/{n:02d}.png").convert("RGBA")
    im = im.crop(im.getbbox())
    im.thumbnail((16, 16), Image.NEAREST)
    out = Image.new("RGBA", (16, 16), (0, 0, 0, 0))
    out.paste(im, ((16 - im.size[0]) // 2, 16 - im.size[1]), im)
    out.save(f"{proj}/assets/pets/fe_{pid}.png")
print("Fantasy-Pets:", len(PETS))
