"""Zeichnet die UI-Bausteine (Rahmen, Slots, Banner, Icons) als Pixel-Art. Aufruf: python3 tools/make_ui.py"""
from PIL import Image, ImageDraw
import os

OUT = "assets/ui2"
os.makedirs(OUT, exist_ok=True)


def hexc(s, a=255):
    s = s.lstrip("#")
    return (int(s[0:2], 16), int(s[2:4], 16), int(s[4:6], 16), a)


def lerp(c1, c2, t):
    return tuple(int(c1[i] + (c2[i] - c1[i]) * t) for i in range(4))


def px(img, x, y, c):
    if 0 <= x < img.width and 0 <= y < img.height:
        img.putpixel((x, y), c)


def rect(img, x0, y0, x1, y1, c):
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1):
            px(img, x, y, c)


def vgrad(img, x0, y0, x1, y1, c1, c2):
    h = max(1, y1 - y0)
    for y in range(y0, y1 + 1):
        c = lerp(c1, c2, (y - y0) / h)
        for x in range(x0, x1 + 1):
            px(img, x, y, c)


def cut_corners(img, n=1):
    w, h = img.size
    for i in range(n):
        for (x, y) in [(0, 0), (w - 1, 0), (0, h - 1), (w - 1, h - 1)]:
            pass
    # Ecken: erste Diagonale entfernen
    for k in range(n):
        for j in range(n - k):
            for (x, y) in [(k, j), (w - 1 - k, j), (k, h - 1 - j), (w - 1 - k, h - 1 - j)]:
                px(img, x, y, (0, 0, 0, 0))


def outline(img, col):
    w, h = img.size
    src = img.copy()
    for y in range(h):
        for x in range(w):
            if src.getpixel((x, y))[3] == 0:
                for dx, dy in [(1, 0), (-1, 0), (0, 1), (0, -1)]:
                    nx, ny = x + dx, y + dy
                    if 0 <= nx < w and 0 <= ny < h and src.getpixel((nx, ny))[3] > 0:
                        img.putpixel((x, y), col)
                        break


# ---------------------------------------------------------------- Palette
OUTL = hexc("1e130b")
W_HI = hexc("d9ac6c")
W_MID = hexc("a67545")
W_LO = hexc("6b4529")
W_DK = hexc("4a2f1b")
GOLD = hexc("f4c04a")
GOLD_D = hexc("b8862a")
CREAM = hexc("f6e7c1")
CREAM_D = hexc("e3cb97")
INK = hexc("3a2718")


def plate_dark(w=32, h=32):
    im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    rect(im, 0, 0, w - 1, h - 1, OUTL)
    # Rahmenband (3 px) mit Bevel
    for i, (hi, lo) in enumerate([(W_HI, W_LO), (W_MID, W_DK), (hexc("33200f"), hexc("33200f"))]):
        o = 1 + i
        for x in range(o, w - o):
            px(im, x, o, hi)
            px(im, x, h - 1 - o, lo)
        for y in range(o, h - o):
            px(im, o, y, hi)
            px(im, w - 1 - o, y, lo)
    vgrad(im, 4, 4, w - 5, h - 5, hexc("3b281a"), hexc("2a1c12"))
    rect(im, 4, 4, w - 5, 4, hexc("1f150d"))
    cut_corners(im, 2)
    # Nieten
    for (x, y) in [(2, 2), (w - 4, 2), (2, h - 4), (w - 4, h - 4)]:
        rect(im, x, y, x + 1, y + 1, GOLD)
        px(im, x + 1, y + 1, GOLD_D)
    return im


def plate_paper(w=32, h=32):
    im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    rect(im, 0, 0, w - 1, h - 1, INK)
    for i, (hi, lo) in enumerate([(hexc("c9a063"), hexc("8a6240")), (hexc("e8d3a0"), hexc("b99660"))]):
        o = 1 + i
        for x in range(o, w - o):
            px(im, x, o, hi)
            px(im, x, h - 1 - o, lo)
        for y in range(o, h - o):
            px(im, o, y, hi)
            px(im, w - 1 - o, y, lo)
    vgrad(im, 3, 3, w - 4, h - 4, hexc("f8ebc8"), hexc("ecd8a8"))
    cut_corners(im, 2)
    return im


def slot(w=26, h=28):
    im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    rect(im, 0, 0, w - 1, h - 1, OUTL)
    rect(im, 1, 1, w - 2, h - 2, hexc("6b4a2d"))  # Glanzkante unten/rechts
    rect(im, 1, 1, w - 3, h - 3, hexc("1b120b"))  # Schatten oben/links
    vgrad(im, 2, 2, w - 3, h - 3, hexc("46321f"), hexc("33241a"))
    cut_corners(im, 1)
    return im


def plank(w=32, h=22, hover=False):
    im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    rect(im, 0, 0, w - 1, h - 1, OUTL if not hover else GOLD_D)
    top = hexc("b88a56") if not hover else hexc("e6b86a")
    bot = hexc("7a5232") if not hover else hexc("a8743c")
    vgrad(im, 1, 1, w - 2, h - 2, top, bot)
    rect(im, 1, 1, w - 2, 1, hexc("e0b57a") if not hover else hexc("ffe2a0"))
    rect(im, 1, h - 2, w - 2, h - 2, hexc("4a2f1b"))
    cut_corners(im, 1)
    return im


def ribbon_parts(main, dark, hi, h=14):
    left = Image.new("RGBA", (8, h), (0, 0, 0, 0))
    mid = Image.new("RGBA", (8, h), (0, 0, 0, 0))
    right = Image.new("RGBA", (8, h), (0, 0, 0, 0))
    for im in (left, mid, right):
        vgrad(im, 0, 0, 7, h - 1, main, dark)
        rect(im, 0, 0, 7, 0, hi)
        rect(im, 0, h - 1, 7, h - 1, OUTL)
        rect(im, 0, 0, 7, 0, OUTL)
        rect(im, 0, 1, 7, 1, hi)
    # Enden mit Kerbe
    for y in range(h):
        d = abs(y - h // 2)
        notch = max(0, 4 - d) if d < 4 else 0
        for x in range(0, notch):
            px(left, x, y, (0, 0, 0, 0))
        for x in range(8 - notch, 8):
            px(right, x, y, (0, 0, 0, 0))
        if notch < 8:
            px(left, notch, y, OUTL)
            px(right, 7 - notch, y, OUTL)
    return left, mid, right


def coin(frame):
    ws = [10, 8, 4, 8]
    w = ws[frame]
    im = Image.new("RGBA", (10, 10), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    x0 = (10 - w) // 2
    d.ellipse([x0, 0, x0 + w - 1, 9], fill=GOLD, outline=hexc("7a5a10"))
    if w >= 8:
        d.ellipse([x0 + 2, 2, x0 + w - 3, 7], outline=GOLD_D)
        px(im, x0 + 2, 2, hexc("fff3b0"))
        px(im, x0 + 3, 1, hexc("fff3b0"))
    elif w >= 4:
        rect(im, x0 + 1, 2, x0 + w - 2, 7, GOLD_D)
    return im


def icon_canvas():
    return Image.new("RGBA", (12, 12), (0, 0, 0, 0))


def season_icon(s):
    im = icon_canvas()
    if s == 0:  # Blüte
        pet = hexc("f59bc0")
        for (x, y) in [(5, 2), (2, 5), (8, 5), (4, 8), (7, 8)]:
            rect(im, x, y, x + 1, y + 1, pet)
        rect(im, 4, 4, 7, 6, hexc("ffd86b"))
        rect(im, 5, 7, 6, 7, hexc("ffd86b"))
        rect(im, 5, 9, 6, 10, hexc("5fa84a"))
    elif s == 1:  # Sonne
        for (x, y) in [(5, 0), (5, 11), (0, 5), (11, 5), (2, 2), (9, 2), (2, 9), (9, 9)]:
            rect(im, x, y, min(x + 1, 11), min(y + 1, 11), hexc("ffb43a"))
        d = ImageDraw.Draw(im)
        d.ellipse([2, 2, 9, 9], fill=hexc("ffd54a"))
        rect(im, 4, 4, 5, 4, hexc("fff2a8"))
    elif s == 2:  # Blatt
        d = ImageDraw.Draw(im)
        d.polygon([(2, 9), (3, 4), (7, 1), (10, 2), (9, 6), (5, 9)], fill=hexc("e0742a"))
        d.line([(2, 10), (8, 4)], fill=hexc("8a3b14"))
        px(im, 6, 3, hexc("f5a24a"))
        px(im, 7, 3, hexc("f5a24a"))
    else:  # Schneeflocke
        c = hexc("cfe8ff")
        for i in range(12):
            if 1 <= i <= 10:
                px(im, i, 5, c); px(im, i, 6, c)
                px(im, 5, i, c); px(im, 6, i, c)
        for i in range(2, 10):
            px(im, i, i, c); px(im, i, 11 - i, c)
        rect(im, 5, 5, 6, 6, hexc("ffffff"))
    outline(im, hexc("2a3a5a") if s == 3 else OUTL)
    return im


def res_icon(kind):
    im = icon_canvas()
    d = ImageDraw.Draw(im)
    if kind == "wood":
        rect(im, 1, 4, 10, 9, hexc("a0683a"))
        rect(im, 1, 4, 10, 5, hexc("c48a52"))
        rect(im, 1, 9, 10, 9, hexc("6e4424"))
        d.ellipse([0, 4, 4, 9], fill=hexc("e6c28a"), outline=hexc("6e4424"))
        px(im, 2, 6, hexc("a0683a")); px(im, 2, 7, hexc("a0683a"))
    elif kind == "stone":
        d.polygon([(1, 8), (2, 4), (5, 2), (9, 3), (10, 7), (8, 9), (3, 9)], fill=hexc("8d97a6"))
        d.polygon([(2, 4), (5, 2), (8, 3), (4, 5)], fill=hexc("c3cbd8"))
        rect(im, 3, 8, 8, 9, hexc("667080"))
    elif kind == "fish":
        d.ellipse([1, 3, 9, 9], fill=hexc("6fb7e0"))
        d.polygon([(8, 6), (11, 3), (11, 9)], fill=hexc("3f86b8"))
        rect(im, 3, 4, 6, 4, hexc("b8e4fa"))
        px(im, 3, 5, OUTL)
    elif kind == "apple":
        d.ellipse([1, 3, 10, 11], fill=hexc("d8362c"))
        rect(im, 3, 4, 4, 5, hexc("f26a5c"))
        rect(im, 6, 0, 6, 3, hexc("5a3a1a"))
        d.polygon([(7, 2), (10, 0), (10, 3)], fill=hexc("5fae42"))
    elif kind == "mushroom":
        d.pieslice([0, 1, 11, 11], 180, 360, fill=hexc("d8362c"))
        rect(im, 1, 6, 10, 6, hexc("a02a22"))
        rect(im, 4, 7, 7, 10, hexc("f3e6c8"))
        for (x, y) in [(3, 4), (7, 3), (9, 5)]:
            px(im, x, y, hexc("fff6e0"))
    outline(im, OUTL)
    return im


def keycap():
    im = Image.new("RGBA", (14, 15), (0, 0, 0, 0))
    rect(im, 0, 0, 13, 14, OUTL)
    rect(im, 1, 1, 12, 11, hexc("e8d6a8"))
    rect(im, 1, 1, 12, 1, hexc("fff3cf"))
    rect(im, 1, 12, 12, 13, hexc("a8884e"))
    cut_corners(im, 1)
    return im


def portrait_frame():
    s = 40
    im = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    rect(im, 0, 0, s - 1, s - 1, OUTL)
    for i, (hi, lo) in enumerate([(W_HI, W_LO), (W_MID, W_DK)]):
        o = 1 + i
        for x in range(o, s - o):
            px(im, x, o, hi); px(im, x, s - 1 - o, lo)
        for y in range(o, s - o):
            px(im, o, y, hi); px(im, s - 1 - o, y, lo)
    rect(im, 3, 3, s - 4, s - 4, hexc("1b120b"))
    for y in range(4, s - 4):
        for x in range(4, s - 4):
            px(im, x, y, (0, 0, 0, 0))
    cut_corners(im, 3)
    for (x, y) in [(1, 1), (s - 3, 1), (1, s - 3), (s - 3, s - 3)]:
        rect(im, x, y, x + 1, y + 1, GOLD)
    return im


def bar_frame():
    im = Image.new("RGBA", (9, 9), (0, 0, 0, 0))
    rect(im, 0, 0, 8, 8, OUTL)
    rect(im, 1, 1, 7, 7, hexc("2a1c12"))
    rect(im, 1, 1, 7, 1, hexc("160e08"))
    cut_corners(im, 1)
    return im


def pin():
    im = Image.new("RGBA", (9, 11), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.ellipse([1, 0, 7, 6], fill=hexc("d8362c"))
    rect(im, 2, 1, 3, 2, hexc("ff8a7a"))
    rect(im, 4, 6, 4, 10, hexc("b0b8c4"))
    outline(im, OUTL)
    return im


def sheet_save(name, im):
    im.save(os.path.join(OUT, name))


if __name__ == "__main__":
    sheet_save("plate_dark.png", plate_dark())
    sheet_save("plate_paper.png", plate_paper())
    sheet_save("slot.png", slot())
    sheet_save("plank.png", plank())
    sheet_save("plank_hover.png", plank(hover=True))
    for name, (m, d, h) in {"red": (hexc("c9483a"), hexc("96302a"), hexc("ec6b5a")),
                            "spring": (hexc("6fb85a"), hexc("4a8a3c"), hexc("94d67e")),
                            "summer": (hexc("e6a83a"), hexc("b87a22"), hexc("ffd06a")),
                            "autumn": (hexc("d0662c"), hexc("9a4018"), hexc("f08a4a")),
                            "winter": (hexc("5f8ccc"), hexc("3f64a0"), hexc("8cb4ec")),
                            "teal": (hexc("4aa397"), hexc("2f7a70"), hexc("6cc4b6"))}.items():
        l, mi, r = ribbon_parts(m, d, h)
        sheet_save("ribbon_%s_l.png" % name, l)
        sheet_save("ribbon_%s_m.png" % name, mi)
        sheet_save("ribbon_%s_r.png" % name, r)
    for f in range(4):
        sheet_save("coin_%d.png" % f, coin(f))
    for s in range(4):
        sheet_save("season_%d.png" % s, season_icon(s))
    for k in ["wood", "stone", "apple", "mushroom", "fish"]:
        sheet_save("res_%s.png" % k, res_icon(k))
    sheet_save("keycap.png", keycap())
    sheet_save("portrait.png", portrait_frame())
    sheet_save("bar.png", bar_frame())
    sheet_save("pin.png", pin())
    print("ok")
