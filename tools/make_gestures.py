"""Zusatz-Animationen (Gesten) aus dem Sunnyside-Pack: hammer, caught, faint, carry, reel, swim -> assets/sunnyside/player_<haar>_<anim>.png"""
import sys, os
from PIL import Image
PACK = sys.argv[1]
OUT = os.path.join(os.path.dirname(__file__), "..", "assets", "sunnyside")
H = PACK + "/Characters/Human/"
HAIRS = ["bowlhair", "curlyhair", "longhair", "mophair", "shorthair", "spikeyhair"]
A = {"hammer": ("HAMMERING", "hamering", 23), "caught": ("CAUGHT", "caught", 10), "faint": ("DEATH", "death", 13),
     "carry": ("CARRY", "carry", 8), "reel": ("REELING", "reeling", 13), "swim": ("SWIMMING", "swimming", 12)}
for key, (folder, name, n) in A.items():
    base = Image.open(f"{H}{folder}/base_{name}_strip{n}.png").convert("RGBA")
    for hair in HAIRS:
        hp = f"{H}{folder}/{hair}_{name}_strip{n}.png"
        sheet = base.copy()
        if os.path.exists(hp):
            sheet.alpha_composite(Image.open(hp).convert("RGBA"))
        else:
            print("fehlt", hp)
        tp = f"{H}{folder}/tools_{name}_strip{n}.png"
        if key in ("hammer", "reel") and os.path.exists(tp):
            sheet.alpha_composite(Image.open(tp).convert("RGBA"))
        sheet.save(f"{OUT}/player_{hair}_{key}.png")
print("ok")
