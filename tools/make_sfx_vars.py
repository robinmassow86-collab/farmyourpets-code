#!/usr/bin/env python3
"""Klangvarianten neu zusammenstellen (v1.7.14): nur natürliche Aufnahmen und echte Instrumente,
keine 8-Bit-/Retro-Töne. Leise normalisiert, sanfte Ein-/Ausblendung, als OGG.
Aufruf: python3 tools/make_sfx_vars.py <packs-Ordner> <assets/sounds/v>"""
import sys, os, subprocess, glob
P, OUT = sys.argv[1], sys.argv[2]
S4 = f"{P}/400_Sounds_Pack"
X96 = f"{P}/96_Extra_SFX"
CZ = f"{P}/Cozy_Farm_UI_Sounds_LITE/Cozy_Farm_UI_Sounds_LITE/WAV"
M = f"{S4}/Musical Effects"
G = {
    "select": [f"{CZ}/click_01.wav", f"{S4}/Materials/wood_small_pickup.wav", f"{S4}/Card and Board/chips_place_1.wav", f"{S4}/Other/finger_click.wav"],
    "hover": [f"{CZ}/hover_01.wav", f"{S4}/Card and Board/card_draw_1.wav"],
    "nope": [f"{X96}/hit_muffled.wav", f"{S4}/Materials/cardboard_hit.wav", f"{S4}/Materials/wood_small_hollow.wav"],
    "menu": [f"{S4}/Items/map_open.wav", f"{S4}/Items/book_open.wav", f"{CZ}/menu_open.wav"],
    "back": [f"{CZ}/back_01.wav", f"{S4}/Items/map_close.wav", f"{S4}/Items/book_close.wav"],
    "confirm": [f"{CZ}/confirm_01.wav", f"{M}/vibraphone_chime_quick.wav", f"{M}/music_box_chime_quick.wav"],
    "stone": [f"{X96}/stone_on_stone.wav", f"{X96}/brick_on_brick.wav", f"{S4}/Materials/stone_push_short.wav", f"{S4}/Materials/pottery_clang.wav", f"{X96}/wood_on_stone.wav"],
    "chop": [f"{S4}/Weapons/sword_light.wav", f"{S4}/Combat and Gore/swipe.wav", f"{S4}/Other/whoosh_1.wav", f"{S4}/Other/whoosh_2.wav", f"{X96}/baseball_bat_on_wood.wav"],
    "harvest": [f"{X96}/leaf_scrunch_1.wav", f"{X96}/leaf_scrunch_3.wav", f"{X96}/leaves_rustle_quick.wav", f"{CZ}/harvest_pluck_01.wav"],
    "hatch": [f"{M}/music_box_chime_positive.wav", f"{M}/vibraphone_chime_positive.wav", f"{M}/xylophone_chime_positive.wav", f"{M}/grand_piano_chime_quick.wav"],
    "buy": [f"{S4}/Items/coins_gather_small.wav", f"{S4}/Items/coin_jingle_small.wav", f"{CZ}/coins_collect.wav"],
    "coin": [f"{S4}/Items/coin_collect.wav", f"{S4}/Items/coins_gather_quick.wav", f"{S4}/Items/gem_collect.wav"],
    "page": [f"{S4}/Items/page_turn.wav", f"{X96}/page_turn.wav"],
    "boom": [f"{X96}/impact_heavy_dull.wav", f"{X96}/impact_heavy_dull_2.wav", f"{S4}/Weapons/harsh_thud.wav"],
    "powerup": [f"{M}/vibraphone_chime_positive.wav", f"{M}/music_box_chime_positive.wav", f"{M}/grand_piano_chime_positive.wav"],
    "water": [f"{S4}/Environment/water_splashing.wav", f"{X96}/splash_quick.wav", f"{S4}/Environment/water_drop_medium.wav"],
    "dig": [f"{S4}/Items/shovel_dig.wav", f"{X96}/shovel_dig.wav"],
    "plant": [f"{X96}/land_in_dirt.wav", f"{X96}/land_in_grass.wav", f"{CZ}/seed_plant_01.wav"],
    "robohit": [f"{S4}/Materials/metal_clang.wav", f"{S4}/Materials/metal_blunt_tap.wav", f"{S4}/Weapons/sword_clash.wav", f"{S4}/Weapons/sword_clash_2.wav", f"{S4}/Combat and Gore/punch.wav"],
    "laser": [f"{S4}/Other/whoosh_2.wav", f"{S4}/Weapons/shot_muffled.wav", f"{S4}/Environment/air_burst.wav", f"{S4}/Weapons/sword_unsheath.wav"],
    "levelup": [f"{M}/grand_piano_level_complete.wav", f"{M}/vibraphone_level_complete.wav"],
    "quest": [f"{M}/music_box_positive_long.wav", f"{M}/grand_piano_positive_long.wav"],
    "bird": [f"{X96}/bird_tweet.wav"],
    "bell": [f"{S4}/Items/jingle_bells_1.wav", f"{S4}/Items/jingle_bells_2.wav"],
    "book_open": [f"{S4}/Items/book_open.wav"],
    "step1": [f"{X96}/land_in_grass.wav", f"{X96}/grass_shuffle.wav"],
    "step2": [f"{X96}/land_in_dirt.wav", f"{X96}/leaves_rustle_quick.wav"],
    "thunder": [f"{X96}/stone_rumble.wav"],
}
for f in glob.glob(f"{OUT}/*.ogg"):
    os.remove(f)
    if os.path.exists(f + ".import"):
        os.remove(f + ".import")
counts = {}
for grp, files in G.items():
    for k, src in enumerate(files):
        assert os.path.exists(src), src
        # leise normalisiert (-16 LUFS-ähnlich via loudnorm), Ausblendung, Hochpass gegen Wummern
        subprocess.run(["ffmpeg", "-v", "quiet", "-y", "-i", src, "-ac", "1", "-ar", "44100",
                        "-af", "highpass=f=60,loudnorm=I=-18:TP=-2,afade=t=in:d=0.004,areverse,afade=t=in:d=0.03,areverse",
                        "-c:a", "libvorbis", "-q:a", "5", f"{OUT}/{grp}_{k}.ogg"], check=True)
    counts[grp] = len(files)
print(counts)
