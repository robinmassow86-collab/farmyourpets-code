# Samentüten-Vorlage (32x32): Papiertüte mit gefaltetem Rand und hellem Etikettfeld.
# Die Feldfrucht wird im Spiel (hud.seed_icon) auf das Etikett gesetzt, das Farbband unten eingefärbt.
import os
from PIL import Image, ImageDraw

out = os.path.join(os.path.dirname(__file__), "..", "assets", "ui", "seed_packet.png")
im = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
d = ImageDraw.Draw(im)
OUT = (60, 38, 28, 255)
# Körper
d.rectangle((5, 5, 26, 30), fill=OUT)
d.rectangle((6, 6, 25, 29), fill=(226, 196, 150, 255))
# gefalteter, gezackter oberer Rand
for x in range(6, 26):
    y = 3 if (x % 4) < 2 else 4
    d.line((x, y, x, 7), fill=(206, 172, 124, 255))
    im.putpixel((x, y - 1), OUT)
d.line((6, 8, 25, 8), fill=(176, 140, 96, 255))
# Seitenschatten
d.rectangle((23, 9, 25, 29), fill=(200, 166, 120, 255))
d.rectangle((6, 9, 7, 29), fill=(238, 214, 172, 255))
# Etikett (weiß)
d.rectangle((8, 10, 23, 24), fill=(252, 248, 236, 255))
d.rectangle((8, 10, 23, 10), fill=(255, 255, 255, 255))
# Farbband (wird eingefärbt: reines Magenta als Platzhalter)
d.rectangle((6, 26, 25, 28), fill=(255, 0, 255, 255))
im.save(out)
print("ok")
