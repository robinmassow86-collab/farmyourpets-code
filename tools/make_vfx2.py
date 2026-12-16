"""Große Effekte aus VFX_Free_Pack als Raster-Sheets. Aufruf: python3 tools/make_vfx2.py <packs2-dir>"""
import sys, os, glob
from PIL import Image
P = os.path.join(sys.argv[1], "VFX_Free_Pack")
out = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "vfx")
plan = {"Explosion2": ("explosion", 128), "PuffAndStars": ("puff", 64), "EldenRing": ("eldenring", 112),
        "Wheel": ("wheel", 112), "TheVortex": ("thevortex", 112), "Constellation": ("constellation", 96),
        "Anima": ("anima", 96)}
for src, (name, cs) in plan.items():
    fs = sorted(glob.glob(os.path.join(P, "Effect_" + src, "30fps", "Frames", "*", "*.png")))
    n = 8
    rows = (len(fs) + n - 1) // n
    sheet = Image.new("RGBA", (n * cs, rows * cs), (0, 0, 0, 0))
    for i, f in enumerate(fs):
        im = Image.open(f).convert("RGBA")
        s = cs / max(im.size)
        im = im.resize((max(1, round(im.width * s)), max(1, round(im.height * s))), Image.BOX)
        sheet.alpha_composite(im, ((i % n) * cs + (cs - im.width) // 2, (i // n) * cs + (cs - im.height) // 2))
    sheet.save(os.path.join(out, name + ".png"))
    print(name, len(fs), cs)
