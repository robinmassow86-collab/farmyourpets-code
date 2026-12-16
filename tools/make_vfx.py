"""Kopiert die verwendeten Sprite-Effekte. Aufruf: python3 tools/make_vfx.py <packs-dir>"""
import sys, os, shutil
packs = sys.argv[1]
src = os.path.join(packs, "Free_Pixel_Effects_Pack")
out = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "vfx")
os.makedirs(out, exist_ok=True)
for name in ["brightfire", "midnight", "weaponhit", "magickahit", "phantom", "felspell", "protectioncircle",
             "sunburn", "nebula", "vortex", "magicbubbles", "freezing"]:
    for f in os.listdir(src):
        if f.endswith(f"_{name}_spritesheet.png"):
            shutil.copy(os.path.join(src, f), os.path.join(out, name + ".png"))
print("fertig")
