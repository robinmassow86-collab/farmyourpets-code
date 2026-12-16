extends RefCounted
## Belebung der Welt: Fische, Enten und Möwen an den Teichen, Insekten, Vögel am Himmel.
## Wird von main.gd erzeugt (Variable "g") und zeichnet auf dessen Zeichenfläche.

const FISH_COLS := [Color(0.97, 0.55, 0.15), Color(0.98, 0.82, 0.25), Color(0.96, 0.9, 0.85), Color(0.82, 0.2, 0.2)]

var g
var rng := RandomNumberGenerator.new()
var fish: Array = []
var ducks: Array = []
var gulls: Array = []
var bugs: Array = []
var drift: Array = []
var gust := 0.0
var gust_t := 12.0
var flyers: Array = []
var ripples: Array = []
var cats: Array = []
## Hofhunde (Dog Mega Pack): laufen über den Hof, einer schläft vor dem Haus
var dogs: Array = []
var dog_tex: Texture2D
var dog_walk_tex: Texture2D   # Laufbilder (tools/make_dogwalk.py): Zeilen dalmi, husky, rotti, je 8 Bilder
const DOG_WALK_ROW := {"dalmi": 0, "husky": 1, "rotti": 2}


## Hund zeichnen: beim Laufen bewegen sich die Beine, sonst Stehen/Schwanzwedeln
func dog_frame(breed: String, walking: bool, t: float, f_idle: int) -> Array:
	if walking and DOG_WALK_ROW.has(breed):
		return [dog_walk_tex, Rect2(float(int(t * 12.0) % 8) * 64.0, float(DOG_WALK_ROW[breed]) * 64.0, 64, 64)]
	return [dog_tex, Rect2(float(f_idle) * 64.0, float(DOG_ROWS[breed][0]) * 64.0, 64, 64)]
const DOG_ROWS := {"dalmi": [0, 7], "sleep": [1, 7], "husky": [2, 6], "rotti": [3, 6]}
var critters: Array = []
var birds: Array = []
var bird_tex: Texture2D
var crit_tex: Dictionary = {}
var cat_tex: Array = []
var fly_t := 6.0
var t := 0.0


func setup(game) -> void:
	g = game
	rng.seed = 424242
	var T: int = g.T  # Kachelgröße
	for pond in g.PONDS:
		var rx: float = pond[2]
		var n_fish := int(rx * 0.9) + 2
		for k in n_fish:
			var f := {"p": _water_point(pond, 0.75), "to": Vector2.ZERO, "sp": rng.randf_range(10.0, 22.0),
					"col": FISH_COLS[rng.randi() % FISH_COLS.size()], "big": rng.randf() < 0.4,
					"pond": pond, "jump": -1.0, "next_jump": rng.randf_range(4.0, 18.0),
					"ph": rng.randf() * 6.28, "dir": 1.0}
			f["to"] = _water_point(pond, 0.75)
			fish.append(f)
		var n_duck := 2 if rx > 8.0 else 1
		for k in n_duck:
			ducks.append({"p": _water_point(pond, 0.6), "to": _water_point(pond, 0.6), "pond": pond,
					"flip": false, "ph": rng.randf() * 6.28, "wait": rng.randf_range(0.0, 3.0), "rip": 0.0})
		for k in 2:
			var gp := _shore_point(pond)
			gulls.append({"p": gp, "to": gp, "state": "walk", "wait": rng.randf_range(0.5, 4.0),
					"ph": rng.randf() * 6.28, "flip": false, "z": 0.0, "from": gp, "prog": 0.0, "pond": pond})

	# Katzen rund um Haus und Hof
	for nm in ["brown", "black", "classic", "siamese", "tricolor"]:
		cat_tex.append([load("res://assets/cats/%s_idle.png" % nm), load("res://assets/cats/%s_jump.png" % nm)])
	var homes := [Vector2(36, 27), Vector2(47, 21), Vector2(33, 34), Vector2(53, 34), Vector2(44, 40)]
	for k in homes.size():
		var hp: Vector2 = homes[k]
		var cp := hp * T
		for tries in 20:
			if _land_ok(cp):
				break
			cp = (hp + Vector2(rng.randf_range(-3.0, 3.0), rng.randf_range(-3.0, 3.0))) * T
		cats.append({"p": cp, "from": cp, "to": cp, "state": "idle", "wait": rng.randf_range(1.0, 8.0),
				"t": rng.randf() * 3.0, "flip": false, "k": k, "prog": 0.0})

	# Hofhunde
	dog_tex = load("res://assets/cats/dogs.png")
	dog_walk_tex = load("res://assets/cats/dogs_walk.png")
	for e in [["dalmi", "Bello", Vector2(40, 33)], ["husky", "Luna", Vector2(50, 36)], ["rotti", "Rocky", Vector2(30, 30)], ["sleep", "Sammy", Vector2(39, 23)]]:
		var dp: Vector2 = (e[2] as Vector2) * T
		for tries in 20:
			if _land_ok(dp):
				break
			dp = ((e[2] as Vector2) + Vector2(rng.randf_range(-3.0, 3.0), rng.randf_range(-2.0, 2.0))) * T
		dogs.append({"k": e[0], "name": e[1], "p": dp, "to": dp, "home": dp, "state": "idle", "wait": rng.randf_range(1.0, 5.0),
				"t": rng.randf() * 3.0, "flip": false, "happy": 0.0})

	# Wildtiere am Hof: Hasen tagsüber, Rehe in der Dämmerung, Füchse nachts
	for kn in ["bunny", "deer", "fox"]:
		crit_tex[kn + "_idle"] = load("res://assets/dungeon/%s_idle.png" % kn)
		crit_tex[kn + "_walk"] = load("res://assets/dungeon/%s_walk.png" % kn)
	var crit_list := [["bunny", Vector2(26, 50)], ["bunny", Vector2(64, 52)], ["bunny", Vector2(84, 30)],
			["deer", Vector2(88, 40)], ["deer", Vector2(20, 24)], ["fox", Vector2(30, 46)], ["fox", Vector2(78, 54)]]
	for e in crit_list:
		var hv: Vector2 = e[1]
		var hp2: Vector2 = hv * T
		for tries in 30:
			if _land_ok(hp2):
				break
			hp2 = (hv + Vector2(rng.randf_range(-6.0, 6.0), rng.randf_range(-6.0, 6.0))) * T
		critters.append({"k": e[0], "p": hp2, "home": hp2, "to": hp2, "wait": rng.randf_range(0.0, 4.0),
				"flip": false, "a": 0.0, "run": false, "ph": rng.randf() * 6.0})

	# Kleine Vögel (Tiny Farm Pack, Vryell): picken in Gruppen und fliegen auf, wenn man kommt
	bird_tex = load("res://assets/small_birds.png")
	for flock in [Vector2(40, 44), Vector2(58, 30), Vector2(24, 36), Vector2(70, 46)]:
		var base: Vector2 = flock * T
		var col := rng.randi() % 4
		for k in rng.randi_range(3, 5):
			var bp := base + Vector2(rng.randf_range(-20.0, 20.0), rng.randf_range(-12.0, 12.0))
			birds.append({"p": bp, "home": bp, "col": col, "st": "peck", "z": 0.0, "v": Vector2.ZERO,
					"flip": rng.randf() < 0.5, "ph": rng.randf() * 6.0, "away": 0.0, "hop": 0.0})

	# Insekten über die ganze Karte verteilt
	for k in 46:
		var kind := "butterfly"
		var r := rng.randf()
		var home := Vector2(rng.randf_range(10.0, g.W - 10.0), rng.randf_range(8.0, g.FH - 8.0)) * T
		if k < 24:
			home = Vector2(rng.randf_range(20.0, 72.0), rng.randf_range(24.0, 58.0)) * T
		if r < 0.35:
			kind = "bee"
		elif r < 0.6:
			kind = "dragonfly"
			var pd: Array = g.PONDS[rng.randi() % g.PONDS.size()]
			home = _water_point(pd, 1.1)
		bugs.append({"k": kind, "p": home, "home": home, "to": home, "wait": rng.randf_range(0.0, 2.0),
				"ph": rng.randf() * 6.28, "c": rng.randi() % 4})


func _water_point(pond: Array, scale: float) -> Vector2:
	var a := rng.randf() * TAU
	var r := sqrt(rng.randf()) * scale
	return Vector2((float(pond[0]) + 0.5 + cos(a) * r * float(pond[2])) * g.T,
			(float(pond[1]) + 0.5 + sin(a) * r * float(pond[3])) * g.T)


func _shore_point(pond: Array) -> Vector2:
	for k in 30:
		var a := rng.randf() * TAU
		var p := Vector2((float(pond[0]) + 0.5 + cos(a) * (float(pond[2]) + 1.5)) * g.T,
				(float(pond[1]) + 0.5 + sin(a) * (float(pond[3]) + 1.5)) * g.T)
		if _land_ok(p):
			return p
	return Vector2((float(pond[0]) + 0.5) * g.T, (float(pond[1]) + float(pond[3]) + 2.0) * g.T)


func _is_water(p: Vector2) -> bool:
	var tx := floori(p.x / g.T)
	var ty := floori(p.y / g.T)
	if tx < 0 or ty < 0 or tx >= g.W or ty >= g.H:
		return false
	return g.ground[ty * g.W + tx] == g.G_WATER


func _land_ok(p: Vector2) -> bool:
	var tx := floori(p.x / g.T)
	var ty := floori(p.y / g.T)
	if tx < 1 or ty < 1 or tx >= g.W - 1 or ty >= g.H - 1:
		return false
	var i: int = ty * g.W + tx
	return g.ground[i] != g.G_WATER and not g.solid[i]


func _near(p: Vector2, dist: float) -> bool:
	return p.distance_to(g.player) < dist


func _ripple(p: Vector2, big: float = 1.0) -> void:
	if ripples.size() < 40:
		ripples.append({"p": p, "t": 0.0, "s": big})


func update(delta: float) -> void:
	t += delta
	var dusk: float = g.day_time / g.DAY_LENGTH
	var season: int = g.season

	# Fische
	for f in fish:
		var p: Vector2 = f["p"]
		if float(f["jump"]) >= 0.0:
			f["jump"] = float(f["jump"]) + delta
			if float(f["jump"]) > 0.6:
				f["jump"] = -1.0
				_ripple(p, 1.4)
				if _near(p, 260.0):
					g._burst(p, "water")
					g._play("water", -12.0, randf_range(1.3, 1.6))
			continue
		var to: Vector2 = f["to"]
		var d := to - p
		if d.length() < 2.0:
			f["to"] = _water_point(f["pond"], 0.75)
		else:
			var np := p + d.normalized() * float(f["sp"]) * delta
			if _is_water(np):
				f["p"] = np
				f["dir"] = 1.0 if d.x >= 0.0 else -1.0
			else:
				f["to"] = _water_point(f["pond"], 0.75)
		f["next_jump"] = float(f["next_jump"]) - delta
		if float(f["next_jump"]) <= 0.0:
			f["next_jump"] = rng.randf_range(8.0, 25.0)
			if season != 3:
				f["jump"] = 0.0
				_ripple(f["p"], 1.2)
				if _near(f["p"], 260.0):
					g._burst(f["p"], "water")
					g._play("water", -12.0, randf_range(1.3, 1.6))

	# Enten
	for d in ducks:
		var p: Vector2 = d["p"]
		d["rip"] = float(d["rip"]) - delta
		if float(d["wait"]) > 0.0:
			d["wait"] = float(d["wait"]) - delta
			continue
		var to: Vector2 = d["to"]
		var dir := to - p
		if dir.length() < 2.0:
			d["to"] = _water_point(d["pond"], 0.6)
			d["wait"] = rng.randf_range(1.0, 5.0)
		else:
			var np := p + dir.normalized() * 12.0 * delta
			if _is_water(np):
				d["p"] = np
				d["flip"] = dir.x > 0.0
				if float(d["rip"]) <= 0.0:
					d["rip"] = 0.9
					_ripple(np, 0.8)
			else:
				d["to"] = _water_point(d["pond"], 0.6)

	# Möwen: laufen am Ufer, fliegen weg, wenn man zu nah kommt
	for gu in gulls:
		var p: Vector2 = gu["p"]
		if gu["state"] == "fly":
			var prog: float = float(gu["prog"]) + delta / 4.0
			gu["prog"] = prog
			var from: Vector2 = gu["from"]
			var to: Vector2 = gu["to"]
			gu["p"] = from.lerp(to, minf(prog, 1.0))
			gu["z"] = sin(minf(prog, 1.0) * PI) * 26.0
			gu["flip"] = to.x > from.x
			if prog >= 1.0:
				gu["state"] = "walk"
				gu["z"] = 0.0
				gu["wait"] = rng.randf_range(1.0, 3.0)
			continue
		if _near(p, 34.0):
			gu["state"] = "fly"
			gu["from"] = p
			var pd: Array = g.PONDS[rng.randi() % g.PONDS.size()]
			gu["to"] = _shore_point(pd)
			gu["pond"] = pd
			gu["prog"] = 0.0
			g._play("bird", -10.0, randf_range(1.2, 1.5))
			continue
		if float(gu["wait"]) > 0.0:
			gu["wait"] = float(gu["wait"]) - delta
			continue
		var to2: Vector2 = gu["to"]
		var dd := to2 - p
		if dd.length() < 1.5:
			var nt: Vector2 = p + Vector2(rng.randf_range(-22.0, 22.0), rng.randf_range(-12.0, 12.0))
			if _land_ok(nt):
				gu["to"] = nt
			gu["wait"] = rng.randf_range(1.0, 4.0)
		else:
			var np2 := p + dd.normalized() * 14.0 * delta
			if _land_ok(np2):
				gu["p"] = np2
				gu["flip"] = dd.x > 0.0
			else:
				gu["to"] = p
				gu["wait"] = 1.0

	_update_critters(delta, dusk)
	_update_drift(delta)
	_update_birds(delta, dusk)

	# Katzen: sitzen, putzen sich und hüpfen ab und zu woandershin
	for c in cats:
		c["t"] = float(c["t"]) + delta
		var cp: Vector2 = c["p"]
		if c["state"] == "idle":
			c["wait"] = float(c["wait"]) - delta
			if float(c["wait"]) <= 0.0:
				var nt := cp + Vector2(rng.randf_range(-44.0, 44.0), rng.randf_range(-26.0, 26.0))
				if _land_ok(nt):
					c["from"] = cp
					c["to"] = nt
					c["state"] = "jump"
					c["prog"] = 0.0
					c["flip"] = nt.x < cp.x
				else:
					c["wait"] = 1.0
		else:
			var prog: float = float(c["prog"]) + delta / 1.1
			c["prog"] = prog
			var cf: Vector2 = c["from"]
			var ct: Vector2 = c["to"]
			c["p"] = cf.lerp(ct, minf(prog, 1.0))
			if prog >= 1.0:
				c["state"] = "idle"
				c["wait"] = rng.randf_range(5.0, 15.0)

	# Hunde: trotten herum, laufen dem Spieler manchmal hinterher, nachts schlafen alle
	var night: bool = dusk > 0.78 or dusk < 0.03
	for d in dogs:
		d["t"] = float(d["t"]) + delta
		d["happy"] = maxf(0.0, float(d["happy"]) - delta)
		if str(d["k"]) == "sleep" or night:
			d["state"] = "idle"
			continue
		var dpp: Vector2 = d["p"]
		if d["state"] == "idle":
			d["wait"] = float(d["wait"]) - delta
			if float(d["wait"]) <= 0.0:
				var tgt: Vector2 = (d["home"] as Vector2) + Vector2(rng.randf_range(-90.0, 90.0), rng.randf_range(-60.0, 60.0))
				if not g.indoor and g.area == "farm" and g.player.distance_to(dpp) < 110.0 and rng.randf() < 0.5:
					tgt = g.player + Vector2(rng.randf_range(-22.0, 22.0), rng.randf_range(8.0, 18.0))
				if _land_ok(tgt):
					d["to"] = tgt
					d["state"] = "walk"
				else:
					d["wait"] = 0.6
		else:
			var dto: Vector2 = d["to"]
			var dd := dto - dpp
			if dd.length() < 2.0:
				d["state"] = "idle"
				d["wait"] = rng.randf_range(2.0, 7.0)
			else:
				d["p"] = dpp + dd.normalized() * minf(dd.length(), 34.0 * delta)
				if absf(dd.x) > 0.5:
					d["flip"] = dd.x < 0.0

	# Insekten
	for b in bugs:
		var p: Vector2 = b["p"]
		if float(b["wait"]) > 0.0:
			b["wait"] = float(b["wait"]) - delta
			continue
		var to: Vector2 = b["to"]
		var d := to - p
		var kind: String = b["k"]
		var sp := 16.0
		if kind == "bee":
			sp = 34.0
		elif kind == "dragonfly":
			sp = 80.0
		if d.length() < 2.0:
			var home: Vector2 = b["home"]
			var rr := 26.0 if kind != "dragonfly" else 40.0
			b["to"] = home + Vector2(rng.randf_range(-rr, rr), rng.randf_range(-rr * 0.6, rr * 0.6))
			if kind == "bee":
				b["wait"] = rng.randf_range(0.4, 1.8)
			elif kind == "dragonfly":
				b["wait"] = rng.randf_range(0.3, 1.6)
		else:
			b["p"] = p + d.normalized() * sp * delta

	# Vögel am Himmel
	fly_t -= delta
	if fly_t <= 0.0 and dusk < 0.85:
		fly_t = rng.randf_range(9.0, 22.0) * (1.6 if season == 3 else 1.0)
		var dirx := 1.0 if rng.randf() < 0.5 else -1.0
		var cc: Vector2 = g.player
		var base := Vector2(cc.x - dirx * 380.0, cc.y + rng.randf_range(-140.0, 100.0))
		var n := rng.randi_range(1, 4)
		for k in n:
			flyers.append({"p": base + Vector2(-dirx * k * 16.0, rng.randf_range(-14.0, 14.0)),
					"v": Vector2(dirx * rng.randf_range(42.0, 56.0), rng.randf_range(-3.0, 3.0)),
					"ph": rng.randf() * 6.28, "h": rng.randf_range(34.0, 52.0)})
		g._play("bird", -12.0, randf_range(0.9, 1.2))
	var i := flyers.size() - 1
	while i >= 0:
		var fl: Dictionary = flyers[i]
		var fp: Vector2 = fl["p"]
		var fv: Vector2 = fl["v"]
		fl["p"] = fp + fv * delta
		if fp.distance_to(g.player) > 520.0:
			flyers.remove_at(i)
		i -= 1

	# Wellen
	i = ripples.size() - 1
	while i >= 0:
		ripples[i]["t"] = float(ripples[i]["t"]) + delta
		if float(ripples[i]["t"]) > 1.1:
			ripples.remove_at(i)
		i -= 1


# Ist das Tier zu dieser Tageszeit unterwegs?
func _crit_active(k: String, dusk: float) -> bool:
	var night := dusk > 0.68 or dusk < 0.04
	if k == "fox":
		return night
	if k == "deer":
		return (dusk > 0.5 and dusk < 0.8) or dusk < 0.12
	return not night and g.season != 3


func _update_critters(delta: float, dusk: float) -> void:
	for c in critters:
		var on: bool = _crit_active(str(c["k"]), dusk) and g.area == "farm"
		c["a"] = move_toward(float(c["a"]), 1.0 if on else 0.0, delta * 0.6)
		var p: Vector2 = c["p"]
		var dpl: float = p.distance_to(g.player)
		var k: String = c["k"]
		var shy: float = 64.0 if k == "deer" else 48.0
		if dpl < shy and float(c["a"]) > 0.1:
			# flüchten
			var away: Vector2 = (p - g.player).normalized()
			var tgt: Vector2 = p + away * 90.0 + Vector2(rng.randf_range(-20.0, 20.0), rng.randf_range(-20.0, 20.0))
			if _land_ok(tgt):
				c["to"] = tgt
				c["run"] = true
		var to: Vector2 = c["to"]
		if p.distance_to(to) > 2.0:
			var spd: float = 95.0 if c["run"] else (22.0 if k == "deer" else 18.0)
			if k == "bunny" and not c["run"]:
				spd = 30.0 * maxf(0.0, sin(t * 9.0 + float(c["ph"])))
			var np: Vector2 = p.move_toward(to, spd * delta)
			if _land_ok(np):
				c["p"] = np
				c["flip"] = to.x < p.x
			else:
				c["to"] = p
		else:
			c["run"] = false
			c["wait"] = float(c["wait"]) - delta
			if float(c["wait"]) <= 0.0:
				var home: Vector2 = c["home"]
				var nt: Vector2 = home + Vector2(rng.randf_range(-70.0, 70.0), rng.randf_range(-50.0, 50.0))
				if _land_ok(nt):
					c["to"] = nt
				c["wait"] = rng.randf_range(2.0, 7.0)


func _update_birds(delta: float, dusk: float) -> void:
	var day: bool = dusk > 0.05 and dusk < 0.66 and g.area == "farm"
	var scare := false
	for b in birds:
		var p: Vector2 = b["p"]
		if b["st"] == "peck":
			if p.distance_to(g.player) < 40.0 or not day:
				scare = true
				break
	for b in birds:
		var p: Vector2 = b["p"]
		if b["st"] == "peck":
			if scare and (p.distance_to(g.player) < 110.0 or not day):
				b["st"] = "fly"
				var dir: Vector2 = (p - g.player).normalized()
				if not day:
					dir = Vector2(rng.randf_range(-1.0, 1.0), -1.0).normalized()
				b["v"] = (dir + Vector2(rng.randf_range(-0.4, 0.4), -0.6)).normalized() * rng.randf_range(90.0, 130.0)
				b["flip"] = float(b["v"].x) < 0.0
				if p.distance_to(g.player) < 200.0:
					g._play("bird", -14.0, rng.randf_range(1.1, 1.4))
				continue
			# kleine Hüpfer beim Picken
			b["hop"] = maxf(0.0, float(b["hop"]) - delta)
			if rng.randf() < delta * 0.5:
				var home: Vector2 = b["home"]
				var np: Vector2 = p + Vector2(rng.randf_range(-8.0, 8.0), rng.randf_range(-4.0, 4.0))
				if np.distance_to(home) < 30.0 and _land_ok(np):
					b["flip"] = np.x < p.x
					b["p"] = np
					b["hop"] = 0.2
		else:
			var v: Vector2 = b["v"]
			b["p"] = p + v * delta
			b["z"] = float(b["z"]) + delta * 40.0
			b["away"] = float(b["away"]) + delta
			if float(b["away"]) > 9.0 and day and (b["home"] as Vector2).distance_to(g.player) > 140.0:
				b["st"] = "peck"
				b["p"] = b["home"]
				b["z"] = 0.0
				b["away"] = 0.0


func draw_birds(view: Rect2) -> void:
	for b in birds:
		var p: Vector2 = b["p"]
		if not view.has_point(p) or float(b["away"]) > 4.0:
			continue
		var col: int = b["col"]
		var right: bool = not b["flip"]
		var row := col * 4 + (2 if right else 0)
		var f := 0
		var pos := p
		if b["st"] == "fly":
			row += 1
			f = int(t * 14.0 + float(b["ph"])) % 2
		else:
			f = int(t * 3.0 + float(b["ph"])) % 4
			pos.y -= 2.0 if float(b["hop"]) > 0.0 else 0.0
			g.draw_rect(Rect2(p.x - 2.0, p.y + 2.0, 5.0, 1.0), Color(0, 0, 0, 0.18))
		g.draw_texture_rect_region(bird_tex, Rect2((pos - Vector2(8.0, 12.0)).round(), Vector2(16, 16)), Rect2(f * 16, row * 16, 16, 16))


func draw_critter(c: Dictionary) -> void:
	var a: float = c["a"]
	if a <= 0.02:
		return
	var p: Vector2 = c["p"]
	var k: String = c["k"]
	var moving: bool = p.distance_to(c["to"]) > 2.0
	var tx: Texture2D = crit_tex[k + ("_walk" if moving else "_idle")]
	var fps := 14.0 if c["run"] else 7.0
	var f := int(t * fps + float(c["ph"])) % 4
	g.draw_set_transform(p.round(), 0.0, Vector2(1.0, 0.4))
	g.draw_circle(Vector2.ZERO, 6.0, Color(0, 0, 0, 0.18 * a))
	g.draw_set_transform(p.round(), 0.0, Vector2(-1.0 if c["flip"] else 1.0, 1.0))
	g.draw_texture_rect_region(tx, Rect2(-16, -31, 32, 32), Rect2(f * 32, 0, 32, 32), Color(1, 1, 1, a))
	g.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# Augen leuchten nachts beim Fuchs
	if k == "fox" and a > 0.5 and int(t * 0.7 + float(c["ph"])) % 5 != 0:
		var ex := 5.0 * (-1.0 if c["flip"] else 1.0)
		g.draw_rect(Rect2(p.x + ex - 0.5, p.y - 12.0, 1, 1), Color(1.0, 0.95, 0.4, a))


func _in_view(p: Vector2, view: Rect2) -> bool:
	return view.has_point(p)


## Fische, Enten und Wellen (liegen auf dem Wasser, unter allen Figuren).
func draw_water(view: Rect2) -> void:
	for r in ripples:
		var rp: Vector2 = r["p"]
		if not _in_view(rp, view):
			continue
		var life: float = float(r["t"]) / 1.1
		var rad: float = (2.0 + life * 9.0) * float(r["s"])
		g.draw_set_transform(rp.round(), 0.0, Vector2(1.0, 0.5))
		g.draw_arc(Vector2.ZERO, rad, 0.0, TAU, 20, Color(1, 1, 1, 0.65 * (1.0 - life)), 1.0)
		g.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	for f in fish:
		var p: Vector2 = f["p"]
		if not _in_view(p, view):
			continue
		var col: Color = f["col"]
		var dir: float = f["dir"]
		var jump: float = f["jump"]
		var flen: int = 6 if f["big"] else 4
		if jump >= 0.0:
			var h := sin(jump / 0.6 * PI) * 10.0
			var fp := (p + Vector2(0, -h)).round()
			g.draw_rect(Rect2(fp.x - 1, fp.y - 3, 3, 6), col)
			g.draw_rect(Rect2(fp.x - 1, fp.y + 3, 3, 2), col.darkened(0.2))
			g.draw_rect(Rect2(fp.x, fp.y - 2, 1, 1), Color(0.1, 0.1, 0.15))
			g.draw_rect(Rect2(p.x - 3, p.y, 6, 1), Color(1, 1, 1, 0.5))
		else:
			var wig := roundf(sin(t * 7.0 + float(f["ph"])))
			var fx := p.round()
			var a := Color(col.r, col.g, col.b, 0.85)
			var left := fx.x - flen * 0.5
			g.draw_rect(Rect2(left + 1, fx.y + 3, flen, 1), Color(0.05, 0.2, 0.4, 0.28))
			g.draw_rect(Rect2(left, fx.y - 1, flen, 2), a)
			if dir > 0.0:
				g.draw_rect(Rect2(left - 1, fx.y - 1 + wig, 1, 2), a.darkened(0.15))
				g.draw_rect(Rect2(left + flen - 1, fx.y - 1, 1, 1), Color(0.1, 0.1, 0.15, 0.9))
			else:
				g.draw_rect(Rect2(left + flen, fx.y - 1 + wig, 1, 2), a.darkened(0.15))
				g.draw_rect(Rect2(left, fx.y - 1, 1, 1), Color(0.1, 0.1, 0.15, 0.9))
	for d in ducks:
		var dp: Vector2 = d["p"]
		if not _in_view(dp, view):
			continue
		var fr := int(t * 2.0 + float(d["ph"])) % 4
		var bob := roundf(sin(t * 2.0 + float(d["ph"])) * 0.5)
		g.draw_set_transform(dp.round() + Vector2(0, bob + 1), 0.0, Vector2(-1.0 if d["flip"] else 1.0, 1.0))
		g.draw_texture_rect_region(g.TEX_DUCK, Rect2(-8, -13, 16, 16), Rect2(fr * 16, 0, 16, 16))
		g.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		g.draw_rect(Rect2(dp.x - 6, dp.y + 1, 12, 1), Color(1, 1, 1, 0.55))


## Möwen laufen mit den anderen Figuren nach Tiefe (y) sortiert.
func draw_gull(gu: Dictionary) -> void:
	var p: Vector2 = gu["p"]
	var z: float = gu["z"]
	var flying: bool = gu["state"] == "fly"
	g.draw_set_transform(p.round(), 0.0, Vector2(1.0, 0.4))
	g.draw_circle(Vector2.ZERO, 4.0, Color(0, 0, 0, 0.18))
	var f := 0
	if flying:
		f = int(t * 10.0) % 4
	else:
		f = int(t * 2.0 + float(gu["ph"])) % 4
	g.draw_set_transform((p + Vector2(0, -z)).round(), 0.0, Vector2(-1.0 if gu["flip"] else 1.0, 1.0))
	g.draw_texture_rect_region(g.TEX_GULL, Rect2(-8, -14, 16, 16), Rect2(f * 16, 0, 16, 16))
	g.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func draw_cat(c: Dictionary) -> void:
	var p: Vector2 = c["p"]
	var pair: Array = cat_tex[int(c["k"])]
	g.draw_set_transform(p.round(), 0.0, Vector2(1.0, 0.4))
	g.draw_circle(Vector2.ZERO, 6.0, Color(0, 0, 0, 0.2))
	var tex: Texture2D
	var f := 0
	var z := 0.0
	if c["state"] == "jump":
		tex = pair[1]
		var prog: float = minf(float(c["prog"]), 0.999)
		f = int(prog * 13.0)
		z = sin(prog * PI) * 5.0
	else:
		tex = pair[0]
		f = int(float(c["t"]) * 4.0) % 7
	g.draw_set_transform((p + Vector2(0, -z)).round(), 0.0, Vector2(-1.0 if c["flip"] else 1.0, 1.0))
	g.draw_texture_rect_region(tex, Rect2(-16, -29, 32, 32), Rect2(f * 32, 0, 32, 32))
	g.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func dog_near(p: Vector2) -> Dictionary:
	for d in dogs:
		if (d["p"] as Vector2).distance_to(p) < 20.0:
			return d
	return {}


func draw_dog(d: Dictionary) -> void:
	var p: Vector2 = d["p"]
	var k: String = d["k"]
	var row: Array = DOG_ROWS[k]
	var sleeping: bool = k == "sleep"
	var walk: bool = d["state"] == "walk"
	var f := 0
	if sleeping:
		f = int(float(d["t"]) * 3.0) % int(row[1])
	else:
		f = int(float(d["t"]) * 6.0) % int(row[1])
	var dusk: float = g.day_time / g.DAY_LENGTH
	var night_sleep: bool = not sleeping and (dusk > 0.78 or dusk < 0.03)
	g.draw_set_transform(p.round(), 0.0, Vector2(1.0, 0.4))
	g.draw_circle(Vector2.ZERO, 8.0, Color(0, 0, 0, 0.2))
	var sc := 0.55
	var sq := 1.0
	if not walk and not sleeping:
		sq = 1.0 + sin(float(d["t"]) * 2.4) * 0.02
	if night_sleep:
		sq = 0.75
	var hop := 0.0
	if float(d["happy"]) > 0.0:
		hop = absf(sin(float(d["happy"]) * 12.0)) * 3.0
	g.draw_set_transform((p + Vector2(0, -hop)).round(), 0.0, Vector2((-sc if d["flip"] else sc), sc * sq))
	var dfr := dog_frame(k, walk, float(d["t"]), f)
	g.draw_texture_rect_region(dfr[0], Rect2(-32, -63, 64, 64), dfr[1])
	g.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if night_sleep and int(float(d["t"]) * 1.5) % 2 == 0:
		g.draw_string(g.hud.world_font(), p + Vector2(6, -20), "z", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(1, 1, 1, 0.8))
	if float(d["happy"]) > 0.0:
		var hy := (1.5 - float(d["happy"])) * 10.0
		g.draw_circle(p + Vector2(-2, -24 - hy), 2.0, Color(1.0, 0.35, 0.45, minf(1.0, float(d["happy"]))))
		g.draw_circle(p + Vector2(1, -24 - hy), 2.0, Color(1.0, 0.35, 0.45, minf(1.0, float(d["happy"]))))
		g.draw_colored_polygon(PackedVector2Array([p + Vector2(-4, -23.5 - hy), p + Vector2(3, -23.5 - hy), p + Vector2(-0.5, -20 - hy)]), Color(1.0, 0.35, 0.45, minf(1.0, float(d["happy"]))))


## Insekten und Vögel über allem.
## Wind: Blüten im Frühling, ein paar Blätter im Sommer, Laub im Herbst, Schnee im Winter.
## Alle paar Sekunden kommt eine Böe, dann fliegt mehr und schneller.
func _update_drift(delta: float) -> void:
	gust_t -= delta
	if gust_t <= 0.0:
		gust_t = rng.randf_range(14.0, 30.0)
		gust = 1.0
	gust = maxf(0.0, gust - delta * 0.18)
	if g.indoor or g.dun or (g.area == "glass" or g.area == "stall" or g.area == "wild"):
		drift.clear()
		return
	var ctr: Vector2 = g.cam.get_screen_center_position()
	var season: int = g.season
	var want: int = [18, 7, 32, 60][season]
	want = int(float(want) * (1.0 + gust * 1.5))
	if g.is_rainy():
		want = 0 if season != 3 else want
	var wind := 18.0 + gust * 60.0
	while drift.size() < want:
		var side := rng.randf() < 0.7
		var sp := ctr + Vector2(rng.randf_range(-340.0, 300.0), rng.randf_range(-200.0, 180.0))
		if side:
			sp = ctr + Vector2(-340.0, rng.randf_range(-200.0, 180.0))
		var cols: Array = [[Color(1.0, 0.8, 0.88), Color(1.0, 0.92, 0.95), Color(0.98, 0.7, 0.8)],
			[Color(0.45, 0.75, 0.3), Color(0.6, 0.85, 0.35)],
			[Color(0.95, 0.55, 0.15), Color(0.85, 0.35, 0.12), Color(0.95, 0.75, 0.25), Color(0.7, 0.4, 0.15)],
			[Color(1, 1, 1), Color(0.92, 0.96, 1.0)]][season]
		drift.append({"p": sp, "c": cols[rng.randi() % cols.size()], "ph": rng.randf() * TAU, "s": rng.randf_range(0.7, 1.3),
				"life": rng.randf_range(5.0, 11.0), "big": rng.randf() < 0.3})
	for n in range(drift.size() - 1, -1, -1):
		var d: Dictionary = drift[n]
		d["life"] = float(d["life"]) - delta
		var ph: float = d["ph"]
		var sc: float = d["s"]
		var vel := Vector2(wind * sc, 10.0 * sc)
		if season == 3:
			vel = Vector2(wind * 0.35 * sc + sin(t * 1.3 + ph) * 8.0, 16.0 * sc)
		else:
			vel += Vector2(0.0, sin(t * 2.2 + ph) * 14.0)
		d["p"] = (d["p"] as Vector2) + vel * delta
		var dp: Vector2 = d["p"]
		if float(d["life"]) <= 0.0 or absf(dp.x - ctr.x) > 380.0 or absf(dp.y - ctr.y) > 240.0:
			drift.remove_at(n)


func draw_drift() -> void:
	var season: int = g.season
	for d in drift:
		var p: Vector2 = (d["p"] as Vector2).round()
		var c: Color = d["c"]
		var a := clampf(float(d["life"]) * 0.8, 0.0, 1.0)
		c.a = a * (0.95 if season != 3 else 0.85)
		var flip := int(t * 6.0 + float(d["ph"]) * 3.0) % 3
		if season == 3:
			g.draw_rect(Rect2(p, Vector2(2, 2) if d["big"] else Vector2(1, 1)), c)
		elif flip == 0:
			g.draw_rect(Rect2(p, Vector2(3, 2)), c)
		elif flip == 1:
			g.draw_rect(Rect2(p, Vector2(2, 2)), c)
		else:
			g.draw_rect(Rect2(p, Vector2(1, 2)), c.darkened(0.2))


func draw_air(view: Rect2) -> void:
	draw_drift()
	var dusk: float = g.day_time / g.DAY_LENGTH
	var season: int = g.season
	for b in bugs:
		var kind: String = b["k"]
		var show := false
		if kind == "butterfly":
			show = season <= 1
		elif kind == "bee":
			show = season <= 2
		else:
			show = season == 1 or season == 0
		if not show or dusk > 0.72:
			continue
		var p: Vector2 = b["p"]
		if not _in_view(p, view):
			continue
		var ph: float = b["ph"]
		var bp := p + Vector2(sin(t * 2.3 + ph) * 3.0, cos(t * 3.1 + ph) * 3.0 - 6.0)
		if kind == "dragonfly":
			bp = p + Vector2(0, -6.0 + sin(t * 9.0 + ph) * 0.6)
		bp = bp.round()
		g.draw_rect(Rect2(p.x - 1, p.y + 1, 3, 1), Color(0, 0, 0, 0.18))
		var flap := int(t * 14.0 + ph * 3.0) % 2
		if kind == "butterfly":
			var cols := [Color(1.0, 0.8, 0.25), Color(0.95, 0.5, 0.85), Color(0.45, 0.7, 1.0), Color(1.0, 0.55, 0.25)]
			var wc: Color = cols[int(b["c"])]
			g.draw_rect(Rect2(bp.x, bp.y, 1, 2), Color(0.2, 0.15, 0.15))
			g.draw_rect(Rect2(bp.x - 2 - flap, bp.y - 1, 2 + flap, 2), wc)
			g.draw_rect(Rect2(bp.x + 1, bp.y - 1, 2 + flap, 2), wc)
		elif kind == "bee":
			g.draw_rect(Rect2(bp.x, bp.y, 3, 2), Color(0.98, 0.8, 0.15))
			g.draw_rect(Rect2(bp.x + 1, bp.y, 1, 2), Color(0.15, 0.1, 0.05))
			g.draw_rect(Rect2(bp.x, bp.y - 1 - flap, 2, 1), Color(0.9, 0.95, 1.0, 0.8))
		else:
			var dc := Color(0.2, 0.75, 0.9) if int(b["c"]) % 2 == 0 else Color(0.85, 0.25, 0.3)
			g.draw_rect(Rect2(bp.x - 2, bp.y, 5, 1), dc)
			g.draw_rect(Rect2(bp.x + 3, bp.y, 1, 1), dc.darkened(0.3))
			g.draw_rect(Rect2(bp.x - 1, bp.y - 1 - flap, 3, 1), Color(0.9, 0.97, 1.0, 0.7))
			g.draw_rect(Rect2(bp.x - 1, bp.y + 1 + flap, 3, 1), Color(0.9, 0.97, 1.0, 0.5))
	for fl in flyers:
		var fp: Vector2 = fl["p"]
		var h: float = fl["h"]
		var fv: Vector2 = fl["v"]
		if not _in_view(fp + Vector2(0, -h), view.grow(60.0)):
			continue
		g.draw_set_transform((fp + Vector2(0, 10)).round(), 0.0, Vector2(1.0, 0.4))
		g.draw_circle(Vector2.ZERO, 4.0, Color(0, 0, 0, 0.14))
		g.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		var bp2 := (fp + Vector2(0, -h)).round()
		var fphase := int(t * 8.0 + float(fl["ph"]) * 2.0) % 4
		var dark := Color(0.16, 0.16, 0.2) if dusk < 0.7 else Color(0.08, 0.08, 0.12)
		g.draw_rect(Rect2(bp2.x - 1, bp2.y, 3, 2), dark)
		g.draw_rect(Rect2(bp2.x + (2 if fv.x > 0.0 else -2), bp2.y, 1, 1), dark)
		if fphase == 0 or fphase == 3:
			g.draw_rect(Rect2(bp2.x - 4, bp2.y - 2, 3, 1), dark)
			g.draw_rect(Rect2(bp2.x + 2, bp2.y - 2, 3, 1), dark)
		else:
			g.draw_rect(Rect2(bp2.x - 4, bp2.y + 1, 3, 1), dark)
			g.draw_rect(Rect2(bp2.x + 2, bp2.y + 1, 3, 1), dark)
