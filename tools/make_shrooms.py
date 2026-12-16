#!/usr/bin/env python3
"""Pilz-Sammelalbum: 16x16-Pilze (ValleyFriends Edible Mushrooms) auf 32x32 hochskalieren, dazu Schattenbilder (unentdeckt).
Aufruf: python3 tools/make_shrooms.py <Ordner items> <Projektordner>"""
import sys
from PIL import Image

src, proj = sys.argv[1], sys.argv[2]
FILES = {
    "stockschwamm": "Honey_Agaric", "edelreizker": "Saffron_Milkcap", "champignon": "Champignon", "rotkappe": "Aspen",
    "morchel": "Morchella_(True_Morels)", "taeubling": "Bare-toothed_Russula", "schmierling": "Greasers",
    "goldtaeubling": "Golden_Brittlegill", "kaiserling": "Ceasar's_Mushroom", "trueffel": "Truffle", "pfifferling": "Chanterelle",
    "indigo": "Indigo_Milkcap", "ritterling": "Grey_Knight", "enoki": "Enoki", "shiitake": "Shiitake", "matsutake": "Matsutake",
    "buchenpilz": "Shimeji", "klapperschwamm": "Maitake", "hallimasch": "Honey_Fungus", "tintling": "Inky_Cap",
    "trichterling": "Common_Funnel", "parasol": "Parasol_Mushroom", "butterpilz": "Suillus_Luteus", "medusa": "Medusa_Mushroom",
    "strohpilz": "Straw_Mushroom", "schopftintling": "Shaggy_Mane", "schwefelporling": "Chicken_of_the_Wood",
    "hummerpilz": "Lobster_Mushroom", "steinpilz": "Penny_Bun", "totentrompete": "Black_Trumpet",
}
for pid, fn in FILES.items():
    im = Image.open(f"{src}/{fn}.png").convert("RGBA").resize((32, 32), Image.NEAREST)
    im.save(f"{proj}/assets/items/pz_{pid}.png")
    sh = Image.new("RGBA", im.size, (0, 0, 0, 0))
    px, sp = im.load(), sh.load()
    for y in range(32):
        for x in range(32):
            if px[x, y][3] > 0:
                sp[x, y] = (40, 34, 60, 200)
    sh.save(f"{proj}/assets/items/pz_{pid}_s.png")
print(len(FILES), "Pilze")
