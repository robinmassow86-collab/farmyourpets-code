"""Pixel-Art für Bienenstock, Honigglas und Sprinkler (selbst gezeichnet)."""
from PIL import Image
import sys
out = sys.argv[1] if len(sys.argv) > 1 else "."

def P(img, x, y, c):
    if 0 <= x < img.width and 0 <= y < img.height:
        img.putpixel((x, y), c)

OL = (52, 34, 32, 255)
# Bienenstock 18x24: Dach, 3 Zargen, Flugloch, Standfüße
h = Image.new("RGBA", (18, 24), (0, 0, 0, 0))
roof = (160, 82, 54, 255); roof_l = (196, 112, 70, 255)
for y in range(0, 5):
    for x in range(1 + (4 - y) // 2, 17 - (4 - y) // 2):
        P(h, x, y, roof_l if y < 2 else roof)
for x in range(0, 18):
    P(h, x, 5, OL)
wood = [(236, 186, 88, 255), (222, 164, 66, 255), (240, 200, 110, 255)]
for b in range(3):
    y0 = 6 + b * 5
    for y in range(y0, y0 + 5):
        for x in range(1, 17):
            c = wood[b % 3]
            if y == y0:
                c = (250, 222, 150, 255)
            if y == y0 + 4:
                c = (176, 116, 44, 255)
            P(h, x, y, c)
    for y in range(y0, y0 + 5):
        P(h, 0, y, OL); P(h, 17, y, OL)
# Flugloch
for x in range(6, 12):
    P(h, x, 19, (60, 36, 24, 255))
for x in range(5, 13):
    P(h, x, 20, (120, 70, 36, 255))
for x in range(1, 17):
    P(h, x, 21, OL)
for x in (2, 3, 14, 15):
    P(h, x, 22, (110, 70, 40, 255)); P(h, x, 23, (80, 50, 30, 255))
# Kontur Dach
for y in range(0, 5):
    P(h, (4 - y) // 2, y, OL); P(h, 17 - (4 - y) // 2, y, OL)
for x in range(2, 16):
    P(h, x, 0, OL) if False else None
h.save(f"{out}/assets/factory/beehive.png")

# Honigglas 14x14
j = Image.new("RGBA", (14, 14), (0, 0, 0, 0))
for x in range(4, 10):
    P(j, x, 1, (200, 60, 50, 255)); P(j, x, 2, (230, 90, 70, 255))
for x in range(3, 11):
    P(j, x, 3, (240, 230, 220, 255))
for y in range(4, 13):
    for x in range(2, 12):
        c = (246, 176, 40, 255) if y > 5 else (250, 214, 110, 255)
        if x == 3 and 6 < y < 11:
            c = (255, 236, 170, 255)
        if x in (2, 11) or y == 12:
            c = (190, 110, 20, 255)
        P(j, x, y, c)
for x in range(4, 10):
    P(j, x, 8, (255, 250, 235, 255)); P(j, x, 9, (255, 250, 235, 255))
for x in range(5, 9):
    P(j, x, 8, (180, 110, 30, 255))
j.save(f"{out}/assets/items/honig.png")

# Sprinkler 12x14: Metallkopf auf Rohr, Steinsockel
s = Image.new("RGBA", (12, 14), (0, 0, 0, 0))
for x in range(1, 11):
    for y in range(10, 14):
        P(s, x, y, (130, 130, 140, 255) if y < 13 else (90, 90, 100, 255))
for y in range(4, 10):
    P(s, 5, y, (150, 160, 170, 255)); P(s, 6, y, (110, 120, 130, 255))
for x in range(2, 10):
    P(s, x, 3, (90, 160, 210, 255)); P(s, x, 2, (140, 200, 240, 255))
for x in range(4, 8):
    P(s, x, 1, (200, 230, 250, 255))
P(s, 2, 1, (180, 220, 250, 255)); P(s, 9, 1, (180, 220, 250, 255))
s.save(f"{out}/assets/factory/sprinkler.png")
print("ok")
