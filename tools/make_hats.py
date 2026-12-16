"""Garderobe: Hüte und Brillen als kleine Pixel-Sprites + Kopfpositionen je Animationsbild.
Ausgabe: assets/hats/hat_<id>.png, assets/hats/face_<id>.png und assets/hats/head.json
(anim -> [[Kopfmitte_x, Stirnzeile_y], ...] im 96x64-Bildraster der Heldensheets)."""
import json
import os
from PIL import Image

OUT = os.path.join(os.path.dirname(__file__), "..", "assets")
HATS_DIR = os.path.join(OUT, "hats")
os.makedirs(HATS_DIR, exist_ok=True)

K = (30, 24, 40)  # Umriss
PAL = {
    "#": K,
    "y": (240, 208, 110), "Y": (206, 166, 70), "r": (214, 60, 62), "R": (150, 36, 50),
    "b": (70, 120, 220), "B": (40, 70, 150), "w": (245, 245, 250), "g": (190, 196, 210), "G": (120, 128, 150),
    "p": (140, 90, 210), "P": (92, 56, 150), "o": (240, 160, 50), "n": (150, 98, 58), "N": (100, 62, 36),
    "k": (60, 58, 70), "l": (80, 180, 90), "L": (46, 120, 62), "m": (244, 140, 180), "c": (120, 220, 240),
    "d": (250, 218, 70), "s": (220, 224, 235),
}

HATS = {
    "stroh": ["....########....",
              "...#yyyyyyyy#...",
              "...#yYyyyyYy#...",
              "...#rrrrrrrr#...",
              ".###yyyyyyyy###.",
              "#yyyyyyyyyyyyyy#",
              ".##############."],
    "muetze": ["....########....",
               "..##bbbbbbbb##..",
               ".#bbbbbbbbbbbb#.",
               ".#wwwwwwwwwwww#.",
               ".#bbbbbbbbbbbb#.",
               ".#BBBBBBBBBBBB#."],
    "kappe": ["....########....",
              "...#rrrrrrrr#...",
              "..#rrrrrrrrrr#..",
              "..#rrrrrrrrrr#..",
              ".#RRRRRRRRRRRR#.",
              ".##############."],
    "zauberer": ["......##......",
                 ".....#pp#.....",
                 ".....#pp#.....",
                 "....#ppdp#....",
                 "....#pppp#....",
                 "...#ppdppp#...",
                 "...#pppppp#...",
                 "..#pppppppp#..",
                 ".#dddddddddd#.",
                 "##PPPPPPPPPP##",
                 "#PPPPPPPPPPPP#"],
    "krone": ["..#..#..#..#..",
              "..#d##d##d#...",
              ".#dddddddddd#.",
              ".#ddrddcddrd#.",
              ".#dddddddddd#.",
              ".############."],
    "cowboy": ["....######....",
               "...#nnnnnn#...",
               "...#nnnnnn#...",
               "...#NNNNNN#...",
               "###nnnnnnnn###",
               "#nnnnnnnnnnnn#",
               ".############."],
    "koch": [".....####.....",
             "...##wwww##...",
             "..#wwwwwwww#..",
             "..#wwwwwwww#..",
             "...#wwwwww#...",
             "...#wwwwww#...",
             "...#gggggg#...",
             "...########..."],
    "pirat": ["......##......",
              "....##kk##....",
              "..##kkkkkk##..",
              ".#kkkkwkkkkk#.",
              "#kkkkwkwkkkkk#",
              "#kkkkkwkkkkkk#",
              ".############."],
    "blumen": [".#m#.#w#.#d#.",
               "#mdm#wdw#mdm#",
               ".#l#lllll#l#.",
               "#lllLLLLLlll#",
               ".############"],
    "hase": ["..#w#....#w#..",
             "..#wm#..#mw#..",
             "..#wm#..#mw#..",
             "..#wm#..#mw#..",
             "..#ww#..#ww#..",
             "...#w####w#...",
             "....########.."],
    "band": ["..............",
             ".############.",
             "#rrrrrrrrrrrr#",
             "#RRRRRRRRRRRR#",
             ".############."],
    "zylinder": ["..##########..",
                 "..#kkkkkkkk#..",
                 "..#kkkkkkkk#..",
                 "..#kkkkkkkk#..",
                 "..#rrrrrrrr#..",
                 "..#kkkkkkkk#..",
                 "###kkkkkkkk###",
                 "#kkkkkkkkkkkk#",
                 ".############."],
    "helm": ["....######....",
             "..##gggggg##..",
             ".#ggggssgggg#.",
             ".#gggsgggggg#.",
             "#gggggggggggG#",
             "#GGGGGGGGGGGG#",
             "#G#........#G#"],
    "tiara": ["......d.......",
              ".....#dd#.....",
              "..d.#dcd#.d...",
              ".#d##dddd##d#.",
              "..############"],
}
HAT_ORDER = ["stroh", "muetze", "kappe", "zauberer", "krone", "cowboy", "koch", "pirat", "blumen", "hase", "band", "zylinder", "helm", "tiara"]

FACES = {
    "rund": ["####.####",
             "#cc###cc#",
             "####.####"],
    "sonne": ["#########",
              "#kkk#kkk#",
              ".###.###."],
    "herz": ["#########",
             "#mm###mm#",
             ".#m...m#."],
    "monokel": [".........",
                "..###....",
                "..#c#.dd."],
}
FACE_ORDER = ["rund", "sonne", "herz", "monokel"]


def make(rows, name, prefix):
    w = max(len(r) for r in rows)
    im = Image.new("RGBA", (w, len(rows)), (0, 0, 0, 0))
    for y, r in enumerate(rows):
        for x, ch in enumerate(r):
            if ch != ".":
                im.putpixel((x, y), PAL[ch] + (255,))
    im.save(os.path.join(HATS_DIR, "%s_%s.png" % (prefix, name)))


for n, rows in HATS.items():
    make(rows, n, "hat")
for n, rows in FACES.items():
    make(rows, n, "face")

# Kopfpositionen aus den Heldensheets (Bowlhair-Komposit)
SK = lambda p: p[3] > 0 and 226 <= p[0] <= 236 and 168 <= p[1] <= 178 and 120 <= p[2] <= 130
ANIMS = ["idle", "walk", "run", "water", "doing", "dig", "axe", "attack", "jump", "mining", "waiting", "hurt", "casting", "roll", "hammer", "caught", "faint", "carry", "reel", "swim"]
data = {}
for a in ANIMS:
    fn = "attackbody" if a == "attack" else a
    sheet = Image.open(os.path.join(OUT, "sunnyside", "player_bowlhair_%s.png" % fn)).convert("RGBA")
    n = sheet.width // 96
    lst = []
    prev = [48, 30]
    for f in range(n):
        fr = sheet.crop((f * 96, 0, f * 96 + 96, 64))
        bb = fr.getbbox()
        if not bb:
            lst.append(prev)
            continue
        cx0 = (bb[0] + bb[2]) // 2
        top = None
        for y in range(bb[1], bb[3]):
            xs = [x for x in range(max(0, cx0 - 8), min(96, cx0 + 9)) if SK(fr.getpixel((x, y)))]
            if len(xs) >= 3:
                top = y
                cxs = xs
                break
        if top is None:
            lst.append(prev)
            continue
        cx = round(sum(cxs) / len(cxs))
        prev = [cx, top]
        lst.append(prev)
    data[a] = lst
with open(os.path.join(HATS_DIR, "head.json"), "w") as fh:
    json.dump({"anims": data, "hats": HAT_ORDER, "faces": FACE_ORDER}, fh)
print("fertig", {a: len(v) for a, v in data.items()})

# Als GDScript-Konstante (JSON wird im Export nicht sicher mitgepackt)
gd = ["extends RefCounted", "## Automatisch erzeugt von tools/make_hats.py", "const HATS := %s" % json.dumps(HAT_ORDER), "const FACES := %s" % json.dumps(FACE_ORDER),
      "const NAMES_HAT := %s" % json.dumps(["Strohhut", "Strickmütze", "Schirmmütze", "Zauberhut", "Krone", "Cowboyhut", "Kochmütze", "Piratenhut", "Blumenkranz", "Hasenohren", "Stirnband", "Zylinder", "Helm", "Diadem"], ensure_ascii=False),
      "const NAMES_FACE := %s" % json.dumps(["Runde Brille", "Sonnenbrille", "Herzbrille", "Monokel"], ensure_ascii=False),
      "const HEAD := %s" % json.dumps(data)]
open(os.path.join(os.path.dirname(__file__), "..", "scripts", "hat_data.gd"), "w").write("\n".join(gd) + "\n")
