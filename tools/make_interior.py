"""Erzeugt die Sprites fuers Hausinnere: Ausschnitte aus 'Modern Interiors Free' (LimeZu, nicht kommerziell)
plus eigene Kueche/Bad im gleichen Pixelstil. Aufruf: python3 tools/make_interior.py <Pfad zu Interiors_free_16x16.png>"""
import sys, os
from PIL import Image, ImageDraw

SRC = sys.argv[1] if len(sys.argv) > 1 else "Interiors_free_16x16.png"
OUT = "assets/interior"
os.makedirs(OUT, exist_ok=True)
sheet = Image.open(SRC).convert("RGBA")

CROPS = {  # name: (x, y, w, h)
    "bed_teal": (92, 16, 40, 32), "bed_white": (92, 48, 40, 32),
    "shelf1": (80, 223, 31, 34), "shelf2": (80, 255, 31, 32),
    "shelf3": (160, 1094, 32, 33), "shelf4": (192, 1094, 32, 33),
    "table": (93, 161, 38, 36), "rug_blue": (212, 177, 40, 60), "rug_red": (114, 244, 60, 40),
    "bench": (128, 288, 47, 25), "window": (115, 391, 25, 20), "curtain": (70, 391, 34, 24),
    "painting": (130, 362, 28, 12), "plant_big": (166, 712, 19, 31), "palm": (212, 703, 23, 32),
    "plant_small": (192, 722, 15, 23), "wardrobe": (114, 772, 29, 33), "dresser": (34, 778, 29, 30),
    "lamp": (192, 856, 15, 31), "fireplace": (65, 1087, 31, 40), "sofa_grey": (17, 1157, 46, 26),
    "sofa_brown": (113, 1158, 46, 24), "mirror": (102, 1079, 19, 31), "chairs": (65, 342, 60, 25),
}
for n, (x, y, w, h) in CROPS.items():
    sheet.crop((x, y, x + w, y + h)).save(f"{OUT}/{n}.png")


def hexc(s, a=255):
    s = s.lstrip("#")
    return (int(s[0:2], 16), int(s[2:4], 16), int(s[4:6], 16), a)


OL = hexc("2a1c14")


def box(d, x0, y0, x1, y1, fill, hi=None, lo=None):
    d.rectangle([x0, y0, x1, y1], fill=fill, outline=OL)
    if hi:
        d.line([(x0 + 1, y0 + 1), (x1 - 1, y0 + 1)], fill=hi)
    if lo:
        d.line([(x0 + 1, y1 - 1), (x1 - 1, y1 - 1)], fill=lo)


def counter(w=16, h=22, sink=False):
    im = Image.new("RGBA", (w, h), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
    box(d, 0, 6, w - 1, h - 1, hexc("b07a48"), hexc("d9a468"), hexc("7a4e2c"))
    d.line([(w // 2, 9), (w // 2, h - 3)], fill=hexc("7a4e2c"))
    d.rectangle([w // 2 - 3, 12, w // 2 - 2, 14], fill=hexc("f0d9a0"))
    d.rectangle([w // 2 + 1, 12, w // 2 + 2, 14], fill=hexc("f0d9a0"))
    box(d, 0, 2, w - 1, 7, hexc("e8e4da"), hexc("ffffff"), hexc("b8b4aa"))
    if sink:
        d.rectangle([3, 3, w - 4, 6], fill=hexc("7f9fb8"), outline=hexc("5a7a94"))
        d.rectangle([w // 2 - 1, 0, w // 2, 2], fill=hexc("c8d0d8"), outline=OL)
        d.point((w // 2 + 1, 0), fill=hexc("c8d0d8"))
    return im


def stove():
    im = Image.new("RGBA", (18, 22), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
    box(d, 0, 6, 17, 21, hexc("d8d8d4"), hexc("ffffff"), hexc("9a9a96"))
    box(d, 0, 2, 17, 7, hexc("3a3a3e"), hexc("55555a"), hexc("222226"))
    for (x, y) in [(3, 3), (10, 3)]:
        d.rectangle([x, y, x + 4, y + 2], fill=hexc("1a1a1c"), outline=hexc("6a6a70"))
    box(d, 2, 12, 15, 19, hexc("2e2e32"), hexc("4a4a50"), hexc("1a1a1c"))
    d.rectangle([4, 11, 13, 11], fill=hexc("9a9a96"))
    for x in (3, 7, 11):
        d.point((x, 9), fill=hexc("d85a3a"))
    return im


def fridge():
    im = Image.new("RGBA", (18, 34), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
    box(d, 0, 0, 17, 33, hexc("dfe6ea"), hexc("ffffff"), hexc("a3b0b8"))
    d.line([(1, 13), (16, 13)], fill=OL)
    d.rectangle([3, 5, 4, 10], fill=hexc("8a96a0"))
    d.rectangle([3, 16, 4, 22], fill=hexc("8a96a0"))
    return im


def tub():
    im = Image.new("RGBA", (46, 26), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
    box(d, 0, 6, 45, 24, hexc("f2f2ee"), hexc("ffffff"), hexc("bdbdb6"))
    d.rectangle([3, 8, 42, 18], fill=hexc("6fb7e0"), outline=hexc("3f86b8"))
    d.line([(5, 10), (14, 10)], fill=hexc("b8e4fa"))
    d.line([(20, 13), (30, 13)], fill=hexc("9ad2f0"))
    d.rectangle([40, 0, 42, 6], fill=hexc("c8d0d8"), outline=OL)
    d.rectangle([38, 0, 41, 1], fill=hexc("c8d0d8"), outline=OL)
    for x in (4, 38):
        d.rectangle([x, 24, x + 3, 25], fill=hexc("a08a5a"), outline=OL)
    return im


def toilet():
    im = Image.new("RGBA", (14, 22), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
    box(d, 2, 0, 11, 8, hexc("f2f2ee"), hexc("ffffff"), hexc("bdbdb6"))
    d.rectangle([5, 1, 8, 2], fill=hexc("c8d0d8"))
    box(d, 1, 8, 12, 14, hexc("f6f6f2"), hexc("ffffff"), hexc("c4c4bc"))
    d.rectangle([3, 9, 10, 12], fill=hexc("dfe8ee"), outline=hexc("a0aab0"))
    box(d, 3, 14, 10, 20, hexc("ecece6"), hexc("ffffff"), hexc("b4b4ac"))
    return im


def basin():
    im = Image.new("RGBA", (18, 34), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
    box(d, 2, 0, 15, 14, hexc("c6dcea"), hexc("e8f6ff"), hexc("8fb0c6"))   # Spiegel
    d.line([(4, 3), (7, 3)], fill=hexc("ffffff"))
    box(d, 1, 16, 16, 21, hexc("f2f2ee"), hexc("ffffff"), hexc("bdbdb6"))
    d.rectangle([8, 14, 9, 16], fill=hexc("c8d0d8"), outline=OL)
    box(d, 4, 22, 13, 33, hexc("e6e6e0"), hexc("ffffff"), hexc("aeaea6"))
    return im


def towel_rug(col):
    im = Image.new("RGBA", (30, 18), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
    d.rounded_rectangle([0, 0, 29, 17], 4, fill=hexc(col), outline=OL)
    d.rounded_rectangle([4, 4, 25, 13], 2, outline=hexc("ffffff"))
    return im


def door():
    im = Image.new("RGBA", (20, 34), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
    box(d, 0, 0, 19, 33, hexc("7a4e2c"), hexc("b07a48"), hexc("5a3a20"))
    box(d, 3, 3, 16, 16, hexc("8a5c34"), hexc("b07a48"), hexc("5a3a20"))
    box(d, 3, 19, 16, 31, hexc("8a5c34"), hexc("b07a48"), hexc("5a3a20"))
    d.rectangle([14, 17, 15, 18], fill=hexc("f4c04a"), outline=OL)
    return im


def mat():
    im = Image.new("RGBA", (26, 10), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
    d.rounded_rectangle([0, 0, 25, 9], 2, fill=hexc("a8473a"), outline=OL)
    d.rectangle([3, 3, 22, 6], outline=hexc("e8c36a"))
    return im


for n, im in {"counter": counter(), "counter_sink": counter(sink=True), "stove": stove(), "fridge": fridge(),
              "tub": tub(), "toilet": toilet(), "basin": basin(), "bathmat": towel_rug("5f9fd0"),
              "door": door(), "doormat": mat()}.items():
    im.save(f"{OUT}/{n}.png")
print("ok", len(os.listdir(OUT)))
