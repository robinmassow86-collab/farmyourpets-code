extends Node2D
## Sprite-Effekte (additiv gemischt) aus dem Free Pixel Effects Pack (gemeinfrei, Davit Masia / CodeManu).

const DEFS := {
	"torch": {"file": "brightfire", "n": 8, "count": 61, "fps": 20.0, "loop": true},
	"torch_blue": {"file": "midnight", "n": 8, "count": 61, "fps": 20.0, "loop": true},
	"hit": {"file": "weaponhit", "n": 6, "count": 30, "fps": 70.0, "loop": false},
	"spark": {"file": "magickahit", "n": 7, "count": 40, "fps": 55.0, "loop": false},
	"twinkle": {"file": "phantom", "n": 8, "count": 61, "fps": 60.0, "loop": false},
	"portal": {"file": "felspell", "n": 10, "count": 91, "fps": 26.0, "loop": true},
	"ring": {"file": "protectioncircle", "n": 8, "count": 61, "fps": 26.0, "loop": true},
	"burst": {"file": "sunburn", "n": 8, "count": 61, "fps": 45.0, "loop": false},
	"nebula": {"file": "nebula", "n": 8, "count": 61, "fps": 60.0, "loop": false},
	"vortex": {"file": "vortex", "n": 8, "count": 61, "fps": 30.0, "loop": true},
	"bubbles": {"file": "magicbubbles", "n": 8, "count": 61, "fps": 40.0, "loop": false},
	"snow": {"file": "freezing", "n": 10, "count": 86, "fps": 30.0, "loop": true},
	# Blut (NEw pack blood), normal gemischt
	"blood1": {"file": "blood1", "n": 6, "count": 22, "fps": 40.0, "loop": false, "mix": true},
	"blood2": {"file": "blood2", "n": 6, "count": 21, "fps": 40.0, "loop": false, "mix": true},
	"blood3": {"file": "blood3", "n": 6, "count": 24, "fps": 40.0, "loop": false, "mix": true},
	"blood4": {"file": "blood4", "n": 6, "count": 13, "fps": 30.0, "loop": false, "mix": true},
	"blood5": {"file": "blood5", "n": 6, "count": 29, "fps": 45.0, "loop": false, "mix": true},
	# VFX Free Pack (große Effekte)
	"explosion": {"file": "explosion", "n": 8, "count": 30, "fps": 30.0, "loop": false, "cs": 128, "mix": true},
	"puff": {"file": "puff", "n": 8, "count": 40, "fps": 40.0, "loop": false, "cs": 64, "mix": true},
	"eldenring": {"file": "eldenring", "n": 8, "count": 30, "fps": 30.0, "loop": false, "cs": 112},
	"wheel": {"file": "wheel", "n": 8, "count": 30, "fps": 30.0, "loop": false, "cs": 112},
	"thevortex": {"file": "thevortex", "n": 8, "count": 30, "fps": 24.0, "loop": true, "cs": 112},
	"constellation": {"file": "constellation", "n": 8, "count": 30, "fps": 24.0, "loop": true, "cs": 96},
	# Holy VFX 02 (Lichtsäule) - Belohnungen
	"holy": {"file": "holy", "n": 16, "count": 16, "fps": 16.0, "loop": false, "cs": 48, "mix": true},
	"anima": {"file": "anima", "n": 8, "count": 30, "fps": 24.0, "loop": true, "cs": 96},
	# Super Pixel Effects Gigapack (Free): Treffer je Element, normal gemischt (tools/make_fx.py)
	"gp_phys": {"file": "gp_phys", "n": 7, "count": 7, "fps": 30.0, "loop": false, "mix": true, "cs": 48},
	"gp_crit": {"file": "gp_crit", "n": 5, "count": 5, "fps": 30.0, "loop": false, "mix": true, "cs": 40},
	"gp_fire": {"file": "gp_fire", "n": 11, "count": 11, "fps": 30.0, "loop": false, "mix": true, "cs": 32},
	"gp_ice": {"file": "gp_ice", "n": 10, "count": 10, "fps": 30.0, "loop": false, "mix": true, "cs": 48},
	"gp_frost": {"file": "gp_frost", "n": 14, "count": 14, "fps": 30.0, "loop": false, "mix": true, "cs": 32},
	"gp_bolt": {"file": "gp_bolt", "n": 9, "count": 9, "fps": 30.0, "loop": false, "mix": true, "cs": 32},
	"gp_nature": {"file": "gp_nature", "n": 18, "count": 18, "fps": 30.0, "loop": false, "mix": true, "cs": 32},
	"gp_blood": {"file": "gp_blood", "n": 10, "count": 10, "fps": 30.0, "loop": false, "mix": true, "cs": 32},
	"gp_holy": {"file": "gp_holy", "n": 9, "count": 9, "fps": 30.0, "loop": false, "mix": true, "cs": 128},
	"gp_dark": {"file": "gp_dark", "n": 10, "count": 10, "fps": 30.0, "loop": false, "mix": true, "cs": 48},
	"gp_kill": {"file": "gp_kill", "n": 10, "count": 10, "fps": 30.0, "loop": false, "mix": true, "cs": 48},
	"gp_heart": {"file": "gp_heart", "n": 23, "count": 23, "fps": 30.0, "loop": false, "mix": true, "cs": 64},
	"gp_coins": {"file": "gp_coins", "n": 31, "count": 31, "fps": 30.0, "loop": false, "mix": true, "cs": 64},
	"gp_smoke": {"file": "gp_smoke", "n": 10, "count": 10, "fps": 30.0, "loop": false, "mix": true, "cs": 32},
	"gp_levelup": {"file": "gp_levelup", "n": 43, "count": 43, "fps": 30.0, "loop": false, "mix": true, "cs": 160},
	"gp_crown": {"file": "gp_crown", "n": 45, "count": 45, "fps": 30.0, "loop": false, "mix": true, "cs": 32},
	"gp_heal": {"file": "gp_heal", "n": 16, "count": 16, "fps": 30.0, "loop": false, "mix": true, "cs": 64},
	"gp_power": {"file": "gp_power", "n": 18, "count": 18, "fps": 30.0, "loop": false, "mix": true, "cs": 64},
	"gp_guard": {"file": "gp_guard", "n": 18, "count": 18, "fps": 30.0, "loop": false, "mix": true, "cs": 64},
	"gp_haste": {"file": "gp_haste", "n": 29, "count": 29, "fps": 30.0, "loop": false, "mix": true, "cs": 64},
	"gp_firework": {"file": "gp_firework", "n": 27, "count": 27, "fps": 30.0, "loop": false, "mix": true, "cs": 48},
	"gp_sparkle": {"file": "gp_sparkle", "n": 17, "count": 17, "fps": 30.0, "loop": false, "mix": true, "cs": 32},
	"gp_strike": {"file": "gp_strike", "n": 7, "count": 7, "fps": 30.0, "loop": false, "mix": true, "cs": 64},
	"gp_epic": {"file": "gp_epic", "n": 13, "count": 13, "fps": 30.0, "loop": false, "mix": true, "cs": 64},
	"gp_death": {"file": "gp_death", "n": 50, "count": 50, "fps": 30.0, "loop": false, "mix": true, "cs": 32},
	"gp_poison": {"file": "gp_poison", "n": 17, "count": 17, "fps": 30.0, "loop": false, "mix": true, "cs": 64},
	"gp_bubbles": {"file": "gp_bubbles", "n": 40, "count": 40, "fps": 30.0, "loop": false, "mix": true, "cs": 64},
	"gp_frostaura": {"file": "gp_frostaura", "n": 16, "count": 16, "fps": 30.0, "loop": false, "mix": true, "cs": 48},
	# Katalog-Effekte (tools/make_fx2.py): Gigapack, Foozle Pixel Magic Effects, Pixel Art VFX Impacts - je Aktion genau einer
	"fx_till": {"file": "fx_till", "n": 21, "count": 21, "fps": 24.0, "loop": false, "mix": true, "cs": 32},
	"fx_build": {"file": "fx_build", "n": 16, "count": 16, "fps": 24.0, "loop": false, "mix": true, "cs": 27},
	"fx_dust": {"file": "fx_dust", "n": 15, "count": 15, "fps": 24.0, "loop": false, "mix": true, "cs": 34},
	"fx_skull": {"file": "fx_skull", "n": 12, "count": 12, "fps": 24.0, "loop": false, "mix": true, "cs": 32},
	"fx_water": {"file": "fx_water", "n": 10, "count": 10, "fps": 24.0, "loop": false, "mix": true, "cs": 31},
	"fx_splash": {"file": "fx_splash", "n": 7, "count": 7, "fps": 24.0, "loop": false, "mix": true, "cs": 24},
	"fx_honey": {"file": "fx_honey", "n": 8, "count": 8, "fps": 24.0, "loop": false, "mix": true, "cs": 48},
	"fx_juice": {"file": "fx_juice", "n": 8, "count": 8, "fps": 24.0, "loop": false, "mix": true, "cs": 32},
	"fx_milk": {"file": "fx_milk", "n": 8, "count": 8, "fps": 24.0, "loop": false, "mix": true, "cs": 25},
	"fx_sprout": {"file": "fx_sprout", "n": 18, "count": 18, "fps": 24.0, "loop": false, "mix": true, "cs": 32},
	"fx_giant": {"file": "fx_giant", "n": 15, "count": 15, "fps": 24.0, "loop": false, "mix": true, "cs": 46},
	"fx_music": {"file": "fx_music", "n": 21, "count": 21, "fps": 24.0, "loop": false, "mix": true, "cs": 64},
	"fx_music2": {"file": "fx_music2", "n": 17, "count": 17, "fps": 24.0, "loop": false, "mix": true, "cs": 61},
	"fx_absorb": {"file": "fx_absorb", "n": 31, "count": 31, "fps": 24.0, "loop": false, "mix": true, "cs": 64},
	"fx_confuse": {"file": "fx_confuse", "n": 16, "count": 16, "fps": 24.0, "loop": false, "mix": true, "cs": 23},
	"fx_spoison": {"file": "fx_spoison", "n": 24, "count": 24, "fps": 24.0, "loop": false, "mix": true, "cs": 45},
	"fx_medal": {"file": "fx_medal", "n": 60, "count": 60, "fps": 24.0, "loop": false, "mix": true, "cs": 29},
	"fx_thumbs": {"file": "fx_thumbs", "n": 60, "count": 60, "fps": 24.0, "loop": false, "mix": true, "cs": 26},
	"fx_magicup": {"file": "fx_magicup", "n": 60, "count": 60, "fps": 24.0, "loop": false, "mix": true, "cs": 40},
	"fx_attackup": {"file": "fx_attackup", "n": 60, "count": 60, "fps": 24.0, "loop": false, "mix": true, "cs": 36},
	"fx_defup": {"file": "fx_defup", "n": 60, "count": 60, "fps": 24.0, "loop": false, "mix": true, "cs": 40},
	"fx_check": {"file": "fx_check", "n": 60, "count": 60, "fps": 24.0, "loop": false, "mix": true, "cs": 33},
	"fx_alert": {"file": "fx_alert", "n": 14, "count": 14, "fps": 24.0, "loop": false, "mix": true, "cs": 39},
	"fx_rankS": {"file": "fx_rankS", "n": 60, "count": 60, "fps": 24.0, "loop": false, "mix": true, "cs": 27},
	"fx_warp": {"file": "fx_warp", "n": 10, "count": 10, "fps": 24.0, "loop": false, "mix": true, "cs": 64},
	"fx_warp2": {"file": "fx_warp2", "n": 10, "count": 10, "fps": 24.0, "loop": false, "mix": true, "cs": 48},
	"fx_warp3": {"file": "fx_warp3", "n": 12, "count": 12, "fps": 24.0, "loop": false, "mix": true, "cs": 62},
	"fx_charge": {"file": "fx_charge", "n": 12, "count": 12, "fps": 24.0, "loop": false, "mix": true, "cs": 48},
	"fx_machine": {"file": "fx_machine", "n": 12, "count": 12, "fps": 24.0, "loop": false, "mix": true, "cs": 51},
	"fx_toon": {"file": "fx_toon", "n": 16, "count": 16, "fps": 24.0, "loop": false, "mix": true, "cs": 64},
	"fx_imp1": {"file": "fx_imp1", "n": 7, "count": 7, "fps": 24.0, "loop": false, "mix": true, "cs": 32},
	"fx_imp2": {"file": "fx_imp2", "n": 7, "count": 7, "fps": 24.0, "loop": false, "mix": true, "cs": 68},
	"fx_imp3": {"file": "fx_imp3", "n": 6, "count": 6, "fps": 24.0, "loop": false, "mix": true, "cs": 35},
	"fx_simp1": {"file": "fx_simp1", "n": 7, "count": 7, "fps": 24.0, "loop": false, "mix": true, "cs": 48},
	"fx_simp4": {"file": "fx_simp4", "n": 8, "count": 8, "fps": 24.0, "loop": false, "mix": true, "cs": 46},
	"fx_simp6": {"file": "fx_simp6", "n": 8, "count": 8, "fps": 24.0, "loop": false, "mix": true, "cs": 78},
	"fx_boom1": {"file": "fx_boom1", "n": 8, "count": 8, "fps": 24.0, "loop": false, "mix": true, "cs": 32},
	"fx_sboom1": {"file": "fx_sboom1", "n": 9, "count": 9, "fps": 24.0, "loop": false, "mix": true, "cs": 48},
	"fx_sboom3": {"file": "fx_sboom3", "n": 14, "count": 14, "fps": 24.0, "loop": false, "mix": true, "cs": 64},
	"fx_epic2": {"file": "fx_epic2", "n": 15, "count": 15, "fps": 24.0, "loop": false, "mix": true, "cs": 96},
	"fx_zap1": {"file": "fx_zap1", "n": 8, "count": 8, "fps": 24.0, "loop": false, "mix": true, "cs": 32},
	"fx_zap3": {"file": "fx_zap3", "n": 10, "count": 10, "fps": 24.0, "loop": false, "mix": true, "cs": 48},
	"fx_flame": {"file": "fx_flame", "n": 5, "count": 5, "fps": 24.0, "loop": false, "mix": true, "cs": 57},
	"fx_flame2": {"file": "fx_flame2", "n": 5, "count": 5, "fps": 24.0, "loop": false, "mix": true, "cs": 54},
	"fx_geyser": {"file": "fx_geyser", "n": 13, "count": 13, "fps": 24.0, "loop": false, "mix": true, "cs": 64},
	"fx_wave": {"file": "fx_wave", "n": 10, "count": 10, "fps": 24.0, "loop": false, "mix": true, "cs": 49},
	"fx_wind": {"file": "fx_wind", "n": 10, "count": 10, "fps": 24.0, "loop": false, "mix": true, "cs": 48},
	"fx_tornado": {"file": "fx_tornado", "n": 9, "count": 9, "fps": 24.0, "loop": false, "mix": true, "cs": 55},
	"fx_frostnova": {"file": "fx_frostnova", "n": 9, "count": 9, "fps": 20.0, "loop": false, "mix": true, "cs": 102},
	"fx_healring": {"file": "fx_healring", "n": 16, "count": 16, "fps": 24.0, "loop": false, "mix": true, "cs": 48},
	"fx_acid": {"file": "fx_acid", "n": 16, "count": 16, "fps": 24.0, "loop": false, "mix": true, "cs": 31},
	"fx_darkrain": {"file": "fx_darkrain", "n": 17, "count": 17, "fps": 24.0, "loop": false, "mix": true, "cs": 37},
	"fx_lightburst": {"file": "fx_lightburst", "n": 10, "count": 10, "fps": 24.0, "loop": false, "mix": true, "cs": 118},
	"fx_bulwark": {"file": "fx_bulwark", "n": 14, "count": 14, "fps": 22.0, "loop": false, "mix": true, "cs": 238},
	"fx_blessing": {"file": "fx_blessing", "n": 6, "count": 6, "fps": 14.0, "loop": false, "mix": true, "cs": 97},
	"fx_swcombo": {"file": "fx_swcombo", "n": 13, "count": 13, "fps": 14.3, "loop": false, "mix": true, "cs": 78},
	"fx_spin": {"file": "fx_spin", "n": 10, "count": 10, "fps": 16.7, "loop": false, "mix": true, "cs": 80},
	"fx_shbash": {"file": "fx_shbash", "n": 13, "count": 13, "fps": 16.7, "loop": false, "mix": true, "cs": 66},
	"fx_barrier": {"file": "fx_barrier", "n": 15, "count": 15, "fps": 18.2, "loop": false, "mix": true, "cs": 50},
	"fx_dashdust": {"file": "fx_dashdust", "n": 12, "count": 12, "fps": 16.7, "loop": false, "mix": true, "cs": 67},
	"fx_crater": {"file": "fx_crater", "n": 15, "count": 15, "fps": 14.3, "loop": false, "mix": true, "cs": 89},
	"fx_berserk": {"file": "fx_berserk", "n": 16, "count": 16, "fps": 14.3, "loop": false, "mix": true, "cs": 54},
	"fx_hammer": {"file": "fx_hammer", "n": 14, "count": 14, "fps": 16.7, "loop": false, "mix": true, "cs": 80},
	"fx_mhit": {"file": "fx_mhit", "n": 12, "count": 12, "fps": 16.7, "loop": false, "mix": true, "cs": 36},
	"fx_fbimp": {"file": "fx_fbimp", "n": 14, "count": 14, "fps": 14.3, "loop": false, "mix": true, "cs": 81},
	"fx_chain": {"file": "fx_chain", "n": 13, "count": 13, "fps": 14.3, "loop": false, "mix": true, "cs": 170},
	"fx_meteor": {"file": "fx_meteor", "n": 25, "count": 25, "fps": 16.7, "loop": false, "mix": true, "cs": 94},
	"fx_blizz": {"file": "fx_blizz", "n": 16, "count": 16, "fps": 14.3, "loop": false, "mix": true, "cs": 80},
	"fx_manash": {"file": "fx_manash", "n": 20, "count": 20, "fps": 14.3, "loop": false, "mix": true, "cs": 71},
	"fx_arcburst": {"file": "fx_arcburst", "n": 18, "count": 18, "fps": 15.4, "loop": false, "mix": true, "cs": 61},
	"fx_arrowimp": {"file": "fx_arrowimp", "n": 16, "count": 16, "fps": 16.7, "loop": false, "mix": true, "cs": 53},
	"fx_thorns": {"file": "fx_thorns", "n": 24, "count": 24, "fps": 14.3, "loop": false, "mix": true, "cs": 118},
	"fx_windblade": {"file": "fx_windblade", "n": 14, "count": 14, "fps": 16.7, "loop": false, "mix": true, "cs": 94},
	"fx_lstrike": {"file": "fx_lstrike", "n": 16, "count": 16, "fps": 12.5, "loop": false, "mix": true, "cs": 120},
	"fx_smite": {"file": "fx_smite", "n": 13, "count": 13, "fps": 12.5, "loop": false, "mix": true, "cs": 117},
	"fx_bubble": {"file": "fx_bubble", "n": 16, "count": 16, "fps": 13.3, "loop": false, "mix": true, "cs": 80},
	"fx_regen": {"file": "fx_regen", "n": 16, "count": 16, "fps": 12.5, "loop": false, "mix": true, "cs": 51},
	"fx_dbeam": {"file": "fx_dbeam", "n": 18, "count": 18, "fps": 14.3, "loop": false, "mix": true, "cs": 93},
	"fx_poison": {"file": "fx_poison", "n": 18, "count": 18, "fps": 12.5, "loop": false, "mix": true, "cs": 59},
	"fx_gslam": {"file": "fx_gslam", "n": 17, "count": 17, "fps": 14.3, "loop": false, "mix": true, "cs": 128},
	"fx_blink": {"file": "fx_blink", "n": 20, "count": 20, "fps": 16.7, "loop": false, "mix": true, "cs": 119},
	"fx_buffup": {"file": "fx_buffup", "n": 12, "count": 12, "fps": 16.7, "loop": false, "mix": true, "cs": 31},
	"fx_gemup": {"file": "fx_gemup", "n": 14, "count": 14, "fps": 16.7, "loop": false, "mix": true, "cs": 29},
	"fx_sanct": {"file": "fx_sanct", "n": 40, "count": 40, "fps": 16.7, "loop": false, "mix": true, "cs": 110},
	"fx_mcircle": {"file": "fx_mcircle", "n": 19, "count": 19, "fps": 12.5, "loop": false, "mix": true, "cs": 91},
	"fx_punch": {"file": "fx_punch", "n": 10, "count": 10, "fps": 16.7, "loop": false, "mix": true, "cs": 40},
	"fx_haste": {"file": "fx_haste", "n": 16, "count": 16, "fps": 16.7, "loop": false, "mix": true, "cs": 63},
	"fx_fportal": {"file": "fx_fportal", "n": 10, "count": 10, "fps": 24.0, "loop": false, "mix": true, "cs": 41},
	"fx_rocks": {"file": "fx_rocks", "n": 10, "count": 10, "fps": 24.0, "loop": false, "mix": true, "cs": 57},
	"fx_spike": {"file": "fx_spike", "n": 9, "count": 9, "fps": 24.0, "loop": false, "mix": true, "cs": 61},
	"fx_fboom": {"file": "fx_fboom", "n": 7, "count": 7, "fps": 24.0, "loop": false, "mix": true, "cs": 55},
	"fx_fw1": {"file": "fx_fw1", "n": 4, "count": 4, "fps": 24.0, "loop": false, "mix": true, "cs": 51},
	"fx_fw2": {"file": "fx_fw2", "n": 7, "count": 7, "fps": 24.0, "loop": false, "mix": true, "cs": 64},
	"fx_fw5": {"file": "fx_fw5", "n": 6, "count": 6, "fps": 24.0, "loop": false, "mix": true, "cs": 123},
	"fx_fw6": {"file": "fx_fw6", "n": 7, "count": 7, "fps": 24.0, "loop": false, "mix": true, "cs": 110},
	"fx_fw7": {"file": "fx_fw7", "n": 7, "count": 7, "fps": 24.0, "loop": false, "mix": true, "cs": 104},
	"fx_bulb": {"file": "fx_bulb", "n": 12, "count": 12, "fps": 24.0, "loop": false, "mix": true, "cs": 42},
}

var g
var sheets := {}
var list: Array = []
var mixn: Node2D


func setup(game) -> void:
	g = game
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	material = mat
	for kind in DEFS.keys():
		var d: Dictionary = DEFS[kind]
		sheets[kind] = load("res://assets/vfx/%s.png" % d["file"])
	mixn = Node2D.new()
	mixn.draw.connect(_draw_mix)
	add_child(mixn)


## Einmaliger Effekt an einer Weltposition.
func add(kind: String, pos: Vector2, col: Color = Color(1, 1, 1, 1), sc: float = 1.0, speed: float = 1.0) -> void:
	if list.size() > 60:
		return
	list.append({"kind": kind, "p": pos, "t": 0.0, "col": col, "sc": sc, "speed": speed})


func _process(delta: float) -> void:
	for n in range(list.size() - 1, -1, -1):
		var e: Dictionary = list[n]
		e["t"] = float(e["t"]) + delta * float(e["speed"])
		var d: Dictionary = DEFS[e["kind"]]
		if int(float(e["t"]) * float(d["fps"])) >= int(d["count"]):
			list.remove_at(n)
	queue_redraw()
	mixn.queue_redraw()


func frame(c: CanvasItem, kind: String, pos: Vector2, t: float, col: Color, sc: float) -> void:
	var d: Dictionary = DEFS[kind]
	var cnt: int = d["count"]
	var f := int(absf(t) * float(d["fps"]))
	if bool(d["loop"]):
		f = f % cnt
	elif f >= cnt:
		return
	var n: int = d["n"]
	var cs: float = float(d.get("cs", 100))
	var tx: Texture2D = sheets[kind]
	var src := Rect2(float(f % n) * cs, float(f / n) * cs, cs, cs)
	c.draw_texture_rect_region(tx, Rect2(pos - Vector2(cs, cs) * 0.5 * sc, Vector2(cs, cs) * sc), src, col)


func _draw() -> void:
	if g == null:
		return
	for e in list:
		if not DEFS[e["kind"]].has("mix"):
			frame(self, e["kind"], e["p"], e["t"], e["col"], e["sc"])
	if g.dun:
		g.dungeon.draw_vfx(self)
		g.draw_weapon_glow(self)
	else:
		g.draw_farm_vfx(self)
		if g.area == "wild":
			g.draw_weapon_glow(self)


func _draw_mix() -> void:
	for e in list:
		if DEFS[e["kind"]].has("mix"):
			frame(mixn, e["kind"], e["p"], e["t"], e["col"], e["sc"])
