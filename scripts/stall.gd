extends RefCounted
## Begehbare Ställe: Hühnerstall und Scheune als eigene Räume weit außerhalb der Karte (wie das Gewächshaus).
## Hühnerstall: Hühner, Nester mit Eiern zum Einsammeln. Scheune: Kühe zum Melken, dazu Schweine und Schafe
## aus deinen Weiden, eine Futterraufe füttert alle Weiden auf einmal.
## Gezeichnet wird über das Spiel-Node (g), damit Spieler und Tiere nach Tiefe sortiert werden.

const ORIGIN := Vector2(-3400.0, -900.0)
const WALL := 56.0
const PROPS := ["hay_bale", "hay_pile", "trough", "water_trough", "nest_row", "milk_can", "bucket", "sack", "lantern", "window", "pitchfork"]

var g
var kind := "coop"
var rw := 352.0
var rh := 208.0
var tex := {}
var items: Array = []        # [Name, lokale Position oben links]
var blocks: Array = []       # feste Flächen (lokal)
var animals: Array = []
var spots: Array = []        # [Rect lokal, Aktion, Hinweis]
var eggs := 0                # liegen in den Nestern
var milk := 0                # melkbereit
var fence: Array = []        # niedrige Holzgatter (Linien, lokal)
var petted := {}             # heute gestreichelt: "coop:3" -> true (glückliche Tiere geben morgen mehr)
var pet_need := {"coop": 5, "barn": 2}


func setup(game) -> void:
	g = game
	for n in PROPS:
		tex[n] = load("res://assets/stall/%s.png" % n)


func enter(k: String) -> void:
	kind = k
	rw = 576.0 if k == "ranch" else 352.0
	rh = 296.0 if k == "ranch" else 208.0
	items = []
	blocks = [Rect2(0, 0, rw, WALL)]
	animals = []
	spots = []
	fence = []
	if k == "ranch":
		_build_ranch()
	elif k == "coop":
		_item("window", Vector2(40, 18))
		_item("window", Vector2(282, 18))
		_item("nest_row", Vector2(148, 26))
		_item("lantern", Vector2(110, 22))
		_item("lantern", Vector2(232, 22))
		_item("hay_pile", Vector2(10, 150), true)
		_item("hay_bale", Vector2(312, 62), true)
		_item("hay_bale", Vector2(312, 80), true)
		_item("water_trough", Vector2(30, 84), true)
		_item("trough", Vector2(200, 112), true)
		_item("sack", Vector2(320, 164), true)
		_item("bucket", Vector2(88, 64), true)
		spots.append([Rect2(140, 50, 72, 30), "eggs", ""])
		for n in 5:
			_animal("chicken", Rect2(20, 70, 312, 120))
	else:
		_item("window", Vector2(30, 18))
		_item("window", Vector2(160, 18))
		_item("window", Vector2(292, 18))
		_item("lantern", Vector2(100, 22))
		_item("lantern", Vector2(250, 22))
		_item("pitchfork", Vector2(132, 30))
		_item("trough", Vector2(14, 60), true)
		_item("trough", Vector2(58, 60), true)
		_item("milk_can", Vector2(120, 150), true)
		_item("bucket", Vector2(104, 160), true)
		_item("hay_bale", Vector2(150, 62), true)
		_item("hay_bale", Vector2(176, 62), true)
		_item("hay_bale", Vector2(162, 50))
		_item("trough", Vector2(214, 60), true)
		_item("water_trough", Vector2(296, 60), true)
		_item("sack", Vector2(326, 176), true)
		_item("hay_pile", Vector2(200, 172), true)
		# Gatter: Kuhstall links, Schweine und Schafe rechts, Mittelgang frei
		fence = [[Vector2(100, 60), Vector2(100, 130)], [Vector2(206, 60), Vector2(206, 130)], [Vector2(206, 130), Vector2(352, 130)]]
		blocks.append(Rect2(98, 60, 4, 70))
		blocks.append(Rect2(204, 60, 4, 70))
		blocks.append(Rect2(206, 128, 110, 4))
		spots.append([Rect2(210, 76, 60, 26), "feed", ""])
		if bool(g.town.built["barn"]):
			for n in 2:
				_animal("cow", Rect2(14, 84, 80, 40))
		for pen in g.town.pens:
			var pk: String = pen["k"]
			if pk == "pig":
				for n in 2:
					_animal("pig", Rect2(214, 86, 130, 34))
			elif pk == "sheep":
				for n in 2:
					_animal("sheep", Rect2(214, 140, 130, 40))
	spots.append([Rect2(rw * 0.5 - 28.0, rh - 20.0, 56.0, 26.0), "exit", "E - Hinausgehen"])


## Monsterhof: weite Wiese mit Teich, alle gezähmten Monster laufen frei herum (außer dem Begleiter)
var trees: Array = []      # Monsterhof: [Baumbild-Index, lokaler Fußpunkt]
const ALTAR := Vector2(288, 120)
var altar_fx := 0.0


func _build_ranch() -> void:
	blocks = [Rect2(0, 0, rw, WALL), Rect2(24, 196, 92, 56)]
	trees = [[0, Vector2(30, 110)], [3, Vector2(150, 72)], [5, Vector2(330, 70)], [7, Vector2(530, 100)], [2, Vector2(548, 200)],
			[9, Vector2(470, 270)], [4, Vector2(160, 270)], [1, Vector2(420, 72)], [6, Vector2(250, 160)]]
	for tr in trees:
		var fp: Vector2 = tr[1]
		blocks.append(Rect2(fp.x - 6, fp.y - 5, 12, 6))
	# Verschmelzungs-Altar
	blocks.append(Rect2(ALTAR.x - 14, ALTAR.y - 8, 28, 9))
	spots = [[Rect2(ALTAR.x - 26, ALTAR.y - 4, 52, 26), "altar", ""], [Rect2(rw * 0.5 - 28.0, rh - 20.0, 56.0, 26.0), "exit", ""]]
	animals = []
	for n in g.tame.tamed.size():
		if n == g.tame.active:
			continue
		var t: Dictionary = g.tame.tamed[n]
		var zone := Rect2(130, 70, rw - 160, rh - 100)
		var p := zone.position + Vector2(randf() * zone.size.x, randf() * zone.size.y)
		animals.append({"k": "mon", "mk": str(t["k"]), "boss": bool(t["boss"]), "ti": n, "p": p, "to": p, "zone": zone,
				"wait": randf_range(0.5, 3.0), "flip": randf() < 0.5, "ph": randf() * 10.0, "joy": 0.0, "moving": false, "milk": false})


func refresh_ranch() -> void:
	if kind == "ranch":
		_build_ranch()


func _item(n: String, p: Vector2, solid: bool = false) -> void:
	items.append([n, p])
	if solid:
		var t: Texture2D = tex[n]
		var fh := minf(float(t.get_height()) * 0.5, 10.0)
		blocks.append(Rect2(p.x + 1.0, p.y + t.get_height() - fh, t.get_width() - 2.0, fh))


func _animal(k: String, zone: Rect2) -> void:
	var p := zone.position + Vector2(randf() * zone.size.x, randf() * zone.size.y)
	animals.append({"k": k, "p": p, "to": p, "zone": zone, "wait": randf_range(0.5, 3.0), "flip": randf() < 0.5,
			"ph": randf() * 10.0, "joy": 0.0, "moving": false, "milk": k == "cow"})


func center() -> Vector2:
	return ORIGIN + Vector2(rw * 0.5, rh * 0.5)


func spawn() -> Vector2:
	return ORIGIN + Vector2(rw * 0.5, rh - 26.0)


func blocked(p: Vector2) -> bool:
	var l := p - ORIGIN
	if l.x < 8.0 or l.x > rw - 8.0 or l.y < WALL + 2.0 or l.y > rh + 2.0:
		return true
	if l.y > rh - 8.0 and absf(l.x - rw * 0.5) > 24.0:
		return true
	for b in blocks:
		if (b as Rect2).has_point(l):
			return true
	return false


func update(dt: float) -> void:
	altar_fx = maxf(0.0, altar_fx - dt)
	for a in animals:
		a["ph"] = float(a["ph"]) + dt
		a["joy"] = maxf(0.0, float(a["joy"]) - dt)
		var p: Vector2 = a["p"]
		var to: Vector2 = a["to"]
		if p.distance_to(to) > 1.0:
			var sp := 14.0 if a["k"] == "chicken" else (16.0 if a["k"] == "mon" else 9.0)
			var np := p.move_toward(to, sp * dt)
			a["flip"] = to.x < p.x
			a["p"] = np
			a["moving"] = true
		else:
			a["moving"] = false
			a["wait"] = float(a["wait"]) - dt
			if float(a["wait"]) <= 0.0:
				var z: Rect2 = a["zone"]
				a["to"] = z.position + Vector2(randf() * z.size.x, randf() * z.size.y)
				a["wait"] = randf_range(1.5, 5.0)


func _near_animal() -> int:
	var l: Vector2 = g.player - ORIGIN
	var best := -1
	var bd := 22.0
	for n in animals.size():
		var d: float = (animals[n]["p"] as Vector2).distance_to(l)
		if d < bd:
			bd = d
			best = n
	return best


func _spot() -> String:
	var l: Vector2 = g.player - ORIGIN
	for s in spots:
		if (s[0] as Rect2).has_point(l):
			return str(s[1])
	return ""


func hint() -> String:
	var s := _spot()
	if s == "exit":
		return "E - Hinausgehen"
	if s == "altar":
		var pr: Array = g.tame.fuse_pair()
		if pr.is_empty():
			return "Verschmelzungs-Altar: Bring zwei gleiche Monster derselben Stufe mit (max +5)"
		var ta: Dictionary = g.tame.tamed[pr[0]]
		var nl: int = g.tame.lv_of(ta) + 1
		var extra := ""
		if nl == 2 or nl == 4:
			extra = " · neue Fähigkeit!"
		elif nl == 5:
			extra = " · Meisterfähigkeit %s!" % g.tame.ULTS[ta["perk"]][0]
		return "E - Verschmelzen: 2x %s → %s +%d%s" % [g.tame.label(ta), str(ta["name"]), nl, extra]
	if s == "eggs":
		return ("E - Eier einsammeln (%d)" % eggs) if eggs > 0 else "Nester leer - morgen gibt es neue Eier"
	if s == "feed":
		var hungry := 0
		for pen in g.town.pens:
			if not bool(pen["fed"]):
				hungry += 1
		return ("E - Futterraufe: %d Weiden füttern (je 3 Feldfrüchte)" % hungry) if hungry > 0 else "Alle Weiden sind satt"
	var na := _near_animal()
	if kind == "ranch":
		if na >= 0:
			var mt: Dictionary = g.tame.tamed[int(animals[na]["ti"])]
			return "%s · %s   E - als Begleiter mitnehmen" % [g.tame.label(mt), _perk_names(mt)]
		if g.tame.active >= 0:
			var ct: Dictionary = g.tame.tamed[g.tame.active]
			return "Dein Begleiter: %s (%s) · Sprich ein Monster an, um zu tauschen" % [g.tame.label(ct), _perk_names(ct)]
		return "Monsterhof: %d Monster · Sprich eins an, damit es dich begleitet" % g.tame.tamed.size()
	if na >= 0:
		var a: Dictionary = animals[na]
		if a["k"] == "cow" and milk > 0:
			return "E - Kuh melken"
		return "E - %s streicheln" % {"chicken": "Huhn", "cow": "Kuh", "pig": "Schwein", "sheep": "Schaf"}[a["k"]]
	return ""


func _perk_names(t: Dictionary) -> String:
	var names: Array = []
	for pk in g.tame.perks_of(t):
		names.append(str(g.tame.PERKS[pk][0]))
	if g.tame.lv_of(t) >= g.tame.MAX_LV:
		names.append("★ " + str(g.tame.ULTS[t["perk"]][0]))
	return ", ".join(names)


func interact() -> void:
	var s := _spot()
	if s == "altar":
		var res: Dictionary = g.tame.fuse()
		if res.is_empty():
			g._say("Für den Altar brauchst du zwei gleiche Monster derselben Stufe")
			return
		altar_fx = 1.6
		_build_ranch()
		var ap := ORIGIN + ALTAR
		g._play("powerup", -2.0, 0.9)
		g._play("cz_gift_love", -6.0, 1.2)
		g._ring(ap + Vector2(0, -10), Color(1.0, 0.55, 0.95), 0.8, 4.0, 50.0)
		g._ring(ap + Vector2(0, -10), Color(1.0, 0.9, 0.5), 0.6, 3.0, 30.0)
		g._burst(ap + Vector2(0, -18), "sparkle")
		g.vfx.add("gp_crown", ap + Vector2(0, -34), Color(1, 1, 1, 1), 0.8)
		var lv: int = g.tame.lv_of(res)
		var msg := "%s ist jetzt %s!" % [str(res["name"]), g.tame.label(res)]
		if lv == 2 or lv == 4:
			msg += " Neue Fähigkeit: %s" % g.tame.PERKS[g.tame.perks_of(res)[-1]][0]
		elif lv == 5:
			msg += " MEISTERFÄHIGKEIT: %s - %s" % [g.tame.ULTS[res["perk"]][0], g.tame.ULTS[res["perk"]][1]]
		g._say(msg)
		# das neue Monster erscheint am Altar
		for a in animals:
			if g.tame.tamed[int(a["ti"])] == res:
				a["p"] = ALTAR + Vector2(0, 16)
				a["to"] = a["p"]
				a["joy"] = 2.0
				a["wait"] = 2.5
		return
	if s == "exit":
		g.leave_stall()
		return
	if s == "eggs":
		if eggs <= 0:
			g._say("Die Hühner legen über Nacht neue Eier")
			return
		g.forage["frischei"] = int(g.forage.get("frischei", 0)) + eggs
		g._say("%d frische Eier eingesammelt" % eggs)
		g._play("harvest", -4.0, 1.2)
		for k in mini(eggs, 6):
			g._burst(ORIGIN + Vector2(156.0 + k * 9.0, 46.0), "sparkle")
		eggs = 0
		return
	if s == "feed":
		var n := 0
		for k in g.town.pens.size():
			if not bool(g.town.pens[k]["fed"]):
				g.feed_pen(k)
				if bool(g.town.pens[k]["fed"]):
					n += 1
		if n > 0:
			g._burst(ORIGIN + Vector2(240, 80), "sparkle")
			for a in animals:
				if a["k"] != "cow":
					a["joy"] = 1.5
					a["to"] = Vector2(240.0 + randf_range(-20, 20), 96.0 + randf_range(-4, 8)) if a["k"] == "pig" else a["to"]
		elif g.town.pens.is_empty():
			g._say("Baue zuerst Weiden (Taste P), dann wohnen hier Schweine und Schafe")
		return
	var na := _near_animal()
	if kind == "ranch":
		if na >= 0:
			var ti: int = int(animals[na]["ti"])
			var old: int = g.tame.active
			g.tame.set_active(ti)
			g.tame.cp = ORIGIN + (animals[na]["p"] as Vector2)
			_build_ranch()
			if old >= 0:
				for a2 in animals:
					if int(a2["ti"]) == old:
						a2["p"] = g.tame.cp - ORIGIN
						a2["to"] = a2["p"]
			g._say("%s begleitet dich jetzt!" % g.tame.label(g.tame.tamed[ti]))
			g._play("cz_gift_love", -4.0, 1.1)
			g._burst(g.tame.cp + Vector2(0, -14), "sparkle")
		return
	if na >= 0:
		var a: Dictionary = animals[na]
		a["joy"] = 1.6
		a["to"] = a["p"]
		if a["k"] == "cow" and milk > 0:
			milk -= 1
			a["milk"] = false
			g.forage["milch"] = int(g.forage.get("milch", 0)) + 1
			g._say("Frische Milch gemolken (+1)")
			g._play("water", -6.0, 1.3)
			g._burst(ORIGIN + (a["p"] as Vector2) + Vector2(0, -6), "water")
		else:
			g._play("cz_gift_love", -8.0, 1.2)
			g._burst(ORIGIN + (a["p"] as Vector2) + Vector2(0, -14), "sparkle")
		var pkey := "%s:%d" % [kind, na]
		if not petted.has(pkey):
			petted[pkey] = true
			var have := 0
			for pk2 in petted.keys():
				if str(pk2).begins_with(kind + ":"):
					have += 1
			var need: int = pet_need.get(kind, 99) if kind == "coop" else animals.size()
			if have == need:
				g._say("Alle Tiere sind heute glücklich! Morgen gibt es etwas mehr.")
				g._ring(g.player + Vector2(0, -8), Color(1.0, 0.6, 0.75), 0.6, 3.0, 40.0)


## Tagwechsel: Hühner legen Eier, Kühe geben Milch (wird im Stall eingesammelt)
func daily() -> void:
	var happy_coop := 0
	var happy_barn := 0
	for pk in petted.keys():
		if str(pk).begins_with("coop:"):
			happy_coop += 1
		elif str(pk).begins_with("barn:"):
			happy_barn += 1
	if bool(g.town.built["coop"]):
		eggs = mini(eggs + 3 + (1 if happy_coop >= 5 else 0), 12)
	if bool(g.town.built["barn"]):
		milk = mini(milk + 2, 2) + (1 if happy_barn >= 2 else 0)
	petted = {}
	for a in animals:
		if a["k"] == "cow":
			a["milk"] = true


func lights() -> Array:
	var out: Array = []
	for it in items:
		if it[0] == "lantern":
			out.append([ORIGIN + (it[1] as Vector2) + Vector2(4, 8), 70.0, 1.0, Color(1.0, 0.75, 0.4)])
		elif it[0] == "window":
			out.append([ORIGIN + (it[1] as Vector2) + Vector2(15, 40), 60.0, 0.6, Color(0.9, 0.95, 1.0)])
	return out


# ---------------------------------------------------------------- Zeichnen

func draw_back() -> void:
	var o := ORIGIN
	if kind == "ranch":
		_draw_ranch_back()
		return
	# Umgebung dunkel
	g.draw_rect(Rect2(o - Vector2(400, 300), Vector2(rw + 800, rh + 600)), Color(0.07, 0.05, 0.04))
	# Holzboden mit Streu
	var fl := Color(0.56, 0.4, 0.26) if kind == "barn" else Color(0.6, 0.45, 0.3)
	g.draw_rect(Rect2(o + Vector2(0, WALL), Vector2(rw, rh - WALL)), fl)
	for y in range(int(WALL), int(rh), 8):
		g.draw_rect(Rect2(o.x, o.y + y, rw, 1), fl.darkened(0.18))
		var off := (y / 8) % 3 * 21
		for x in range(off, int(rw), 64):
			g.draw_rect(Rect2(o.x + x, o.y + y, 1, 8), fl.darkened(0.22))
	# Strohhalme auf dem Boden
	for k in 140:
		var sx := fmod(float(k) * 53.7, rw - 4.0)
		var sy := WALL + 4.0 + fmod(float(k) * 31.3, rh - WALL - 8.0)
		var sc := Color(0.93, 0.8, 0.45, 0.85) if k % 3 else Color(0.8, 0.62, 0.3, 0.85)
		g.draw_rect(Rect2(o + Vector2(sx, sy), Vector2(3 if k % 2 else 2, 1)), sc)
	# Rückwand: Holzbretter, Balken
	var wc := Color(0.62, 0.4, 0.25)
	g.draw_rect(Rect2(o, Vector2(rw, WALL)), wc)
	for x in range(0, int(rw), 12):
		g.draw_rect(Rect2(o.x + x, o.y, 1, WALL), wc.darkened(0.25))
		g.draw_rect(Rect2(o.x + x + 1, o.y, 1, WALL), wc.lightened(0.08))
	g.draw_rect(Rect2(o.x, o.y, rw, 6), Color(0.38, 0.23, 0.15))
	g.draw_rect(Rect2(o.x, o.y + 6, rw, 1), Color(0.25, 0.15, 0.1))
	g.draw_rect(Rect2(o.x, o.y + WALL - 4, rw, 4), Color(0.42, 0.26, 0.16))
	g.draw_rect(Rect2(o.x, o.y + WALL, rw, 3), Color(0, 0, 0, 0.25))
	# Seitenwände
	g.draw_rect(Rect2(o.x - 6, o.y, 6, rh + 6), Color(0.36, 0.22, 0.14))
	g.draw_rect(Rect2(o.x + rw, o.y, 6, rh + 6), Color(0.36, 0.22, 0.14))
	# Sonnenstrahlen durch die Fenster
	var night: bool = g.day_time / g.DAY_LENGTH > 0.7
	for it in items:
		if it[0] == "window" and not night:
			var wp: Vector2 = o + (it[1] as Vector2)
			var pts := PackedVector2Array([wp + Vector2(4, 20), wp + Vector2(26, 20), wp + Vector2(60, 120), wp + Vector2(30, 120)])
			g.draw_colored_polygon(pts, Color(1.0, 0.95, 0.75, 0.08 + 0.02 * sin(g.anim_t)))
	# Gatter
	for fe in fence:
		var a: Vector2 = o + (fe[0] as Vector2)
		var b: Vector2 = o + (fe[1] as Vector2)
		var hz: bool = absf(a.y - b.y) < 1.0
		var step := 16.0
		var ln := a.distance_to(b)
		var d := (b - a).normalized()
		var k := 0.0
		while k <= ln:
			var pp := a + d * k
			g.draw_rect(Rect2(pp.x - 1.5, pp.y - 14, 3, 14), Color(0.42, 0.26, 0.16))
			g.draw_rect(Rect2(pp.x - 1.5, pp.y - 14, 3, 1), Color(0.7, 0.5, 0.32))
			k += step
		if hz:
			g.draw_rect(Rect2(a.x, a.y - 11, ln, 2), Color(0.6, 0.4, 0.24))
			g.draw_rect(Rect2(a.x, a.y - 5, ln, 2), Color(0.6, 0.4, 0.24))
		else:
			g.draw_rect(Rect2(a.x - 1, a.y - 14, 2, ln + 2), Color(0.55, 0.36, 0.22))
	# Wanddeko (ohne Tiefensortierung)
	for it in items:
		var n: String = it[0]
		if n in ["window", "lantern", "nest_row", "pitchfork"]:
			_draw_item(it)
	# Eier in den Nestern
	if kind == "coop":
		for k in eggs:
			var slot := k % 3
			var row := k / 3
			var ep: Vector2 = o + Vector2(154.0 + slot * 17.0 + float(row % 2) * 4.0 + float(row) * 1.0, 46.0 - float(row) * 2.0)
			g.draw_rect(Rect2(ep, Vector2(4, 5)), Color(0.98, 0.95, 0.88))
			g.draw_rect(Rect2(ep + Vector2(1, -1), Vector2(2, 1)), Color(0.98, 0.95, 0.88))
			g.draw_rect(Rect2(ep + Vector2(3, 1), Vector2(1, 3)), Color(0.85, 0.8, 0.72))
	# Laternenschein
	for it in items:
		if it[0] == "lantern":
			var lp: Vector2 = o + (it[1] as Vector2) + Vector2(4.5, 8)
			g.draw_circle(lp, 9.0 + sin(g.anim_t * 3.0) * 0.8, Color(1.0, 0.8, 0.4, 0.12))


func _draw_ranch_back() -> void:
	var o := ORIGIN
	g.draw_rect(Rect2(o - Vector2(400, 300), Vector2(rw + 800, rh + 600)), Color(0.12, 0.22, 0.12))
	var gr := Color(0.42, 0.68, 0.3)
	g.draw_rect(Rect2(o, Vector2(rw, rh)), gr)
	# Grasflecken und Halme
	for k in 260:
		var gx := fmod(float(k) * 71.3, rw - 4.0)
		var gy := WALL + fmod(float(k) * 37.9, rh - WALL - 4.0)
		var c := gr.darkened(0.12) if k % 3 == 0 else gr.lightened(0.1)
		var sway := sin(g.anim_t * 1.6 + float(k)) * 0.6
		g.draw_rect(Rect2(o + Vector2(gx, gy), Vector2(1, 3)), c)
		g.draw_rect(Rect2(o + Vector2(gx + 2.0 + sway, gy - 1.0), Vector2(1, 3)), c)
	# Blumen
	var fcols := [Color(1.0, 0.85, 0.3), Color(1.0, 0.5, 0.6), Color(0.7, 0.75, 1.0), Color(1, 1, 1)]
	for k in 40:
		var fx := fmod(float(k) * 113.7 + 30.0, rw - 10.0)
		var fy := WALL + 10.0 + fmod(float(k) * 59.3, rh - WALL - 20.0)
		g.draw_rect(Rect2(o + Vector2(fx, fy), Vector2(2, 2)), fcols[k % 4])
		g.draw_rect(Rect2(o + Vector2(fx, fy + 2), Vector2(1, 2)), Color(0.25, 0.5, 0.2))
	# Hecke hinten mit Bäumen
	g.draw_rect(Rect2(o, Vector2(rw, WALL)), Color(0.2, 0.42, 0.22))
	for x in range(0, int(rw), 18):
		var hh := 10.0 + float((x * 7) % 9)
		g.draw_circle(o + Vector2(x + 9, WALL - 6), 12.0, Color(0.24, 0.5, 0.26))
		g.draw_circle(o + Vector2(x + 7, WALL - 10 - hh * 0.2), 7.0, Color(0.32, 0.6, 0.3))
	g.draw_rect(Rect2(o.x, o.y + WALL, rw, 3), Color(0, 0, 0, 0.18))
	# Teich
	var pc := o + Vector2(70, 224)
	g.draw_set_transform(pc, 0.0, Vector2(1.0, 0.6))
	g.draw_circle(Vector2.ZERO, 50.0, Color(0.3, 0.5, 0.25))
	g.draw_circle(Vector2.ZERO, 46.0, Color(0.25, 0.55, 0.8))
	g.draw_circle(Vector2(-8, -6), 34.0, Color(0.35, 0.65, 0.9))
	g.draw_arc(Vector2.ZERO, 30.0 + fmod(g.anim_t * 8.0, 12.0), 0.0, TAU, 24, Color(1, 1, 1, 0.25), 1.0)
	g.draw_set_transform(Vector2.ZERO)
	# Zaun ringsum
	for x in range(0, int(rw) + 1, 24):
		for yy in [WALL + 2.0, rh]:
			if yy == rh and absf(float(x) - rw * 0.5) < 30.0:
				continue
			g.draw_rect(Rect2(o.x + x - 1.5, o.y + yy - 12.0, 3, 12), Color(0.5, 0.32, 0.18))
	g.draw_rect(Rect2(o.x, o.y + WALL - 7, rw, 2), Color(0.62, 0.42, 0.24))
	for side in [0.0, rw]:
		g.draw_rect(Rect2(o.x + side - 2.0, o.y + WALL, 4, rh - WALL), Color(0.55, 0.36, 0.2))
	# Schild
	var sp := o + Vector2(rw * 0.5 - 40.0, 12.0)
	g.draw_rect(Rect2(sp, Vector2(80, 20)), Color(0.5, 0.32, 0.18))
	g.draw_rect(Rect2(sp + Vector2(2, 2), Vector2(76, 16)), Color(0.72, 0.52, 0.3))
	g.draw_string(g.hud.world_font(), sp + Vector2(0, 14), "Monsterhof", HORIZONTAL_ALIGNMENT_CENTER, 80, 8, Color(0.25, 0.14, 0.08))


## Runder Steinaltar mit Runenkreis und schwebendem Kristall
func _draw_altar() -> void:
	var p := ORIGIN + ALTAR
	var pul := 0.6 + 0.4 * sin(g.anim_t * 2.2)
	var can: bool = not g.tame.fuse_pair().is_empty()
	var rc := Color(1.0, 0.5, 0.95) if can else Color(0.6, 0.6, 0.8)
	g.draw_set_transform(p + Vector2(0, 2), 0.0, Vector2(1.0, 0.42))
	g.draw_circle(Vector2.ZERO, 26.0, Color(0.38, 0.36, 0.42))
	g.draw_circle(Vector2.ZERO, 23.0, Color(0.55, 0.53, 0.6))
	g.draw_arc(Vector2.ZERO, 19.0, 0.0, TAU, 32, Color(rc.r, rc.g, rc.b, 0.5 * pul + altar_fx * 0.3), 1.5)
	for k in 6:
		var a: float = g.anim_t * 0.6 + float(k) * TAU / 6.0
		g.draw_rect(Rect2(Vector2(cos(a), sin(a)) * 19.0 - Vector2(1.5, 1.5), Vector2(3, 3)), Color(rc.r, rc.g, rc.b, 0.7 * pul))
	g.draw_set_transform(Vector2.ZERO)
	# Sockel
	g.draw_rect(Rect2(p.x - 9, p.y - 14, 18, 14), Color(0.3, 0.28, 0.34))
	g.draw_rect(Rect2(p.x - 8, p.y - 13, 16, 12), Color(0.6, 0.58, 0.66))
	g.draw_rect(Rect2(p.x - 8, p.y - 13, 16, 2), Color(0.75, 0.73, 0.8))
	g.draw_rect(Rect2(p.x - 11, p.y - 16, 22, 3), Color(0.45, 0.43, 0.5))
	# Kristall schwebt
	var cy := p.y - 28.0 + sin(g.anim_t * 2.0) * 2.0 - altar_fx * 6.0
	var cpts := PackedVector2Array([Vector2(p.x, cy - 7), Vector2(p.x + 5, cy), Vector2(p.x, cy + 7), Vector2(p.x - 5, cy)])
	g.draw_circle(Vector2(p.x, cy), 9.0 + altar_fx * 8.0, Color(rc.r, rc.g, rc.b, 0.15 * pul + altar_fx * 0.25))
	g.draw_colored_polygon(cpts, rc)
	g.draw_colored_polygon(PackedVector2Array([Vector2(p.x, cy - 7), Vector2(p.x + 5, cy), Vector2(p.x, cy)]), rc.lightened(0.4))
	g.draw_polyline(PackedVector2Array([cpts[0], cpts[1], cpts[2], cpts[3], cpts[0]]), Color(0.2, 0.1, 0.25), 1.0)
	if can:
		for k in 3:
			var ph := fmod(g.anim_t * 0.8 + float(k) * 0.33, 1.0)
			g.draw_rect(Rect2(p.x - 6.0 + float(k) * 6.0, p.y - 12.0 - ph * 26.0, 1, 2), Color(1, 0.8, 1, 1.0 - ph))


func _draw_item(it: Array) -> void:
	var t: Texture2D = tex[it[0]]
	var p: Vector2 = ORIGIN + (it[1] as Vector2)
	if it[0] == "lantern":
		g.draw_line(p + Vector2(4.5, -18), p + Vector2(4.5, 0), Color(0.25, 0.18, 0.15), 1.0)
		g.draw_texture(t, p + Vector2(sin(g.anim_t * 1.3) * 0.5, 0))
		return
	g.draw_texture(t, p)


## Tiere und Bodenmöbel für die Tiefensortierung: [y, Art, Index]
func collect(ents: Array) -> void:
	for n in items.size():
		var nm: String = items[n][0]
		if nm in ["window", "lantern", "nest_row", "pitchfork"]:
			continue
		var t: Texture2D = tex[nm]
		ents.append([ORIGIN.y + (items[n][1] as Vector2).y + t.get_height(), 1, n])
	for n in animals.size():
		ents.append([ORIGIN.y + (animals[n]["p"] as Vector2).y, 2, n])
	if g.tame.active >= 0:
		ents.append([g.tame.cp.y, 3, 0])
	if kind == "ranch":
		ents.append([ORIGIN.y + ALTAR.y, 5, 0])
		for n in trees.size():
			ents.append([ORIGIN.y + (trees[n][1] as Vector2).y, 4, n])


func draw_ent(kind_id: int, n: int) -> void:
	if kind_id == 1:
		_draw_item(items[n])
		return
	if kind_id == 3:
		g.tame.draw_comp()
		return
	if kind_id == 5:
		_draw_altar()
		return
	if kind_id == 4:
		var tt: Texture2D = g.TEX_FTREE[int(trees[n][0]) % g.TEX_FTREE.size()]
		var tp: Vector2 = ORIGIN + (trees[n][1] as Vector2)
		g.draw_set_transform(tp, 0.0, Vector2(1.0, 0.35))
		g.draw_circle(Vector2.ZERO, 14.0, Color(0, 0, 0, 0.22))
		g.draw_set_transform(Vector2.ZERO)
		g.draw_texture(tt, tp - Vector2(tt.get_width() * 0.5, tt.get_height() - 2.0))
		return
	var a: Dictionary = animals[n]
	if a["k"] == "mon":
		var mp: Vector2 = ORIGIN + (a["p"] as Vector2)
		var mtt: Dictionary = g.tame.tamed[int(a["ti"])]
		g.tame.draw_monster(g, str(a["mk"]), bool(a["boss"]), mp, bool(a["flip"]), bool(a["moving"]), float(a["ph"]), 0.0, g.tame.lv_of(mtt))
		g.tame.draw_stars(g, mp + Vector2(0, -34 if not bool(a["boss"]) else -42), g.tame.lv_of(mtt), float(a["ph"]))
		var l: Vector2 = g.player - ORIGIN
		if l.distance_to(a["p"]) < 26.0:
			var mt: Dictionary = g.tame.tamed[int(a["ti"])]
			var nm: String = g.tame.label(mt)
			var f: Font = g.hud.world_font()
			g.draw_string(f, mp + Vector2(-60, -40), nm, HORIZONTAL_ALIGNMENT_CENTER, 120, 8, Color(0, 0, 0, 0.6))
			g.draw_string(f, mp + Vector2(-60, -41), nm, HORIZONTAL_ALIGNMENT_CENTER, 120, 8, Color(1.0, 0.85, 0.4) if bool(mt["boss"]) else Color(1, 1, 1))
		return
	var t: Texture2D = {"chicken": g.TEX_CHICKEN, "cow": g.TEX_COW, "pig": g.TEX_PIG, "sheep": g.TEX_SHEEP}[a["k"]]
	var p: Vector2 = ORIGIN + (a["p"] as Vector2)
	var f := int(float(a["ph"]) * (8.0 if bool(a["moving"]) else 3.0)) % 4
	var hop := 0.0
	if float(a["joy"]) > 0.0:
		hop = -absf(sin(float(a["ph"]) * 12.0)) * 3.0
	g.draw_set_transform(p, 0.0, Vector2(1.0, 0.35))
	g.draw_circle(Vector2.ZERO, 9.0 if a["k"] != "chicken" else 5.0, Color(0, 0, 0, 0.22))
	g.draw_set_transform(p.round() + Vector2(0, hop), 0.0, Vector2(-1.0 if bool(a["flip"]) else 1.0, 1.0))
	g.draw_texture_rect_region(t, Rect2(-16, -28, 32, 32), Rect2(f * 32, 0, 32, 32))
	g.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if float(a["joy"]) > 0.0 and g.folk != null:
		var ef := int(float(a["ph"]) * 6.0) % 3
		g.draw_texture_rect_region(g.folk.emote_tex, Rect2(p + Vector2(-7, -40 + hop), Vector2(14, 14)), Rect2((24 + ef) * 32, 0, 32, 32))
	if a["k"] == "cow" and milk > 0:
		var bob := sin(g.anim_t * 3.0 + float(n)) * 1.5
		g.draw_rect(Rect2(p + Vector2(-2, -36 + bob), Vector2(5, 6)), Color(0.98, 0.98, 1.0, 0.95))
		g.draw_rect(Rect2(p + Vector2(-2, -37 + bob), Vector2(5, 1)), Color(0.6, 0.7, 0.85))


func draw_front() -> void:
	var o := ORIGIN
	# Vorderkante mit Tor
	var fy := o.y + rh
	var gap := 24.0
	g.draw_rect(Rect2(o.x - 6, fy, rw * 0.5 - gap + 6, 8), Color(0.36, 0.22, 0.14))
	g.draw_rect(Rect2(o.x + rw * 0.5 + gap, fy, rw * 0.5 - gap + 6, 8), Color(0.36, 0.22, 0.14))
	g.draw_rect(Rect2(o.x + rw * 0.5 - gap, fy + 2, gap * 2, 6), Color(0.95, 0.85, 0.55, 0.25))
