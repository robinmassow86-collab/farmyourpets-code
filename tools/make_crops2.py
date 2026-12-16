#!/usr/bin/env python3
"""Neue Feldfrüchte aus Super Retro Ranch (Wachstum) + Vegetables (32er-Symbole).
Aufruf: python3 tools/make_crops2.py <SRR assets/crops> <Vegetables/One> <Tropical-Spritesheet> <Projektordner>"""
import sys
from PIL import Image

srr, veg, trop, proj = sys.argv[1:5]
# file, Wachstumsblatt, Bildhöhe, 4 Stufen, Symbol (16er) , 32er-Symbol
CROPS = {
    "tomate": ("tomato", "tomato/growth_basic/tomato_16x32_23frames.png", 32, [1, 3, 6, 15], "tomato/icon/tomato_icon_16x16_4frames.png", "Tomato.png"),
    "mais": ("corn", "corn/growth_basic/corn_16x32_8frames.png", 32, [1, 3, 4, 5], "corn/icon/corn_icon_16x16_2frames.png", "Corn.png"),
    "zwiebel": ("onion", "onion/growth_basic/onion_16x32_7frames.png", 32, [1, 2, 4, 5], "onion/icon/onion_icon_16x16.png", "Onion.png"),
    "lauch": ("leek", "leek/growth_basic/leek_16x32_7frames.png", 32, [1, 3, 4, 5], "leek/icon/leek_icon_16x16.png", "Green Onions.png"),
    "aubergine": ("eggplant", "eggplant/growth_basic/eggplant_16x32_7frames.png", 32, [1, 2, 3, 4], "eggplant/icon/eggplant_icon_16x16.png", "Eggplant.png"),
    "paprika": ("pepper", "pepper/growth_basic/pepper_16x32_11frames.png", 32, [3, 5, 7, 9], "pepper/icon/pepper_icon_16x16_2frames.png", "Red Sweet Pepper.png"),
    "erdbeere": ("strawberry", "berry/growth_basic/berry_16x16_7frames.png", 16, [1, 3, 4, 5], "berry/icon/berry_icon_16x16.png", None),
    "brokkoli": ("broccoli", "broccoli/growth_basic/broccoli_16x32_7frames.png", 32, [1, 3, 4, 5], "broccoli/icon/broccoli_icon_16x16.png", "Broccoli.png"),
}


def trim(im):
    bb = im.getbbox()
    return im.crop(bb) if bb else im


for key, (fn, sheet, h, stages, icon, v32) in CROPS.items():
    sh = Image.open(f"{srr}/{sheet}").convert("RGBA")
    for i, fr in enumerate(stages):
        trim(sh.crop((fr * 16, 0, fr * 16 + 16, h))).save(f"{proj}/assets/sunnyside/crops/{fn}_{i + 1:02d}.png")
    ic = Image.open(f"{srr}/{icon}").convert("RGBA")
    trim(ic.crop((0, 0, 16, 16))).save(f"{proj}/assets/sunnyside/crops/{fn}_05.png")
    if v32:
        Image.open(f"{veg}/{v32}").convert("RGBA").resize((32, 32), Image.NEAREST).save(f"{proj}/assets/veg32/{key}.png")
    else:
        Image.open(trop).convert("RGBA").crop((0, 128, 32, 160)).save(f"{proj}/assets/veg32/{key}.png")
print(len(CROPS), "Feldfrüchte")
