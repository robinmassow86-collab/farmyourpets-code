import sys, os, glob, shutil
from PIL import Image
PACK = sys.argv[1]; OUT = sys.argv[2]
os.makedirs(OUT, exist_ok=True)
H = PACK + "/Characters/Human/"
HAIRS = ["bowlhair", "curlyhair", "longhair", "mophair", "shorthair", "spikeyhair"]
ANIMS = {"idle": ("IDLE", "idle", 9), "walk": ("WALKING", "walk", 8), "run": ("RUN", "run", 8),
         "water": ("WATERING", "watering", 5), "doing": ("DOING", "doing", 8),
         "dig": ("DIG", "dig", 13), "axe": ("AXE", "axe", 10)}
for key, (folder, name, n) in ANIMS.items():
    base = Image.open(f"{H}{folder}/base_{name}_strip{n}.png").convert("RGBA")
    tools = Image.open(f"{H}{folder}/tools_{name}_strip{n}.png").convert("RGBA")
    for hair in HAIRS:
        hp = f"{H}{folder}/{hair}_{name}_strip{n}.png"
        sheet = base.copy()
        sheet.alpha_composite(Image.open(hp).convert("RGBA"))
        if key in ("water", "doing", "dig", "axe"):
            sheet.alpha_composite(tools)
        sheet.save(f"{OUT}/player_{hair}_{key}.png")
for f in glob.glob(PACK + "/Elements/Animals/*.png") + glob.glob(PACK + "/Elements/Plants/*.png"):
    shutil.copy(f, f"{OUT}/" + os.path.basename(f).replace("spr_deco_", ""))
os.makedirs(OUT + "/crops", exist_ok=True)
for f in glob.glob(PACK + "/Elements/Crops/*.png"):
    shutil.copy(f, OUT + "/crops/" + os.path.basename(f))
for f in glob.glob(PACK + "/Elements/VFX/*/*.png"):
    shutil.copy(f, OUT + "/vfx_" + os.path.basename(f))
shutil.copy(PACK + "/Tileset/spr_tileset_sunnysideworld_16px.png", OUT + "/tileset.png")
os.makedirs(OUT + "/ui", exist_ok=True)
for f in glob.glob(PACK + "/UI/*.png"):
    shutil.copy(f, OUT + "/ui/" + os.path.basename(f))
print("ok", len(os.listdir(OUT)))
