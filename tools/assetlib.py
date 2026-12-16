#!/usr/bin/env python3
"""Asset-Bibliothek: katalogisiert alle entpackten Packs (Standard /home/claude/packs).
  python3 tools/assetlib.py build            # Index neu aufbauen (/home/claude/assetlib.db)
  python3 tools/assetlib.py find <wörter..>  # Dateien suchen (alle Wörter im Pfad), z.B. find bridge wood
  python3 tools/assetlib.py cats             # Packs nach Kategorie sortiert
  python3 tools/assetlib.py packs            # Übersicht aller Packs (Anzahl Bilder/Audio/3D)
  python3 tools/assetlib.py show <pack>      # Ordnerstruktur eines Packs
Optionen: -n N (Treffer), -w 64 (nur Bilder <=64 px breit), -k img|audio|3d|other, -c <Kategorie-Teil>
"""
import os, sys, sqlite3, re
from PIL import Image
ROOT = os.environ.get("PACKS", "/home/claude/packs")
DB = os.environ.get("ASSETDB", "/home/claude/assetlib.db")
IMG = {".png", ".webp", ".gif", ".jpg", ".jpeg", ".bmp"}
AUD = {".wav", ".ogg", ".mp3"}
D3 = {".fbx", ".obj", ".glb", ".gltf", ".blend", ".dae"}
OTH = {".aseprite", ".ase", ".gdshader", ".tres", ".tscn", ".json", ".tmx", ".tsx", ".txt", ".rtf", ".md", ".pdf", ".psd", ".ttf", ".otf", ".gd"}

# Kategorien: erste passende Regel (Stichworte im Pack-Namen, klein geschrieben) gewinnt
CATS = [
    ("Texturen (PBR/Foto)", ["=tree_bark", "=bush_hedge", "=snowy_hedge_bush", "=wall_with_plants", "=metal_plates", "=mud", "=beach", "=ice", "=water", "=free_pixel_tiles_pack", "=damaged_parquet", "=skull_floor", "=cave_floor", "=mystical", "=stone_wall", "=lava", "=metal", "=cave_wall", "=roof", "=sand", "=pile_of_gold", "=roots", "=alien_floor"]),
    ("Audio/Sound", ["sound", "sfx", "audio", "mp3", "footstep"]),
    ("UI/Menüs/Cursor", ["_ui_", "ui_kit", "ui_pack", "fantasyui", "uipack", "interface", "button", "cursor", "border_and_panels", "paper", "hologram"]),
    ("Icons", ["icon", "skill_icons", "minerals", "crafting_materials"]),
    ("Effekte (VFX/Shader)", ["vfx", "fx", "tornado", "hit_effect", "blood", "explosion", "flame", "mysterious_object", "watersource", "status_effects", "einzelsprites", "effect", "fires", "fire_worm", "portal", "shader", "particles", "pvfx", "brackeys"]),
    ("3D-Modelle (für 2D kaum nutzbar)", ["kaykit", "cenji", "quaternius", "stylizedgrass", "low_poly", "lowpoly", "easy_animated", "isometric"]),
    ("Sci-Fi/Weltraum", ["space", "sci-fi", "scifi", "spaceship", "alien", "marsh", "factory", "industrial", "lasers", "blaster", "toaster", "outer_buddies"]),
    ("Monster/Gegner", ["monster", "enemies", "skeleton", "undead", "kobold", "demon", "wizard", "frost_guardian", "forest_monsters", "mythic", "wolfpack", "shadow", "blood", "trap_and_weapon"]),
    ("Tiere", ["duck", "animal", "cat", "dog", "horse", "chicken", "bird", "fishing"]),
    ("Figuren/NPCs", ["character", "adventurer", "hero", "pipoya", "npc", "charamel", "lancer", "mp_character", "sprite_pack", "blacksmith", "pocket_creature", "mpwsp", "main-characters", "tfp_", "tap_", "base_animations", "animation_pack", "sprites", "tiny_rpg", "small-8", "emotes"]),
    ("Essen/Items/Ernte", ["food", "pixelfood", "harvest", "farm_craft", "items", "chests", "pots", "mining"]),
    ("Interieur/Innenräume", ["interior", "rooms", "spaces"]),
    ("Dungeon/Höhle", ["dungeon", "crawler", "cave", "cursed", "trapmoor", "crater"]),
    ("Welt/Tiles/Gebäude/Natur", ["farm", "village", "overworld", "exterior", "forest", "tree", "world", "retro", "sunnyside", "cute_fantasy", "mystic", "tileset", "beach", "winter", "christmas", "halloween", "spruce", "postapoc", "ranch", "castle", "west", "underwater", "gentle", "basic_asset", "pixel_16", "dannypixel", "tiny_wonder", "tiles", "worldseed", "bridge", "microroguelike", "graphics"]),
]


def is_pbr(pd):
    for _, _, fs in os.walk(pd):
        if any(f.endswith("_diffuseOriginal.bmp") for f in fs):
            return True
    return False


def category(pack, pbr=False):
    n = pack.lower()
    if pbr:
        return "Texturen (PBR/Foto)"
    for name, keys in CATS:
        if any((n == k[1:]) if k.startswith("=") else (k in n) for k in keys):
            return name
    return "Sonstiges"


def build():
    if os.path.exists(DB): os.remove(DB)
    c = sqlite3.connect(DB)
    c.execute("create table f(pack text, path text, ext text, kind text, w int, h int, size int, lc text, cat text)")
    n = 0
    for pack in sorted(os.listdir(ROOT)):
        pd = os.path.join(ROOT, pack)
        if not os.path.isdir(pd): continue
        pbr = is_pbr(pd)
        for dp, _, fs in os.walk(pd):
            for fn in fs:
                e = os.path.splitext(fn)[1].lower()
                if e in IMG: k = "img"
                elif e in AUD: k = "audio"
                elif e in D3: k = "3d"
                elif e in OTH: k = "other"
                else: continue
                p = os.path.join(dp, fn); rel = os.path.relpath(p, pd)
                w = h = 0
                if k == "img":
                    try:
                        with Image.open(p) as im: w, h = im.size
                    except Exception: pass
                c.execute("insert into f values(?,?,?,?,?,?,?,?,?)", (pack, rel, e, k, w, h, os.path.getsize(p), (pack + "/" + rel).lower(), category(pack, pbr)))
                n += 1
    c.execute("create index i1 on f(pack)")
    c.commit(); print(n, "Dateien indexiert ->", DB)

def find(words, n=40, maxw=0, kind=None, cat=None):
    c = sqlite3.connect(DB)
    q = "select pack,path,w,h from f where " + " and ".join(["lc like ?"] * len(words))
    a = ["%" + w.lower().replace(" ", "_") + "%" for w in words]
    if kind: q += " and kind=?"; a.append(kind)
    if cat: q += " and cat like ?"; a.append("%" + cat + "%")
    if maxw: q += " and w>0 and w<=?"; a.append(maxw)
    q += " order by pack,path limit ?"; a.append(n)
    for p, r, w, h in c.execute(q, a):
        print(f"{p}/{r}" + (f"  [{w}x{h}]" if w else ""))

def packs():
    c = sqlite3.connect(DB)
    for p, i, a, d, o in c.execute("select pack,sum(kind='img'),sum(kind='audio'),sum(kind='3d'),sum(kind='other') from f group by pack order by pack"):
        print(f"{p:60s} img {i:5d}  audio {a:4d}  3d {d:4d}  other {o:3d}")

def cats():
    c = sqlite3.connect(DB)
    for cat in [x[0] for x in CATS] + ["Sonstiges"]:
        rows = c.execute("select pack,count(*) from f where cat=? group by pack order by pack", (cat,)).fetchall()
        print(f"\n## {cat}  ({len(rows)} Packs)")
        for p, n in rows:
            print(f"  {p}  ({n})")


def show(pack):
    c = sqlite3.connect(DB)
    from collections import Counter
    cnt = Counter()
    for (r,) in c.execute("select path from f where pack=?", (pack,)):
        cnt[os.path.dirname(r)] += 1
    for d, k in sorted(cnt.items()): print(f"{k:5d}  {d or '.'}")

if __name__ == "__main__":
    a = sys.argv[1:]
    if not a: print(__doc__); sys.exit()
    n = 40; maxw = 0; kind = None; cat = None
    if "-n" in a: i = a.index("-n"); n = int(a[i + 1]); del a[i:i + 2]
    if "-w" in a: i = a.index("-w"); maxw = int(a[i + 1]); del a[i:i + 2]
    if "-c" in a: i = a.index("-c"); cat = a[i + 1]; del a[i:i + 2]
    if "-k" in a: i = a.index("-k"); kind = a[i + 1]; del a[i:i + 2]
    cmd = a[0]
    if cmd == "build": build()
    elif cmd == "find": find(a[1:], n, maxw, kind, cat)
    elif cmd == "cats": cats()
    elif cmd == "packs": packs()
    elif cmd == "show": show(a[1])
