#!/usr/bin/env python3
"""Schneidet Waffen-, Rüstungs- und Geräte-Symbole aus dem Raven-Fantasy-Icons-Spritesheet (32x32).
Aufruf: python3 tools/make_items.py <Spritesheet 32x32.png> <Projektordner> [<Mineralien-Ordner PNG/Transperent>]"""
import sys
from PIL import Image

sheet = Image.open(sys.argv[1]).convert("RGBA")
proj = sys.argv[2]


def cell(r, c):
    return sheet.crop((c * 32, r * 32, c * 32 + 32, r * 32 + 32))


# Waffen -> assets/dungeon/wp_12.png ... (Reihenfolge = items.gd WEAPON_DEFS)
WEAPONS = [(90, 3), (91, 0), (92, 3), (91, 3), (94, 0), (93, 3),
           (91, 9), (94, 5), (90, 4), (94, 1), (94, 4), (105, 5), (105, 6), (105, 8),
           (106, 5), (106, 6), (107, 0), (107, 3), (107, 4), (107, 5), (107, 9), (108, 8), (108, 9), (105, 9), (106, 9), (106, 11),
           (108, 10), (108, 13), (110, 0), (106, 14), (107, 15), (112, 0), (112, 2), (108, 15)]
for n, (r, c) in enumerate(WEAPONS):
    cell(r, c).save(f"{proj}/assets/dungeon/wp_{12 + n}.png")

# Rüstungen -> assets/items/<id>.png
SETS = {"jaeger": 3, "glutstahl": 4, "mondsilber": 10, "drachen": 6}
for name, col in SETS.items():
    cell(119, col).save(f"{proj}/assets/items/helm_{name}.png")
    cell(120, col).save(f"{proj}/assets/items/brust_{name}.png")
    cell(121, col).save(f"{proj}/assets/items/stiefel_{name}.png")
SHIELDS = {"kristall": 2, "blatt": 3, "rubin": 4, "mond": 1, "sonne": 0}
for name, col in SHIELDS.items():
    cell(113, col).save(f"{proj}/assets/items/schild_{name}.png")

# Arbeitsgeräte -> assets/items/gad_<id>.png
GADGETS = {"sprinkler": (10, 4), "saeer": (7, 1), "ernter": (7, 14), "wachstum": (7, 8), "gluecksmuenze": (8, 2), "sammelsack": (9, 13)}
for name, (r, c) in GADGETS.items():
    cell(r, c).save(f"{proj}/assets/items/gad_{name}.png")
# Erze und Edelsteine -> assets/items/erz_<id>.png (48 Free Minerals Pixel Art Icons Pack, Ordner PNG/Transperent)
if len(sys.argv) > 3:
    ORES = {"kupfer": 11, "eisen": 19, "silber": 43, "bernstein": 7, "gold": 27, "amethyst": 13, "mondstein": 46, "drachenglas": 28}
    for name, idx in ORES.items():
        Image.open(f"{sys.argv[3]}/Icon{idx}.png").convert("RGBA").save(f"{proj}/assets/items/erz_{name}.png")
print("fertig:", len(WEAPONS), "Waffen,", len(SETS) * 3 + len(SHIELDS), "Rüstungen,", len(GADGETS), "Geräte")
