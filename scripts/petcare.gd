extends RefCounted
## Haustiere wie ein Tamagotchi: Streuner auf dem Hof zähmen, dann wohnen sie im Haus.
## Im Haus haben sie Bedürfnisse (Hunger, Spaß, Pflege, Energie), suchen sich Körbchen, Napf und Spielzeug
## und bringen Geschenke, wenn es ihnen gut geht.

var g
const MAX_PETS := 6
const CAT_BREEDS := ["Braune Katze", "Schwarze Katze", "Getigerte Katze", "Siamkatze", "Glückskatze"]
const DOG_BREEDS := {"dalmi": "Dalmatiner", "husky": "Husky", "rotti": "Rottweiler"}
const CAT_NAMES := ["Minka", "Mimi", "Luna", "Tiger", "Felix", "Kiki", "Momo", "Nala", "Simba", "Pünktchen"]
const DOG_NAMES := ["Bello", "Rocky", "Sammy", "Lucky", "Balu", "Paula", "Bruno", "Frieda", "Keks", "Wuffi"]
## Möbel, die Haustiere nutzen
const BEDS := {"cat": ["pet_catbed", "pet_dogbed", "rt_sofa", "rt_sofa_green", "sofa_grey", "sofa_brown", "pet_cattree"],
	"dog": ["pet_dogbed", "pet_doghouse", "pet_catbed", "rt_rug_big", "rt_rug_big_green", "rug_red", "rug_blue"]}
const TOYS := {"cat": ["pet_cattree", "pet_mouse", "pet_ball"], "dog": ["pet_ball", "pet_bone"]}
const BOWLS := ["pet_bowl0", "pet_bowl1", "pet_bowl2", "pet_bowl3"]
const FOOD_PACK := 5
const FOOD_PRICE := 30

var pets: Array = []          # Haustiere im Haus
var trust: Dictionary = {}    # Vertrauen der Streuner: "cat"/"dog" -> 0..100
var food := 3                 # Tierfutter-Portionen
var migrated := false
var stray_cd := 0.0
var sel := -1                 # Haustier im Pflege-Fenster
var _petted_t: Dictionary = {}


func setup(game) -> void:
	g = game


# ---------------------------------------------------------------- Streuner draußen

func owned_cats() -> Array:
	var out: Array = []
	for p in pets:
		if str(p["sp"]) == "cat":
			out.append(int(p["breed"]))
	return out


func owned_dogs() -> Array:
	var out: Array = []
	for p in pets:
		if str(p["sp"]) == "dog":
			out.append(str(p["breed"]))
	return out


## Nur ein Streuner je Art läuft auf dem Hof herum - immer eine Rasse, die man noch nicht hat
func fix_strays() -> void:
	var oc := owned_cats()
	if g.wild.cats.size() > 1:
		g.wild.cats = g.wild.cats.slice(0, 1)
	for c in g.wild.cats:
		var free: Array = []
		for i in CAT_BREEDS.size():
			if not oc.has(i):
				free.append(i)
		c["k"] = free[randi() % free.size()] if not free.is_empty() else randi() % CAT_BREEDS.size()
		c["gone"] = pets.size() >= MAX_PETS
	var od := owned_dogs()
	var keep: Array = []
	for d in g.wild.dogs:
		if str(d["k"]) != "sleep" and keep.is_empty():
			keep.append(d)
	g.wild.dogs = keep
	for d in g.wild.dogs:
		var freed: Array = []
		for k in DOG_BREEDS.keys():
			if not od.has(k):
				freed.append(k)
		d["k"] = freed[randi() % freed.size()] if not freed.is_empty() else DOG_BREEDS.keys()[randi() % 3]
		d["name"] = DOG_BREEDS[str(d["k"])]
		d["gone"] = pets.size() >= MAX_PETS


func stray_near(p: Vector2) -> Dictionary:
	if g.area != "farm" or g.indoor:
		return {}
	for c in g.wild.cats:
		if not bool(c.get("gone", false)) and (c["p"] as Vector2).distance_to(p) < 20.0:
			return {"sp": "cat", "e": c}
	for d in g.wild.dogs:
		if not bool(d.get("gone", false)) and (d["p"] as Vector2).distance_to(p) < 22.0:
			return {"sp": "dog", "e": d}
	return {}


func stray_hint(s: Dictionary) -> String:
	var sp: String = s["sp"]
	var tr := int(trust.get(sp, 0))
	var nm: String = CAT_BREEDS[int(s["e"]["k"])] if sp == "cat" else str(DOG_BREEDS[str(s["e"]["k"])])
	return "%s zähmen  (Vertrauen %d%%, Futter %d)" % [nm, tr, food]


## E beim Streuner: füttern (mit Tierfutter, Katzen auch mit Fisch) oder vorsichtig streicheln
func tame(s: Dictionary) -> void:
	var sp: String = s["sp"]
	var e: Dictionary = s["e"]
	if pets.size() >= MAX_PETS:
		g._say("Dein Haus ist voll - mehr als %d Tiere passen nicht hinein" % MAX_PETS)
		return
	if stray_cd > 0.0:
		g._say("Das Tier frisst noch - gib ihm einen Moment")
		return
	var gain := 0
	if food > 0:
		food -= 1
		gain = 35
		g._say("Du gibst Tierfutter ... es frisst gierig!")
	elif sp == "cat" and int(g.forage.get("forelle", 0)) > 0:
		g.forage["forelle"] = int(g.forage["forelle"]) - 1
		gain = 35
		g._say("Du gibst eine Forelle ... die Katze schnurrt!")
	else:
		gain = 8
		g._say("Es schnuppert an deiner Hand. Mit Tierfutter vom Händler geht es schneller!")
	stray_cd = 4.0
	trust[sp] = mini(100, int(trust.get(sp, 0)) + gain)
	e["happy"] = 1.5
	g._play("select", -6.0, 0.8 if sp == "dog" else 1.3)
	for k in 4:
		g.vfx.add("twinkle", (e["p"] as Vector2) + Vector2(randf_range(-6, 6), -14 + randf_range(-4, 4)), Color(1.0, 0.5, 0.6), 0.4)
	if int(trust[sp]) >= 100:
		_adopt(sp, e)


func _adopt(sp: String, e: Dictionary) -> void:
	trust[sp] = 0
	var breed: Variant = int(e["k"]) if sp == "cat" else str(e["k"])
	var names: Array = CAT_NAMES if sp == "cat" else DOG_NAMES
	var taken: Array = []
	for p in pets:
		taken.append(p["name"])
	var nm := str(names[randi() % names.size()])
	for tries in 20:
		if not taken.has(nm):
			break
		nm = str(names[randi() % names.size()])
	add_pet(sp, breed, nm, 25.0)
	g._say("%s vertraut dir jetzt und zieht bei dir ein! Schau im Haus nach." % nm)
	g.play_jingle("victory")
	g._holy(e["p"])
	g._stat_add("gezaehmt", 1)
	e["gone"] = true
	e["back_day"] = int(g.day) + 1


func add_pet(sp: String, breed: Variant, nm: String, love: float) -> void:
	var p := Vector2(140.0 + randf_range(-30, 30), 150.0 + randf_range(-20, 20))
	pets.append({"sp": sp, "breed": breed, "name": nm, "p": p, "to": p, "st": "idle", "t": randf() * 3.0, "wait": 2.0,
		"flip": false, "hunger": 80.0, "fun": 70.0, "care": 70.0, "energy": 80.0, "love": love, "emote": "", "emote_t": 0.0,
		"act": "", "act_t": 0.0, "gift": false})


func update(delta: float) -> void:
	stray_cd = maxf(0.0, stray_cd - delta)
	if not migrated:
		migrated = true
		if pets.is_empty():
			add_pet("cat", 2, "Minka", 40.0)
	# Streuner kommen am nächsten Tag mit neuer Rasse zurück
	for c in g.wild.cats + g.wild.dogs:
		if bool(c.get("gone", false)) and int(c.get("back_day", 999999)) <= int(g.day) and pets.size() < MAX_PETS:
			c["gone"] = false
			c.erase("back_day")
			fix_strays()
			break
	var dl: float = g.DAY_LENGTH
	var dusk: float = g.day_time / dl
	var night := dusk > 0.8 or dusk < 0.04
	for p in pets:
		var sleeping := str(p["st"]) == "sleep"
		p["hunger"] = maxf(0.0, float(p["hunger"]) - delta * 100.0 / (1.3 * dl))
		p["fun"] = maxf(0.0, float(p["fun"]) - delta * 100.0 / (1.1 * dl) * (0.3 if sleeping else 1.0))
		p["care"] = maxf(0.0, float(p["care"]) - delta * 100.0 / (2.2 * dl))
		if sleeping:
			p["energy"] = minf(100.0, float(p["energy"]) + delta * 100.0 / (0.25 * dl))
		else:
			p["energy"] = maxf(0.0, float(p["energy"]) - delta * 100.0 / (1.6 * dl))
		p["t"] = float(p["t"]) + delta
		p["emote_t"] = maxf(0.0, float(p["emote_t"]) - delta)
		if not g.indoor or g.interior.mode != "home":
			continue
		_ai(p, delta, night)


func mood(p: Dictionary) -> float:
	return (float(p["hunger"]) + float(p["fun"]) + float(p["care"]) + float(p["energy"])) * 0.25


func _ai(p: Dictionary, delta: float, night: bool) -> void:
	var st: String = p["st"]
	var pos: Vector2 = p["p"]
	if st == "walk":
		var to: Vector2 = p["to"]
		var d := to - pos
		var sp := 26.0 if str(p["sp"]) == "cat" else 30.0
		if d.length() < 1.5:
			p["st"] = str(p.get("then", "idle"))
			p["wait"] = randf_range(3.0, 8.0)
			p["t"] = 0.0
			if str(p["st"]) == "eat":
				p["wait"] = 2.5
			elif str(p["st"]) == "play":
				p["wait"] = 3.0
		else:
			p["p"] = pos + d.normalized() * minf(d.length(), sp * delta)
			if absf(d.x) > 0.3:
				p["flip"] = d.x < 0.0
		return
	if st == "sleep":
		if not night and float(p["energy"]) > 95.0:
			p["st"] = "idle"
			p["wait"] = 1.0
		return
	p["wait"] = float(p["wait"]) - delta
	if float(p["wait"]) > 0.0:
		return
	# Was als Nächstes? Müde -> Körbchen, hungrig -> Napf, sonst Spielzeug oder herumstreunen
	if night or float(p["energy"]) < 18.0:
		_go(p, _find(BEDS[str(p["sp"])]), "sleep")
	elif float(p["hunger"]) < 35.0 and randf() < 0.5:
		_go(p, _find(BOWLS), "idle")
		_emote(p, "hunger")
	elif randf() < 0.35:
		_go(p, _find(TOYS[str(p["sp"])]), "play")
	else:
		var tgt := pos + Vector2(randf_range(-70, 70), randf_range(-40, 40))
		if not g.interior.blocked(g.interior.ORIGIN + tgt) and tgt.y > 60.0:
			_go(p, tgt, "idle")
		else:
			p["wait"] = 0.8


func _go(p: Dictionary, tgt: Vector2, then: String) -> void:
	if tgt == Vector2.INF:
		p["wait"] = 2.0
		if then == "sleep":
			p["st"] = "sleep"
		return
	p["to"] = tgt
	p["then"] = then
	p["st"] = "walk"
	p["t"] = 0.0


## Mittelpunkt (unten) eines Möbelstücks der Liste im Haus, sonst Vector2.INF
func _find(names: Array) -> Vector2:
	var cand: Array = []
	for it in g.interior.items:
		if it.has("cat"):
			continue
		if names.has(str(it.get("n", ""))):
			var t: Texture2D = it["t"]
			cand.append((it["p"] as Vector2) + Vector2(t.get_width() * 0.5, t.get_height() - 4.0))
	for it in g.interior.floor_items:
		if names.has(str(it.get("n", ""))):
			var t2: Texture2D = it["t"]
			cand.append((it["p"] as Vector2) + t2.get_size() * 0.5 + Vector2(0, 2))
	if cand.is_empty():
		return Vector2.INF
	return cand[randi() % cand.size()]


func _emote(p: Dictionary, e: String) -> void:
	p["emote"] = e
	p["emote_t"] = 2.5


func near(world: Vector2) -> int:
	if not g.indoor or g.interior.mode != "home":
		return -1
	var best := -1
	var bd := 22.0
	for i in pets.size():
		var d: float = (g.interior.ORIGIN + (pets[i]["p"] as Vector2)).distance_to(world)
		if d < bd:
			bd = d
			best = i
	return best


# ---------------------------------------------------------------- Pflege

func open(i: int) -> void:
	sel = i
	g.menu_open = true
	g.menu_page = "petcare"
	g._play("menu", -8.0)
	var p: Dictionary = pets[i]
	if str(p["st"]) == "walk":
		p["st"] = "idle"
	p["wait"] = 4.0


func has_toy(sp: String) -> bool:
	return _find(TOYS[sp]) != Vector2.INF


## 0 füttern, 1 streicheln, 2 spielen, 3 bürsten
func care(action: int) -> void:
	if sel < 0 or sel >= pets.size():
		return
	var p: Dictionary = pets[sel]
	var nm: String = p["name"]
	var wpos: Vector2 = g.interior.ORIGIN + (p["p"] as Vector2)
	match action:
		0:
			if food <= 0:
				if str(p["sp"]) == "cat" and int(g.forage.get("forelle", 0)) > 0:
					g.forage["forelle"] = int(g.forage["forelle"]) - 1
				else:
					g._say("Kein Tierfutter mehr - beim Händler gibt es neues")
					g._play("nope", -6.0)
					return
			else:
				food -= 1
			if float(p["hunger"]) > 92.0:
				g._say("%s ist pappsatt" % nm)
			p["hunger"] = minf(100.0, float(p["hunger"]) + 65.0)
			p["love"] = minf(100.0, float(p["love"]) + 2.0)
			var bowl := _find(BOWLS)
			if bowl != Vector2.INF:
				_go(p, bowl, "eat")
			else:
				p["st"] = "eat"
				p["wait"] = 2.0
			g._say("%s frisst genüsslich" % nm)
			g._play("harvest", -8.0, 1.4)
		1:
			var last: float = float(_petted_t.get(sel, -99.0))
			var now: float = g.anim_t
			var k := 1.0 if now - last > 20.0 else 0.35
			_petted_t[sel] = now
			p["fun"] = minf(100.0, float(p["fun"]) + 16.0 * k)
			p["care"] = minf(100.0, float(p["care"]) + 8.0 * k)
			p["love"] = minf(100.0, float(p["love"]) + 1.5 * k)
			_emote(p, "love")
			g._say("%s %s" % [nm, "schnurrt zufrieden" if str(p["sp"]) == "cat" else "wedelt mit dem Schwanz"])
			g._play("cz_gift_love", -6.0, 1.1 if str(p["sp"]) == "cat" else 0.95)
			for n in 5:
				g.vfx.add("twinkle", wpos + Vector2(randf_range(-6, 6), -12 + randf_range(-4, 4)), Color(1.0, 0.5, 0.6), 0.4)
		2:
			if not has_toy(str(p["sp"])):
				g._say("Kauf bei Tom ein Spielzeug (Ball, Maus, Knochen oder Kratzbaum)")
				g._play("nope", -6.0)
				return
			if float(p["energy"]) < 15.0:
				g._say("%s ist zu müde zum Spielen" % nm)
				return
			p["fun"] = minf(100.0, float(p["fun"]) + 38.0)
			p["energy"] = maxf(0.0, float(p["energy"]) - 12.0)
			p["love"] = minf(100.0, float(p["love"]) + 3.0)
			_go(p, _find(TOYS[str(p["sp"])]), "play")
			g._say("%s jagt los!" % nm)
			g._play("step2", -4.0, 1.6)
		3:
			p["care"] = minf(100.0, float(p["care"]) + 45.0)
			p["love"] = minf(100.0, float(p["love"]) + 1.0)
			_emote(p, "shine")
			g._say("%s glänzt jetzt wieder" % nm)
			g._play("water", -10.0, 1.6)
	g._check_achievements()


## Jeden Morgen: glückliche Tiere mögen dich mehr und bringen Geschenke
func new_day() -> void:
	var gifts: Array = []
	for p in pets:
		var m := mood(p)
		if m >= 60.0:
			p["love"] = minf(100.0, float(p["love"]) + 5.0)
			if randf() < 0.55:
				var r := randf()
				if r < 0.5:
					var c := randi_range(10, 40) + int(float(p["love"]) * 0.4)
					g.coins += c
					gifts.append("%s: %d Münzen" % [p["name"], c])
				elif r < 0.75:
					g.forage["obst"] = int(g.forage["obst"]) + 2
					gifts.append("%s: 2 Obst" % p["name"])
				elif r < 0.9:
					g.forage["pilz"] = int(g.forage["pilz"]) + 2
					gifts.append("%s: 2 Pilze" % p["name"])
				else:
					g.forage["juwel"] = int(g.forage["juwel"]) + 1
					gifts.append("%s: ein Juwel!" % p["name"])
		elif m < 30.0:
			p["love"] = maxf(0.0, float(p["love"]) - 3.0)
		p["st"] = "idle"
		p["energy"] = maxf(float(p["energy"]), 70.0)
	if not gifts.is_empty():
		g._say("Geschenke deiner Tiere - " + ", ".join(gifts))


func hearts(p: Dictionary) -> int:
	return clampi(int(float(p["love"]) / 20.0), 0, 5)


# ---------------------------------------------------------------- Zeichnen (im Haus)

func draw_pet(i: int) -> void:
	var p: Dictionary = pets[i]
	var o: Vector2 = g.interior.ORIGIN
	var pos: Vector2 = o + (p["p"] as Vector2)
	var st: String = p["st"]
	var t: float = p["t"]
	g.draw_set_transform(pos.round(), 0.0, Vector2(1.0, 0.4))
	g.draw_circle(Vector2.ZERO, 6.0, Color(0, 0, 0, 0.22))
	g.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var flip: bool = p["flip"]
	var hop := 0.0
	if st == "play":
		hop = absf(sin(t * 9.0)) * 5.0
	if str(p["sp"]) == "cat":
		var pair: Array = g.wild.cat_tex[int(p["breed"]) % g.wild.cat_tex.size()]
		var tex: Texture2D = pair[0]
		var f := int(t * 4.0) % 7
		var sq := Vector2(1, 1)
		if st == "walk":
			tex = pair[1]
			f = int(t * 14.0) % 13
		elif st == "sleep":
			f = 0
			sq = Vector2(1.08, 0.82)
		elif st == "eat":
			sq = Vector2(1.0, 0.94 + absf(sin(t * 8.0)) * 0.06)
		g.draw_set_transform((pos + Vector2(0, -hop)).round(), 0.0, Vector2(-sq.x if flip else sq.x, sq.y))
		g.draw_texture_rect_region(tex, Rect2(-16, -29, 32, 32), Rect2(f * 32, 0, 32, 32))
	else:
		var row: Array = g.wild.DOG_ROWS[str(p["breed"])]
		var fd := 0
		var sq2 := Vector2(1, 1)
		if st == "walk" or st == "play":
			fd = int(t * 10.0) % int(row[1])
		elif st == "sleep":
			sq2 = Vector2(1.06, 0.78)
		elif st == "eat":
			sq2 = Vector2(1.0, 0.94 + absf(sin(t * 8.0)) * 0.06)
		else:
			sq2 = Vector2(1.0, 1.0 + sin(t * 2.4) * 0.02)
		var sc := 0.5
		g.draw_set_transform((pos + Vector2(0, -hop)).round(), 0.0, Vector2((-sc if flip else sc) * sq2.x, sc * sq2.y))
		var dfr: Array = g.wild.dog_frame(str(p["breed"]), st == "walk" or st == "play", t, fd)
		g.draw_texture_rect_region(dfr[0], Rect2(-32, -63, 64, 64), dfr[1])
	g.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	_draw_status(p, pos)


func _draw_status(p: Dictionary, pos: Vector2) -> void:
	var t: float = p["t"]
	var f: Font = g.hud.world_font()
	var st: String = p["st"]
	if st == "sleep":
		for k in 2:
			var ph := fmod(t * 0.6 + k * 0.5, 1.0)
			g.draw_string(f, pos + Vector2(6 + ph * 6.0, -18 - ph * 10.0), "z", HORIZONTAL_ALIGNMENT_LEFT, -1, 7 + k, Color(1, 1, 1, 1.0 - ph))
		return
	var em: String = p["emote"]
	if float(p["emote_t"]) <= 0.0:
		# von selbst zeigen, was fehlt
		if float(p["hunger"]) < 25.0:
			em = "hunger"
		elif float(p["fun"]) < 25.0:
			em = "sad"
		elif float(p["care"]) < 25.0:
			em = "dirty"
		elif mood(p) > 80.0 and fmod(t, 6.0) < 1.2:
			em = "love"
		else:
			return
	var bob := sin(g.anim_t * 4.0) * 1.0
	var bp := pos + Vector2(0, -30 + bob)
	match em:
		"love":
			var c := Color(1.0, 0.35, 0.5)
			g.draw_circle(bp + Vector2(-1.5, 0), 2.2, c)
			g.draw_circle(bp + Vector2(1.5, 0), 2.2, c)
			g.draw_colored_polygon(PackedVector2Array([bp + Vector2(-3.6, 0.6), bp + Vector2(3.6, 0.6), bp + Vector2(0, 4.4)]), c)
		"hunger":
			_bubble(bp)
			g.draw_texture_rect(g.hud._item_tex("fisch"), Rect2(bp - Vector2(5, 6), Vector2(10, 10)), false)
		"sad":
			_bubble(bp)
			g.draw_arc(bp + Vector2(0, 3), 2.5, PI + 0.4, TAU - 0.4, 6, Color(0.3, 0.4, 0.7), 1.0)
			g.draw_rect(Rect2(bp + Vector2(-3, -2), Vector2(1, 1)), Color(0.2, 0.2, 0.3))
			g.draw_rect(Rect2(bp + Vector2(2, -2), Vector2(1, 1)), Color(0.2, 0.2, 0.3))
		"dirty":
			_bubble(bp)
			for k in 3:
				g.draw_circle(bp + Vector2(-3 + k * 3, -1 + (k % 2) * 2), 1.2, Color(0.55, 0.42, 0.3))
		"shine":
			for k in 4:
				var a: float = g.anim_t * 3.0 + k * PI * 0.5
				g.draw_rect(Rect2(bp + Vector2(cos(a), sin(a)) * 6.0, Vector2(1, 1)), Color(1, 1, 0.8))


func _bubble(bp: Vector2) -> void:
	g.draw_circle(bp, 6.5, Color(1, 1, 1, 0.92))
	g.draw_circle(bp + Vector2(-2, 7), 1.4, Color(1, 1, 1, 0.92))


# ---------------------------------------------------------------- Speichern

func save() -> Dictionary:
	var pl: Array = []
	for p in pets:
		pl.append({"sp": p["sp"], "breed": p["breed"], "name": p["name"], "x": (p["p"] as Vector2).x, "y": (p["p"] as Vector2).y,
			"hunger": p["hunger"], "fun": p["fun"], "care": p["care"], "energy": p["energy"], "love": p["love"]})
	return {"pets": pl, "trust": trust, "food": food, "migrated": migrated}


func load_state(d: Dictionary) -> void:
	pets = []
	for e in d.get("pets", []):
		var sp := str(e["sp"])
		var breed: Variant = int(e["breed"]) if sp == "cat" else str(e["breed"])
		add_pet(sp, breed, str(e["name"]), float(e.get("love", 0.0)))
		var p: Dictionary = pets[pets.size() - 1]
		p["p"] = Vector2(float(e.get("x", 140.0)), float(e.get("y", 150.0)))
		p["to"] = p["p"]
		for k in ["hunger", "fun", "care", "energy"]:
			p[k] = float(e.get(k, 70.0))
	trust = {}
	var td: Dictionary = d.get("trust", {})
	for k in td.keys():
		trust[str(k)] = int(td[k])
	food = int(d.get("food", 3))
	migrated = bool(d.get("migrated", false))
