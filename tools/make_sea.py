"""Unterwasserwelt aus 'Underwater Diving' (ansimuz, CC0). Aufruf: python3 tools/make_sea.py <packs4-dir>"""
import sys, os, collections
from PIL import Image
P = os.path.join(sys.argv[1], "underwater-diving-files", "underwater-diving-files", "PNG")
D = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets")
out_d = os.path.join(D, "dungeon"); out_s = os.path.join(D, "sea")
def L(p): return Image.open(os.path.join(P, p)).convert("RGBA")
def strip(img, fw, fh):
    n = img.width // fw
    return [img.crop((i * fw, 0, i * fw + fw, fh)) for i in range(n)]
def save(frames, fw, fh, path):
    s = Image.new("RGBA", (fw * len(frames), fh))
    for i, f in enumerate(frames):
        s.alpha_composite(f, (i * fw, 0))
    s.save(path)
def fit(frame, fw, fh):
    f = frame.copy(); f.thumbnail((fw, fh), Image.NEAREST)
    c = Image.new("RGBA", (fw, fh)); c.alpha_composite(f, ((fw - f.width) // 2, (fh - f.height) // 2)); return c
death = strip(L("FX/enemy-death.png"), 52, 53)
for k, f, fw, fh in [("fish", "enemies/fish.png", 32, 32), ("dart", "enemies/fish-dart.png", 39, 20),
                     ("bigfish", "enemies/fish-big.png", 54, 49)]:
    fr = strip(L(f), fw, fh)
    for an in ["idle", "walk", "attack", "hurt"]:
        save(fr, fw, fh, os.path.join(out_d, "%s_%s.png" % (k, an)))
    save([fit(d, fw, fh) for d in death], fw, fh, os.path.join(out_d, "%s_death.png" % k))
mine = L("enemies/mine.png"); cell = Image.new("RGBA", (82, 82)); cell.alpha_composite(mine, (18, 18))
red = cell.copy(); px = red.load()
for y in range(82):
    for x in range(82):
        r, g, b, a = px[x, y]
        if a: px[x, y] = (min(255, r + 120), g // 2, b // 2, a)
for an in ["idle", "walk", "hurt"]:
    save([cell], 82, 82, os.path.join(out_d, "mine_%s.png" % an))
save([cell, red, cell, red], 82, 82, os.path.join(out_d, "mine_attack.png"))
save(strip(L("FX/explosion.png"), 82, 82)[:8], 82, 82, os.path.join(out_d, "mine_death.png"))
for an, f in [("swim", "player-swiming"), ("idle", "player-idle"), ("rush", "player-rush"), ("hurt", "player-hurt")]:
    L("player/%s.png" % f).save(os.path.join(out_s, "diver_%s.png" % an))
L("FX/bubbles.png").save(os.path.join(out_s, "bubbles.png"))
L("environment/tiles.png").save(os.path.join(out_s, "rock.png"))
# Requisiten per Zusammenhangskomponenten
im = L("environment/props.png"); W, H = im.size; a = im.load(); seen = bytearray(W * H); comps = []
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
            if n > 60: comps.append((x0, y0, x1 + 1, y1 + 1))
want = {"coral_y": (455, 350), "coral_p": (540, 350), "kelp": (640, 345), "totem": (480, 150),
        "totem_moss": (650, 150), "arch": (870, 165), "rockchunk": (95, 140)}
for k, (px_, py_) in want.items():
    best = min(comps, key=lambda c: (abs((c[0] + c[2]) / 2 - px_) + abs((c[1] + c[3]) / 2 - py_)))
    c = im.crop(best)
    f = 4 if k in ("totem", "totem_moss", "arch", "rockchunk") else 2
    c = c.resize((c.width // f, c.height // f), Image.NEAREST)
    c.save(os.path.join(out_s, k + ".png")); print(k, best, c.size)
print("fertig")
