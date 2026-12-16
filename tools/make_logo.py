"""Titel-Logo "Farm Your Pets" (Fredoka SemiBold, OFL): Verlauf, dicke Kontur, Glanzkante, Schatten,
leicht hüpfende Buchstaben, Blätter und Pfotenabdruck. Ausgabe assets/ui/logo.png (hohe Auflösung)."""
import math, sys
from PIL import Image, ImageDraw, ImageFont, ImageFilter
proj = sys.argv[1] if len(sys.argv) > 1 else "."
FONT = f"{proj}/assets/fonts/Fredoka_600SemiBold.ttf"
W, H = 1600, 640
S = 1.0

def grad(size, top, bot):
    g = Image.new("RGBA", size)
    d = ImageDraw.Draw(g)
    for y in range(size[1]):
        t = y / max(1, size[1] - 1)
        c = tuple(int(top[i] + (bot[i] - top[i]) * t) for i in range(3)) + (255,)
        d.line([(0, y), (size[0], y)], fill=c)
    return g

def word(text, size, top, bot, outline, bounce, tilt):
    f = ImageFont.truetype(FONT, size)
    # Buchstaben einzeln mit leichtem Hüpfen und Neigen
    pad = 60
    widths = [f.getbbox(ch)[2] for ch in text]
    tw = sum(widths) + pad * 2
    th = int(size * 1.5) + pad * 2
    mask = Image.new("L", (tw, th), 0)
    x = pad
    for i, ch in enumerate(text):
        if ch == " ":
            x += widths[i]
            continue
        cm = Image.new("L", (widths[i] + 40, th), 0)
        ImageDraw.Draw(cm).text((20, pad), ch, font=f, fill=255)
        cm = cm.rotate(math.sin(i * 1.3) * tilt, resample=Image.BICUBIC, center=(cm.width / 2, th / 2))
        dy = int(math.sin(i * 0.9 + 0.5) * bounce)
        mask.paste(cm, (x - 20, dy), cm)
        x += widths[i] - int(size * 0.02)
    bb = mask.getbbox()
    mask = mask.crop((bb[0] - 40, bb[1] - 40, bb[2] + 40, bb[3] + 40))
    out = Image.new("RGBA", mask.size, (0, 0, 0, 0))
    # Schatten
    sh = mask.filter(ImageFilter.MaxFilter(outline * 2 + 1)).filter(ImageFilter.GaussianBlur(6))
    shadow = Image.new("RGBA", mask.size, (40, 18, 8, 0))
    shadow.putalpha(sh.point(lambda v: int(v * 0.6)))
    out.alpha_composite(shadow, (8, 14))
    # dicke Kontur
    ol = mask.filter(ImageFilter.MaxFilter(outline * 2 + 1))
    oc = Image.new("RGBA", mask.size, (74, 38, 20, 255))
    oc.putalpha(ol)
    out.alpha_composite(oc)
    # zweite, helle Innenkontur
    il = mask.filter(ImageFilter.MaxFilter(5))
    ic = Image.new("RGBA", mask.size, (255, 247, 224, 255))
    ic.putalpha(il)
    out.alpha_composite(ic)
    # Füllung mit Verlauf
    fill = grad(mask.size, top, bot)
    fill.putalpha(mask)
    out.alpha_composite(fill)
    # Glanz oben
    gl = Image.new("L", mask.size, 0)
    ImageDraw.Draw(gl).rectangle([0, 0, mask.width, int(mask.height * 0.47)], fill=90)
    gm = Image.composite(gl, Image.new("L", mask.size, 0), mask.filter(ImageFilter.MinFilter(9)))
    gc = Image.new("RGBA", mask.size, (255, 255, 255, 0))
    gc.putalpha(gm)
    out.alpha_composite(gc)
    return out

farm = word("Farm", 300, (255, 232, 120), (244, 140, 40), 16, 14, 4)
pets = word("Your Pets", 170, (190, 240, 110), (70, 160, 60), 12, 10, 3)
logo = Image.new("RGBA", (W, H), (0, 0, 0, 0))
fx = (W - farm.width) // 2
logo.alpha_composite(farm, (fx, 0))
px = (W - pets.width) // 2 + 30
logo.alpha_composite(pets, (px, farm.height - 120))

# Blätter am F
def leaf(img, cx, cy, ang, sc, col):
    lw, lh = int(90 * sc), int(46 * sc)
    l = Image.new("RGBA", (lw + 20, lh + 20), (0, 0, 0, 0))
    d = ImageDraw.Draw(l)
    d.ellipse([10, 10, lw + 10, lh + 10], fill=(74, 38, 20, 255))
    d.ellipse([16, 15, lw + 4, lh + 5], fill=col)
    d.line([(18, lh // 2 + 10), (lw, lh // 2 + 8)], fill=(40, 110, 40, 255), width=max(2, int(5 * sc)))
    l = l.rotate(ang, resample=Image.BICUBIC, expand=True)
    img.alpha_composite(l, (int(cx - l.width / 2), int(cy - l.height / 2)))

leaf(logo, fx + 70, 70, 35, 1.0, (120, 200, 80, 255))
leaf(logo, fx + 145, 48, -20, 0.8, (150, 220, 90, 255))

# Pfotenabdruck hinter "Pets"
paw = Image.new("RGBA", (150, 150), (0, 0, 0, 0))
d = ImageDraw.Draw(paw)
for (x, y, r) in [(75, 95, 36), (32, 52, 17), (60, 30, 17), (92, 30, 17), (120, 52, 17)]:
    d.ellipse([x - r - 7, y - r - 7, x + r + 7, y + r + 7], fill=(74, 38, 20, 255))
for (x, y, r) in [(75, 95, 36), (32, 52, 17), (60, 30, 17), (92, 30, 17), (120, 52, 17)]:
    d.ellipse([x - r, y - r, x + r, y + r], fill=(255, 170, 190, 255))
paw = paw.rotate(-18, resample=Image.BICUBIC, expand=True)
logo.alpha_composite(paw, (px + pets.width - 120, farm.height - 175))

bb = logo.getbbox()
logo = logo.crop((bb[0] - 10, bb[1] - 10, bb[2] + 10, bb[3] + 10))
logo.save(f"{proj}/assets/ui/logo.png")
print("Logo", logo.size)
