extends RefCounted
## Werkhof neben dem Händler: Maschinen aus dem Factory-Paket verarbeiten Ernte zu wertvolleren Waren.
## Backofen: Weizen -> Brot. Konservenfabrik: Gemüse -> Konserve. Alchemie-Labor: Pilze + Juwel -> Trank.

var g
var tex: Dictionary = {}

const AREA := Rect2i(58, 23, 26, 5)
const MACHINES := {
	"ofen": {"name": "Backofen", "pos": Vector2(1000, 27 * 16 + 4), "coins": 150, "wood": 15, "stone": 20,
		"desc": "Backt aus 1 Weizen ein Bauernbrot (Verkauf 130 Münzen). Dauert 40 Sekunden.",
		"fw": 64, "fh": 64, "n": 7, "sc": 0.62, "time": 40.0, "out": "brot"},
	"konserve": {"name": "Konservenfabrik", "pos": Vector2(1064, 27 * 16 + 6), "coins": 350, "wood": 20, "stone": 30,
		"desc": "Macht aus 5 Karotten, Radieschen, Kartoffeln oder Kohl eine Konserve (Verkauf 120 Münzen). Dauert 60 Sekunden.",
		"fw": 128, "fh": 128, "n": 10, "sc": 0.42, "time": 60.0, "out": "konserve"},
	"labor": {"name": "Alchemie-Labor", "pos": Vector2(1118, 27 * 16 + 6), "coins": 500, "wood": 10, "stone": 40,
		"desc": "Braut aus 2 Pilzen und 1 Juwel einen zufälligen Trank für die Höhle. Dauert 50 Sekunden.",
		"fw": 101, "fh": 133, "n": 6, "sc": 0.36, "time": 50.0, "out": "trank"},
	# Hof-Verarbeitung (Farm Craft, World of Solaria): Einzelbilder, "fw" = 0
	"webstuhl": {"name": "Nähtisch", "pos": Vector2(946, 27 * 16 + 6), "coins": 300, "wood": 25, "stone": 0,
		"desc": "Näht aus 3 Wolle einen Stoffballen (Verkauf 160 Münzen). Dauert 45 Sekunden.",
		"fw": 0, "sc": 1.0, "time": 45.0, "out": "stoff"},
	"kaese": {"name": "Käserei", "pos": Vector2(1276, 27 * 16 + 6), "coins": 250, "wood": 15, "stone": 10,
		"desc": "Macht aus 2 Milch einen Käse (Verkauf 85 Münzen). Dauert 40 Sekunden.",
		"fw": 0, "sc": 1.0, "time": 40.0, "out": "kaese"},
	"kompost": {"name": "Komposter", "pos": Vector2(1308, 27 * 16 + 6), "coins": 120, "wood": 20, "stone": 0,
		"desc": "Macht aus 3 Feldfrüchten 2 Dünger. Dünger aufs gepflügte Feld (Taste T): wächst schneller und bringt mehr Ernte.",
		"fw": 0, "sc": 1.0, "time": 30.0, "out": "duenger"},
}
const ORDER := ["ofen", "konserve", "labor", "webstuhl", "kaese", "kompost"]

## Zustand je Maschine: {"built": bool, "t": Restzeit, "ready": bool}
var state: Dictionary = {}


func setup(game) -> void:
	g = game
	for k in ["ofen", "konserve", "labor", "dampf", "tank"]:
		tex[k] = load("res://assets/factory/%s.png" % k)
	tex["webstuhl"] = load("res://assets/factory/naehtisch.png")
	tex["kaese"] = load("res://assets/factory/butterfass.png")
	tex["kompost"] = load("res://assets/factory/kompost.png")
	tex["i_webstuhl"] = load("res://assets/items/stoff.png")
	tex["i_kaese"] = load("res://assets/items/kaese_gouda.png")
	tex["i_kompost"] = load("res://assets/items/duenger.png")
	tex["i_ofen"] = load("res://assets/food/07_bread.png")
	tex["i_konserve"] = load("res://assets/ui3/rpg_cargo_bag.png")
	tex["i_labor"] = load("res://assets/ui3/potion_blue.png")
	for id in ORDER:
		state[id] = {"built": false, "t": 0.0, "ready": false}


func any_built() -> bool:
	for id in ORDER:
		if bool(state[id]["built"]):
			return true
	return false


func build(id: String) -> void:
	state[id]["built"] = true
	# Platz frei machen: Streugut im Werkhof entfernen
	var n: int = g.decor.size() - 1
	while n >= 0:
		var dp: Vector2 = g.decor[n]["p"]
		var tp := Vector2i(floori(dp.x / 16.0), floori(dp.y / 16.0))
		if AREA.has_point(tp) and not ["box", "stove", "shop"].has(str(g.decor[n]["k"])):
			g._remove_decor(n)
		n -= 1
	apply_solid()


func apply_solid() -> void:
	for id in ORDER:
		if not bool(state[id]["built"]):
			continue
		var p: Vector2 = MACHINES[id]["pos"]
		var tx := floori(p.x / 16.0)
		var ty := floori(p.y / 16.0)
		for dx in range(-1, 2):
			var i: int = (ty - 1) * g.W + tx + dx
			if i >= 0 and i < g.solid.size():
				g.solid[i] = true


func update(delta: float) -> void:
	for id in ORDER:
		var st: Dictionary = state[id]
		if not bool(st["built"]) or bool(st["ready"]) or float(st["t"]) <= 0.0:
			continue
		st["t"] = float(st["t"]) - delta
		if float(st["t"]) <= 0.0:
			st["t"] = 0.0
			st["ready"] = true
			if g.area == "farm" and (MACHINES[id]["pos"] as Vector2).distance_to(g.player) < 300.0:
				g._play("powerup", -18.0)


func near(p: Vector2) -> String:
	if g.area != "farm" or g.indoor:
		return ""
	for id in ORDER:
		if bool(state[id]["built"]) and (MACHINES[id]["pos"] as Vector2).distance_to(p) < 28.0:
			return id
	return ""


func hint(id: String) -> String:
	var st: Dictionary = state[id]
	var nm: String = MACHINES[id]["name"]
	if bool(st["ready"]):
		return "%s: fertig - abholen" % nm
	if float(st["t"]) > 0.0:
		return "%s arbeitet ... %d s" % [nm, ceili(float(st["t"]))]
	return "%s befüllen" % nm


## Günstigste Gemüsesorte mit mindestens n Stück
func _veg(n: int) -> String:
	for key in ["karotte", "radieschen", "kartoffel", "kohl"]:
		if int(g.harvest_inv.get(key, 0)) >= n:
			return key
	return ""


func interact(id: String) -> void:
	var st: Dictionary = state[id]
	var m: Dictionary = MACHINES[id]
	var p: Vector2 = m["pos"]
	if bool(st["ready"]):
		st["ready"] = false
		match id:
			"ofen":
				g.forage["brotlaib"] = int(g.forage.get("brotlaib", 0)) + 1
				g._say("Frisches Bauernbrot! (Beim Händler 130 Münzen)")
			"konserve":
				g.forage["konserve"] = int(g.forage.get("konserve", 0)) + 1
				g._say("Eine Gemüsekonserve! (Beim Händler 120 Münzen)")
			"webstuhl":
				g.forage["stoff"] = int(g.forage.get("stoff", 0)) + 1
				g._say("Ein Stoffballen! (Beim Händler 160 Münzen)")
			"kaese":
				g.forage["kaese"] = int(g.forage.get("kaese", 0)) + 1
				g._say("Ein Laib Käse! (Beim Händler 85 Münzen)")
			"kompost":
				g.duenger += 2
				g._say("2 Dünger fertig! Mit T aufs gepflügte Feld streuen.")
			"labor":
				var pk: String = g.POTION_ORDER[randi() % 3]
				g.potions[pk] = int(g.potions[pk]) + 1
				g._say("%s gebraut!" % g.POTIONS[pk]["name"])
		g._play("coin", -12.0)
		g._stat_add("verarbeitet", 1)
		for k in 10:
			g._puff(p + Vector2(0, -16), Color(1.0, 0.9, 0.5), Vector2(randf_range(-30, 30), randf_range(-50, -10)), 0.7, 1.5, -1.5)
		return
	if float(st["t"]) > 0.0:
		g._say(hint(id))
		return
	var ok := false
	match id:
		"ofen":
			if int(g.harvest_inv.get("weizen", 0)) >= 1:
				g.harvest_inv["weizen"] = int(g.harvest_inv["weizen"]) - 1
				ok = true
			else:
				g._say("Der Backofen braucht 1 Weizen")
		"konserve":
			var vk := _veg(5)
			if vk != "":
				g.harvest_inv[vk] = int(g.harvest_inv[vk]) - 5
				g._say("5x %s kommen in die Konservenfabrik" % g.CROPS[vk]["name"])
				ok = true
			else:
				g._say("Die Konservenfabrik braucht 5 Karotten, Radieschen, Kartoffeln oder Kohl")
		"webstuhl":
			if int(g.forage.get("wolle", 0)) >= 3:
				g.forage["wolle"] = int(g.forage["wolle"]) - 3
				ok = true
			else:
				g._say("Der Nähtisch braucht 3 Wolle (Schafweide im Baumodus)")
		"kaese":
			if int(g.forage.get("milch", 0)) >= 2:
				g.forage["milch"] = int(g.forage["milch"]) - 2
				ok = true
			else:
				g._say("Die Käserei braucht 2 Milch")
		"kompost":
			var have := 0
			for key in g.CROP_KEYS:
				if not g.is_egg(key):
					have += int(g.harvest_inv.get(key, 0))
			if have >= 3:
				var need := 3
				while need > 0:
					var best := ""
					for key in g.CROP_KEYS:
						if not g.is_egg(key) and int(g.harvest_inv.get(key, 0)) > 0 and (best == "" or int(g.CROPS[key]["sell"]) < int(g.CROPS[best]["sell"])):
							best = key
					g.harvest_inv[best] = int(g.harvest_inv[best]) - 1
					need -= 1
				ok = true
			else:
				g._say("Der Komposter braucht 3 Feldfrüchte (die günstigsten werden genommen)")
		"labor":
			if int(g.forage.get("pilz", 0)) >= 2 and int(g.forage.get("juwel", 0)) >= 1:
				g.forage["pilz"] = int(g.forage["pilz"]) - 2
				g.forage["juwel"] = int(g.forage["juwel"]) - 1
				ok = true
			else:
				g._say("Das Labor braucht 2 Pilze und 1 Juwel")
	if ok:
		st["t"] = float(m["time"])
		g._play("stone", -8.0, 1.6)
		g.vfx.add("bubbles", p + Vector2(0, -14), Color(0.6, 1.0, 0.9), 0.6)
	else:
		g._play("nope", -8.0)


func build_items() -> Array:
	var out: Array = []
	for id in ORDER:
		var m: Dictionary = MACHINES[id]
		var done: bool = bool(state[id]["built"])
		out.append({"kind": "machine", "key": id, "icon": "ui3:rpg_hammer", "label": str(m["name"]) + (" (gebaut)" if done else ""),
				"desc": "Werkhof neben dem Händler. " + str(m["desc"]), "coins": 0 if done else int(m["coins"]),
				"wood": 0 if done else int(m["wood"]), "stone": 0 if done else int(m["stone"]), "maxed": done})
	return out


func collect(view: Rect2, ents: Array) -> void:
	if g.area != "farm" or g.indoor:
		return
	for n in ORDER.size():
		var id: String = ORDER[n]
		var p: Vector2 = MACHINES[id]["pos"]
		if bool(state[id]["built"]) and view.grow(60.0).has_point(p):
			ents.append([p.y, 18, n])
	if any_built():
		var dp := Vector2(1212, 27 * 16 + 6)
		if view.grow(80.0).has_point(dp):
			ents.append([dp.y, 18, 10])


func draw(n: int) -> void:
	var t: float = g.anim_t
	if n == 10:
		# Dampfgenerator und Tank als Kulisse, Rauch steigt auf
		var dp := Vector2(1212, 27 * 16 + 6)
		var dt: Texture2D = tex["dampf"]
		var f := int(t * 8.0) % 7
		_shadow(dp, 26.0)
		g.draw_texture_rect_region(dt, Rect2(dp - Vector2(151, 120) * 0.34, Vector2(151, 133) * 0.34), Rect2(f * 151, 0, 151, 133))
		var tt: Texture2D = tex["tank"]
		_shadow(dp + Vector2(30, 2), 16.0)
		g.draw_texture_rect(tt, Rect2(dp + Vector2(30, 2) - Vector2(52, 90) * 0.36, Vector2(104, 99) * 0.36), false)
		if randf() < 0.08:
			g._puff(dp + Vector2(-8, -38), Color(0.85, 0.85, 0.9, 0.5), Vector2(randf_range(-4, 4), -18), 1.6, 2.0, 3.0)
		return
	var id: String = ORDER[n]
	var m: Dictionary = MACHINES[id]
	var st: Dictionary = state[id]
	var p: Vector2 = m["pos"]
	var working: bool = float(st["t"]) > 0.0
	if int(m["fw"]) == 0:
		var it: Texture2D = tex[id]
		var isz := it.get_size()
		_shadow(p, isz.x * 0.45)
		var sh2 := Vector2(roundf(sin(t * 30.0)) * 0.5, 0) if working else Vector2.ZERO
		var ip0 := p - Vector2(isz.x * 0.5, isz.y - 2) + sh2
		g.ol_tex(it, ip0)
		g.draw_texture(it, ip0)
		_progress(id, p, isz.y, working)
		return
	var fw: int = m["fw"]
	var fh: int = m["fh"]
	var sc: float = m["sc"]
	var fr := int(t * 10.0) % int(m["n"]) if working else 0
	_shadow(p, fw * sc * 0.45)
	var shake := Vector2(roundf(sin(t * 40.0)) * 0.5, 0) if working else Vector2.ZERO
	g.draw_texture_rect_region(tex[id], Rect2(p - Vector2(fw * 0.5, fh - 6) * sc + shake, Vector2(fw, fh) * sc), Rect2(fr * fw, 0, fw, fh))
	if working:
		if randf() < 0.1:
			g._puff(p + Vector2(randf_range(-6, 6), -fh * sc + 6), Color(0.8, 0.8, 0.85, 0.5), Vector2(0, -16), 1.2, 1.6, 2.0)
		# Fortschrittsbalken
		var k: float = 1.0 - float(st["t"]) / float(m["time"])
		var br := Rect2(p.x - 14, p.y - fh * sc - 6, 28, 4)
		g.draw_rect(br, Color(0.05, 0.07, 0.12, 0.8))
		g.draw_rect(Rect2(br.position + Vector2(1, 1), Vector2(26 * k, 2)), Color(0.4, 1.0, 0.85))
	elif bool(st["ready"]):
		var bob := sin(t * 4.0) * 2.0
		var ip := p + Vector2(0, -fh * sc - 10 + bob)
		g.draw_circle(ip, 8.0, Color(1.0, 0.9, 0.4, 0.3 + 0.2 * sin(t * 6.0)))
		var icon: Texture2D = tex["i_" + id]
		g.draw_texture_rect(icon, Rect2(ip - Vector2(7, 7), Vector2(14, 14)), false)


func _progress(id: String, p: Vector2, hh: float, working: bool) -> void:
	var st: Dictionary = state[id]
	var m: Dictionary = MACHINES[id]
	var t: float = g.anim_t
	if working:
		if randf() < 0.06:
			g._puff(p + Vector2(randf_range(-4, 4), -hh), Color(0.9, 0.9, 0.9, 0.5), Vector2(0, -14), 1.0, 1.2, 1.6)
		var k: float = 1.0 - float(st["t"]) / float(m["time"])
		var br := Rect2(p.x - 12, p.y - hh - 7, 24, 4)
		g.draw_rect(br, Color(0.05, 0.07, 0.12, 0.8))
		g.draw_rect(Rect2(br.position + Vector2(1, 1), Vector2(22 * k, 2)), Color(0.4, 1.0, 0.85))
	elif bool(st["ready"]):
		var ip := p + Vector2(0, -hh - 10 + sin(t * 4.0) * 2.0)
		g.draw_circle(ip, 8.0, Color(1.0, 0.9, 0.4, 0.3 + 0.2 * sin(t * 6.0)))
		g.draw_texture_rect(tex["i_" + id], Rect2(ip - Vector2(7, 7), Vector2(14, 14)), false)


func _shadow(p: Vector2, r: float) -> void:
	g.draw_set_transform(p, 0.0, Vector2(1.0, 0.35))
	g.draw_circle(Vector2.ZERO, r, Color(0, 0, 0, 0.25))
	g.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func lights() -> Array:
	var out: Array = []
	for id in ORDER:
		var st: Dictionary = state[id]
		if bool(st["built"]):
			if int(MACHINES[id]["fw"]) == 0:
				continue
			var c := Color(1.0, 0.55, 0.2) if id == "ofen" else (Color(0.4, 0.9, 1.0) if id == "labor" else Color(0.9, 0.9, 1.0))
			out.append([(MACHINES[id]["pos"] as Vector2) + Vector2(0, -14), 56.0 if float(st["t"]) > 0.0 else 36.0, 0.9, c])
	return out


func save() -> Dictionary:
	return state.duplicate(true)


func load_state(d: Dictionary) -> void:
	for id in ORDER:
		if d.has(id):
			var e: Dictionary = d[id]
			state[id] = {"built": bool(e.get("built", false)), "t": float(e.get("t", 0.0)), "ready": bool(e.get("ready", false))}
	apply_solid()
