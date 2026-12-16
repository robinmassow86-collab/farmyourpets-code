"""Waldtiere aus Minifolks Forest Animals (LYASeeK). Aufruf: python3 tools/make_forest.py <packs3-dir>"""
import sys, os
from PIL import Image
src = os.path.join(sys.argv[1], "MinifolksForestAnimals", "Without outline")
out = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "dungeon")
rows = {"wolf": ("MiniWolf", {"idle": 0, "walk": 1, "attack": 3, "hurt": 6, "death": 7}),
        "boar": ("MiniBoar", {"idle": 0, "walk": 2, "attack": 3, "hurt": 4, "death": 5}),
        "bear": ("MiniBear", {"idle": 0, "walk": 1, "attack": 3, "hurt": 6, "death": 7}),
        "deer": ("MiniDeer1", {"idle": 0, "walk": 1}),
        "bunny": ("MiniBunny", {"idle": 0, "walk": 1}),
        "fox": ("MiniFox", {"idle": 0, "walk": 1})}
for k, (f, m) in rows.items():
    im = Image.open(os.path.join(src, f + ".png")).convert("RGBA")
    cols = im.width // 32
    bottoms = []
    for an, r in m.items():
        frames = [im.crop((c * 32, r * 32, c * 32 + 32, r * 32 + 32)) for c in range(cols)]
        frames = [fr for fr in frames if fr.getbbox()]
        strip = Image.new("RGBA", (32 * len(frames), 32))
        for i, fr in enumerate(frames):
            strip.paste(fr, (i * 32, 0)); bottoms.append(fr.getbbox()[3])
        strip.save(os.path.join(out, "%s_%s.png" % (k, an)))
    print(k, "fuss", max(bottoms))
for k in ["deer", "bunny", "fox"]:
    for an in ["attack", "hurt", "death"]:
        Image.open(os.path.join(out, "%s_idle.png" % k)).save(os.path.join(out, "%s_%s.png" % (k, an)))
