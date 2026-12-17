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
