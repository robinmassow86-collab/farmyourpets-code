extends RefCounted
## Feine Umgebungsdetails: Fußspuren, Frösche und Seerosen, Fliegen, Motten an Laternen, Teich-Glühwürmchen,
## Laub am Boden (Herbst) sowie herunterfallende Dinge (Schnee, Tannenzapfen, Obst, Beeren).

var g
var rng := RandomNumberGenerator.new()
var prints: Array = []
var last_print := Vector2.ZERO
var side := 1.0
var frogs: Array = []
var pads: Array = []
var falls: Array = []
var ponds: Array = []
var inited := false
var flat: Dictionary = {}
var t := 0.0


func _init_world() -> void:
	inited = true
	ponds = []
	for p in g.PONDS:
		ponds.append(p)
	for p in g.town.ponds:
		ponds.append(p)
	for pi in ponds.size():
		var pd: Array = ponds[pi]
		var rx := float(pd[2])
		var n := clampi(int(rx * 0.5), 1, 3)
		for k in n:
			var a := rng.randf() * TAU
			var fp := Vector2((float(pd[0]) + 0.5 + cos(a) * (rx + 0.9)) * 16.0, (float(pd[1]) + 0.5 + sin(a) * (float(pd[3]) + 0.9)) * 16.0)
			frogs.append({"p": fp, "home": fp, "pond": pi, "z": 0.0, "st": "sit", "w": rng.randf_range(1.0, 5.0), "a": 1.0,
					"v": Vector2.ZERO, "ph": rng.randf() * 6.0, "flip": rng.randf() < 0.5})
		for k in int(rx * 0.8) + 2:
			var a2 := rng.randf() * TAU
			var rr := sqrt(rng.randf()) * 0.78
			pads.append({"p": Vector2((float(pd[0]) + 0.5 + cos(a2) * rr * rx) * 16.0, (float(pd[1]) + 0.5 + sin(a2) * rr * float(pd[3])) * 16.0),
					"s": rng.randf_range(0.8, 1.3), "fl": rng.randf() < 0.35})


func _is_land(p: Vector2) -> bool:
	var tx := floori(p.x / 16.0)
	var ty := floori(p.y / 16.0)
	if tx < 1 or ty < 1 or tx >= g.W - 1 or ty >= g.H - 1:
		return false
	var i: int = ty * g.W + tx
	return g.ground[i] != g.G_WATER and not g.solid[i]


# ---------------------------------------------------------------- Update

func update(delta: float) -> void:
	t += delta
	if not inited and g.town.ponds.size() > 0:
		_init_world()
	if g.indoor or g.dun or (g.area == "glass" or g.area == "stall" or g.area == "wild"):
		prints.clear()
		falls.clear()
		return
	_update_prints(delta)
	_update_frogs(delta)
	_update_falls(delta)
	_update_leafpiles(delta)


func _update_prints(delta: float) -> void:
	for n in range(prints.size() - 1, -1, -1):
		prints[n]["t"] = float(prints[n]["t"]) - delta * (3.0 if g.is_rainy() else 1.0)
		if float(prints[n]["t"]) <= 0.0:
			prints.remove_at(n)
	if not g.moving or g.jump_t > 0.0 or g.riding:
		return
	var p: Vector2 = g.player
	if p.distance_to(last_print) < 8.0:
		return
	var dir := (p - last_print).normalized()
	if last_print == Vector2.ZERO or p.distance_to(last_print) > 40.0:
		dir = g.face
	last_print = p
	side = -side
	var perp := Vector2(-dir.y, dir.x)
	var pos := p + perp * side * 2.5 + Vector2(0, -1)
	var tx := floori(p.x / 16.0)
	var ty := floori(p.y / 16.0)
	if tx < 0 or ty < 0 or tx >= g.W or ty >= g.H:
		return
	var gr: int = g.ground[ty * g.W + tx]
	if gr == g.G_WATER:
		return
	var kind := "grass"
	var life := 12.0
	if g.season == 3:
		kind = "snow"
		life = 45.0
	elif gr == g.G_PATH:
		kind = "dust"
		life = 14.0
	elif g.tiles[ty * g.W + tx] != g.S_GRASS:
		kind = "soil"
		life = 20.0
	prints.append({"p": pos, "t": life, "life": life, "k": kind, "ang": dir.angle(), "r": rng.randi() % 3})
	if prints.size() > 160:
		prints.pop_front()
	# kleine Partikel je Jahreszeit
	if gr != g.G_PATH and rng.randf() < 0.5:
		if g.season == 2:
			var lc: Array = [Color(0.95, 0.55, 0.15), Color(0.85, 0.3, 0.12), Color(0.95, 0.78, 0.25)]
			g._puff(p + Vector2(rng.randf_range(-4, 4), -2), lc[rng.randi() % 3], Vector2(rng.randf_range(-14, 14), rng.randf_range(-22, -8)), 0.7, 1.0, -0.8)
		elif g.season == 3:
			g._puff(p + Vector2(rng.randf_range(-4, 4), -1), Color(1, 1, 1, 0.9), Vector2(rng.randf_range(-12, 12), rng.randf_range(-16, -6)), 0.55, 1.2, -1.0)
		elif g.season == 0 and rng.randf() < 0.4:
			g._puff(p + Vector2(rng.randf_range(-4, 4), -2), Color(1.0, 0.85, 0.92), Vector2(rng.randf_range(-10, 10), rng.randf_range(-18, -8)), 0.8, 1.0, -0.8)
		elif g.season == 1 and rng.randf() < 0.3:
			g._puff(p + Vector2(rng.randf_range(-4, 4), -2), Color(0.6, 0.85, 0.35), Vector2(rng.randf_range(-10, 10), rng.randf_range(-16, -6)), 0.5, 1.0, -0.8)


func _update_frogs(delta: float) -> void:
	for f in frogs:
		var active: bool = g.season != 3 and g.area == ("town" if (f["p"] as Vector2).x >= 96.0 * 16.0 else "farm")
		f["a"] = move_toward(float(f["a"]), 1.0 if active else 0.0, delta * 1.5)
		var p: Vector2 = f["p"]
		if f["st"] == "hop":
			f["z"] = float(f["z"]) + delta
			var hl := 0.34
			var k := float(f["z"]) / hl
			f["p"] = p + (f["v"] as Vector2) * delta
			if k >= 1.0:
				f["z"] = 0.0
				f["st"] = "sit"
				f["w"] = rng.randf_range(1.5, 6.0)
				if not _is_land(f["p"]):
					# ins Wasser gesprungen: Wellen, dann am Ufer wieder auftauchen
					f["st"] = "dive"
					f["w"] = rng.randf_range(4.0, 9.0)
					g.wild._ripple(f["p"], 0.8)
		elif f["st"] == "dive":
			f["w"] = float(f["w"]) - delta
			if float(f["w"]) <= 0.0:
				f["p"] = f["home"]
				f["st"] = "sit"
				g.wild._ripple(f["home"], 0.5)
		else:
			f["w"] = float(f["w"]) - delta
			var scared: bool = float(f["a"]) > 0.5 and p.distance_to(g.player) < 40.0 and g.area == ("town" if p.x >= 96.0 * 16.0 else "farm")
			if scared or float(f["w"]) <= 0.0:
				var pd: Array = ponds[int(f["pond"])]
				var cen := Vector2((float(pd[0]) + 0.5) * 16.0, (float(pd[1]) + 0.5) * 16.0)
				var dirv: Vector2
				if scared:
					dirv = (cen - p).normalized() * 14.0 if rng.randf() < 0.6 else (p - g.player).normalized() * 12.0
				else:
					dirv = Vector2(rng.randf_range(-12, 12), rng.randf_range(-8, 8))
				f["st"] = "hop"
				f["z"] = 0.0
				f["v"] = dirv / 0.34
				f["flip"] = dirv.x < 0.0


func _update_falls(delta: float) -> void:
	for n in range(falls.size() - 1, -1, -1):
		var d: Dictionary = falls[n]
		var k: String = d["k"]
		if not bool(d["landed"]):
			d["vy"] = float(d["vy"]) + 340.0 * delta
			d["p"] = (d["p"] as Vector2) + Vector2(float(d["vx"]), float(d["vy"])) * delta
			if (d["p"] as Vector2).y >= float(d["gy"]):
				d["p"] = Vector2((d["p"] as Vector2).x, float(d["gy"]))
				if k == "snow":
					for q in 3:
						g._puff(d["p"], Color(1, 1, 1, 0.9), Vector2(rng.randf_range(-16, 16), rng.randf_range(-20, -6)), 0.5, 1.4, -1.5)
					falls.remove_at(n)
					continue
				if int(d["bounce"]) < 1 and k != "apple_x":
					d["bounce"] = int(d["bounce"]) + 1
					d["vy"] = -float(d["vy"]) * 0.35
					d["vx"] = float(d["vx"]) * 0.4
					d["p"] = Vector2((d["p"] as Vector2).x, float(d["gy"]) - 1.0)
				else:
					d["landed"] = true
					d["vx"] = 0.0
					d["rest"] = 26.0 if k != "cone" else 9.0
					g._play("plant", -14.0, 1.8)
		else:
			d["rest"] = float(d["rest"]) - delta
			if (k == "apple" or k == "berry") and (d["p"] as Vector2).distance_to(g.player) < 13.0:
				g.forage["obst"] = int(g.forage["obst"]) + 1
				g._say("Obst aufgesammelt (+1)")
				g._play("harvest", -6.0, 1.2)
				g._stat_add("gesammelt", 1)
				g._burst((d["p"] as Vector2) + Vector2(0, -4), "sparkle")
				g.fxe("fruit", d["p"], 0.7)
				falls.remove_at(n)
				continue
			if float(d["rest"]) <= 0.0:
				falls.remove_at(n)


## Etwas fällt aus einer Krone: kind = cone | apple | berry | snow
func drop(kind: String, from: Vector2, ground_y: float, vx: float = 0.0, col: Color = Color(0.9, 0.15, 0.12)) -> void:
	falls.append({"k": kind, "p": from, "vx": vx, "vy": rng.randf_range(-20.0, 10.0), "gy": ground_y + rng.randf_range(-3.0, 4.0), "landed": false,
			"bounce": 0, "rest": 0.0, "col": col, "ph": rng.randf() * 6.0})


# ---------------------------------------------------------------- Laubhaufen (Herbst)

func _pile_at(tx: int, ty: int) -> bool:
	if g.season != 2 or tx < 2 or ty < 2 or tx >= g.W - 2 or ty >= g.H - 2:
		return false
	var h: int = (tx * 73856093) ^ (ty * 19349663)
	if absi(h) % 61 != 0:
		return false
	var i: int = ty * g.W + tx
	if g.ground[i] != g.G_GRASS or g.solid[i] or g.occ.has(i):
		return false
	if g.area == "farm" and (tx > 95 or ty >= g.FH):
		return false
	return true


func _update_leafpiles(delta: float) -> void:
	for k in flat.keys():
		flat[k] = float(flat[k]) - delta
		if float(flat[k]) <= 0.0:
			flat.erase(k)
	if g.season != 2 or float(g.jump_t) <= 0.0:
		return
	var pt := Vector2i(floori(g.player.x / 16.0), floori(g.player.y / 16.0))
	for dy in range(-1, 2):
		for dx in range(-1, 2):
			var tx: int = pt.x + dx
			var ty: int = pt.y + dy
			var key: int = ty * g.W + tx
			if flat.has(key) or not _pile_at(tx, ty):
				continue
			var c := Vector2(float(tx) * 16.0 + 8.0, float(ty) * 16.0 + 12.0)
			if c.distance_to(g.player) > 11.0:
				continue
			flat[key] = 25.0
			g._play("plant", -8.0, 1.6)
			g._play("step2", -10.0, 0.8)
			var cols: Array = [Color(0.86, 0.36, 0.12), Color(0.93, 0.62, 0.15), Color(0.7, 0.2, 0.1), Color(0.85, 0.75, 0.2)]
			for q in 22:
				g._puff(c + Vector2(rng.randf_range(-6, 6), -4), cols[q % 4], Vector2(rng.randf_range(-34, 34), rng.randf_range(-70, -25)), rng.randf_range(0.7, 1.3), 1.8, -0.6)


func _draw_leafpiles(view: Rect2) -> void:
	if g.season != 2:
		return
	var x0: int = maxi(2, floori(view.position.x / 16.0))
	var x1: int = mini(g.W - 3, ceili(view.end.x / 16.0))
	var y0: int = maxi(2, floori(view.position.y / 16.0))
	var y1: int = mini(g.H - 3, ceili(view.end.y / 16.0))
	var cols: Array = [Color(0.86, 0.36, 0.12), Color(0.93, 0.62, 0.15), Color(0.7, 0.2, 0.1), Color(0.85, 0.75, 0.2)]
	for ty in range(y0, y1 + 1):
		for tx in range(x0, x1 + 1):
			if not _pile_at(tx, ty):
				continue
			var key: int = ty * g.W + tx
			var base := Vector2(float(tx) * 16.0 + 8.0, float(ty) * 16.0 + 13.0)
			var sq: bool = flat.has(key)
			var hgt: int = 4 if sq else 10
			g.draw_rect(Rect2(base.x - 8, base.y - 1, 16, 2), Color(0, 0, 0, 0.18))
			for r in hgt:
				var fr: float = float(r) / float(hgt)
				var w: int = int(round(19.0 * sqrt(maxf(0.0, 1.0 - fr * fr * (0.9 if not sq else 0.6)))))
				var x := int(base.x) - w / 2
				var seg := 0
				while seg < w:
					var sw: int = 2 + ((tx + ty + r + seg) % 2)
					sw = mini(sw, w - seg)
					var hh: int = absi((tx * 31 + ty * 17 + r * 7 + seg * 13) % 11)
					var cc: Color = cols[hh % 4]
					if r == 0:
						cc = cc.darkened(0.3)
					elif r >= hgt - 2:
						cc = cc.lightened(0.12)
					g.draw_rect(Rect2(x + seg, base.y - 1 - r, sw, 1), cc)
					seg += sw
			if not sq:
				g.draw_rect(Rect2(base.x - 2, base.y - hgt - 1, 3, 1), cols[(tx + 1) % 4])
				g.draw_rect(Rect2(base.x + 2, base.y - 4, 1, 1), Color(1, 0.9, 0.5, 0.8))


# ---------------------------------------------------------------- Zeichnen

func draw_ground(view: Rect2) -> void:
	if g.indoor or g.dun or (g.area == "glass" or g.area == "stall" or g.area == "wild"):
		return
	_draw_leafpiles(view)
	# Seerosen
	for pd in pads:
		var p: Vector2 = pd["p"]
		if not view.grow(10).has_point(p) or not _near_ok(p):
			continue
		var sw := sin(g.anim_t * 1.2 + p.x * 0.1) * 0.6
		var pc := Color(0.2, 0.55, 0.28) if g.season != 2 else Color(0.5, 0.5, 0.2)
		if g.season == 3:
			pc = Color(0.7, 0.85, 0.9)
		var s: float = pd["s"]
		g.draw_rect(Rect2(p.x - 3 * s + sw, p.y - 1, 6 * s, 3), pc.darkened(0.3))
		g.draw_rect(Rect2(p.x - 3 * s + sw, p.y - 1.5, 6 * s, 2.5), pc)
		g.draw_rect(Rect2(p.x + sw, p.y - 1.5, 1, 1.5), Color(0.15, 0.4, 0.8, 0.8))
		if bool(pd["fl"]) and g.season != 3:
			g.draw_rect(Rect2(p.x - 1 + sw, p.y - 3, 3, 2), Color(1.0, 0.7, 0.85))
			g.draw_rect(Rect2(p.x + sw, p.y - 4, 1, 1), Color(1.0, 0.95, 0.5))
	# Fußspuren
	for pr in prints:
		var a: float = clampf(float(pr["t"]) / 3.5, 0.0, 1.0)
		var p2: Vector2 = pr["p"]
		if not view.has_point(p2):
			continue
		var kind: String = pr["k"]
		var col := Color(0.12, 0.3, 0.1, 0.35 * a)
		var hi := Color(0.55, 0.8, 0.3, 0.3 * a)
		if kind == "snow":
			col = Color(0.55, 0.65, 0.82, 0.8 * a)
			hi = Color(1, 1, 1, 0.6 * a)
		elif kind == "dust":
			col = Color(0.45, 0.3, 0.18, 0.4 * a)
			hi = Color(0.85, 0.7, 0.5, 0.3 * a)
		elif kind == "soil":
			col = Color(0.25, 0.14, 0.08, 0.5 * a)
			hi = Color(0.6, 0.4, 0.25, 0.3 * a)
		var vert: bool = absf(sin(float(pr["ang"]))) > 0.6
		if vert:
			g.draw_rect(Rect2(p2.x - 1, p2.y - 2, 3, 4), col)
			g.draw_rect(Rect2(p2.x - 1, p2.y - 2, 3, 1), hi)
		else:
			g.draw_rect(Rect2(p2.x - 2, p2.y - 1, 4, 3), col)
			g.draw_rect(Rect2(p2.x - 2, p2.y - 1, 1, 3), hi)
	# Laub am Boden (Herbst) und Schneewehen-Glitzern (Winter)
	if g.season == 2 or g.season == 3:
		_draw_floor_detail(view)
	# Frösche
	for f in frogs:
		var fa: float = f["a"]
		if fa < 0.05 or f["st"] == "dive":
			continue
		var fp: Vector2 = f["p"]
		if not view.grow(8).has_point(fp):
			continue
		_draw_frog(f, fp, fa)


func _near_ok(p: Vector2) -> bool:
	return p.x >= 96.0 * 16.0 if g.area == "town" else p.x < 96.0 * 16.0


func _draw_frog(f: Dictionary, p: Vector2, a: float) -> void:
	var hop := 0.0
	if f["st"] == "hop":
		var k: float = float(f["z"]) / 0.34
		hop = sin(k * PI) * 5.0
	var base := Color(0.3, 0.68, 0.25, a)
	var dark := Color(0.15, 0.4, 0.15, a)
	var pale := Color(0.85, 0.95, 0.6, a)
	var dir := -1.0 if bool(f["flip"]) else 1.0
	g.draw_rect(Rect2(p.x - 3, p.y - 1, 7, 2), Color(0, 0, 0, 0.22 * a))
	var y := p.y - 3.0 - hop
	var breath := sin(g.anim_t * 3.0 + float(f["ph"])) * 0.5
	g.draw_rect(Rect2(p.x - 3, y, 6, 3), base)
	g.draw_rect(Rect2(p.x - 3, y + 2, 6, 1), dark)
	g.draw_rect(Rect2(p.x - 2 + dir, y + 2, 3, 1 + int(breath > 0.2)), pale)
	g.draw_rect(Rect2(p.x - 3 + (1 if dir > 0 else 0), y - 2, 2, 2), base)
	g.draw_rect(Rect2(p.x + 1 - (1 if dir > 0 else 0), y - 2, 2, 2), base)
	g.draw_rect(Rect2(p.x - 2 + (1 if dir > 0 else 0), y - 2, 1, 1), Color(0.05, 0.05, 0.05, a))
	g.draw_rect(Rect2(p.x + 2 - (1 if dir > 0 else 0), y - 2, 1, 1), Color(0.05, 0.05, 0.05, a))
	g.draw_rect(Rect2(p.x - 4 + (1 if dir > 0 else 0), y + 2, 2, 1), dark)
	g.draw_rect(Rect2(p.x + 3 - (1 if dir > 0 else 0), y + 2, 2, 1), dark)


func _draw_floor_detail(view: Rect2) -> void:
	var x0 := maxi(floori(view.position.x / 16.0), 1)
	var x1 := mini(floori(view.end.x / 16.0), g.W - 2)
	var y0 := maxi(floori(view.position.y / 16.0), 1)
	var y1 := mini(floori(view.end.y / 16.0), g.H - 2)
	var autumn: bool = g.season == 2
	var lc: Array = [Color(0.95, 0.55, 0.15), Color(0.82, 0.28, 0.12), Color(0.95, 0.78, 0.25), Color(0.6, 0.35, 0.14)]
	for ty in range(y0, y1 + 1):
		for tx in range(x0, x1 + 1):
			var i: int = ty * g.W + tx
			if g.ground[i] != g.G_GRASS:
				continue
			var h: int = tx * 374761393 + ty * 668265263
			h = (h ^ (h >> 13)) * 1274126177
			var hh: int = absi((h ^ (h >> 16)) & 0x7fffffff)
			if hh % 100 >= (9 if autumn else 6):
				continue
			var px := float(tx * 16 + (hh >> 7) % 12 + 2)
			var py := float(ty * 16 + (hh >> 11) % 12 + 2)
			if autumn:
				var c: Color = lc[(hh >> 4) % 4]
				for k in 3:
					var ox := float((hh >> (3 + k * 3)) % 5) - 2.0
					var oy := float((hh >> (5 + k * 2)) % 4) - 1.0
					g.draw_rect(Rect2(px + ox, py + oy, 2, 1), c)
					g.draw_rect(Rect2(px + ox, py + oy + 1, 1, 1), c.darkened(0.3))
			else:
				var tw := 0.5 + 0.5 * sin(g.anim_t * 3.0 + float(hh % 100))
				g.draw_rect(Rect2(px, py, 1, 1), Color(0.8, 0.9, 1.0, 0.35 + 0.5 * tw))


func draw_air(view: Rect2) -> void:
	if g.indoor or g.dun or (g.area == "glass" or g.area == "stall" or g.area == "wild"):
		return
	var dusk: float = g.day_time / g.DAY_LENGTH
	var night := smoothstep(0.6, 0.88, dusk)
	var rainy: bool = g.is_rainy()
	# Fliegen und Teich-Glühwürmchen
	if inited and not rainy and g.season != 3:
		for pi in ponds.size():
			var pd: Array = ponds[pi]
			var cen := Vector2((float(pd[0]) + 0.5) * 16.0, (float(pd[1]) + 0.5) * 16.0)
			if not _near_ok(cen) or not view.grow(float(pd[2]) * 16.0 + 40.0).has_point(cen):
				continue
			var rx := float(pd[2]) * 16.0
			var ry := float(pd[3]) * 16.0
			var cnt := int(rx / 10.0) + 3
			for k in cnt:
				var ph := float(k) * 2.37 + float(pi) * 1.3
				var fp := cen + Vector2(sin(g.anim_t * (0.6 + 0.1 * float(k % 3)) + ph) * rx * 0.85, cos(g.anim_t * (0.5 + 0.12 * float(k % 4)) + ph * 1.7) * ry * 0.7 - 7.0)
				fp += Vector2(sin(g.anim_t * 15.0 + ph) * 1.2, cos(g.anim_t * 13.0 + ph * 2.0) * 1.2)
				if night < 0.3:
					g.draw_rect(Rect2(fp.x, fp.y, 1, 1), Color(0.08, 0.08, 0.1, 0.9))
					var wf := sin(g.anim_t * 60.0 + ph) > 0.0
					g.draw_rect(Rect2(fp.x - 1, fp.y - 1, 1, 1), Color(0.9, 0.95, 1.0, 0.5 if wf else 0.15))
					g.draw_rect(Rect2(fp.x + 1, fp.y - 1, 1, 1), Color(0.9, 0.95, 1.0, 0.15 if wf else 0.5))
				elif k % 2 == 0:
					var gl := 0.4 + 0.6 * maxf(0.0, sin(g.anim_t * 1.6 + ph * 3.0))
					g.draw_circle(fp, 3.5, Color(0.8, 1.0, 0.35, 0.12 * gl * night))
					g.draw_rect(Rect2(fp.x, fp.y, 2, 2), Color(1.0, 1.0, 0.55, gl * night))
	# Glitzern auf dem Wasser: Sonnenpunkte blinken tagsüber auf den Teichen
	if inited and not rainy and night < 0.5 and g.season != 3:
		for pi in ponds.size():
			var pw: Array = ponds[pi]
			var cw := Vector2((float(pw[0]) + 0.5) * 16.0, (float(pw[1]) + 0.5) * 16.0)
			if not view.grow(float(pw[2]) * 16.0).has_point(cw):
				continue
			var rxw: float = float(pw[2]) * 16.0 * 0.8
			var ryw: float = float(pw[3]) * 16.0 * 0.8
			var nw: int = int(float(pw[2]) * 1.6) + 3
			for k in nw:
				var sl: float = fposmod(float(g.anim_t) * 0.5 + float(k) * 0.618 + float(pi) * 0.3, 1.0)
				if sl > 0.28:
					continue
				var cyc: int = int(float(g.anim_t) * 0.5 + float(k) * 0.618 + float(pi) * 0.3)
				var ang: float = float((cyc * 7 + k * 13 + pi * 5) % 360) * 0.01745
				var rad: float = sqrt(float((cyc * 11 + k * 17) % 100) / 100.0)
				var wp := (cw + Vector2(cos(ang) * rxw * rad, sin(ang) * ryw * rad)).round()
				var wa: float = sin(sl / 0.28 * PI)
				g.draw_rect(Rect2(wp.x, wp.y, 1, 1), Color(1, 1, 1, 0.9 * wa))
				if wa > 0.6:
					g.draw_rect(Rect2(wp.x - 1, wp.y, 3, 1), Color(1, 1, 1, 0.35))
					g.draw_rect(Rect2(wp.x, wp.y - 1, 1, 3), Color(1, 1, 1, 0.35))
	# Kaminrauch der Stadthäuser: im Herbst/Winter und abends, steigt auf und driftet mit dem Wind
	if inited and g.area == "town" and (g.season >= 2 or dusk > 0.55 or rainy):
		for hi in g.town.HOUSES.size():
			var dpos: Vector2 = g.town.door_pos(hi)
			var flp: bool = bool(g.town.HOUSES[hi].get("flip", false))
			var cp: Vector2 = dpos + Vector2(-24.0 if flp else 24.0, -78.0)
			if not view.grow(40).has_point(cp):
				continue
			var sf: int = (int(float(g.anim_t) * 10.0) + hi * 7) % 30
			g.draw_texture_rect_region(g.TEX_SMOKE, Rect2(cp.x - 7.0, cp.y - 37.0, 15, 37), Rect2(sf * 15, 0, 15, 37), Color(1, 1, 1, 0.8))
	# Libellen: flitzen tagsüber im Frühling/Sommer über den größeren Teichen, schweben, schießen weiter
	if inited and not rainy and night < 0.2 and (g.season == 0 or g.season == 1):
		for pi in ponds.size():
			var pd2: Array = ponds[pi]
			if float(pd2[2]) < 3.0:
				continue
			var cen2 := Vector2((float(pd2[0]) + 0.5) * 16.0, (float(pd2[1]) + 0.5) * 16.0)
			if not view.grow(float(pd2[2]) * 16.0 + 30.0).has_point(cen2):
				continue
			var rx2 := float(pd2[2]) * 16.0
			var ry2 := float(pd2[3]) * 16.0
			for k in 2:
				var seg: float = float(g.anim_t) * 0.35 + float(k) * 3.7 + float(pi) * 1.9
				var si: float = floorf(seg)
				var fr: float = seg - si
				var ease_t: float = smoothstep(0.0, 0.18, fr)
				var ax: float = sin(si * 12.9898 + float(pi)) * 0.8
				var ay: float = cos(si * 78.233 + float(k)) * 0.7
				var bx: float = sin((si + 1.0) * 12.9898 + float(pi)) * 0.8
				var by: float = cos((si + 1.0) * 78.233 + float(k)) * 0.7
				var dp: Vector2 = cen2 + Vector2(lerpf(ax, bx, ease_t) * rx2, lerpf(ay, by, ease_t) * ry2 - 9.0)
				dp += Vector2(0.0, sin(g.anim_t * 6.0 + float(k)) * 0.8)
				dp = dp.round()
				var wg: int = int(g.anim_t * 30.0 + float(k)) % 2
				var body: Color = Color(0.2, 0.75, 0.85) if (pi + k) % 2 == 0 else Color(0.85, 0.3, 0.35)
				g.draw_rect(Rect2(dp.x - 2, dp.y + 3, 5, 1), Color(0, 0, 0, 0.12))
				g.draw_rect(Rect2(dp.x - 2, dp.y, 5, 1), body)
				g.draw_rect(Rect2(dp.x + 3, dp.y, 1, 1), body.lightened(0.3))
				g.draw_rect(Rect2(dp.x - 1, dp.y - 1 - wg, 2, 1), Color(0.9, 0.97, 1.0, 0.65))
				g.draw_rect(Rect2(dp.x - 1, dp.y + 1 + wg, 2, 1), Color(0.9, 0.97, 1.0, 0.65))
	# Motten um die Laternen
	if night > 0.3 and not rainy and g.area == "town":
		for li in g.town.lamp_pos.size():
			var lp: Array = g.town.lamp_pos[li]
			var lpos: Vector2 = lp[0]
			if not view.grow(20).has_point(lpos):
				continue
			for k in 3:
				var ph2 := float(li) * 1.7 + float(k) * 2.1
				var mp := lpos + Vector2(sin(g.anim_t * (1.8 + 0.3 * float(k)) + ph2) * (7.0 + float(k)), cos(g.anim_t * (2.3 + 0.2 * float(k)) + ph2 * 1.3) * 5.0 - 3.0)
				var wing := int(g.anim_t * 20.0 + ph2) % 2
				g.draw_rect(Rect2(mp.x - 1, mp.y, 3, 1), Color(0.95, 0.92, 0.8, 0.9 * night))
				g.draw_rect(Rect2(mp.x - 1, mp.y - wing, 1, 1), Color(0.85, 0.8, 0.7, 0.8 * night))
				g.draw_rect(Rect2(mp.x + 1, mp.y - (1 - wing), 1, 1), Color(0.85, 0.8, 0.7, 0.8 * night))
	# Fallendes
	for d in falls:
		var p: Vector2 = d["p"]
		if not view.has_point(p):
			continue
		var k: String = d["k"]
		var fade := 1.0 if not bool(d["landed"]) else clampf(float(d["rest"]) / 2.0, 0.0, 1.0)
		if k == "cone":
			var rot := int(float(d["ph"]) + p.y * 0.3) % 2
			g.draw_rect(Rect2(p.x - 1, p.y - 4, 3, 5), Color(0.42, 0.27, 0.13, fade))
			g.draw_rect(Rect2(p.x - 1, p.y - 4, 3, 1), Color(0.62, 0.42, 0.22, fade))
			g.draw_rect(Rect2(p.x - 1 + rot, p.y - 2, 2, 1), Color(0.28, 0.17, 0.09, fade))
			g.draw_rect(Rect2(p.x, p.y - 1, 1, 1), Color(0.28, 0.17, 0.09, fade))
		elif k == "apple" or k == "berry":
			var c: Color = d["col"]
			var sz := 4 if k == "apple" else 3
			g.draw_rect(Rect2(p.x - sz / 2, p.y - sz, sz, sz), c)
			g.draw_rect(Rect2(p.x - sz / 2 + 1, p.y - sz, 1, 1), c.lightened(0.5))
			g.draw_rect(Rect2(p.x - sz / 2, p.y - 1, sz, 1), c.darkened(0.3))
			if k == "apple":
				g.draw_rect(Rect2(p.x, p.y - sz - 1, 1, 1), Color(0.3, 0.5, 0.15))
			if bool(d["landed"]) and int(g.anim_t * 3.0) % 2 == 0:
				g.draw_rect(Rect2(p.x + 3, p.y - 6, 1, 1), Color(1, 1, 0.8, 0.9))
		elif k == "snow":
			g.draw_rect(Rect2(p.x - 1, p.y - 2, 3, 3), Color(1, 1, 1, 0.95))
			g.draw_rect(Rect2(p.x, p.y - 4, 1, 2), Color(1, 1, 1, 0.5))
