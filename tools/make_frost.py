"""Frostwächter-Boss (Frost Guardian FREE, CraftPix/chierit). Aufruf: python3 tools/make_frost.py <packs7-dir>"""
import sys, os, glob, re
from PIL import Image
P = os.path.join(sys.argv[1], "Frost_Guardian_FREE_v1.0", "Frost_Guardian_FREE_v1.0", "PNG files")
out = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "dungeon")
for an, d in {"idle": "idle", "walk": "walk", "attack": "1_atk", "hurt": "take_hit", "death": "death"}.items():
    fs = sorted(glob.glob(os.path.join(P, d, "*.png")), key=lambda f: int(re.findall(r"(\d+)\.png$", f)[0]))
    s = Image.new("RGBA", (192 * len(fs), 128))
    for i, f in enumerate(fs):
        s.alpha_composite(Image.open(f).convert("RGBA"), (i * 192, 0))
    s.save(os.path.join(out, "frostguard_%s.png" % an))
print("fertig")
