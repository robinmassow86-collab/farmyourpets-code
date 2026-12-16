"""Dungeon-Grafik aus craftpix 'free-2d-top-down-pixel-dungeon' + 'Animated Chests'.
Aufruf: python3 tools/make_dungeon_tiles.py <packs2-dir>"""
import sys, os, shutil
from PIL import Image
P = sys.argv[1]
out = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "dungeon")
dp = os.path.join(P, "free-2d-top-down-pixel-dungeon-asset-pack", "PNG")
wf = Image.open(os.path.join(dp, "walls_floor.png")).convert("RGBA")
tiles = Image.new("RGBA", (16 * 8, 16), (0, 0, 0, 0))
src = [(0, 336), (16, 336), (0, 352), (16, 352), (160, 0), (176, 0), (160, 16), (176, 16)]
for i, (x, y) in enumerate(src):
    tiles.paste(wf.crop((x, y, x + 16, y + 16)), (i * 16, 0))
tiles.save(os.path.join(out, "tiles.png"))
cr = Image.open(os.path.join(dp, "decorative_cracks_floor.png")).convert("RGBA")
cr.save(os.path.join(out, "cracks.png"))
fire = Image.open(os.path.join(dp, "fire_animation.png")).convert("RGBA")
torch = Image.new("RGBA", (32 * 6, 48)); braz = Image.new("RGBA", (48 * 6, 48))
for f in range(6):
    torch.paste(fire.crop((40, f * 48, 72, f * 48 + 48)), (f * 32, 0))
    braz.paste(fire.crop((80, f * 48, 128, f * 48 + 48)), (f * 48, 0))
def strip(img):
    px = img.load()
    for y in range(img.height):
        for x in range(img.width):
            if px[x, y][3] < 200:
                px[x, y] = (0, 0, 0, 0)
strip(torch); strip(braz)
torch.save(os.path.join(out, "torch.png")); braz.save(os.path.join(out, "brazier.png"))
ob = Image.open(os.path.join(dp, "Objects.png")).convert("RGBA")
objs = {"vase_a": (353, 3, 367, 22), "vase_b": (368, 0, 384, 24), "vase_c": (193, 64, 207, 83),
        "vase_d": (241, 64, 255, 83), "vase_e": (210, 67, 221, 83), "crates": (258, 10, 283, 40),
        "barrels": (292, 48, 319, 78), "gold_a": (199, 7, 218, 24), "gold_b": (224, 7, 240, 19),
        "gold_c": (197, 38, 219, 55), "shield": (353, 69, 368, 84)}
for k, r in objs.items():
    ob.crop(r).save(os.path.join(out, "obj_%s.png" % k))
shutil.copy(os.path.join(P, "Animated_Chests", "Animated Chests", "Chests.png"), os.path.join(out, "chests.png"))
print("fertig")
