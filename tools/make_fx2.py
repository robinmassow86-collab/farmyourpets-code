#!/usr/bin/env python3
"""Effekte aus dem Katalog -> assets/vfx/fx_<name>.png (waagrechter Streifen, quadratische Zellen).
Quellen: Super Pixel Effects Gigapack (Free), Foozle Pixel Magic Effects, Holy VFX 01, Pixel Art VFX Impacts (Frostwindz).
Aufruf: python3 tools/make_fx2.py <packs-Ordner> <Ausgabe-Ordner> [hue]  -> gibt DEFS-Zeilen für vfx.gd aus."""
import sys, os, glob, colorsys
from PIL import Image

packs, out = sys.argv[1], sys.argv[2]
GP = glob.glob(f"{packs}/Super_Pixel_Effects_Gigapack*/*/spritesheet")[0]
FZ = f"{packs}/Foozle_2DE0001_Pixel_Magic_Effects/Foozle_2DE0001_Pixel_Magic_Effects"
IMP = f"{packs}/Pixel_Art_VFX_Impacts_-_FREE_Version"
HOLY = f"{packs}/Holy_VFX_01/Holy VFX 01/Separated Frames"

# name: (Quelle, Pfad, Farbton-Drehung in Grad oder None, Sättigung-Faktor)
FX = {
    # Gigapack (kleine Varianten)
    "till": ("gp", "Smoke Bursts/directional_smoke_burst_001", ("tint", (0.62, 0.45, 0.3))),
    "build": ("gp", "Smoke Bursts/looping_smoke_burst_002", None),
    "dust": ("gp", "Smoke Bursts/looping_smoke_burst_001", ("tint", (0.8, 0.7, 0.55))),
    "skull": ("gp", "Smoke Bursts/stylized_skull_smoke_burst_001", None),
    "water": ("gp", "Splatters/burst_splatter_001", ("hue", 215)),
    "splash": ("gp", "Splatters/directional_splatter_003", ("hue", 200)),
    "honey": ("gp", "Splatters/burst_splatter_003", ("hue", 45)),
    "juice": ("gp", "Splatters/directional_splatter_006", ("hue", 330)),
    "milk": ("gp", "Splatters/directional_splatter_001", ("tint", (0.95, 0.95, 1.0))),
    "sprout": ("gp", "Magic Bursts/round_sparkle_burst_002", ("hue", 95)),
    "harvest": ("gp", "Magic Bursts/round_sparkle_burst_003", ("hue", 40)),
    "glitter": ("gp", "Fantasy Spells/status_sparkling_001", None),
    "giant": ("gp", "Magic Bursts/round_firework_burst_001", None),
    "music": ("gp", "Magic Bursts/directional_music_burst_001", None),
    "music2": ("gp", "Magic Bursts/directional_music_burst_002", None),
    "absorb": ("gp", "Fantasy Spells/spell_absorb_001", None),
    "confuse": ("gp", "Fantasy Spells/status_confused_001", None),
    "death2": ("gp", "Fantasy Spells/spell_death_002", None),
    "spoison": ("gp", "Fantasy Spells/status_poison_001", None),
    "medal": ("gp", "Symbols/symbol_place_1st_001", None),
    "thumbs": ("gp", "Symbols/symbol_thumbs_up_001", None),
    "magicup": ("gp", "Symbols/symbol_magic_up_001", None),
    "attackup": ("gp", "Symbols/symbol_attack_up_001", None),
    "defup": ("gp", "Symbols/symbol_defense_up_001", None),
    "check": ("gp", "Symbols/symbol_success_001", None),
    "fail": ("gp", "Symbols/symbol_failure_001", None),
    "alert": ("gp", "Symbols/symbol_alert_001", None),
    "bulb": ("gp", "Symbols/symbol_lightbulb_001", None),
    "question": ("gp", "Symbols/symbol_question_001", None),
    "rankS": ("gp", "Symbols/symbol_rank_S_001", None),
    "warp": ("gp", "Sci-fi/scifi_warp_001", ("hue", 200)),
    "warp2": ("gp", "Sci-fi/scifi_warp_002", ("hue", 270)),
    "warp3": ("gp", "Sci-fi/scifi_warp_003", None),
    "charge": ("gp", "Sci-fi/scifi_charge_up_001", None),
    "machine": ("gp", "Sci-fi/scifi_spark_burst_001", None),
    "muzzle": ("gp", "Sci-fi/scifi_muzzle_flash_001", None),
    "toon": ("gp", "Impacts/toon_impact_002", ("hue", 40)),
    "imp1": ("gp", "Impacts/directional_impact_001", None),
    "imp2": ("gp", "Impacts/directional_impact_002", None),
    "imp3": ("gp", "Impacts/directional_impact_003", None),
    "simp1": ("gp", "Impacts/symmetrical_impact_001", None),
    "simp4": ("gp", "Impacts/symmetrical_impact_004", None),
    "simp6": ("gp", "Impacts/symmetrical_impact_006", None),
    "boom1": ("gp", "Explosions/symmetrical_explosion_001", None),
    "sboom1": ("gp", "Explosions/stylized_explosion_001", None),
    "sboom3": ("gp", "Explosions/stylized_explosion_003", None),
    "epic2": ("gp", "Explosions/epic_explosion_002", None),
    "zap1": ("gp", "Lightning/lightning_burst_001", None),
    "zap3": ("gp", "Lightning/lightning_burst_003", None),
    "flame": ("gp", "Fire/fire_looping_003A", None),
    "flame2": ("gp", "Fire/fire_looping_004A", None),
    # Foozle Pixel Magic Effects
    "geyser": ("dir", f"{FZ}/Water_Geyser", None),
    "wave": ("dir", f"{FZ}/Water", None),
    "wind": ("dir", f"{FZ}/Wind", None),
    "tornado": ("dir", f"{FZ}/Tornado", None),
    "fportal": ("dir", f"{FZ}/Portal", None),
    "rocks": ("dir", f"{FZ}/Rocks", None),
    "spike": ("dir", f"{FZ}/Earth_Spike", None),
    "fboom": ("dir", f"{FZ}/Explosion", None),
    # Holy VFX 01
    "holyrise": ("glob", f"{HOLY}/Holy VFX 01 Initial*.png", None),
    "holyimpact": ("glob", f"{HOLY}/Holy VFX 01 Impact*.png", None),
    # Pixel Art VFX Impacts (Frostwindz)
    "fw1": ("dir", f"{IMP}/VFX1/COLOR/Frames", None),
    "fw2": ("dir", f"{IMP}/VFX2/COLOR/Frames", None),
    "fw3": ("dir", f"{IMP}/VFX3/COLOR/Frames", None),
    "fw4": ("dir", f"{IMP}/VFX4/COLOR/Frames", None),
    "fw5": ("dir", f"{IMP}/VFX5/COLOR/Frames", None),
    "fw6": ("dir", f"{IMP}/VFX6/COLOR/Frames", None),
    "fw7": ("dir", f"{IMP}/VFX7/COLOR/Frames", None),
    # Klassen-Fertigkeiten (v1.7.13): Frost Knight / Vampire (Frostwindz), Holy VFX 02, Acid VFX, Dark VFX 1
    "frostnova": ("dir", f"{packs}/Pixel_Art_VFX_-_Frost_Knight_-_FREE_Version/VFX2/frames", None),
    "healring": ("dir", f"{packs}/Holy_VFX_02/Holy VFX 02/Separated Frames", None),
    "acid": ("dir", f"{packs}/Acid_VFX_01_-_02/Acid VFX 01 - 02/Acid VFX 1/Separated Frames", None),
    "darkrain": ("dir", f"{packs}/Dark_VFX_1/Dark VFX 1/Separeted frames", None),
    "bulwark": ("dir", f"{packs}/Pixel_Art_VFX_-_Frost_Knight_-_FREE_Version/VFX1/frames", ("tint", (1.0, 0.8, 0.4))),
    "blessing": ("dir", f"{packs}/Pixel_Art_VFX_-_Vampire_-_FREE_Version/VFX3/Frames", ("tint", (1.0, 0.95, 0.6))),
    "lightburst": ("dir", f"{packs}/Pixel_Art_VFX_-_Vampire_-_FREE_Version/VFX1/Frames", ("tint", (1.0, 0.85, 0.45))),
}


def recolor(im, mode):
    if mode is None:
        return im
    px = im.load()
    for y in range(im.height):
        for x in range(im.width):
            r, g, b, a = px[x, y]
            if a == 0:
                continue
            h, l, s = colorsys.rgb_to_hls(r / 255, g / 255, b / 255)
            if mode[0] == "hue":
                h = mode[1] / 360.0
                s = max(s, 0.55)
                rr, gg, bb = colorsys.hls_to_rgb(h, l, s)
            else:
                t = mode[1]
                rr, gg, bb = t[0] * (0.35 + l), t[1] * (0.35 + l), t[2] * (0.35 + l)
            px[x, y] = (min(255, int(rr * 255)), min(255, int(gg * 255)), min(255, int(bb * 255)), a)
    return im


def frames_of(kind, path):
    if kind == "gp":
        d = glob.glob(f"{GP}/{path}/*_small_*")[0]
        im = Image.open(f"{d}/spritesheet.png").convert("RGBA")
        fr = []
        for line in open(f"{d}/spritesheet.txt"):
            if "=" in line:
                x, y, w, h = [int(v) for v in line.split("=")[1].split()]
                fr.append(im.crop((x, y, x + w, y + h)))
        return fr
    if kind == "dir":
        fs = sorted(f for f in os.listdir(path) if f.lower().endswith(".png"))
        fs.sort(key=lambda f: int("".join(c for c in f if c.isdigit()) or 0))
        return [Image.open(os.path.join(path, f)).convert("RGBA") for f in fs]
    fs = glob.glob(path)
    fs.sort(key=lambda f: int("".join(c for c in os.path.basename(f) if c.isdigit()) or 0))
    return [Image.open(f).convert("RGBA") for f in fs]


only = sys.argv[3:] if len(sys.argv) > 3 else list(FX.keys())
for name in only:
    kind, path, col = FX[name]
    fr = [recolor(f, col) for f in frames_of(kind, path)]
    # leere Ränder weg (gemeinsamer Rahmen über alle Bilder), dann quadratisch
    box = None
    for f in fr:
        b = f.getbbox()
        if b:
            box = b if box is None else (min(box[0], b[0]), min(box[1], b[1]), max(box[2], b[2]), max(box[3], b[3]))
    if box:
        fr = [f.crop(box) for f in fr]
    cs = max(max(f.width, f.height) for f in fr)
    n = len(fr)
    strip = Image.new("RGBA", (cs * n, cs), (0, 0, 0, 0))
    for i, f in enumerate(fr):
        strip.paste(f, (i * cs + (cs - f.width) // 2, (cs - f.height) // 2))
    strip.save(f"{out}/fx_{name}.png")
    print(f'\t"fx_{name}": {{"file": "fx_{name}", "n": {n}, "count": {n}, "fps": 24.0, "loop": false, "mix": true, "cs": {cs}}},')
