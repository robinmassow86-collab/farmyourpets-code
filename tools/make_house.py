import sys
from PIL import Image
src, out = sys.argv[1], sys.argv[2]
s = Image.open(src).convert("RGBA")
X0, X1, Y0, Y1 = 1680, 1886, 982, 1242
house = s.crop((X0, Y0, X1, Y1)).copy()
w, h = house.size
px = house.load()
# rechter unterer Bereich (Kiefer verdeckt die Wand): Spiegelung der linken Seite
for y in range(1125 - Y0, h):
    for x in range(1858 - X0, w):
        sx = (w - 1) - x
        px[x, y] = px[sx, y]
# Goblin unter der Tuer: untere Zeilen aus der Zeile darueber fortsetzen
for y in range(1226 - Y0, h):
    for x in range(1776 - X0, 1834 - X0):
        px[x, y] = px[x, 1224 - Y0]
# gruene Pixel (Gras, Baeume) transparent
for y in range(h):
    for x in range(w):
        r, g, b, a = px[x, y]
        if g > r + 12 and g > b + 8:
            px[x, y] = (0, 0, 0, 0)
# Hintergrund oberhalb des Daches (ausser Schornstein) und unten abschneiden
for y in range(0, 34):
    for x in range(w):
        if not (31 <= x <= 66):
            px[x, y] = (0, 0, 0, 0)
house = house.crop((0, 0, w, 243))
w, h = house.size
px = house.load()
for x in range(w):
    if px[x, h - 1][3] > 0:
        px[x, h - 1] = (86, 48, 48, 255)
house.save(out)
print(house.size)
