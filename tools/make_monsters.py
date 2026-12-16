#!/usr/bin/env python3
"""Baut aus den Katalog-Packs die Gegner-Streifen assets/dungeon/<art>_<anim>.png und gibt KINDS-Werte aus."""
import os, sys
from PIL import Image
P = "/home/claude/packs/"
OUT = "/home/claude/farmyourpets/assets/dungeon/"
MCF = P + "Monsters_Creatures_Fantasy/Monsters_Creatures_Fantasy/"
MCF2 = P + "Monsters_Creatures_Fantasy_2/Monsters Creatures Fantasy 2/"
WIZ = P + "EVil_Wizard_2/EVil Wizard 2/Sprites/"
DEM = P + "Flying_Demon_2D_Pixel_Art/Flying Demon 2D Pixel Art/Sprites/with_outline/"
MUSH = P + "Forest_Monsters_FREE/Forest_Monsters_FREE/Mushroom/Mushroom without VFX/"
# art: (fw, fh, {anim: Datei}, Zielhöhe in Spielpixeln, schwebt, Blick nach links?)
DEFS = {
    "eye":     (150, 150, {"idle": MCF + "Flying eye/Flight.png", "walk": MCF + "Flying eye/Flight.png", "attack": MCF + "Flying eye/Attack.png",
                           "hurt": MCF + "Flying eye/Take Hit.png", "death": MCF + "Flying eye/Death.png"}, 26),
    "goblin2": (150, 150, {"idle": MCF + "Goblin/Idle.png", "walk": MCF + "Goblin/Run.png", "attack": MCF + "Goblin/Attack.png",
                           "hurt": MCF + "Goblin/Take Hit.png", "death": MCF + "Goblin/Death.png"}, 30),
    "skshield": (150, 150, {"idle": MCF + "Skeleton/Idle.png", "walk": MCF + "Skeleton/Walk.png", "attack": MCF + "Skeleton/Attack.png",
                           "hurt": MCF + "Skeleton/Take Hit.png", "death": MCF + "Skeleton/Death.png"}, 32),
    "maw":     (146, 146, {"idle": MCF2 + "Mimic/idle_transformed.png", "walk": MCF2 + "Mimic/walk.png", "attack": MCF2 + "Mimic/attack_1.png",
                           "hurt": MCF2 + "Mimic/hurt.png", "death": MCF2 + "Mimic/death.png"}, 30),
    "wizard":  (250, 250, {"idle": WIZ + "Idle.png", "walk": WIZ + "Run.png", "attack": WIZ + "Attack1.png",
                           "hurt": WIZ + "Take hit.png", "death": WIZ + "Death.png"}, 34),
    "imp":     (81, 71, {"idle": DEM + "FLYING.png", "walk": DEM + "FLYING.png", "attack": DEM + "ATTACK.png",
                         "hurt": DEM + "HURT.png", "death": DEM + "DEATH.png"}, 26),
}
for kind, (fw, fh, anims, target) in DEFS.items():
    bb = None
    for an, f in anims.items():
        im = Image.open(f).convert("RGBA")
        if im.height != fh:
            print("WARN", kind, an, im.size)
        n = im.width // fw
        im = im.crop((0, 0, n * fw, im.height))
        im.save(OUT + "%s_%s.png" % (kind, an))
        if an == "idle":
            for i in range(n):
                b = im.crop((i * fw, 0, (i + 1) * fw, fh)).getbbox()
                if b:
                    bb = b if bb is None else (min(bb[0], b[0]), min(bb[1], b[1]), max(bb[2], b[2]), max(bb[3], b[3]))
    ch = bb[3] - bb[1]
    ds = round(target / ch, 3)
    print("%s: fw %d fh %d ax %.1f ay %.1f ds %s  (Inhalt %dx%d)" % (kind, fw, fh, fw / 2, bb[3] - 1, ds, bb[2] - bb[0], ch))

# Kaktusling (Free Enemies, Cactuar 1A): 8-Richtungs-Blatt, wir nehmen die Reihe "nach unten" als einzelne Ansicht
cs = Image.open(P + "Free_Enemies/Free Enemies/Anim/Cactuar 1A[anim].png").convert("RGBA")
row = cs.crop((0, 320, 640, 480))
frames = []
for i in range(4):
    fr = row.crop((i * 160, 0, i * 160 + 160, 160))
    b = fr.getbbox()
    fr = fr.crop(b)
    h = 54
    w = max(1, round(fr.width * h / fr.height))
    fr = fr.resize((w, h), Image.NEAREST)
    cv = Image.new("RGBA", (64, 64), (0, 0, 0, 0))
    cv.paste(fr, ((64 - w) // 2, 62 - h), fr)
    frames.append(cv)
def strip(fs, name):
    out = Image.new("RGBA", (64 * len(fs), 64), (0, 0, 0, 0))
    for i, f in enumerate(fs):
        out.paste(f, (i * 64, 0), f)
    out.save(OUT + "cactus_%s.png" % name)
strip(frames[:1], "idle")
strip(frames, "walk")
strip(frames, "attack")
strip(frames[:1], "hurt")
strip(frames[:1], "death")
print("cactus: fw 64 fh 64 ax 32 ay 61 ds 0.5")
