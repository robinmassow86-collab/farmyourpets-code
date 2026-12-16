"""Marktstände aus SuperRetroWorld Market Pack (CC-BY). Aufruf: python3 tools/make_market.py <packs2-dir>"""
import sys, os
from PIL import Image
P = sys.argv[1]
A = Image.open(os.path.join(P, "SuperRetroWorld_MarketPack_Full", "SuperRetroWorld_MarketPack_Full", "atlas_16x.png")).convert("RGBA")
out = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "town")
cans = {"orange": (80, 17, 128, 48), "red": (80, 49, 128, 80), "pink": (80, 81, 128, 112), "blue": (80, 113, 128, 144), "green": (80, 145, 128, 176)}
goods = {"veg": [(128, 93, 144, 112), (144, 93, 160, 112), (160, 93, 176, 112)],
         "fruit": [(176, 93, 192, 112), (192, 93, 208, 112), (208, 94, 224, 112)],
         "potion": [(130, 112, 162, 143)], "flower": [(161, 112, 192, 143)]}
counter = A.crop((2, 20, 48, 48))
post = A.crop((53, 22, 61, 56))
plan = [("stall_veg", "orange", "veg"), ("stall_fruit", "red", "fruit"), ("stall_potion", "blue", "potion"),
        ("stall_flower", "pink", "flower"), ("stall_green", "green", "veg")]
for name, can, gk in plan:
    img = Image.new("RGBA", (52, 64), (0, 0, 0, 0))
    img.alpha_composite(counter, (3, 34))
    g = goods[gk]
    if len(g) == 3:
        for i, r in enumerate(g):
            img.alpha_composite(A.crop(r), (4 + i * 15, 34))
    else:
        c = A.crop(g[0]); img.alpha_composite(c, (26 - c.width // 2, 31))
    img.alpha_composite(post, (2, 24)); img.alpha_composite(post, (42, 24))
    img.alpha_composite(A.crop(cans[can]), (2, 0))
    img.save(os.path.join(out, name + ".png"))
A.crop((329, 16, 384, 60)).save(os.path.join(out, "market_lanterns.png"))
print("fertig")
