"""Leuchtende Höhlen-Objekte (craftpix Free Top-Down Cave Objects), halbe Größe. Aufruf: python3 tools/make_caveobj.py <packs8-dir>"""
import sys, os
from PIL import Image
P = os.path.join(sys.argv[1], "Free-Top-Down-Pixel-Art-Cave-Objects", "PNG", "Objects_separately", "64")
out = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "dungeon")
pick = {"crys_bg": "Blue-green_crystal_light_shadow1", "crys_bg2": "Blue-green_crystal_light_shadow2",
        "crys_bgv": "crystal_blue-green_vertical1", "crys_w": "white_crystal_light_shadow1-1",
        "crys_wv": "white_crystal_vertical1", "mush_blue": "mushroom2_light_shadow2", "mush_red": "mushroom1_light_shadow1",
        "mush_teal": "mushroom4_light_shadow1", "statue": "caveman_statue_light_shadow1", "gate_fire": "Gates_light_shadow2",
        "bonefire": "Bonefire_light_shadow", "rockspire": "Beige_rpck_light_shadow2"}
for k, f in pick.items():
    im = Image.open(os.path.join(P, f + ".png")).convert("RGBA")
    im = im.crop(im.getbbox())
    im = im.resize((max(1, im.width // 2), max(1, im.height // 2)), Image.LANCZOS)
    px = im.load()
    for y in range(im.height):
        for x in range(im.width):
            r, g, b, a = px[x, y]
            px[x, y] = (r, g, b, 0 if a < 80 else 255)
    im.save(os.path.join(out, "c_%s.png" % k)); print(k, im.size)
