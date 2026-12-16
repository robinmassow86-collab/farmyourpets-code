"""Deko aus craftpix 'Free Undead Tileset' (halbe Größe). Aufruf: python3 tools/make_undead.py <packs2-dir>"""
import sys, os, collections
from PIL import Image
P = os.path.join(sys.argv[1], "Free-Undead-Tileset-Top-Down-Pixel-Art", "PNG", "Objects.png")
out = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "dungeon")
im = Image.open(P).convert("RGBA")
W, H = im.size; a = im.load(); seen = bytearray(W * H); comps = []
for y in range(H):
    for x in range(W):
        if a[x, y][3] > 0 and not seen[y * W + x]:
            q = collections.deque([(x, y)]); seen[y * W + x] = 1; x0 = x1 = x; y0 = y1 = y; n = 0
            while q:
                cx, cy = q.popleft(); n += 1
                x0 = min(x0, cx); x1 = max(x1, cx); y0 = min(y0, cy); y1 = max(y1, cy)
                for dx in (-1, 0, 1):
                    for dy in (-1, 0, 1):
                        nx, ny = cx + dx, cy + dy
                        if 0 <= nx < W and 0 <= ny < H and not seen[ny * W + nx] and a[nx, ny][3] > 0:
                            seen[ny * W + nx] = 1; q.append((nx, ny))
            if n > 25:
                comps.append((x0, y0, x1 + 1, y1 + 1))
comps.sort(key=lambda c: (c[1] // 32, c[0]))
pick = {"throne": 0, "ribs": 12, "ruin_a": 58, "ruin_b": 61, "statue": 81, "rock_big": 117, "bonepile": 144,
        "skelrem": 132, "bush_dead": 40, "bush_dead2": 126, "plant_a": 87, "plant_b": 129, "plant_s": 165,
        "dry_a": 78, "dry_b": 168, "dry_c": 200, "rock_a": 111, "rock_b": 112, "stump": 152, "hands_ice": 66,
        "hands": 22, "grave_a": 52, "grave_b": 184, "grave_c": 188, "grave_d": 192,
        "bone_0": 90, "bone_1": 91, "bone_2": 92, "bone_3": 93, "bone_4": 99, "bone_5": 102, "bone_6": 103, "bone_7": 104}
for k, i in pick.items():
    c = im.crop(comps[i])
    c = c.resize((max(1, c.width // 2), max(1, c.height // 2)), Image.LANCZOS)
    px = c.load()
    for y in range(c.height):
        for x in range(c.width):
            r, g, b, al = px[x, y]
            px[x, y] = (r, g, b, 0 if al < 90 else 255)
    c.save(os.path.join(out, "u_%s.png" % k))
print("fertig")
