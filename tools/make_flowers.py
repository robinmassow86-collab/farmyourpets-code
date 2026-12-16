"""Blumen als Feldfrüchte aus dem Tiny Garden Pack (objects.png, 16er Raster):
Zeile 1 Symbol, 2 Samenkorn, 3 Keimling, 4-5 Knospe (16x32), 6-7 Blüte (16x32)."""
import sys
from PIL import Image
src, proj = sys.argv[1:3]
sh = Image.open(src).convert("RGBA")
FLOWERS = {"rose": 0, "lilie": 1, "margerite": 2, "hortensie": 4, "hyazinthe": 5, "orchidee": 6, "tulpe": 7}

def trim(im):
    bb = im.getbbox()
    return im.crop(bb) if bb else im

for key, c in FLOWERS.items():
    x = c * 16
    trim(sh.crop((x, 32, x + 16, 48))).save(f"{proj}/assets/sunnyside/crops/fl_{key}_01.png")
    trim(sh.crop((x, 48, x + 16, 64))).save(f"{proj}/assets/sunnyside/crops/fl_{key}_02.png")
    trim(sh.crop((x, 64, x + 16, 96))).save(f"{proj}/assets/sunnyside/crops/fl_{key}_03.png")
    trim(sh.crop((x, 96, x + 16, 128))).save(f"{proj}/assets/sunnyside/crops/fl_{key}_04.png")
    ic = sh.crop((x, 16, x + 16, 32))
    trim(ic).save(f"{proj}/assets/sunnyside/crops/fl_{key}_05.png")
    ic.resize((32, 32), Image.NEAREST).save(f"{proj}/assets/veg32/{key}.png")
print(len(FLOWERS), "Blumen")
