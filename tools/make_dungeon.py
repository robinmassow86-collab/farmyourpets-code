"""Erzeugt die Assets fuer die Mondhoehle. Aufruf: python3 tools/make_dungeon.py <packs-dir>"""
import sys, os
from PIL import Image

packs = sys.argv[1]
S = os.path.join(packs, "Sunnyside_World_ASSET_PACK_V2.1/Sunnyside_World_ASSET_PACK_V2.1/Sunnyside_World_Assets/Characters")
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets")
D = os.path.join(OUT, "dungeon")
os.makedirs(D, exist_ok=True)

# Spieler-Angriff: Basis + Frisur + Werkzeug-Ebene
base = Image.open(f"{S}/Human/ATTACK/base_attack_strip10.png").convert("RGBA")
tools = Image.open(f"{S}/Human/ATTACK/tools_attack_strip10.png").convert("RGBA")
for hair in ["bowlhair", "curlyhair", "longhair", "mophair", "shorthair", "spikeyhair"]:
    sheet = base.copy()
    sheet.alpha_composite(Image.open(f"{S}/Human/ATTACK/{hair}_attack_strip10.png").convert("RGBA"))
    sheet.alpha_composite(tools)
    sheet.save(f"{OUT}/sunnyside/player_{hair}_attack.png")

# Gegner
for name in ["idle", "walk", "attack", "hurt", "death"]:
    for f in os.listdir(f"{S}/Goblin/PNG"):
        if f.startswith(f"spr_{name}_strip"):
            im = Image.open(f"{S}/Goblin/PNG/{f}").convert("RGBA")
            im.save(f"{D}/goblin_{name}.png")
            print("goblin", name, im.size, f)
    for f in os.listdir(f"{S}/Skeleton/PNG"):
        if f.startswith(f"skeleton_{name}_strip"):
            im = Image.open(f"{S}/Skeleton/PNG/{f}").convert("RGBA")
            im.save(f"{D}/skeleton_{name}.png")
            print("skeleton", name, im.size, f)

# Waffen- und Edelstein-Icons (Raven Fantasy Icons, 32x32)
sheet = Image.open(os.path.join(packs, "Free_-_Raven_Fantasy_Icons/Free - Raven Fantasy Icons/Full Spritesheet/32x32.png")).convert("RGBA")
def icon(col, row, name):
    sheet.crop((col * 32, row * 32, col * 32 + 32, row * 32 + 32)).save(f"{D}/{name}.png")
for i, col in enumerate([10, 9, 11, 12]):
    icon(col, 9, f"wp_{i}")
for i in range(8):
    icon(i, 10, f"gem_{i}")
icon(15, 9, "coin_big")
print("fertig")
