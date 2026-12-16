extends RefCounted
## Leben in Sonnental: Die Bewohner kommen tagsüber aus ihren Häusern, spazieren über Wege und
## Marktplatz, bleiben stehen, zeigen kleine Sprechblasen (Pipoya Popup Emotes) und gehen abends heim.
## Dazu ein paar Leute ohne eigenes Haus (Kind, Opa, Gärtnerin), die über die Hauptstraße kommen.

const Looks := preload("res://scripts/looks.gd")
var g
var folk: Array = []
var walk_tex: Dictionary = {}
var idle_tex: Dictionary = {}
var emote_tex: Texture2D

## Wegnetz (Weltkoordinaten): wird aus der Straße der Stadt (town.ROAD) aufgebaut
var NODES: Dictionary = {}
var EDGES: Array = []
## Lieblingsorte zum Stehenbleiben
var SPOTS: Array = []

## Emotes: [Zeile, Spalte] im 32x32-Raster, je 3 Bilder nebeneinander
const EMOTES := {"!": [0, 0], "?": [0, 3], "note": [0, 9], "sparkle": [0, 15], "heart": [0, 24], "zzz": [2, 0],
	"sun": [5, 6], "bread": [6, 27], "fish": [7, 9], "flower": [1, 12], "smile": [9, 12], "dots": [1, 21]}

const EXTRA := [
	{"id": "kid", "name": "Lio", "hair": "spikeyhair", "tint": Color(1.0, 0.95, 0.9), "home": "r0",
		"lines": ["Fang mich doch! ... Ach nee, ich bin zu schnell!", "Hast du schon die Mondhöhle gesehen? Unheimlich!", "Ich will später auch einen Hof haben!"],
		"emotes": ["note", "smile", "!"]},
	{"id": "opa", "name": "Opa Kurt", "hair": "bowlhair", "tint": Color(0.82, 0.82, 0.86), "home": "r2",
		"lines": ["Früher war hier alles nur Wiese.", "Gieß deine Pflanzen jeden Tag, dann wachsen sie.", "Im Winter wächst nicht viel - spar dir Vorräte!"],
		"emotes": ["sun", "dots", "zzz"]},
	{"id": "gaertnerin", "name": "Mira", "hair": "longhair", "tint": Color(0.92, 1.05, 0.9), "home": "r5",
		"lines": ["Blumen machen jede Stadt schöner.", "Die Kürbisse wachsen im Herbst am besten.", "Hast du die Bienen bei den Blumen gesehen?"],
		"emotes": ["flower", "heart", "sparkle"]},
]
## Weitere Stadtbewohner: Aussehen = [Haut, Haarfarbe, Kleidung, Akzent] (Indizes aus looks.gd)
const MORE := [
	{"id": "baeckerlehrling", "name": "Jonas", "hair": "mophair", "look": [1, 3, 8, 4], "home": "r3",
		"lines": ["Ich lerne gerade, Brot zu backen. Der Teig klebt überall!", "Frische Brötchen gibt es früh am Morgen.", "Bruno ist streng, aber fair."],
		"emotes": ["bread", "smile", "note"]},
	{"id": "fischer", "name": "Ole", "hair": "shorthair", "look": [2, 10, 1, 1], "home": "r9",
		"lines": ["Im Angelteich beißen die Forellen am besten bei Regen.", "Geduld ist das ganze Geheimnis beim Angeln.", "Mein Rekord: ein Goldfisch! Glaubt mir keiner."],
		"emotes": ["fish", "sun", "dots"]},
	{"id": "studentin", "name": "Yara", "hair": "curlyhair", "look": [4, 2, 6, 3], "home": "r6",
		"lines": ["Ich schreibe eine Arbeit über Bauernhöfe. Darf ich zuschauen?", "Deine Felder sehen toll aus!", "Hier in Sonnental ist es so friedlich."],
		"emotes": ["?", "heart", "note"]},
	{"id": "schmied", "name": "Gustav", "hair": "bowlhair", "look": [3, 11, 9, 5], "home": "r8",
		"lines": ["Mit der richtigen Hacke geht die Arbeit doppelt so schnell.", "Erz findest du tief in den Höhlen.", "Ich hab schon Schwerter für Helden geschmiedet!"],
		"emotes": ["dots", "!", "smile"]},
	{"id": "imkerin", "name": "Lotte", "hair": "longhair", "look": [1, 8, 3, 1], "home": "r5",
		"lines": ["Bienen sind fleißiger als wir alle.", "Honig macht jeden Tag süßer.", "Pst, nicht erschrecken - sie sind ganz friedlich."],
		"emotes": ["flower", "sparkle", "sun"]},
	{"id": "postbote", "name": "Emil", "hair": "spikeyhair", "look": [2, 4, 4, 0], "home": "r7",
		"lines": ["Ich bringe die Post. Heute leider nichts für dich.", "Jeden Tag 20 Kilometer zu Fuß!", "Manchmal verlaufe ich mich im Wald."],
		"emotes": ["!", "note", "sun"]},
	{"id": "malerin", "name": "Greta", "hair": "curlyhair", "look": [0, 9, 10, 6], "home": "r10",
		"lines": ["Ich suche das perfekte Licht für mein Bild.", "Der Herbst hat die schönsten Farben.", "Malst du auch? Ich leihe dir einen Pinsel!"],
		"emotes": ["sparkle", "heart", "smile"]},
	{"id": "wanderer", "name": "Ben", "hair": "shorthair", "look": [5, 2, 11, 5], "home": "r1",
		"lines": ["Ich bin nur auf der Durchreise... schon seit drei Jahren.", "Hinter dem Wald gibt es eine Mondhöhle.", "Hast du einen Apfel übrig?"],
		"emotes": ["sun", "dots", "?"]},
	{"id": "kind2", "name": "Mia", "hair": "bowlhair", "look": [1, 7, 7, 4], "home": "r4",
		"lines": ["Wer zuerst am Brunnen ist, hat gewonnen!", "Ich hab einen Frosch gefangen. Er heißt Herbert.", "Bist du der Bauer? Cool!"],
		"emotes": ["smile", "note", "heart"]},
]
const LOOKS := {"rosa": [0, 1, 7, 1], "bruno": [2, 11, 0, 1], "tom": [0, 5, 4, 4], "fiona": [3, 3, 8, 0], "tina": [1, 6, 1, 2],
	"kid": [0, 8, 5, 3], "opa": [1, 10, 5, 4], "gaertnerin": [4, 0, 1, 3]}

const WEAR := {"bruno": [6, -1], "opa": [5, 0], "gaertnerin": [0, -1], "fischer": [0, -1], "baeckerlehrling": [10, -1], "schmied": [12, -1],
	"imkerin": [8, -1], "postbote": [2, -1], "malerin": [-1, 2], "studentin": [-1, 0], "kind2": [9, -1], "rosa": [4, -1], "tom": [2, -1],
	"wanderer": [5, -1], "kid": [1, -1]}

const NPC_EMOTES := {"rosa": ["sparkle", "sun", "heart"], "bruno": ["bread", "heart", "note"], "tom": ["dots", "!", "smile"],
	"fiona": ["fish", "note", "sun"], "tina": ["heart", "flower", "smile"]}


func _build_net() -> void:
	NODES = {}
	EDGES = []
	SPOTS = []
	var tn = g.town
	var nr: int = tn.ROAD.size()
	for i in nr:
		NODES["r%d" % i] = tn.road_pos(i)
		SPOTS.append("r%d" % i)
		if i < nr - 1:
			NODES["h%d" % i] = (tn.road_pos(i) + tn.road_pos(i + 1)) * 0.5
			EDGES.append(["r%d" % i, "h%d" % i])
			EDGES.append(["h%d" % i, "r%d" % (i + 1)])
			SPOTS.append("h%d" % i)
	NODES["pz_a"] = Vector2(124 * 16 + 8, 50 * 16)
	NODES["pz_b"] = Vector2(134 * 16 + 8, 50 * 16)
	EDGES.append(["pz_a", "pz_b"])
	EDGES.append(["pz_a", "r2"])
	EDGES.append(["pz_b", "r3"])
	SPOTS.append("pz_a")
	SPOTS.append("pz_b")
	for i in tn.HOUSES.size():
		var h: Dictionary = tn.HOUSES[i]
		var id: String = h["id"]
		var lk: Vector2i = h["lk"]
		var dp: Vector2 = tn.door_pos(i) + Vector2(0, 4)
		NODES["k_" + id] = Vector2(dp.x, float(lk.y + 1) * 16.0)
		NODES["l_" + id] = Vector2(float(lk.x + 1) * 16.0, float(lk.y + 1) * 16.0)
		EDGES.append(["d_" + id, "k_" + id])
		EDGES.append(["k_" + id, "l_" + id])
		var best := "r0"
		var bd := 1e9
		for n in NODES.keys():
			if str(n).begins_with("r") or str(n).begins_with("h"):
				var d: float = (NODES[n] as Vector2).distance_to(NODES["l_" + id])
				if d < bd:
					bd = d
					best = n
		EDGES.append(["l_" + id, best])


func setup(game) -> void:
	g = game
	_build_net()
	emote_tex = load("res://assets/ui/emotes.png")
	for id in g.town.NPCS.keys():
		if id == "pater":
			continue
		var npc: Dictionary = g.town.NPCS[id]
		folk.append({"id": id, "name": npc["name"], "hair": npc["hair"], "tint": npc["tint"], "npc": true,
			"home": "d_" + id, "emotes": NPC_EMOTES.get(id, ["smile"])})
	folk.append({"id": "pater", "name": "Pater Anselm", "hair": "bowlhair", "tint": Color(0.78, 0.78, 0.86), "npc": true,
		"home": "r0", "emotes": ["dots"], "static": true})
	for e in EXTRA:
		var f: Dictionary = e.duplicate()
		f["npc"] = false
		folk.append(f)
	for e in MORE:
		var f2: Dictionary = e.duplicate()
		f2["npc"] = false
		folk.append(f2)
	for f in folk:
		var h: String = f["hair"]
		var lk: Array = f.get("look", LOOKS.get(f["id"], [0, 0, 0, 0]))
		if lk != [0, 0, 0, 0]:
			f["tint"] = Color(1, 1, 1)
		var tk: String = "%s|%d|%d|%d|%d" % [h, lk[0], lk[1], lk[2], lk[3]]
		f["tkey"] = tk
		if not walk_tex.has(tk):
			walk_tex[tk] = Looks.recolor(load("res://assets/sunnyside/hd/player_%s_walk.png" % h), lk)
			idle_tex[tk] = Looks.recolor(load("res://assets/sunnyside/hd/player_%s_idle.png" % h), lk)
		f["out"] = false
		f["p"] = Vector2.ZERO
		f["path"] = []
		f["wait"] = randf_range(0.0, 6.0)
		f["t"] = randf() * 5.0
		f["flip"] = false
		f["emote"] = ""
		f["emote_t"] = 0.0
		f["leave_at"] = randf_range(0.08, 0.2)
		f["back_at"] = randf_range(0.56, 0.66)
		if bool(f.get("static", false)):
			f["out"] = true
			f["p"] = Vector2(135.0 * 16.0 - 18.0, 29.0 * 16.0)


func _node(n: String) -> Vector2:
	if n.begins_with("d_"):
		var id := n.substr(2)
		for i in g.town.HOUSES.size():
			if g.town.HOUSES[i]["id"] == id:
				return g.town.door_pos(i) + Vector2(0, 4)
	return NODES[n]


func _neighbors(n: String) -> Array:
	var out: Array = []
	for e in EDGES:
		if e[0] == n:
			out.append(e[1])
		elif e[1] == n:
			out.append(e[0])
	return out


## Kürzester Weg im Wegnetz (Breitensuche)
func _route(a: String, b: String) -> Array:
	var prev := {a: ""}
	var q: Array = [a]
	while not q.is_empty():
		var c: String = q.pop_front()
		if c == b:
			break
		for nb in _neighbors(c):
			if not prev.has(nb):
				prev[nb] = c
				q.append(nb)
	if not prev.has(b):
		return []
	var path: Array = []
	var c2 := b
	while c2 != "":
		path.push_front(c2)
		c2 = prev[c2]
	return path


func _nearest(p: Vector2) -> String:
	var best := "r2"
	var bd := 1e9
	for n in NODES.keys():
		var d: float = p.distance_to(NODES[n])
		if d < bd:
			bd = d
			best = n
	return best


func is_out(id: String) -> bool:
	for f in folk:
		if f["id"] == id:
			return bool(f["out"])
	return false


func update(delta: float) -> void:
	var dk: float = g.day_time / g.DAY_LENGTH
	var rainy: bool = g.is_rainy()
	for f in folk:
		f["t"] = float(f["t"]) + delta
		f["emote_t"] = maxf(0.0, float(f["emote_t"]) - delta)
		if bool(f.get("static", false)):
			f["flip"] = g.player.x < (f["p"] as Vector2).x
			continue
		var want_out: bool = dk > float(f["leave_at"]) and dk < float(f["back_at"]) and not rainy
		if not bool(f["out"]):
			if want_out and not g.indoor:
				f["out"] = true
				f["p"] = _node(f["home"])
				f["path"] = _route(f["home"], str(SPOTS[randi() % SPOTS.size()]))
				f["going_home"] = false
			continue
		# Spieler steht daneben: stehen bleiben und hinschauen
		var pp: Vector2 = f["p"]
		if g.area == "town" and pp.distance_to(g.player) < 22.0:
			f["flip"] = g.player.x < pp.x
			f["talking"] = true
			continue
		f["talking"] = false
		var path: Array = f["path"]
		if path.is_empty():
			if not want_out and not bool(f.get("going_home", false)):
				f["path"] = _route(_nearest(pp), f["home"])
				f["going_home"] = true
				continue
			if bool(f.get("going_home", false)):
				f["out"] = false
				continue
			f["wait"] = float(f["wait"]) - delta
			if randf() < delta * 0.12 and float(f["emote_t"]) <= 0.0:
				var em: Array = f["emotes"]
				f["emote"] = em[randi() % em.size()]
				f["emote_t"] = 2.2
			if float(f["wait"]) <= 0.0:
				f["path"] = _route(_nearest(pp), str(SPOTS[randi() % SPOTS.size()]))
				f["wait"] = randf_range(3.0, 9.0)
			continue
		var tgt := _node(path[0])
		var spd := 26.0 if (f["id"] != "kid" and f["id"] != "kind2") else 40.0
		var np := pp.move_toward(tgt, spd * delta)
		if absf(tgt.x - pp.x) > 0.5:
			f["flip"] = tgt.x < pp.x
		f["p"] = np
		if np.distance_to(tgt) < 1.0:
			path.pop_front()


func near(p: Vector2) -> Dictionary:
	if g.area != "town":
		return {}
	for f in folk:
		if bool(f["out"]) and (f["p"] as Vector2).distance_to(p) < 20.0:
			return f
	return {}


func collect(view: Rect2, ents: Array) -> void:
	if g.area != "town":
		return
	for n in folk.size():
		var f: Dictionary = folk[n]
		if bool(f["out"]) and view.grow(30.0).has_point(f["p"]):
			ents.append([(f["p"] as Vector2).y, 17, n])


func draw(n: int) -> void:
	var f: Dictionary = folk[n]
	var p: Vector2 = (f["p"] as Vector2).round()
	var h: String = f["tkey"]
	var moving: bool = not (f["path"] as Array).is_empty() and not bool(f.get("talking", false))
	var tx: Texture2D = walk_tex[h] if moving else idle_tex[h]
	var fr := int(float(f["t"]) * (10.0 if moving else 6.0)) % (8 if moving else 9)
	var sc := (0.85 if (f["id"] == "kid" or f["id"] == "kind2") else 1.0) * 1.25
	g.draw_set_transform(p, 0.0, Vector2(1.0, 0.4))
	g.draw_circle(Vector2.ZERO, 5.0 * sc, Color(0, 0, 0, 0.22))
	g.draw_set_transform(p, 0.0, Vector2((-1.0 if f["flip"] else 1.0) * sc, sc))
	g.draw_texture_rect_region(tx, Rect2(Vector2(-48, -39), Vector2(96, 64)), Rect2(fr * 192, 0, 192, 128), f["tint"])
	g.draw_wear(WEAR.get(f["id"], [-1, -1]), "walk" if moving else "idle", fr, Vector2(-48, -39))
	g.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# Sprechblase: Auftrag (!) hat Vorrang, sonst ab und zu ein Gefühl
	var em := ""
	if bool(f["npc"]) and (g.town.npc_state(f["id"]) == 1 or g.story_state(f["id"]) == 1):
		em = "!"
	elif bool(f["npc"]) and (g.town.npc_state(f["id"]) == 2 or g.story_state(f["id"]) == 2):
		em = "sparkle"
	elif float(f["emote_t"]) > 0.0:
		em = f["emote"]
	if em != "":
		var rc: Array = EMOTES[em]
		var ef := int(float(f["t"]) * 5.0) % 3
		var bob := roundf(sin(float(f["t"]) * 4.0) * 1.0)
		g.draw_texture_rect_region(emote_tex, Rect2(p + Vector2(-8, -48 + bob), Vector2(16, 16)),
				Rect2((int(rc[1]) + ef) * 32, int(rc[0]) * 32, 32, 32))
	if bool(f.get("talking", false)):
		var fnt: Font = g.hud.world_font()
		g.draw_string(fnt, p + Vector2(-40, -26), str(f["name"]), HORIZONTAL_ALIGNMENT_CENTER, 80, 8, Color(1, 1, 1, 0.9))
