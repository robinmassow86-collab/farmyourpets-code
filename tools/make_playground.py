"""Erzeugt Steg (Cute Fantasy Bridge_Wood, gedreht und verlängert) und das Schaukel-Gerüst (eigene Zeichnung in der Palette von Cute Fantasy).
Aufruf: python3 tools/make_playground.py <packs-ordner>"""
import sys, os
from PIL import Image, ImageDraw

PACKS = sys.argv[1] if len(sys.argv) > 1 else "/home/claude/packs"
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "town")
src = Image.open(PACKS + "/Cute_Fantasy_Free/Cute_Fantasy_Free/Outdoor decoration/Bridge_Wood.png").convert("RGBA")
seg = src.crop((56, 19, 88, 61))  # senkrechtes Brückenstück 32x42


def bridge(n):
    top = seg.crop((0, 0, 32, 14)); mid = seg.crop((0, 14, 32, 22)); endp = seg.crop((0, 22, 32, 28)); bot = seg.crop((0, 28, 32, 42))
    h = 14 + 8 * n + 6 + 14
    v = Image.new("RGBA", (32, h), (0, 0, 0, 0))
    y = 0
    v.alpha_composite(top, (0, y)); y += 14
    for _ in range(n):
        v.alpha_composite(mid, (0, y)); y += 8
    v.alpha_composite(endp, (0, y)); y += 6
    v.alpha_composite(bot, (0, y))
    return v.rotate(90, expand=True)


bridge(16).save(os.path.join(OUT, "bridge_h.png"))

OL = (63, 40, 50, 255); PL = (184, 111, 80, 255); SH = (145, 83, 59, 255); HI = (228, 166, 114, 255); CAP = (234, 212, 170, 255)
im = Image.new("RGBA", (56, 42), (0, 0, 0, 0)); d = ImageDraw.Draw(im)


def leg(x0, x1, y0, y1):
    d.line([(x0, y0), (x1, y1)], fill=OL, width=5)
    d.line([(x0, y0), (x1, y1)], fill=PL, width=3)
    d.line([(x0 - 1, y0), (x1 - 1, y1)], fill=HI, width=1)


for cx in (8, 48):  # zwei A-Böcke (links, rechts), je zwei Beine
    leg(cx, cx - 6, 5, 39)
    leg(cx, cx + 6, 5, 39)
# Querbalken
d.rectangle([1, 1, 54, 8], fill=OL)
d.rectangle([2, 2, 53, 7], fill=PL)
d.rectangle([2, 2, 53, 3], fill=HI)
d.rectangle([2, 6, 53, 7], fill=SH)
for x in (2, 53):
    d.rectangle([x - 1, 2, x, 7], fill=CAP)
im.save(os.path.join(OUT, "swing_frame.png"))
# Wippen-Bock (Plank wird im Spiel animiert gezeichnet)
sb = Image.new("RGBA", (20, 12), (0, 0, 0, 0)); e = ImageDraw.Draw(sb)
e.polygon([(10, 0), (19, 11), (1, 11)], fill=OL)
e.polygon([(10, 2), (17, 10), (3, 10)], fill=PL)
e.line([(10, 2), (4, 10)], fill=HI)
e.line([(10, 3), (16, 10)], fill=SH)
sb.save(os.path.join(OUT, "seesaw_base.png"))
print("ok")
