#!/usr/bin/env python3
"""Treffer-Effekte je Element aus dem Super Pixel Effects Gigapack (Free) -> assets/vfx/gp_<name>.png (waagrechte Streifen).
Aufruf: python3 tools/make_fx.py <Gigapack spritesheet-Ordner> <Projektordner>; gibt die DEFS-Zeilen für vfx.gd aus."""
import sys
from PIL import Image

src, proj = sys.argv[1], sys.argv[2]
FX = {
    "phys": "Impacts/symmetrical_impact_003/symmetrical_impact_003_small_yellow",
    "crit": "Impacts/directional_impact_004/directional_impact_004_small_yellow",
    "fire": "Explosions/symmetrical_explosion_002/symmetrical_explosion_002_small_orange",
    "ice": "Impacts/symmetrical_impact_002/symmetrical_impact_002_small_blue",
    "frost": "Magic Bursts/round_sparkle_burst_001/round_sparkle_burst_001_small_blue",
    "bolt": "Lightning/lightning_burst_002/lightning_burst_002_small_violet",
    "nature": "Magic Bursts/round_sparkle_burst_002/round_sparkle_burst_002_small_green",
    "blood": "Splatters/burst_splatter_001/burst_splatter_001_small_red",
    "holy": "Magic Bursts/round_light_burst_001/round_light_burst_001_small_yellow",
    "dark": "Explosions/stylized_explosion_002/stylized_explosion_002_small_violet",
    "kill": "Explosions/symmetrical_explosion_004/symmetrical_explosion_004_small_orange",
    "heart": "Magic Bursts/round_heart_burst_001/round_heart_burst_001_small_red",
    "coins": "Magic Bursts/directional_coin_burst_001/directional_coin_burst_001_small_yellow",
    "smoke": "Smoke Bursts/symmetrical_smoke_burst_001/symmetrical_smoke_burst_001_small_gray",
    "levelup": "Symbols/symbol_level_up_text_001/symbol_level_up_text_001_small_blue",
    "crown": "Symbols/symbol_crown_001/symbol_crown_001_small_yellow",
    "heal": "Fantasy Spells/spell_heal_001/spell_heal_001_small_red",
    "power": "Fantasy Spells/spell_attack_up_001/spell_attack_up_001_small_red",
    "guard": "Fantasy Spells/spell_defense_up_001/spell_defense_up_001_small_blue",
    "haste": "Fantasy Spells/spell_haste_001/spell_haste_001_small_green",
    "firework": "Magic Bursts/round_firework_burst_002/round_firework_burst_002_small_yellow",
    "sparkle": "Magic Bursts/round_sparkle_burst_003/round_sparkle_burst_003_small_red",
    # Spezialattacken der Hüter
    "strike": "Lightning/lightning_strike_001/lightning_strike_001_small_violet",
    "epic": "Explosions/epic_explosion_001/epic_explosion_001_small_orange",
    "death": "Fantasy Spells/spell_death_001/spell_death_001_small_red",
    "poison": "Fantasy Spells/spell_poison_001/spell_poison_001_small_green",
    "bubbles": "Magic Bursts/directional_bubble_burst_001/directional_bubble_burst_001_small_green",
    "frostaura": "Lightning/lightning_aura_002/lightning_aura_002_small_blue",
}
import glob, os
for name, rel in FX.items():
    cand = glob.glob(f"{src}/{rel.rsplit('_', 1)[0]}_*/spritesheet.png")
    path = f"{src}/{rel}/spritesheet.png"
    if not os.path.exists(path):
        path = sorted(cand)[0]
    im = Image.open(path).convert("RGBA")
    # Rasterblätter laut spritesheet.txt in einen waagrechten Streifen umpacken
    rects = []
    for line in open(path[:-4] + ".txt"):
        if "=" in line:
            x, y, w, hh = [int(v) for v in line.split("=")[1].split()]
            rects.append((x, y, w, hh))
    # quadratische Zellen (Kante = größere Seite), Bild mittig - breite Bilder wie "Level Up" werden nicht abgeschnitten
    h = max(max(r[2], r[3]) for r in rects)
    n = len(rects)
    strip = Image.new("RGBA", (h * n, h), (0, 0, 0, 0))
    for i, (x, y, w, hh) in enumerate(rects):
        strip.paste(im.crop((x, y, x + w, y + hh)), (i * h + (h - w) // 2, (h - hh) // 2))
    strip.save(f"{proj}/assets/vfx/gp_{name}.png")
    print(f'\t"gp_{name}": {{"file": "gp_{name}", "n": {n}, "count": {n}, "fps": 30.0, "loop": false, "cs": {h}}},')
