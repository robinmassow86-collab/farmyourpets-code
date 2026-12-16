#!/usr/bin/env python3
"""Nahtlose Pixel-Bodentexturen für die Wildnis-/Gruft-Gebiete aus den PBR-Texturpacks (Diffuse herunterskaliert, Farben reduziert).
Aufruf: python3 tools/make_ground.py <packs-Ordner> <Projektordner>"""
import sys
from PIL import Image, ImageEnhance

packs, proj = sys.argv[1], sys.argv[2]
# Gebiet: (Pfad, Helligkeit, Sättigung, Kontrast)
SRC = {
    "desert": ("Sand/Sand/3", 0.92, 0.95, 0.9),
    "shore": ("Sand/Sand/2", 1.0, 0.85, 0.85),
    "graveyard": ("Ground/Ground/14", 0.42, 0.55, 0.9),
    "deep": ("Beach/Beach/2", 0.55, 0.9, 0.9),
    "ice": ("Ice/Ice/4", 0.92, 0.85, 0.85),
    "lava": ("Cave_Floor/Cave Floor/12", 0.7, 0.95, 1.0),
}
# Ränder (Blätterdach-Ersatz außerhalb des Waldes)
SRC.update({
    "desert_w": ("Desert/Desert/3", 0.62, 0.9, 1.0),
    "shore_w": ("Beach/Beach/5", 0.85, 0.9, 0.95),
    "graveyard_w": ("Mud/Mud/3", 0.3, 0.45, 0.9),
    "deep_w": ("Cave_Floor/Cave Floor/11", 0.55, 0.9, 0.9),
    "ice_w": ("Snow_Ground/Snow Ground/4", 0.8, 0.85, 0.95),
    "lava_w": ("Lava/Lava/1", 0.85, 1.0, 1.0),
    "wood_w": ("Bush_Hedge/Bush_Hedge/2", 0.95, 1.05, 1.0),
    "wood_w3": ("Snowy_Hedge_Bush/Snowy Hedge_Bush/3", 0.92, 0.85, 0.95),
})
S = 96
for name, (path, br, sat, con) in SRC.items():
    num = path.split("/")[-1]
    im = Image.open(f"{packs}/{path}/{num}_diffuseOriginal.bmp").convert("RGB").resize((S, S), Image.LANCZOS)
    im = ImageEnhance.Brightness(im).enhance(br)
    im = ImageEnhance.Color(im).enhance(sat)
    im = ImageEnhance.Contrast(im).enhance(con)
    im = im.quantize(20, dither=Image.Dither.NONE).convert("RGBA")
    im.save(f"{proj}/assets/dungeon/ground_{name}.png")
print("Böden:", ", ".join(SRC))
