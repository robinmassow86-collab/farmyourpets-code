#!/usr/bin/env python3
"""Fisch-Symbole (Pixel Gnome Fishing Pack, Outline-Versionen) 2-fach (36x36) nach assets/items/fi_<id>.png.
Aufruf: python3 tools/make_fish.py <SAMPLE PACK-Ordner> <Projektordner>"""
import sys
from PIL import Image

src, proj = sys.argv[1], sys.argv[2]
FISH = {
    "forelle": "B - Fresh Water/Rainbow Trout Outline.png", "karpfen": "B - Fresh Water/Catfish Outline.png",
    "goldfisch": "B - Fresh Water/Goldfish Outline.png", "barsch": "B - Fresh Water/Bass Outline.png",
    "skalar": "B - Fresh Water/Angelfish Outline.png", "sardelle": "A - Salt Water/Anchovy Outline.png",
    "clownfisch": "A - Salt Water/Clownfish Outline.png", "krebs": "A - Salt Water/Crab - Dungeness Outline.png",
    "kugelfisch": "A - Salt Water/Pufferfish Outline.png", "doktorfisch": "A - Salt Water/Surgeonfish Outline.png",
    "dose": "C - Misc/Rusty Can Outline.png", "wurm": "C - Misc/Worm Outline.png",
}
for fid, fn in FISH.items():
    im = Image.open(f"{src}/{fn}").convert("RGBA")
    im = im.crop(im.getbbox())
    s = 2
    big = im.resize((im.size[0] * s, im.size[1] * s), Image.NEAREST)
    out = Image.new("RGBA", (36, 36), (0, 0, 0, 0))   # 2-fach, gleichmäßige Pixel
    out.paste(big, ((36 - big.size[0]) // 2, (36 - big.size[1]) // 2), big)
    out.save(f"{proj}/assets/items/fi_{fid}.png")
    print(fid, im.size, "x", s)
    if fid not in ("dose", "wurm"):
        px = out.load()
        sh = Image.new("RGBA", out.size, (0, 0, 0, 0))
        for y in range(out.size[1]):
            for x in range(out.size[0]):
                if px[x, y][3] > 0:
                    sh.putpixel((x, y), (34, 40, 64, 210))
        sh.save(f"{proj}/assets/items/fi_{fid}_s.png")
