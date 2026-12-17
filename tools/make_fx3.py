#!/usr/bin/env python3
"""PVFX Foundry (CC0) -> assets/vfx/fx_<name>.png (waagrechter Streifen, quadratische Zellen).
Aufruf: python3 tools/make_fx3.py <pvfx-effects-Ordner> <Ausgabe-Ordner> name=gruppe/effekt ...
Gibt die DEFS-Zeilen für vfx.gd aus."""
import sys, json
from PIL import Image

root, out = sys.argv[1], sys.argv[2]
for arg in sys.argv[3:]:
    name, path = arg.split("=")
    d = f"{root}/{path}/strict/grid"
    m = json.load(open(f"{d}/manifest.json"))
    sheet = Image.open(f"{d}/sprite-sheet.png").convert("RGBA")
    fr, durs = [], []
    for f in m["frames"]:
        s = f["sheet"]
        fr.append(sheet.crop((s["x"], s["y"], s["x"] + s["width"], s["y"] + s["height"])))
        durs.append(f["duration"]["numerator_ms"] / f["duration"]["denominator"])
    # leere Endbilder weg
    while len(fr) > 1 and fr[-1].getbbox() is None:
        fr.pop(); durs.pop()
    box = None
    for f in fr:
        b = f.getbbox()
        if b:
            box = b if box is None else (min(box[0], b[0]), min(box[1], b[1]), max(box[2], b[2]), max(box[3], b[3]))
    if box:
        fr = [f.crop(box) for f in fr]
    cs = max(max(f.width, f.height) for f in fr)
    n = len(fr)
    strip = Image.new("RGBA", (cs * n, cs), (0, 0, 0, 0))
    for i, f in enumerate(fr):
        strip.paste(f, (i * cs + (cs - f.width) // 2, (cs - f.height) // 2))
    strip.save(f"{out}/fx_{name}.png")
    fps = round(1000.0 / (sum(durs) / len(durs)), 1)
    loop = "true" if m.get("loop_mode") not in (None, "none") else "false"
    print(f'\t"fx_{name}": {{"file": "fx_{name}", "n": {n}, "count": {n}, "fps": {fps}, "loop": {loop}, "mix": true, "cs": {cs}}},')
