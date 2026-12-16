# Symbol der Portal-Schriftrolle (32x32): gerollte Pergamentrolle mit blauer Rune und Siegelband.
import os
from PIL import Image, ImageDraw
out = os.path.join(os.path.dirname(__file__), "..", "assets", "items", "portalrolle.png")
im = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
d = ImageDraw.Draw(im)
OUT = (52, 34, 26, 255)
d.rectangle((6, 8, 25, 23), fill=OUT)
d.rectangle((7, 9, 24, 22), fill=(238, 220, 178, 255))
d.rectangle((7, 9, 24, 10), fill=(250, 238, 205, 255))
d.rectangle((7, 21, 24, 22), fill=(214, 190, 142, 255))
for x0 in (3, 24):
    d.ellipse((x0, 6, x0 + 5, 25), fill=OUT)
    d.ellipse((x0 + 1, 7, x0 + 4, 24), fill=(222, 198, 150, 255))
    d.line((x0 + 2, 9, x0 + 2, 22), fill=(190, 160, 112, 255))
# Rune
d.line((15, 11, 15, 20), fill=(70, 140, 235, 255))
d.line((12, 13, 18, 18), fill=(70, 140, 235, 255))
d.line((18, 13, 12, 18), fill=(70, 140, 235, 255))
d.point((15, 11), fill=(190, 225, 255, 255))
# Siegelband
d.rectangle((14, 22, 17, 27), fill=(180, 40, 40, 255))
d.point((15, 27), fill=(120, 20, 20, 255))
im.save(out)
print("ok")
