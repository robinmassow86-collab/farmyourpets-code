extends RefCounted
## Jahreszeiten-Deko: Herbst = Halloween (Kürbisse, Kessel, Grabsteine), Winter = Weihnachten
## (geschmückte Bäume, Schneemänner, Geschenke, Zuckerstangen, Lebkuchenhaus).
## Einträge: [sprite, Weltposition der Füße, Maßstab, Licht-Art]

var g
var tex: Dictionary = {}

const AUTUMN := [
	# Hof: vor dem Haus und am Weg
	["h_jack1", Vector2(650, 446), 0.7, "jack"], ["h_jack2", Vector2(745, 446), 0.7, "jack"],
	["h_pump_s", Vector2(632, 452), 0.6, ""], ["h_pump_s2", Vector2(762, 452), 0.6, ""],
	["h_pile", Vector2(880, 452), 0.55, ""], ["h_jack_big", Vector2(905, 456), 0.5, "jack"],
	["h_cauldron", Vector2(584, 420), 0.7, "cauldron"], ["h_lamp", Vector2(860, 440), 0.8, "lamp"],
	["h_graves", Vector2(500, 452), 0.8, ""],
	# Stadtplatz
	["h_pile", Vector2(1880, 640), 0.6, ""], ["h_jack_big", Vector2(1992, 640), 0.55, "jack"],
	["h_jack1", Vector2(1900, 560), 0.6, "jack"], ["h_jack2", Vector2(1976, 560), 0.6, "jack"],
	["h_cauldron", Vector2(2040, 600), 0.7, "cauldron"],
]

const WINTER := [
	["x_tree1", Vector2(600, 452), 1.0, "tree"], ["x_gift1", Vector2(588, 456), 1.0, ""], ["x_gift3", Vector2(612, 457), 1.0, ""],
	["x_snow2", Vector2(770, 450), 1.0, ""], ["x_cane", Vector2(652, 448), 0.8, ""], ["x_cane", Vector2(742, 448), 0.8, ""],
	["x_snow1", Vector2(880, 452), 1.0, ""], ["x_gift4", Vector2(892, 455), 1.0, ""],
	# Stadtplatz: großer Baum neben dem Brunnen, Lebkuchenhaus
	["x_tree2", Vector2(1880, 600), 1.4, "tree"], ["x_gift2", Vector2(1866, 606), 1.0, ""], ["x_gift5", Vector2(1894, 607), 1.0, ""],
	["x_gift6", Vector2(1880, 610), 1.0, ""], ["x_tree1", Vector2(1992, 600), 1.2, "tree"],
	["x_snow2", Vector2(2066, 650), 1.0, ""], ["x_snow1", Vector2(1830, 640), 1.0, ""],
]

const SPRITES := ["x_tree1", "x_tree2", "x_snow1", "x_snow2", "x_ginger", "x_gift1", "x_gift2", "x_gift3", "x_gift4", "x_gift5",
	"x_gift6", "x_cane", "h_cauldron", "h_graves", "h_lamp", "h_pile", "h_jack_big", "h_jack1", "h_jack2", "h_witch",
	"h_pump_o", "h_pump_g", "h_pump_b", "h_pump_s", "h_pump_s2"]


func setup(game) -> void:
	g = game
	for n in SPRITES:
		tex[n] = load("res://assets/season/%s.png" % n)


func list() -> Array:
	if g.season == 2:
		return AUTUMN
	if g.season == 3:
		return WINTER
	return []


func collect(view: Rect2, ents: Array) -> void:
	var l := list()
	for n in l.size():
		var p: Vector2 = l[n][1]
		if view.grow(40.0).has_point(p):
			ents.append([p.y, 15, n])


func draw_item(n: int) -> void:
	var e: Array = list()[n]
	var t: Texture2D = tex[str(e[0])]
	var p: Vector2 = e[1]
	var sc: float = e[2]
	var kind: String = e[3]
	var at: float = g.anim_t
	var sz := Vector2(t.get_width(), t.get_height())
	var src := Rect2(Vector2.ZERO, sz)
	if str(e[0]) == "h_cauldron":
		# 3 Bilder à 33 px: blubbernder Kessel
		src = Rect2(float(int(at * 6.0) % 3) * 33.0, 0, 33, 37)
		sz = Vector2(33, 37)
	g.draw_set_transform(p, 0.0, Vector2(1.0, 0.4))
	g.draw_circle(Vector2.ZERO, sz.x * sc * 0.4, Color(0, 0, 0, 0.22))
	g.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var dst := Rect2((p - Vector2(sz.x * 0.5, sz.y - 1.0) * sc).round(), sz * sc)
	g.draw_texture_rect_region(t, dst, src)
	var dk: float = g.day_time / g.DAY_LENGTH
	var night := smoothstep(0.55, 0.8, dk)
	if kind == "tree":
		# blinkende Lichterkette
		for k in 7:
			var a := float(k) * 2.4
			var hy := 0.25 + float(k) / 9.0
			var lp := p + Vector2(sin(a) * sz.x * sc * 0.28 * hy * 1.6, -sz.y * sc * (1.0 - hy))
			var on := int(at * 2.0 + float(k)) % 3 != 0
			if on:
				var cl := [Color(1, 0.3, 0.3), Color(1, 0.9, 0.3), Color(0.4, 0.8, 1), Color(0.5, 1, 0.5)][k % 4] as Color
				g.draw_rect(Rect2(lp.round() - Vector2(1, 1), Vector2(2, 2)), Color(cl.r, cl.g, cl.b, 0.6 + 0.4 * night))
		# Stern oben
		var sp := p + Vector2(0.0, -sz.y * sc + 2.0)
		var tw := 0.5 + 0.5 * sin(at * 3.0)
		g.draw_rect(Rect2(sp.round() - Vector2(1, 1), Vector2(3, 3)), Color(1.0, 0.95, 0.5, 0.4 + 0.5 * tw))
	elif kind == "cauldron" and int(at * 3.0 + p.x) % 4 == 0:
		g._puff(p + Vector2(randf_range(-4, 4), -sz.y * sc + 6.0), Color(0.5, 1.0, 0.4, 0.6), Vector2(0, -12), 0.8, 1.5, -1.0)


## Lichtquellen für die Nacht
func lights(ctr: Vector2) -> Array:
	var out: Array = []
	var fl := 0.85 + 0.15 * sin(float(Time.get_ticks_msec()) / 70.0)
	for e in list():
		var p: Vector2 = e[1]
		if p.distance_to(ctr) > 420.0:
			continue
		match str(e[3]):
			"jack":
				out.append([p + Vector2(0, -8), 48.0 * fl, 1.0, Color(1.0, 0.55, 0.15)])
			"cauldron":
				out.append([p + Vector2(0, -14), 52.0, 0.9, Color(0.45, 1.0, 0.35)])
			"lamp":
				out.append([p + Vector2(4, -26), 56.0, 1.0, Color(1.0, 0.75, 0.35)])
			"tree":
				var cyc := [Color(1.0, 0.4, 0.4), Color(0.5, 0.8, 1.0), Color(1.0, 0.9, 0.5), Color(0.5, 1.0, 0.5)]
				out.append([p + Vector2(0, -22), 64.0, 1.0, cyc[int(g.anim_t * 0.8) % 4]])
	return out
