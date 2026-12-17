extends RefCounted
## Hof-Gebäude, Zäune, Blumen und die Stadt Sonnental mit ihren Bewohnern.
## Alles hier ist Kulisse ("props") ohne Speicherstand; gespeichert werden nur gebaute Gebäude und Aufträge.

const FARM_W := 96
const TOWN_RECT := Rect2i(96, 6, 54, 100)
const CAVE_RES := Rect2i(83, 33, 6, 5)
const CAVE_POS := Vector2(1384.0, 600.0)
const FOREST_RES := Rect2i(0, 25, 5, 9)
const FOREST_POS := Vector2(40.0, 476.0)
const CELLAR_POS := Vector2(130.0 * 16.0 + 8.0, 28.0 * 16.0)
const GRAVE_POS := Vector2(135.0 * 16.0, 20.0 * 16.0)
const RANCH := Rect2i(20, 11, 17, 13)
const GLASS_AREA := Rect2i(58, 13, 10, 9)
const GLASS_BEDS := Rect2i(60, 19, 7, 2)
const WELL_RES := Rect2i(31, 25, 5, 3)
const WELL_POS := Vector2(536.0, 432.0)
const BARN_POS := Vector2(408.0, 288.0)
const COOP_POS := Vector2(520.0, 320.0)
const GLASS_POS := Vector2(1016.0, 288.0)
const WELL_RANGE := 9.0
const BUILD_ORDER := ["well", "coop", "barn", "glass"]
const BUILD_INFO := {
	"well": {"name": "Brunnen", "coins": 60, "wood": 0, "stone": 12,
		"desc": "Gießt jeden Morgen alle bepflanzten Felder im Umkreis von 9 Kacheln."},
	"coop": {"name": "Hühnerstall", "coins": 120, "wood": 20, "stone": 0,
		"desc": "Begehbar: Die Hühner legen jeden Tag 3 Eier in die Nester. Drinnen einsammeln."},
	"barn": {"name": "Scheune", "coins": 300, "wood": 40, "stone": 10,
		"desc": "Begehbar: Zwei Kühe zum Melken, dazu Ställe für Schweine und Schafe mit Futterraufe."},
	"glass": {"name": "Gewächshaus", "coins": 400, "wood": 25, "stone": 25,
		"desc": "Die Beete davor wachsen in jeder Jahreszeit und gehen im Winter nicht ein."},
}
const WERK_RES := Rect2i(58, 23, 26, 5)
const GRUFT_RES := Rect2i(88, 32, 9, 6)
## Gebäude frei platzierbar: Ankerkachel (Fußpunkt) -> belegte Kacheln relativ dazu
const BUILD_OFF := {"well": Vector2i(0, -1), "coop": Vector2i(-1, -2), "barn": Vector2i(-2, -3), "glass": Vector2i(-2, -3)}
const DEFAULT_TILE := {"well": Vector2i(33, 27), "coop": Vector2i(32, 20), "barn": Vector2i(25, 18), "glass": Vector2i(63, 18)}
const BUILD_RECT := {
	"well": Rect2i(33, 26, 2, 1), "coop": Rect2i(31, 18, 3, 2), "barn": Rect2i(23, 15, 5, 3),
	"glass": Rect2i(61, 15, 5, 3),
}
## lk = Punkt auf der Straße, zu dem der Weg von der Haustür führt
const HOUSES := [
	{"id": "rosa", "name": "Rathaus", "tex": "house_red", "flip": false, "hx": 104, "fr": 26, "lk": Vector2i(106, 29)},
	{"id": "bruno", "name": "Bäckerei", "tex": "house_orange", "flip": true, "hx": 110, "fr": 38, "lk": Vector2i(122, 40)},
	{"id": "tom", "name": "Tischlerei", "tex": "house_teal", "flip": false, "hx": 124, "fr": 67, "lk": Vector2i(126, 71)},
	{"id": "fiona", "name": "Fischerhütte", "tex": "house_blue", "flip": true, "hx": 118, "fr": 99, "lk": Vector2i(120, 103)},
	{"id": "tina", "name": "Tierhandlung", "tex": "house_purple", "flip": false, "hx": 126, "fr": 131, "lk": Vector2i(128, 135)},
]
const DECO_HOUSES := [
	{"back": true, "flip": false, "hx": 100, "fr": 46, "tex": "house_blue", "lk": Vector2i(116, 49)},
	{"back": false, "flip": true, "hx": 142, "fr": 62, "tex": "house_red", "lk": Vector2i(139, 64)},
	{"back": true, "flip": false, "hx": 100, "fr": 84, "tex": "house_green", "lk": Vector2i(112, 86)},
	{"back": true, "flip": true, "hx": 142, "fr": 118, "tex": "house_orange", "lk": Vector2i(139, 120)},
	{"back": false, "flip": true, "hx": 124, "fr": 149, "tex": "house_jade", "lk": Vector2i(117, 151)},
	{"back": false, "flip": false, "hx": 100, "fr": 128, "tex": "house_purple", "lk": Vector2i(112, 132)},
]
## Erhöhungen (Plateaus) mit Klippenwand (unten 2 Kacheln) und Treppe: r = Fläche, sx = linke Kachel der Treppe
const PLATEAUS := [
	{"r": Rect2i(129, 5, 12, 8), "sx": 136, "name": "Aussichtshügel"},
	{"r": Rect2i(136, 30, 11, 10), "sx": 141, "name": "Ostterrasse"},
	{"r": Rect2i(129, 80, 9, 10), "sx": 133, "name": "Kleiner Hügel"},
	{"r": Rect2i(99, 108, 11, 10), "sx": 104, "name": "Westterrasse"},
	{"r": Rect2i(131, 140, 11, 9), "sx": 136, "name": "Südblick"},
	# Hof: Terrassen mit Treppe nach Süden (Ackern auf der Fläche ist erlaubt, nur der Rand ist fest)
	{"r": Rect2i(44, 4, 12, 8), "sx": 49, "name": "Nordterrasse"},
	{"r": Rect2i(34, 40, 12, 10), "sx": 39, "name": "Weidenhügel"},
	{"r": Rect2i(54, 38, 11, 9), "sx": 59, "name": "Teichblick"},
	{"r": Rect2i(84, 4, 9, 8), "sx": 88, "name": "Ostblick"},
]
## Hauptstraße: eine lange S-Kurve durch den Stadtteil (Eckpunkte, Straße 2 Kacheln breit)
const ROAD := [Vector2i(97, 29), Vector2i(122, 29), Vector2i(122, 46), Vector2i(138, 46), Vector2i(138, 71),
	Vector2i(112, 71), Vector2i(112, 103), Vector2i(138, 103), Vector2i(138, 135), Vector2i(116, 135), Vector2i(116, 155)]
const NPCS := {
	"rosa": {"name": "Rosa", "title": "Bürgermeisterin", "hair": "longhair", "tint": Color(1.0, 0.88, 0.95),
		"hello": "Willkommen in Sonnental! Ich bin Rosa, die Bürgermeisterin.",
		"thanks": ["Sonnental blüht dank dir auf!", "Du bist eine echte Bereicherung für unsere Stadt."]},
	"bruno": {"name": "Bruno", "title": "Bäcker", "hair": "mophair", "tint": Color(1.0, 0.95, 0.85),
		"hello": "Hallo! Bei mir duftet es immer nach frischem Brot.",
		"thanks": ["Mein Brot schmeckt dank dir noch besser!", "Komm vorbei, wenn du Hunger hast."]},
	"tom": {"name": "Tom", "title": "Tischler", "hair": "shorthair", "tint": Color(0.95, 1.0, 0.92),
		"hello": "Tag! Ich bin Tom. An der Werkbank baue ich dir gern etwas für deinen Hof.",
		"thanks": ["Gutes Holz, gute Arbeit.", "Schau an der Werkbank vorbei, wenn du bauen willst."]},
	"fiona": {"name": "Fiona", "title": "Fischerin", "hair": "curlyhair", "tint": Color(0.9, 0.96, 1.05),
		"hello": "Hallo, Landwirt! Das Wasser hier ist voller Fische.",
		"thanks": ["Der Fang des Tages gehört dir!", "Petri Heil!"]},
	"pater": {"name": "Pater Anselm", "title": "Priester", "hair": "bowlhair", "tint": Color(0.78, 0.78, 0.86),
		"hello": "Friede sei mit dir, Wanderer.",
		"thanks": ["Hinter der Kirche ruhen die Seelen. Sei leise dort.", "Der Keller bleibt versiegelt, bis die Zeit reif ist.", "Die Glocke läutet für alle, die tapfer sind."]},
	"tina": {"name": "Tina", "title": "Tierzüchterin", "hair": "spikeyhair", "tint": Color(1.0, 0.92, 0.9),
		"hello": "Hi! Ich liebe Tiere. Ich bin Tina.",
		"thanks": ["Deine Tiere haben Glück mit dir.", "Pass gut auf sie auf!"]},
}
const QUESTS := {
	"pater": [],
	"rosa": [
		{"text": "Bring mir 6 Karotten für das Stadtfest.", "src": "harvest", "key": "karotte", "n": 6, "coins": 60,
			"seed": "kuerbis", "seed_n": 2},
		{"text": "Das Fest braucht noch 4 Kürbisse!", "src": "harvest", "key": "kuerbis", "n": 4, "coins": 140,
			"seed": "", "seed_n": 0}],
	"bruno": [
		{"text": "Ich brauche 6 frische Eier für meinen Kuchen. (Hühnerstall)", "src": "forage", "key": "frischei", "n": 6,
			"coins": 90, "seed": "", "seed_n": 0},
		{"text": "Bring mir 5 Kartoffeln für mein Brot.", "src": "harvest", "key": "kartoffel", "n": 5, "coins": 110,
			"seed": "kartoffel", "seed_n": 4}],
	"tom": [
		{"text": "Ich brauche 20 Holz für ein Bauprojekt.", "src": "wood", "key": "", "n": 20, "coins": 80,
			"seed": "", "seed_n": 0},
		{"text": "Bring mir 12 Steine für ein Fundament.", "src": "stone", "key": "", "n": 12, "coins": 120,
			"seed": "", "seed_n": 0}],
	"fiona": [
		{"text": "Fang mir bitte 2 Forellen!", "src": "forage", "key": "forelle", "n": 2, "coins": 70,
			"seed": "", "seed_n": 0},
		{"text": "Ein Karpfen wäre mal etwas Feines. Bringst du mir einen?", "src": "forage", "key": "karpfen", "n": 1,
			"coins": 120, "seed": "", "seed_n": 0}],
	"tina": [
		{"text": "Meine Tiere brauchen Milch: bring mir 4 Milch. (Scheune)", "src": "forage", "key": "milch", "n": 4,
			"coins": 100, "seed": "", "seed_n": 0},
		{"text": "Bring mir 5 Kohlköpfe als Futter.", "src": "harvest", "key": "kohl", "n": 5, "coins": 120,
			"seed": "", "seed_n": 0}],
}
const FENCE_MAP := {0: Vector2i(0, 3), 1: Vector2i(0, 2), 4: Vector2i(0, 0), 5: Vector2i(0, 1), 2: Vector2i(1, 0),
	8: Vector2i(3, 0), 10: Vector2i(2, 0), 6: Vector2i(1, 1), 12: Vector2i(3, 1), 14: Vector2i(2, 1),
	7: Vector2i(1, 2), 13: Vector2i(3, 2), 15: Vector2i(2, 2), 3: Vector2i(1, 3), 9: Vector2i(3, 3), 11: Vector2i(2, 3)}
const FLOWERS := ["fl_tulip_red", "fl_tulip_yel", "fl_flower_red", "fl_flower_yel", "fl_daisy_red", "fl_daisy_yel",
	"fl_bush_red", "fl_bush_yel"]
const POTS := ["fl_pot_red", "fl_pot_yel", "fl_pot2_red", "fl_pot2_yel", "fl_pot3_red", "fl_pot3_yel"]

var g
var tex: Dictionary = {}
var props: Array = []
var fence: Dictionary = {}
var lamp_pos: Array = []
var solid_tiles: Array = []
var built := {"well": false, "coop": false, "barn": false, "glass": false}
var bpos := {"well": Vector2i(33, 27), "coop": Vector2i(32, 20), "barn": Vector2i(25, 18), "glass": Vector2i(63, 18)}
## Selbst gesetzte Zäune
var user_fence: Dictionary = {}
var pending: Dictionary = {}     # bezahlte, noch nicht aufgestellte Gebäude
var fence_kit := 0
var base_fence: Dictionary = {}


func foot(id: String) -> Vector2:
	var t: Vector2i = bpos[id]
	return Vector2(t.x * 16 + 8, t.y * 16)


func brect(id: String, tile: Vector2i = Vector2i(-9999, 0)) -> Rect2i:
	var t: Vector2i = bpos[id] if tile.x == -9999 else tile
	var r: Rect2i = BUILD_RECT[id]
	return Rect2i(t + BUILD_OFF[id], r.size)


func glass_beds() -> Rect2i:
	return Rect2i((bpos["glass"] as Vector2i) + Vector2i(-3, 1), GLASS_BEDS.size)
var npc_q := {}
var npc_taken := {}
var _in_town := false


func tx_(name: String) -> Texture2D:
	if not tex.has(name):
		if name.begins_with("house_") and (name.ends_with("_f") or name.ends_with("_b") or name.ends_with("_bf")):
			tex[name] = _house_variant(name)
		else:
			tex[name] = load("res://assets/town/%s.png" % name)
	return tex[name]


## Gespiegelte Häuser (Tür rechts) und Rückansicht ohne Tür (Wand mit Fenster), damit nicht alle gleich stehen
func _house_variant(name: String) -> Texture2D:
	var flip := name.ends_with("_f") or name.ends_with("_bf")
	var back := name.ends_with("_b") or name.ends_with("_bf")
	var base_name := name.substr(0, name.rfind("_"))
	var img: Image = (load("res://assets/town/%s.png" % base_name) as Texture2D).get_image()
	img.convert(Image.FORMAT_RGBA8)
	if back:
		img.blit_rect(img, Rect2i(3, 86, 14, 25), Vector2i(20, 86))
		img.blit_rect(img, Rect2i(46, 89, 10, 13), Vector2i(22, 90))
	if flip:
		img.flip_x()
	return ImageTexture.create_from_image(img)


# ---------------------------------------------------------------- Abfragen

func reserved(tx: int, ty: int) -> bool:
	var p := Vector2i(tx, ty)
	return TOWN_RECT.has_point(p) or CAVE_RES.has_point(p) or FOREST_RES.has_point(p) or WERK_RES.has_point(p) \
			or GRUFT_RES.has_point(p)


func in_glass(tx: int, ty: int) -> bool:
	return bool(built["glass"]) and glass_beds().has_point(Vector2i(tx, ty))


func house_x(i: int) -> int:
	return int(HOUSES[i]["hx"])


func house_foot(i: int) -> float:
	return float(int(HOUSES[i]["fr"])) * 16.0


func door_pos(i: int) -> Vector2:
	var dxo := 45.0 if bool(HOUSES[i].get("flip", false)) else 37.0
	return Vector2(float(house_x(i)) * 16.0 + dxo, house_foot(i) + 6.0)


## Nachtlichter der Stadt: Laternen und beleuchtete Fenster in Kameranähe.
func light_sources(ctr: Vector2) -> Array:
	var out: Array = []
	for lp in lamp_pos:
		var p: Vector2 = lp[0]
		if absf(p.x - ctr.x) < 400.0 and absf(p.y - ctr.y) < 250.0:
			var lc := Color(0.75, 0.82, 1.0) if bool(lp[1]) else Color(1.0, 0.8, 0.5)
			out.append([p + Vector2(0.0, -14.0), 78.0, 0.9, lc])
	for i in HOUSES.size():
		var wp := Vector2(float(house_x(i)) * 16.0 + 40.0, house_foot(i) - 26.0)
		if absf(wp.x - ctr.x) < 400.0 and absf(wp.y - ctr.y) < 250.0:
			out.append([wp, 54.0, 0.85, Color(1.0, 0.78, 0.4)])
	out.sort_custom(func(a, b): return (a[0] as Vector2).distance_to(ctr) < (b[0] as Vector2).distance_to(ctr))
	return out


const FOUNTAIN_POS := Vector2(129 * 16 + 8, 49 * 16 - 14)


func forest_near(p: Vector2) -> bool:
	return p.distance_to(FOREST_POS + Vector2(0.0, 12.0)) < 24.0


func cellar_near(p: Vector2) -> bool:
	return p.distance_to(CELLAR_POS + Vector2(0.0, 10.0)) < 24.0


func grave_near(p: Vector2) -> bool:
	return p.distance_to(GRAVE_POS + Vector2(0.0, 10.0)) < 24.0


func cave_near(p: Vector2) -> bool:
	return p.distance_to(CAVE_POS + Vector2(0.0, 6.0)) < 22.0


func house_near(p: Vector2) -> int:
	for i in HOUSES.size():
		if p.distance_to(door_pos(i)) < 22.0:
			return i
	return -1


func quest_of(id: String) -> Dictionary:
	var list: Array = QUESTS[id]
	var qi: int = int(npc_q.get(id, 0))
	if qi >= list.size():
		return {}
	return list[qi]


func have_of(q: Dictionary) -> int:
	var src: String = q["src"]
	if src == "harvest":
		return int(g.harvest_inv[q["key"]])
	if src == "forage":
		return int(g.forage[q["key"]])
	if src == "wood":
		return int(g.wood)
	return int(g.stone)


## 0 = nichts, 1 = neuer Auftrag, 2 = abgabebereit, 3 = läuft
func npc_state(id: String) -> int:
	var q := quest_of(id)
	if q.is_empty():
		return 0
	if not bool(npc_taken.get(id, false)):
		return 1
	if have_of(q) >= int(q["n"]):
		return 2
	return 3


# ---------------------------------------------------------------- Erzeugen

func _prop(name: String, foot: Vector2, extra: Dictionary = {}) -> Dictionary:
	var t := tx_(name)
	var d := {"t": t, "p": foot - Vector2(roundf(t.get_width() * 0.5), t.get_height()), "y": foot.y}
	for k in extra.keys():
		d[k] = extra[k]
	props.append(d)
	return d


func _tile_ok(p: Vector2i) -> bool:
	if p.x < 1 or p.y < 1 or p.x >= g.W - 1 or p.y >= g.H - 1:
		return false
	var i: int = p.y * g.W + p.x
	return g.ground[i] == g.G_GRASS and not g.solid[i]


func _fline(a: Vector2i, b: Vector2i, gaps: Array = []) -> void:
	var d := Vector2i(signi(b.x - a.x), signi(b.y - a.y))
	var p := a
	for guard in 400:
		var key: int = p.x if d.y == 0 else p.y
		if not gaps.has(key) and _tile_ok(p):
			fence[p] = true
		if p == b:
			break
		p += d


## Blumenkacheln der Stadt: pflückbar, wachsen nach (Tage bis zum Nachwachsen in flower_gone).
var flower_tiles := {}
var flower_gone := {}


func pluck_flower(tx: int, ty: int) -> bool:
	var i: int = ty * g.W + tx
	if not flower_tiles.has(i) or flower_gone.has(i) or g.season == 3:
		return false
	flower_gone[i] = 3
	return true


func regrow_flowers() -> void:
	for k in flower_gone.keys():
		flower_gone[k] = int(flower_gone[k]) - 1
		if int(flower_gone[k]) <= 0:
			flower_gone.erase(k)


func _flower_at(tx: int, ty: int, seed_n: int) -> void:
	var i: int = ty * g.W + tx
	if tx < 1 or ty < 1 or tx >= g.W - 1 or ty >= g.H - 1 or g.ground[i] != g.G_GRASS or g.solid[i]:
		return
	var h: int = (tx * 7 + ty * 13 + seed_n * 5) % 8
	var h2: int = (tx * 3 + ty * 11 + seed_n * 7) % 8
	_prop(FLOWERS[h], Vector2(tx * 16 + 5 + (tx % 3), ty * 16 + 15), {"fl": i})
	_prop(FLOWERS[h2], Vector2(tx * 16 + 11 + (ty % 3), ty * 16 + 13), {"fl": i})
	g.occ[i] = true
	flower_tiles[i] = true


func _pot_at(tx: int, ty: int, seed_n: int) -> void:
	var i: int = ty * g.W + tx
	if g.ground[i] == g.G_WATER or g.solid[i]:
		return
	_prop(POTS[(tx * 5 + ty * 3 + seed_n) % POTS.size()], Vector2(tx * 16 + 8, ty * 16 + 15))
	g.occ[i] = true


var smith_pos := Vector2.ZERO


func _smith(tx: int, ty: int) -> void:
	for dx in range(-1, 2):
		var i: int = ty * g.W + tx + dx
		if g.solid[i] or g.ground[i] == g.G_WATER or fence.has(Vector2i(tx + dx, ty)):
			return
	smith_pos = Vector2(tx * 16 + 8, ty * 16 + 15)
	var d := _prop("smith", smith_pos, {"smith": true, "lastf": -1})
	d["p"] = smith_pos
	for dx in range(-1, 2):
		var i: int = ty * g.W + tx + dx
		g.solid[i] = true
		g.occ[i] = true
		solid_tiles.append(i)


func smith_near(p: Vector2) -> bool:
	return smith_pos != Vector2.ZERO and p.distance_to(smith_pos + Vector2(0, 8)) < 30.0


var market_pos := Vector2.ZERO


func market_near(p: Vector2) -> bool:
	return market_pos != Vector2.ZERO and p.distance_to(market_pos + Vector2(14, 10)) < 34.0


func _stall(name: String, tx: int, ty: int) -> void:
	for dx in range(-1, 2):
		var i: int = ty * g.W + tx + dx
		if g.solid[i] or g.ground[i] == g.G_WATER or fence.has(Vector2i(tx + dx, ty)):
			return
	var ex := {"stall": true}
	if name == "stall_veg":
		ex["merchant"] = true
		market_pos = Vector2(tx * 16 + 8, ty * 16 + 15)
	_prop(name, Vector2(tx * 16 + 8, ty * 16 + 15), ex)
	for dx in range(-1, 2):
		var i: int = ty * g.W + tx + dx
		g.solid[i] = true
		g.occ[i] = true
		solid_tiles.append(i)


func _lamp(tx: int, ty: int, blue: bool = false) -> void:
	var i: int = ty * g.W + tx
	if g.solid[i] or g.ground[i] == g.G_WATER:
		return
	_prop("lamp_blue" if blue else "lamp", Vector2(tx * 16 + 8, ty * 16 + 15), {"light": true})
	lamp_pos.append([Vector2(tx * 16 + 8, ty * 16 + 2), blue])
	g.solid[i] = true
	g.occ[i] = true
	solid_tiles.append(i)


func _bench(tx: int, ty: int) -> void:
	_prop("bench", Vector2(tx * 16 + 16, ty * 16 + 16))
	for k in 2:
		var i: int = ty * g.W + tx + k
		g.solid[i] = true
		g.occ[i] = true
		solid_tiles.append(i)


## Vorgarten vor einem Haus: Blumenbeete links und rechts, Hecke mit Lücke zur Tür
## Zaun-Vorgarten mit Gartentor, Briefkasten-Beet und Zaunecken (statt Hecke)
func _fence_yard(hx: int, fr: int) -> void:
	var row := fr + 2
	_fline(Vector2i(hx - 3, row), Vector2i(hx + 8, row), [hx + 1, hx + 2, hx + 3])
	_fline(Vector2i(hx - 3, row - 4), Vector2i(hx - 3, row - 1))
	_fline(Vector2i(hx + 8, row - 4), Vector2i(hx + 8, row - 1))
	_fline(Vector2i(hx - 3, row - 4), Vector2i(hx - 2, row - 4))
	_fline(Vector2i(hx + 7, row - 4), Vector2i(hx + 8, row - 4))
	_prop("gate", Vector2((hx + 1) * 16 + 24, row * 16 + 15), {"gate": true})


func _front_garden(hx: int, fr: int, seed_n: int, fenced: bool = false) -> void:
	if fenced:
		_fence_yard(hx, fr)
	for bx in [hx - 2, hx + 5]:
		var ok := true
		for dx in 2:
			if not _tile_ok(Vector2i(bx + dx, fr)) or fence.has(Vector2i(bx + dx, fr)):
				ok = false
		if ok:
			props.append({"t": tx_("fl_bush_red"), "p": Vector2(bx * 16, fr * 16), "y": float(fr * 16 + 15), "bed": 2, "seed": seed_n + bx, "fw": 32})
	var row := fr + 2
	var x0 := hx - 2
	var run := 0
	for tx in range(hx - 2, hx + 8 if not fenced else hx - 2):
		var free: bool = _tile_ok(Vector2i(tx, row)) and not fence.has(Vector2i(tx, row)) and g.ground[row * g.W + tx] == g.G_GRASS
		if tx >= hx + 1 and tx <= hx + 3:
			free = false
		if free:
			if run == 0:
				x0 = tx
			run += 1
		if (not free or tx == hx + 7) and run > 0:
			if run >= 2:
				props.append({"t": tx_("fl_bush_yel"), "p": Vector2(x0 * 16, row * 16 - 4), "y": float(row * 16 + 12), "hedge": run, "seed": seed_n + x0, "fw": run * 16})
			run = 0
	_cherry(hx - 3, fr - 1)


func _cherry(tx: int, ty: int) -> void:
	for pgd in playgrounds:
		var pr: Rect2i = pgd["rect"]
		if Rect2i(pr.position - Vector2i(1, 2), pr.size + Vector2i(2, 4)).has_point(Vector2i(tx, ty)):
			return
	if not _tile_ok(Vector2i(tx, ty)) or fence.has(Vector2i(tx, ty)) or g.ground[ty * g.W + tx] != g.G_GRASS:
		return
	var t := load("res://assets/sunnyside/tree_cherry_strip4.png") as Texture2D
	props.append({"t": t, "p": Vector2(tx * 16 - 8, ty * 16 - 16), "y": float(ty * 16 + 15), "cherry": true, "ph": float(tx * 3 + ty) * 0.37,
		"fw": 32})


func _mailbox(tx: int, ty: int, name: String) -> void:
	var i: int = ty * g.W + tx
	_prop(name, Vector2(tx * 16 + 8, ty * 16 + 15))
	g.solid[i] = true
	g.occ[i] = true
	solid_tiles.append(i)


func gen(rng_seed: int) -> void:
	props.clear()
	ponds.clear()
	flower_tiles.clear()
	fence.clear()
	lamp_pos.clear()
	solid_tiles.clear()
	sign_spots.clear()
	# ---- Hof: Straßenzäune mit Lücken, dazu Blumen davor
	_fline(Vector2i(12, 28), Vector2i(35, 28), [19, 20, 27, 28])
	_fline(Vector2i(59, 28), Vector2i(89, 28), [66, 67, 75, 76, 83, 84])
	_fline(Vector2i(12, 31), Vector2i(35, 31), [18, 19, 26, 27])
	_fline(Vector2i(52, 31), Vector2i(89, 31), [58, 59, 66, 67, 74, 75, 82, 83])
	for tx in range(12, 36):
		if tx % 2 == 0 and not [19, 20, 27, 28].has(tx):
			_flower_at(tx, 27, 1)
		if tx % 2 == 1 and not [18, 19, 26, 27].has(tx):
			_flower_at(tx, 32, 2)
	for tx in range(59, 90):
		if tx % 2 == 0 and not [66, 67, 75, 76, 83, 84].has(tx):
			_flower_at(tx, 27, 3)
	for tx in range(52, 90):
		if tx % 2 == 1 and not [58, 59, 66, 67, 74, 75, 82, 83].has(tx):
			_flower_at(tx, 32, 4)
	# Blumenbeet vor dem Haus
	for tx in range(40, 52):
		if tx != 42 and tx != 43 and tx != 46 and tx != 40:
			_flower_at(tx, 23, 6)
	_mailbox(40, 23, "mail_red")
	_lamp(41, 27)
	_lamp(44, 27)
	_bench(44, 25)
	for tx in [60, 72, 84]:
		_lamp(tx, 27)
	# Gewächshaus-Bereich: Blumen und Laterne
	for tx in range(58, 68):
		if tx % 2 == 0:
			_flower_at(tx, 22, 7)
	# Wegweiser zur Stadt (Hofseite)
	_prop("signpost", Vector2(91 * 16 + 8, 28 * 16 + 14), {"sign": "Sonnental"})
	g.solid[28 * g.W + 91] = true
	solid_tiles.append(28 * g.W + 91)
	# ---- Stadt
	_gen_town()
	base_fence = fence.duplicate()
	for p in user_fence.keys():
		fence[p] = true
	was_fence = fence.duplicate()
	_fence_props()
	# ---- Gebäude (nur sichtbar, wenn gebaut) und ihre Tiere
	_building_props()
	props.sort_custom(func(a, b): return float(a["y"]) < float(b["y"]))
	apply_solid()


## Zaun-Bilder je nach Nachbarn (Ecken, Geraden) neu setzen
func _fence_props() -> void:
	for p in fence.keys():
		var pv: Vector2i = p
		var mask := 0
		if fence.has(pv + Vector2i(0, -1)):
			mask |= 1
		if fence.has(pv + Vector2i(1, 0)):
			mask |= 2
		if fence.has(pv + Vector2i(0, 1)):
			mask |= 4
		if fence.has(pv + Vector2i(-1, 0)):
			mask |= 8
		var cell: Vector2i = FENCE_MAP[mask]
		var d := _prop("fence_%d_%d" % [cell.x, cell.y], Vector2(pv.x * 16 + 8, pv.y * 16 + 14), {"fence": true})
		d["p"] = Vector2(pv.x * 16, pv.y * 16)
		d["y"] = float(pv.y * 16 + 13)
		var i: int = pv.y * g.W + pv.x
		g.solid[i] = true
		g.occ[i] = true
		solid_tiles.append(i)


func _building_props() -> void:
	_prop("well", foot("well") + Vector2(0, 3), {"b": "well"})
	_prop("barn", foot("barn") + Vector2(0, 4), {"b": "barn"})
	_prop("coop", foot("coop") + Vector2(0, 3), {"b": "coop"})
	_prop("greenhouse", foot("glass") + Vector2(0, 4), {"b": "glass"})
	for c in [[-40.0, 12.0, 0.0], [38.0, 30.0, 1.3]]:
		_anim("cow", foot("barn") + Vector2(c[0], c[1]), float(c[2]), "barn")
	for c in [[-28.0, 16.0, 0.0], [20.0, 20.0, 0.7], [-6.0, 30.0, 1.9]]:
		_anim("chicken", foot("coop") + Vector2(c[0], c[1]), float(c[2]), "coop")


## Gebäude oder Zäune haben sich geändert: Bilder und feste Kacheln neu aufbauen
func rebuild_dynamic() -> void:
	for i in range(props.size() - 1, -1, -1):
		var d: Dictionary = props[i]
		if d.has("fence") or d.has("b"):
			props.remove_at(i)
	# Zaunkacheln, die es nicht mehr gibt, freigeben
	for i in range(solid_tiles.size() - 1, -1, -1):
		var ti: int = solid_tiles[i]
		var tp := Vector2i(ti % g.W, int(ti / g.W))
		if was_fence.has(tp) and not fence.has(tp):
			g.solid[ti] = false
			g.occ.erase(ti)
			solid_tiles.remove_at(i)
	for pen in pens:
		for tp in pen_ring(pen["t"]):
			fence[tp] = true
	was_fence = fence.duplicate()
	_fence_props()
	_building_props()
	_pen_props()
	props.sort_custom(func(a, b): return float(a["y"]) < float(b["y"]))
	apply_solid()


var was_fence: Dictionary = {}


func place_fence(tp: Vector2i) -> bool:
	if fence.has(tp):
		return false
	fence[tp] = true
	user_fence[tp] = true
	was_fence[tp] = true
	rebuild_dynamic()
	return true


func remove_fence(tp: Vector2i) -> bool:
	if not user_fence.has(tp):
		return false
	user_fence.erase(tp)
	fence.erase(tp)
	rebuild_dynamic()
	return true


# ---------------------------------------------------------------- Tiergehege (Baumodus)
## Eingezäunte Weide (7x5 mit Tor unten in der Mitte). Füttern mit 3 Feldfrüchten -> am Morgen Ertrag.
const PEN_SIZE := Vector2i(7, 5)
const PEN_INFO := {
	"sheep": {"name": "Schafweide", "coins": 180, "wood": 15, "n": 3, "prod": "wolle", "per": 1, "tex": "res://assets/sunnyside/sheep_01_strip4.png"},
	"pig": {"name": "Schweinekoben", "coins": 240, "wood": 15, "n": 2, "prod": "trueffel", "per": 1, "tex": "res://assets/sunnyside/pig_01_strip4.png"},
	"duck": {"name": "Ententeich", "coins": 150, "wood": 10, "n": 4, "prod": "frischei", "per": 1, "tex": "res://assets/sunnyside/duck_strip4.png"},
	"cow": {"name": "Kuhweide", "coins": 300, "wood": 20, "n": 2, "prod": "milch", "per": 2, "tex": "res://assets/sunnyside/cow_strip4.png"},
}
var pens: Array = []      # {"k": Art, "t": Vector2i oben links, "fed": bool}


func pen_rect(t: Vector2i) -> Rect2i:
	return Rect2i(t, PEN_SIZE)


func pen_ring(t: Vector2i) -> Array:
	var out: Array = []
	var r := pen_rect(t)
	for tx in range(r.position.x, r.end.x):
		out.append(Vector2i(tx, r.position.y))
		if tx != r.position.x + 3:
			out.append(Vector2i(tx, r.end.y - 1))
	for ty in range(r.position.y + 1, r.end.y - 1):
		out.append(Vector2i(r.position.x, ty))
		out.append(Vector2i(r.end.x - 1, ty))
	return out


func pen_at(tp: Vector2i) -> int:
	for k in pens.size():
		if pen_rect(pens[k]["t"]).has_point(tp):
			return k
	return -1


func pen_gate(k: int) -> Vector2:
	var t: Vector2i = pens[k]["t"]
	return Vector2((t.x + 3) * 16 + 8, (t.y + PEN_SIZE.y) * 16)


func pen_near(p: Vector2) -> int:
	for k in pens.size():
		var t: Vector2i = pens[k]["t"]
		var c := Vector2((t.x + 3.5) * 16, (t.y + 2.5) * 16)
		if absf(p.x - c.x) < 64.0 and absf(p.y - c.y) < 60.0:
			return k
	return -1


func add_pen(kind: String, t: Vector2i) -> void:
	pens.append({"k": kind, "t": t, "fed": false})
	rebuild_dynamic()


func remove_pen(k: int) -> void:
	for tp in pen_ring(pens[k]["t"]):
		fence.erase(tp)
	pens.remove_at(k)
	rebuild_dynamic()


func _pen_props() -> void:
	for k in pens.size():
		var pen: Dictionary = pens[k]
		var info: Dictionary = PEN_INFO[pen["k"]]
		var t: Vector2i = pen["t"]
		var tex: Texture2D = load(str(info["tex"]))
		var fw: int = int(tex.get_width() / 4)
		# Futtertrog (Enten: kleiner Teich)
		if pen["k"] != "duck":
			_prop("crate_a", Vector2((t.x + 5) * 16 + 8, (t.y + 1) * 16 + 15), {"b": "pen"})
		for a in int(info["n"]):
			var foot := Vector2((t.x + 2 + a * 1.5) * 16, (t.y + 3) * 16 + 4)
			props.append({"t": tex, "p": foot - Vector2(fw * 0.5, tex.get_height()), "y": foot.y, "b": "pen", "anim": pen["k"],
					"fw": fw, "ph": float(a) * 1.7 + float(k), "foot": foot, "roam": Vector2(18.0, 6.0), "pen": k})


func _anim(kind: String, foot: Vector2, phase: float, b: String) -> void:
	var t: Texture2D = g.TEX_COW if kind == "cow" else g.TEX_CHICKEN
	var fw: int = int(t.get_width() / 4)
	props.append({"t": t, "p": foot - Vector2(fw * 0.5, t.get_height()), "y": foot.y, "b": b, "anim": kind,
			"fw": fw, "ph": phase, "foot": foot})


func _path_rect(r: Rect2i) -> void:
	var W: int = g.W
	for ty in range(r.position.y, r.end.y):
		for tx in range(r.position.x, r.end.x):
			if g.ground[ty * W + tx] == g.G_GRASS:
				g.ground[ty * W + tx] = g.G_PATH


## Ausgefranste Wegränder und Rastplätze, damit die Wege nicht wie gerade Rechtecke wirken
func _ragged_paths(rng: RandomNumberGenerator) -> void:
	var W: int = g.W
	var todo: Array = []
	for ty in range(7, g.H - 5):
		for tx in range(97, 149):
			var i: int = ty * W + tx
			if g.ground[i] != g.G_PATH:
				continue
			for dv in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var n: Vector2i = Vector2i(tx, ty) + dv
				var ni: int = n.y * W + n.x
				if n.x > 97 and n.x < 148 and g.ground[ni] == g.G_GRASS and not g.solid[ni] and not g.occ.has(ni) and rng.randf() < 0.17:
					todo.append(ni)
	for ni in todo:
		g.ground[ni] = g.G_PATH


## Straßenlaternen: gleichmäßig alle 8 Felder, abwechselnd links/rechts am Wegrand,
## nie dicht an einer anderen Laterne (Markt/Park haben eigene).
func _road_lamps() -> void:
	var n := 0
	for k in ROAD.size() - 1:
		var a: Vector2i = ROAD[k]
		var b: Vector2i = ROAD[k + 1]
		var horiz: bool = a.y == b.y
		var ln: int = absi(a.x - b.x) + absi(a.y - b.y)
		var st := 5
		while st < ln - 3:
			var tx: int
			var ty: int
			var side: int = 1 if n % 2 == 0 else -1
			var ok := false
			for tryk in 2:
				var sd: int = side if tryk == 0 else -side
				if horiz:
					tx = mini(a.x, b.x) + st
					ty = a.y - 2 if sd < 0 else a.y + 3
				else:
					ty = mini(a.y, b.y) + st
					tx = a.x - 2 if sd < 0 else a.x + 3
				if tx < 98 or tx > 146:
					continue
				if _town_free(tx, ty, 0) and _lamp_gap_ok(tx, ty, 6):
					_lamp(tx, ty, true)
					ok = true
					break
			if ok:
				n += 1
			st += 8
	return


func _lamp_gap_ok(tx: int, ty: int, gap: int) -> bool:
	for lp in lamp_pos:
		var q: Vector2 = lp[0]
		if absf(q.x - (tx * 16 + 8)) < gap * 16 and absf(q.y - (ty * 16 + 2)) < gap * 16 and bool(lp[1]):
			return false
	return true


## Straßenrand: Laternen, Bänke, Fässer, Blumentöpfe in regelmäßigen, leicht wechselnden Abständen
func _road_dressing() -> void:
	var n := 0
	for k in ROAD.size() - 1:
		var a: Vector2i = ROAD[k]
		var b: Vector2i = ROAD[k + 1]
		var horiz: bool = a.y == b.y
		var ln: int = absi(a.x - b.x) + absi(a.y - b.y)
		var t := 4
		while t < ln - 2:
			var side: int = 1 if n % 2 == 0 else -1
			var tx: int
			var ty: int
			if horiz:
				tx = mini(a.x, b.x) + t
				ty = a.y - 2 if side < 0 else a.y + 3
			else:
				ty = mini(a.y, b.y) + t
				tx = a.x - 2 if side < 0 else a.x + 3
			var kind: int = (n * 3 + k) % 6
			n += 1
			t += 5 + (n * 7 + k) % 4
			if tx < 98 or tx > 146:
				continue
			if not _town_free(tx, ty, 0) or not _tile_ok(Vector2i(tx + 1, ty)):
				continue
			match kind:
				0, 3:
					_flower_at(tx, ty, n)
				1:
					_bench(tx, ty)
				2:
					_prop("barrel_a", Vector2(tx * 16 + 6, ty * 16 + 15))
					_prop("crate_a", Vector2(tx * 16 + 20, ty * 16 + 15))
					for q in 2:
						g.solid[ty * g.W + tx + q] = true
						g.occ[ty * g.W + tx + q] = true
						solid_tiles.append(ty * g.W + tx + q)
				4:
					_pot_at(tx, ty, n)
					_pot_at(tx + 1, ty, n + 2)
				5:
					_mailbox(tx, ty, "mail_red" if n % 2 == 0 else "mail_blue")
					_flower_at(tx + 1, ty, n)


## Kopfsteinpflaster auf Marktplatz, Park und vor der Kirche
var road_set := {}


func cobble(tx: int, ty: int) -> bool:
	if road_set.has(Vector2i(tx, ty)):
		return true
	if ty >= 64:
		return g.gh_floor(tx, ty)
	if g.user_path.has(ty * g.W + tx):
		return true
	return tx >= 116 and tx < 140 and ty >= 42 and ty < 52 or tx >= 113 and tx < 128 and ty >= 9 and ty < 17 \
			or tx >= 134 and tx < 136 and ty >= 28 and ty < 42 or tx >= 124 and tx < 136 and ty >= 29 and ty < 31


func _church() -> void:
	var W: int = g.W
	_path_rect(Rect2i(134, 28, 2, 14))
	_path_rect(Rect2i(124, 29, 12, 2))
	_prop("church", Vector2(135 * 16, 28 * 16 - 2), {"church": true})
	for ty in range(22, 28):
		for tx in range(131, 139):
			var i: int = ty * W + tx
			g.solid[i] = true
			g.occ[i] = true
			solid_tiles.append(i)
	_sign_at("Kirche", 136, 31)
	# Kellertür an der Westseite, Friedhofstor hinter der Kirche
	_prop("cellar", CELLAR_POS + Vector2(0, 8), {"cellar": true})
	_prop("cemetery_gate", GRAVE_POS + Vector2(0, 8), {"gate": true})
	_sign_at("Keller", 128, 28)
	_sign_at("Friedhof", 139, 21)
	# Wegweiser an den Stadträndern
	_sign_at("Seeufer", 118, 154)
	_sign_at("Wüste", 146, 17)


func _plateaus() -> void:
	var W: int = g.W
	for pl in PLATEAUS:
		var r: Rect2i = pl["r"]
		var sx: int = int(pl["sx"])
		_clear_decor(Rect2i(r.position - Vector2i(1, 1), r.size + Vector2i(2, 5)))
		for ty in range(r.position.y, r.end.y):
			for tx in range(r.position.x, r.end.x):
				var i: int = ty * W + tx
				var stair: bool = (tx == sx or tx == sx + 1) and ty >= r.end.y - 4
				if g.ground[i] == g.G_WATER:
					continue
				if stair:
					g.occ[i] = true
					continue
				var rim: bool = tx == r.position.x or tx == r.end.x - 1 or ty == r.position.y or ty >= r.end.y - 2
				if rim:
					g.solid[i] = true
					solid_tiles.append(i)
					g.occ[i] = true


## Bereiche, in denen alte Spielstände kein Dekor mehr mitbringen dürfen (Spielplatz, Steg, Terrassen).
func in_feature_area(t: Vector2i) -> bool:
	for pgd in playgrounds:
		var pr: Rect2i = pgd["rect"]
		if Rect2i(pr.position - Vector2i(1, 2), pr.size + Vector2i(2, 4)).has_point(t):
			return true
	if Rect2i(111, 116, 19, 9).has_point(t):
		return true
	for pl in PLATEAUS:
		var r: Rect2i = pl["r"]
		if Rect2i(r.position - Vector2i(1, 1), r.size + Vector2i(2, 5)).has_point(t):
			return true
	return false


## Entfernt vorhandenes Dekor (Bäume, Steine ...) im Bereich lautlos, damit nichts im Plateau-Rand steckt.
func _clear_decor(r: Rect2i) -> void:
	var n: int = g.decor.size() - 1
	while n >= 0:
		var d: Dictionary = g.decor[n]
		var k: String = d["k"]
		if k != "box" and k != "stove" and k != "shop" and k != "shopx":
			var p: Vector2 = d["p"]
			if r.has_point(Vector2i(floori(p.x / 16.0), floori((p.y - 1.0) / 16.0))):
				for idx in g._decor_tiles_of(k, p):
					var ii: int = idx
					g.occ.erase(ii)
					if ii >= 0 and ii < g.solid.size():
						g.solid[ii] = false
				g.decor.remove_at(n)
		n -= 1


func draw_plateaus(view: Rect2) -> void:
	var pt: Texture2D = tx_("plat3")
	var st: Texture2D = tx_("stairs")
	var gm: Color = g.GRASS_MODS[g.season]
	for pl in PLATEAUS:
		var r: Rect2i = pl["r"]
		var sx: int = int(pl["sx"])
		var rr := Rect2(r.position.x * 16.0, r.position.y * 16.0, r.size.x * 16.0, r.size.y * 16.0 + 4.0)
		if not rr.intersects(view):
			continue
		for ty in range(r.position.y, r.end.y):
			for tx in range(r.position.x, r.end.x):
				if tx * 16 + 16 < view.position.x or tx * 16 > view.end.x or ty * 16 + 16 < view.position.y or ty * 16 > view.end.y:
					continue
				var col := 1
				if tx == r.position.x:
					col = 0
				elif tx == r.end.x - 1:
					col = 2
				var row := 1
				if ty == r.position.y:
					row = 0
				elif ty == r.end.y - 2:
					row = 2
				elif ty == r.end.y - 1:
					row = 3
				if row == 1 and col == 1:
					continue
				if (tx == sx or tx == sx + 1) and ty >= r.end.y - 4:
					continue
				g.draw_texture_rect_region(pt, Rect2(tx * 16.0, ty * 16.0, 16, 16), Rect2(col * 16, row * 16, 16, 16), gm if row < 2 else Color.WHITE)
		g.draw_texture_rect(st, Rect2(sx * 16.0, (r.end.y - 4) * 16.0, 32, 64), false)
		g.draw_rect(Rect2(r.position.x * 16.0 + 6, r.end.y * 16.0, r.size.x * 16.0 - 12, 3), Color(0, 0, 0, 0.16))


func _plateau_furniture() -> void:
	for pl in PLATEAUS:
		var r: Rect2i = pl["r"]
		var cx := r.position.x + 2
		_bench(cx + 2, r.position.y + 2)
		_lamp(cx, r.position.y + 2, true)
		_lamp(r.end.x - 3, r.position.y + 2, true)
		_cherry(r.end.x - 4, r.position.y + 3)
		_cherry(cx, r.position.y + 4)
		_prop("signpost", Vector2((int(pl["sx"]) - 1) * 16 + 8, (r.end.y - 5) * 16 + 14), {"sign": str(pl["name"])})
		_bench(r.end.x - 5, r.position.y + 2)


func _house_at(hx: int, fr: int, tex_name: String, idx: int, flip: bool = false, back: bool = false) -> void:
	var W: int = g.W
	var cx: float = hx * 16.0 + 40.0
	var d := {"house": idx} if idx >= 0 else {}
	var tname := tex_name + ("_b" if back else "") + ("f" if (flip and back) else ("_f" if flip else ""))
	_prop(tname, Vector2(cx, fr * 16.0), d)
	for ty in range(fr - 4, fr):
		for tx in range(hx, hx + 5):
			g.solid[ty * W + tx] = true
			g.occ[ty * W + tx] = true
			solid_tiles.append(ty * W + tx)
	for tx in [hx, hx + 4]:
		_flower_at(tx, fr, hx + tx)
	_flower_at(hx - 1, fr - 1, hx)
	_flower_at(hx + 5, fr - 1, hx + 2)
	_flower_at(hx + 5, fr, hx + 1)


## Holzsteg über den Teich bei (122,120): schließt einen Rundweg zwischen Ost- und Westseite.
var bridges: Array = []
var playgrounds: Array = []


func _bridge() -> void:
	var W: int = g.W
	_path_rect(Rect2i(112, 119, 6, 2))
	_path_rect(Rect2i(127, 119, 12, 2))
	_path_rect(Rect2i(112, 121, 2, 12))
	for ty in [119, 120]:
		for tx in range(118, 127):
			g.solid[ty * W + tx] = false
	bridges.append({"t": tx_("bridge_h"), "p": Vector2(1879, 1904)})
	for ty in range(116, 125):
		for tx in range(111, 130):
			if g.ground[ty * W + tx] != g.G_WATER:
				g.occ[ty * W + tx] = true
	_lamp(117, 118, true)
	_lamp(127, 118, true)
	_sign_at("Holzsteg", 115, 121)


## Spielplatz mit Sandkasten, Schaukeln, Wippe und Bänken; sucht selbst eine freie Wiese in Ankernähe.
func _playground(ax: int, ay: int) -> void:
	var W: int = g.W
	var best := Vector2i(-1, -1)
	var bd := 1.0e9
	for oy in range(-16, 17):
		for ox in range(-16, 17):
			var x0 := ax + ox
			var y0 := ay + oy
			var dd := float(ox * ox + oy * oy)
			if dd >= bd:
				continue
			var ok := true
			for ty in range(y0 - 1, y0 + 8):
				for tx in range(x0 - 1, x0 + 12):
					if not _town_free(tx, ty, 0):
						ok = false
						break
				if not ok:
					break
			if ok:
				bd = dd
				best = Vector2i(x0, y0)
	if best.x < 0:
		return
	var x0 := best.x
	var y0 := best.y
	for ty in range(y0 - 1, y0 + 8):
		for tx in range(x0 - 1, x0 + 12):
			g.occ[ty * W + tx] = true
	# Einfriedung aus Zaun, Lücke unten in der Mitte
	_fline(Vector2i(x0 - 1, y0 - 1), Vector2i(x0 + 11, y0 - 1))
	_fline(Vector2i(x0 - 1, y0 + 7), Vector2i(x0 + 11, y0 + 7), [x0 + 4, x0 + 5, x0 + 6])
	_fline(Vector2i(x0 - 1, y0), Vector2i(x0 - 1, y0 + 6))
	_fline(Vector2i(x0 + 11, y0), Vector2i(x0 + 11, y0 + 6))
	playgrounds.append({"sand": Rect2i(x0 + 1, y0 + 4, 5, 3), "rect": Rect2i(x0, y0, 11, 7)})
	# Schaukel: Fuß der beiden Böcke blockiert, dazwischen kann man hindurchlaufen
	var sw := _prop("swing_frame", Vector2((x0 + 3) * 16 + 8, (y0 + 3) * 16 + 1), {"swing": true, "ph": float(x0) * 0.7})
	for lx in [x0 + 1, x0 + 5]:
		g.solid[(y0 + 2) * W + lx] = true
		solid_tiles.append((y0 + 2) * W + lx)
	sw["y"] = float((y0 + 3) * 16)
	# Wippe
	_prop("seesaw_base", Vector2((x0 + 8) * 16 + 8, (y0 + 3) * 16 + 4), {"seesaw": true, "ph": float(y0) * 0.9})
	g.solid[(y0 + 2) * W + x0 + 8] = true
	solid_tiles.append((y0 + 2) * W + x0 + 8)
	_bench(x0 + 7, y0 + 5)
	_lamp(x0 + 10, y0 + 1, true)
	_lamp(x0, y0 + 1, true)
	_sign_at("Spielplatz", x0 + 3, y0 + 8)
	for fx in [x0 + 9, x0 + 10]:
		_flower_at(fx, y0 + 6, fx)
		_flower_at(fx, y0, fx + 3)


var ponds: Array = []


func _pond(cx: float, cy: float, rx: float, ry: float) -> void:
	ponds.append([cx - 0.5, cy - 0.5, rx, ry])
	var W: int = g.W
	for ty in range(int(cy - ry) - 1, int(cy + ry) + 2):
		for tx in range(int(cx - rx) - 1, int(cx + rx) + 2):
			var ddx: float = (tx - cx) / rx
			var ddy: float = (ty - cy) / ry
			if ddx * ddx + ddy * ddy <= 1.0 and tx > 96 and ty > 6 and tx < W - 2 and ty < g.H - 6:
				g.ground[ty * W + tx] = g.G_WATER
				g.solid[ty * W + tx] = true


## Weg von der Haustür senkrecht nach unten und dann seitlich zur Straße
func _link(dx: int, fr: int, lk: Vector2i) -> void:
	_path_rect(Rect2i(dx - 1, fr + 1, 2, maxi(1, lk.y - fr)))
	var x0 := mini(dx - 1, lk.x)
	_path_rect(Rect2i(x0, lk.y, absi(lk.x - dx + 1) + 2, 2))


func _grove(r: Rect2i, rng: RandomNumberGenerator, dens: float) -> void:
	for ty in range(r.position.y, r.end.y, 2):
		for tx in range(r.position.x, r.end.x, 2):
			if rng.randf() < dens:
				var ttx := tx + rng.randi_range(0, 1)
				var tty := ty + rng.randi_range(0, 1)
				if _town_free(ttx, tty, 0):
					g._add_tree(ttx, tty, rng)


func road_pos(i: int) -> Vector2:
	var r: Vector2i = ROAD[i]
	return Vector2((r.x + 1) * 16.0, (r.y + 1) * 16.0)


func _gen_town() -> void:
	var W: int = g.W
	var rng := RandomNumberGenerator.new()
	rng.seed = 777
	# Teiche: kleine im Wald versteckt, einer zum Angeln im Süden
	for pd in [[103.0, 10.0, 4.5, 3.2], [147.0, 11.0, 3.6, 2.8], [101.0, 36.0, 3.0, 2.4], [104.0, 60.0, 3.6, 2.6],
			[145.0, 91.0, 5.5, 4.0], [146.0, 146.0, 4.0, 3.0], [103.0, 96.0, 3.2, 2.4], [122.0, 120.0, 4.5, 3.2], [104.0, 150.0, 4.0, 3.0], [145.0, 122.0, 3.0, 2.4], [128.0, 58.0, 3.0, 2.2]]:
		_pond(pd[0], pd[1], pd[2], pd[3])
	# Straße als lange S-Kurve, gepflastert
	road_set.clear()
	sign_req.clear()
	extra_houses.clear()
	for k in ROAD.size() - 1:
		var a: Vector2i = ROAD[k]
		var b: Vector2i = ROAD[k + 1]
		var rr := Rect2i(mini(a.x, b.x), mini(a.y, b.y), absi(a.x - b.x) + 2, absi(a.y - b.y) + 2)
		_path_rect(rr)
		for ty in range(rr.position.y, rr.end.y):
			for tx in range(rr.position.x, rr.end.x):
				if g.ground[ty * W + tx] == g.G_PATH:
					road_set[Vector2i(tx, ty)] = true
	_plateaus()
	# Marktplatz und Park
	_path_rect(Rect2i(116, 42, 24, 10))
	_path_rect(Rect2i(113, 9, 15, 1))
	_path_rect(Rect2i(113, 15, 15, 1))
	_path_rect(Rect2i(113, 9, 1, 7))
	_path_rect(Rect2i(127, 9, 1, 7))
	_path_rect(Rect2i(119, 9, 2, 20))
	_path_rect(Rect2i(113, 12, 15, 1))
	# (Ausbuchtungen an Wegraendern entfernt: _ragged_paths(rng))
	_bridge()
	_church()
	# Häuser mit Bewohnern und Wohnhäuser ohne Zutritt, jeweils mit Weg zur Straße
	for i in HOUSES.size():
		var h: Dictionary = HOUSES[i]
		var hfl: bool = bool(h.get("flip", false))
		_link(int(h["hx"]) + (3 if hfl else 2), int(h["fr"]), h["lk"])
		_house_at(int(h["hx"]), int(h["fr"]), str(h["tex"]), i, hfl)
		_mailbox(int(h["hx"]) + (1 if hfl else 3), int(h["fr"]), "mail_blue" if i % 2 == 0 else "mail_grey")
	for dh in DECO_HOUSES:
		var dfl: bool = bool(dh.get("flip", false))
		var dbk: bool = bool(dh.get("back", false))
		if dbk:
			# Rückansicht: der Weg führt seitlich am Haus vorbei
			var sdx := int(dh["hx"]) + (0 if dfl else 6)
			_link(sdx, int(dh["fr"]) - 3, dh["lk"])
		else:
			_link(int(dh["hx"]) + (3 if dfl else 2), int(dh["fr"]), dh["lk"])
		_house_at(int(dh["hx"]), int(dh["fr"]), str(dh["tex"]), -1, dfl, dbk)
		if not dbk:
			_mailbox(int(dh["hx"]) + (1 if dfl else 3), int(dh["fr"]), "mail_grey" if int(dh["hx"]) % 2 == 0 else "mail_blue")
	_extra_houses(rng)
	# Laternen und Blumen entlang der Straße
	for k in ROAD.size() - 1:
		var a2: Vector2i = ROAD[k]
		var b2: Vector2i = ROAD[k + 1]
		var horiz: bool = a2.y == b2.y
		var n: int = (absi(a2.x - b2.x) if horiz else absi(a2.y - b2.y))
		for st in range(0, n + 1, 1):
			var tx0: int = (mini(a2.x, b2.x) + st) if horiz else a2.x
			var ty0: int = a2.y if horiz else (mini(a2.y, b2.y) + st)
			if st % 2 == 0 and rng.randf() < 0.7:
				if horiz:
					_flower_at(tx0, ty0 + (-1 if st % 4 == 0 else 2), st + k)
				else:
					_flower_at(tx0 + (-1 if st % 4 == 0 else 2), ty0, st + k)
	# Marktplatz mit Brunnen, Bänken, Töpfen, Laternen
	_prop("fountain", Vector2(129 * 16 + 8, 49 * 16 - 2))
	for ty in range(47, 49):
		for tx in range(128, 131):
			g.solid[ty * W + tx] = true
			g.occ[ty * W + tx] = true
			solid_tiles.append(ty * W + tx)
	_bench(124, 49)
	_bench(134, 49)
	_bench(118, 48)
	for lp in [Vector2i(116, 42), Vector2i(139, 42), Vector2i(116, 51), Vector2i(139, 51), Vector2i(127, 51), Vector2i(125, 43)]:
		_lamp(lp.x, lp.y, true)
	_stall("stall_fruit", 118, 44)
	_stall("stall_veg", 127, 44)
	_smith(131, 44)
	_stall("stall_flower", 135, 44)
	_stall("stall_potion", 138, 44)
	for tx in range(117, 139):
		if tx % 2 == 0:
			_pot_at(tx, 51, tx)
	for ty in range(43, 51):
		_pot_at(116, ty, ty)
	# Stadtpark nördlich der Hauptstraße
	_prop("fountain", Vector2(120 * 16 + 8, 12 * 16 - 2))
	for ty in range(10, 12):
		for tx in range(119, 122):
			g.solid[ty * W + tx] = true
			g.occ[ty * W + tx] = true
			solid_tiles.append(ty * W + tx)
	_bench(115, 10)
	_bench(123, 10)
	_bench(115, 13)
	_bench(123, 13)
	for lp2 in [Vector2i(113, 8), Vector2i(127, 8), Vector2i(113, 16), Vector2i(127, 16), Vector2i(120, 8)]:
		_lamp(lp2.x, lp2.y, true)
	for tx in range(114, 127):
		if tx < 119 or tx > 121:
			_pot_at(tx, 14, tx)
			_flower_at(tx, 11, tx + 5)
	for cp2 in [Vector2i(116, 8), Vector2i(124, 8), Vector2i(116, 16), Vector2i(124, 16)]:
		_cherry(cp2.x, cp2.y)
	_sign_at("Stadtpark", 118, 18)
	_playground(122, 58)
	# Vorgärten, Hecken und Kirschbäume
	for i in HOUSES.size():
		_front_garden(int(HOUSES[i]["hx"]), int(HOUSES[i]["fr"]), i, i % 2 == 1)
	for di in DECO_HOUSES.size():
		var dh: Dictionary = DECO_HOUSES[di]
		if not bool(dh.get("back", false)):
			_front_garden(int(dh["hx"]), int(dh["fr"]), 7 + int(dh["hx"]), di % 2 == 0)
	for xh in extra_houses:
		_front_garden(int(xh.x), int(xh.y), 31 + int(xh.x), false)
	for cp in [Vector2i(99, 24), Vector2i(111, 31), Vector2i(125, 33), Vector2i(141, 31), Vector2i(111, 43), Vector2i(130, 54),
			Vector2i(103, 52), Vector2i(144, 48), Vector2i(117, 56), Vector2i(124, 76), Vector2i(104, 79), Vector2i(132, 96),
			Vector2i(118, 108), Vector2i(104, 100), Vector2i(132, 112), Vector2i(144, 80), Vector2i(108, 92), Vector2i(124, 126),
			Vector2i(110, 140), Vector2i(130, 148), Vector2i(144, 134), Vector2i(104, 120), Vector2i(120, 140), Vector2i(142, 104)]:
		_cherry(cp.x, cp.y)
	_lamp(131, 28, true)
	_lamp(138, 28, true)
	for fx in [130, 132, 137, 139]:
		_flower_at(fx, 28, fx)
	_road_lamps()
	_road_dressing()
	# Schilder: alle gleich - auf der Wiese direkt neben dem Weg, nie auf dem Weg, mit Abstand zueinander
	_sign_at("Sonnental", 98, 27)
	_sign_at("Marktplatz", 121, 41)
	_sign_at("Angelteich", 140, 95)
	_sign_at("Südviertel", 114, 73)
	_place_signs()
	# Waldstücke zwischen den Straßen: man sieht nie die ganze Stadt auf einmal
	for gr in [Rect2i(98, 32, 10, 4), Rect2i(98, 54, 8, 6),
			Rect2i(140, 36, 8, 8), Rect2i(98, 14, 12, 6)]:
		_grove(gr, rng, 0.8)
	for gy in range(56, g.H - 8, 9):
		for gx in [98, 140]:
			_grove(Rect2i(gx + rng.randi_range(0, 2), gy + rng.randi_range(0, 3), rng.randi_range(5, 7), rng.randi_range(3, 5)), rng, 0.7)
	# Blumenwiesen und Bäume - locker verteilt, Abstand zu Wegen, damit die Stadt offen wirkt
	for k in 420:
		var tx := rng.randi_range(97, 148)
		var ty := rng.randi_range(8, g.H - 8)
		var edge: bool = tx < 102 or tx > 143
		if _town_free(tx, ty, 2 if edge else 3) and (edge or rng.randf() < 0.45):
			g._add_tree(tx, ty, rng)
	for k in 260:
		var fx := rng.randi_range(97, 148)
		var fy := rng.randi_range(8, g.H - 8)
		if _town_free(fx, fy, 0) and rng.randf() < 0.7:
			_flower_at(fx, fy, k)
	for k in 70:
		var cx := rng.randi_range(98, 147)
		var cy := rng.randi_range(9, g.H - 9)
		for j in rng.randi_range(4, 8):
			var fx2 := cx + rng.randi_range(-2, 2)
			var fy2 := cy + rng.randi_range(-1, 1)
			if _town_free(fx2, fy2, 0):
				_flower_at(fx2, fy2, k * 9 + j)
	for k in 90:
		var bx := rng.randi_range(98, 146)
		var by := rng.randi_range(9, g.H - 8)
		if _town_free(bx, by, 1):
			var kind2: String = ["bush2", "bush2", "berry_r", "berry_o", "mushroom"][rng.randi() % 5]
			g._add_decor(kind2, Vector2(bx * 16 + 8, (by + 1) * 16), rng.randi() % 4, true)
	_plateau_furniture()
	# Waldrand der Stadt
	for ty in range(6, g.H - 4, 2):
		for tx in range(96, 150, 2):
			if tx < 98 or tx >= 146 or ty < 9 or ty >= g.H - 7:
				if _town_free(tx, ty, 0):
					g._add_tree(tx, ty, rng)


## Schilder: werden gesammelt und dann auf eine freie Wiesenkachel direkt am Weg gesetzt
var sign_req: Array = []
var sign_spots: Array = []


func _sign_at(name: String, tx: int, ty: int) -> void:
	sign_req.append([name, Vector2i(tx, ty)])


func _sign_ok(t: Vector2i) -> bool:
	var W: int = g.W
	if t.x < 97 or t.x > 148 or t.y < 7 or t.y > g.H - 6:
		return false
	var i: int = t.y * W + t.x
	if g.ground[i] != g.G_GRASS or g.solid[i] or fence.has(t) or (g.occ.has(i) and not flower_tiles.has(i)) or in_feature_area(t):
		return false
	# der Pfosten steht neben einem Weg, aber nicht vor einer Hauswand
	var near_path := false
	for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		var n: Vector2i = t + d
		if g.ground[n.y * W + n.x] == g.G_PATH:
			near_path = true
	if not near_path:
		return false
	for sp in sign_spots:
		var q: Vector2i = sp
		if absi(q.x - t.x) < 4 and absi(q.y - t.y) < 3:
			return false
	return true


func _place_signs() -> void:
	for rq in sign_req:
		var want: Vector2i = rq[1]
		var best := Vector2i(-1, -1)
		var bd := 999.0
		for dy in range(-4, 5):
			for dx in range(-4, 5):
				var t := want + Vector2i(dx, dy)
				if _sign_ok(t):
					var dd := Vector2(dx, dy).length()
					if dd < bd:
						bd = dd
						best = t
		if best.x < 0:
			continue
		var i: int = best.y * g.W + best.x
		if flower_tiles.has(i):
			flower_tiles.erase(i)
			for n in range(props.size() - 1, -1, -1):
				if int(props[n].get("fl", -1)) == i:
					props.remove_at(n)
		_prop("signpost", Vector2(best.x * 16 + 8, best.y * 16 + 14), {"sign": str(rq[0])})
		g.solid[i] = true
		g.occ[i] = true
		solid_tiles.append(i)
		sign_spots.append(best)
	sign_req.clear()


## Zusätzliche Wohnhäuser nördlich der waagerechten Straßenstücke, wo Platz ist: die Stadt wirkt belebter
var extra_houses: Array = []
const EXTRA_TEX := ["house_green", "house_jade", "house_teal", "house_orange", "house_blue", "house_red"]


func _extra_houses(rng: RandomNumberGenerator) -> void:
	var W: int = g.W
	var n := 0
	for k in ROAD.size() - 1:
		var a: Vector2i = ROAD[k]
		var b: Vector2i = ROAD[k + 1]
		if a.y != b.y:
			continue
		var fr: int = a.y - 2
		var hx: int = mini(a.x, b.x) + 2
		while hx + 6 < maxi(a.x, b.x) and n < 7:
			var ok := true
			for ty in range(fr - 6, fr + 2):
				for tx in range(hx - 2, hx + 7):
					var i: int = ty * W + tx
					if tx < 99 or tx > 145 or g.ground[i] != g.G_GRASS or g.solid[i] or g.occ.has(i) or in_feature_area(Vector2i(tx, ty)):
						ok = false
			if ok:
				_link(hx + 2, fr, Vector2i(hx + 2, a.y))
				_house_at(hx, fr, EXTRA_TEX[(hx + fr) % EXTRA_TEX.size()], -1, rng.randf() < 0.5)
				_mailbox(hx + 3, fr, "mail_grey" if n % 2 == 0 else "mail_blue")
				extra_houses.append(Vector2i(hx, fr))
				n += 1
				hx += 10
			else:
				hx += 2


func _town_free(tx: int, ty: int, margin: int) -> bool:
	var W: int = g.W
	for dy in range(-margin, margin + 1):
		for dx in range(-margin, margin + 1):
			var x := tx + dx
			var y := ty + dy
			if x < 1 or y < 1 or x >= W - 1 or y >= g.H - 1:
				return false
			var i: int = y * W + x
			if g.ground[i] != g.G_GRASS or g.solid[i] or g.occ.has(i) or fence.has(Vector2i(x, y)):
				return false
	return true


func fence_gap_note(_hx: int) -> void:
	pass


## Feste Flächen der gebauten Gebäude und aller Kulissen (nach dem Laden erneut aufrufen).
func apply_solid() -> void:
	for i in solid_tiles:
		g.solid[i] = true
	for id in BUILD_ORDER:
		if bool(built[id]):
			var r: Rect2i = brect(id)
			for ty in range(r.position.y, r.end.y):
				for tx in range(r.position.x, r.end.x):
					g.solid[ty * g.W + tx] = true


## Nach dem Laden eines Spielstands: Streugut unter Zäunen, Gebäuden und in der Stadt entfernen.
func clean_after_load() -> void:
	for r in [TOWN_RECT]:
		g._clear_area(r)
	for id in BUILD_ORDER:
		if bool(built[id]):
			g._clear_area(brect(id))
	for p in fence.keys():
		var pv: Vector2i = p
		g._clear_area(Rect2i(pv.x, pv.y, 1, 1))
	for i in solid_tiles:
		g._clear_area(Rect2i(i % g.W, int(i / g.W), 1, 1))
	apply_solid()


# ---------------------------------------------------------------- Tagwechsel

func daily() -> void:
	regrow_flowers()
	if bool(built["well"]):
		var wc := foot("well") - Vector2(0.0, 8.0)
		for i in g.worked:
			var st: int = g.tiles[i]
			if st == g.S_PLANTED:
				var tc: Vector2 = g._tile_center(i)
				if tc.distance_to(wc) <= WELL_RANGE * 16.0:
					g.watered[i] = true
	g.stall.daily()
	var made := {}
	for pen in pens:
		if bool(pen["fed"]):
			var info: Dictionary = PEN_INFO[pen["k"]]
			var n: int = int(info["n"]) * int(info["per"])
			if pen["k"] == "pig":
				n = 0
				for a in int(info["n"]):
					if randf() < 0.6:
						n += 1
			g.forage[info["prod"]] = int(g.forage.get(info["prod"], 0)) + n
			made[info["prod"]] = int(made.get(info["prod"], 0)) + n
			pen["fed"] = false
	if not made.is_empty():
		var parts := PackedStringArray()
		for pk in made.keys():
			parts.append("%d %s" % [int(made[pk]), g.forage_name(str(pk))])
		g._say("Deine Tiere waren fleißig: " + ", ".join(parts))


func build_items() -> Array:
	var out: Array = []
	for id in BUILD_ORDER:
		var info: Dictionary = BUILD_INFO[id]
		var done: bool = bool(built[id])
		var pend: bool = pending.has(id)
		out.append({"kind": "build", "key": id, "icon": "town:" + str(_icon_name(id)),
				"label": str(info["name"]) + (" (gebaut)" if done else (" (bereit zum Aufstellen)" if pend else "")),
				"desc": str(info["desc"]) + " Du stellst es selbst auf deinem Hof auf (Taste P).",
				"coins": 0 if done or pend else int(info["coins"]), "wood": 0 if done or pend else int(info["wood"]),
				"stone": 0 if done or pend else int(info["stone"]), "maxed": done or pend})
	out.append({"kind": "fencekit", "key": "fence", "icon": "town:fence_1_0", "label": "Zaunbündel: 10 Zäune  (hast %d)" % fence_kit,
			"desc": "Zäune selbst setzen: auf dem Hof Taste P, dann Kacheln anklicken. Rechtsklick nimmt eigene Zäune wieder weg.",
			"coins": 20, "wood": 10, "stone": 0})
	return out


func _icon_name(id: String) -> String:
	if id == "glass":
		return "greenhouse"
	return id


# ---------------------------------------------------------------- Zeichnen

func in_view(d: Dictionary, view: Rect2) -> bool:
	var p: Vector2 = d["p"]
	var t: Texture2D = d["t"]
	var w := float(t.get_width())
	if d.has("fw"):
		w = float(d["fw"])
	return p.x + w > view.position.x and p.x < view.end.x and p.y + t.get_height() > view.position.y \
			and p.y < view.end.y + 40.0


## Requisiten nach 256-px-Feldern einsortiert (schnelles Sammeln fürs Bild); neu bei Änderung der Liste
var _pbuck := {}
var _pbuck_n := -1
var _pbuck_first: Dictionary


func _prop_buckets() -> void:
	_pbuck.clear()
	_pbuck_n = props.size()
	_pbuck_first = props[0] if not props.is_empty() else {}
	for n in props.size():
		var d: Dictionary = props[n]
		var p: Vector2 = d["p"]
		var t: Texture2D = d["t"]
		var w := float(d["fw"]) if d.has("fw") else (float(t.get_width()) if t != null else 16.0)
		var h := float(t.get_height()) if t != null else 16.0
		for by in range(floori(p.y / 256.0), floori((p.y + h + 40.0) / 256.0) + 1):
			for bx in range(floori(p.x / 256.0), floori((p.x + w) / 256.0) + 1):
				var k := Vector2i(bx, by)
				if not _pbuck.has(k):
					_pbuck[k] = []
				(_pbuck[k] as Array).append(n)


func collect(view: Rect2, ents: Array) -> void:
	if _pbuck_n != props.size() or (not props.is_empty() and not is_same(_pbuck_first, props[0])):
		_prop_buckets()
	var seen := {}
	var cand: Array = []
	for by in range(floori(view.position.y / 256.0) - 1, floori(view.end.y / 256.0) + 1):
		for bx in range(floori(view.position.x / 256.0), floori(view.end.x / 256.0) + 1):
			for n0 in _pbuck.get(Vector2i(bx, by), []):
				if not seen.has(n0):
					seen[n0] = true
					cand.append(n0)
	for n in cand:
		var d: Dictionary = props[n]
		if d.has("b") and built.has(d["b"]) and not bool(built[d["b"]]):
			continue
		if d.has("fl") and (flower_gone.has(d["fl"]) or g.season == 3):
			continue
		if in_view(d, view):
			ents.append([float(d["y"]), 7, n])


func draw_prop(n: int) -> void:
	var d: Dictionary = props[n]
	var t: Texture2D = d["t"]
	var p: Vector2 = d["p"]
	if d.has("anim"):
		var fw: int = int(d["fw"])
		var ph: float = float(d["ph"])
		var fr := int(g.anim_t * (3.0 if d["anim"] == "chicken" else 2.0) + ph * 3.0) % 4
		if d.has("roam"):
			# Gehege-Tiere: gemütlich hin und her laufen, Blickrichtung folgt der Bewegung
			var rm: Vector2 = d["roam"]
			var tt: float = g.anim_t * 0.22 + ph * 2.0
			var off := Vector2(roundf(sin(tt) * rm.x), roundf(sin(tt * 0.7 + ph) * rm.y))
			var left: bool = cos(tt) < 0.0
			var pp: Vector2 = p + off
			g.draw_set_transform(Vector2(pp.x + fw * 0.5, pp.y + t.get_height() - 2), 0.0, Vector2(1.0, 0.35))
			g.draw_circle(Vector2.ZERO, fw * 0.3, Color(0, 0, 0, 0.18))
			g.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			var rr := Rect2(pp, Vector2(fw, t.get_height()))
			if left:
				rr = Rect2(pp + Vector2(fw, 0), Vector2(-fw, t.get_height()))
			g.draw_texture_rect_region(t, rr, Rect2(fr * fw, 0, fw, t.get_height()))
			var pk: int = int(d.get("pen", -1))
			if pk >= 0 and pk < pens.size() and bool(pens[pk]["fed"]) and int(g.anim_t * 0.5 + ph) % 4 == 0:
				var hp := (pp + Vector2(fw * 0.5 - 2, 6.0 - fmod(g.anim_t * 6.0, 6.0))).round()
				var hc := Color(1.0, 0.4, 0.55)
				g.draw_rect(Rect2(hp, Vector2(2, 2)), hc)
				g.draw_rect(Rect2(hp + Vector2(3, 0), Vector2(2, 2)), hc)
				g.draw_rect(Rect2(hp + Vector2(0, 2), Vector2(5, 1)), hc)
				g.draw_rect(Rect2(hp + Vector2(1, 3), Vector2(3, 1)), hc)
				g.draw_rect(Rect2(hp + Vector2(2, 4), Vector2(1, 1)), hc)
			return
		var wob := roundf(sin(g.anim_t * 0.35 + ph * 4.0) * 5.0)
		g.draw_texture_rect_region(t, Rect2(p + Vector2(wob, 0.0), Vector2(fw, t.get_height())),
				Rect2(fr * fw, 0, fw, t.get_height()))
		return
	if d.has("swing"):
		g._cast_shadow(t, Rect2(0, 0, t.get_width(), t.get_height()), p + Vector2(28, 40), 56.0, 42.0)
		g.draw_texture(t, p)
		var near := clampf(1.0 - g.player.distance_to(p + Vector2(28, 36)) / 90.0, 0.0, 1.0)
		var amp: float = 0.16 + float(g.wild.gust) * 0.35 + near * 0.3
		for k in 2:
			var ang: float = amp * sin(g.anim_t * (2.1 + near * 0.8) + float(d["ph"]) + k * 1.4)
			var top := p + Vector2(18.0 + k * 20.0, 8.0)
			var bot := top + Vector2(sin(ang), cos(ang)) * 24.0
			g.draw_line(top + Vector2(-4, 0), bot + Vector2(-4, 0), Color(0.85, 0.72, 0.52), 1.0)
			g.draw_line(top + Vector2(4, 0), bot + Vector2(4, 0), Color(0.85, 0.72, 0.52), 1.0)
			g.draw_rect(Rect2(bot.x - 7, bot.y, 14, 4), Color(0.25, 0.16, 0.2))
			g.draw_rect(Rect2(bot.x - 6, bot.y + 1, 12, 2), Color(0.72, 0.44, 0.31))
			g.draw_rect(Rect2(bot.x - 6, bot.y + 1, 12, 1), Color(0.89, 0.65, 0.45))
		return
	if d.has("seesaw"):
		var piv := p + Vector2(10.0, 3.0)
		var near2 := clampf(1.0 - g.player.distance_to(piv) / 80.0, 0.0, 1.0)
		var tilt := (0.12 + near2 * 0.16) * sin(g.anim_t * (1.5 + near2 * 0.9) + float(d["ph"]))
		g.draw_texture(t, p)
		g.draw_set_transform(piv, tilt, Vector2.ONE)
		g.draw_rect(Rect2(-23, -4, 46, 5), Color(0.25, 0.16, 0.2))
		g.draw_rect(Rect2(-22, -3, 44, 3), Color(0.72, 0.44, 0.31))
		g.draw_rect(Rect2(-22, -3, 44, 1), Color(0.89, 0.65, 0.45))
		for sx in [-19, 19]:
			g.draw_rect(Rect2(sx - 1, -9, 3, 6), Color(0.25, 0.16, 0.2))
			g.draw_rect(Rect2(sx, -8, 1, 5), Color(0.57, 0.33, 0.23))
		g.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		return
	if d.has("smith"):
		var fr := int(g.anim_t * 8.0) % 7
		var sc := 0.62
		g.draw_set_transform(p, 0.0, Vector2(1.0, 0.35))
		g.draw_circle(Vector2(-4, 0), 14.0, Color(0, 0, 0, 0.25))
		g.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		g.draw_texture_rect_region(t, Rect2(p - Vector2(42, 79) * sc, Vector2(96, 96) * sc), Rect2(fr * 96, 0, 96, 96))
		if fr == 3 and int(d["lastf"]) != 3:
			var ap := p + Vector2(-12, -12)
			for k in 6:
				g._puff(ap, Color(1.0, 0.75, 0.3), Vector2(randf_range(-40, 20), randf_range(-50, -10)), 0.4, 1.0, -1.5)
			if g.player.distance_to(p) < 140.0 and g.area == "town":
				g._play("stone", -16.0, 1.7)
		d["lastf"] = fr
		return
	if d.has("cherry"):
		var cf: int = g._tree_frame(int(float(d["ph"]) * 3.0))
		g._cast_shadow(t, Rect2(cf * 32, 0, 32, 34), p + Vector2(16, 32), 32.0, 34.0)
		g.draw_texture_rect_region(t, Rect2(p, Vector2(32, 34)), Rect2(cf * 32, 0, 32, 34), g.TREE_MODS[g.season] if g.season == 3 else Color.WHITE)
		# Blütenblätter rieseln im Frühling
		if g.season == 0 and randf() < 0.03:
			g._puff(p + Vector2(randf_range(4, 28), randf_range(6, 18)), Color(1.0, 0.7, 0.82, 0.9), Vector2(randf_range(4, 14), randf_range(4, 10)), 1.8, 1.0, 0.0)
		return
	if d.has("hedge"):
		var hn: int = int(d["hedge"])
		var hc := Color(0.24, 0.52, 0.24) if g.season != 3 else Color(0.78, 0.86, 0.9)
		if g.season == 2:
			hc = Color(0.5, 0.48, 0.2)
		var r := Rect2(p.x, p.y, hn * 16.0, 14.0)
		g.draw_rect(Rect2(r.position + Vector2(0, 11), Vector2(r.size.x, 4)), Color(0, 0, 0, 0.18))
		g.draw_rect(Rect2(r.position + Vector2(1, 2), r.size - Vector2(2, 3)), hc.darkened(0.25))
		g.draw_rect(Rect2(r.position + Vector2(1, 1), Vector2(r.size.x - 2, 9)), hc)
		for k in hn * 3:
			var bx := r.position.x + 3.0 + float(k) * 5.3
			var by := r.position.y + 2.0 + float((k * 7 + int(d["seed"])) % 4)
			g.draw_circle(Vector2(bx, by), 2.6, hc.lightened(0.12))
			if g.season == 0 and (k + int(d["seed"])) % 4 == 0:
				g.draw_rect(Rect2(bx, by - 1, 2, 2), Color(1.0, 0.85, 0.9))
		return
	if d.has("bed"):
		var nb: int = int(d["bed"])
		var br := Rect2(p.x + 1, p.y + 7, nb * 16.0 - 2, 8)
		g.draw_rect(br, Color(0.45, 0.3, 0.18))
		g.draw_rect(Rect2(br.position, Vector2(br.size.x, 1)), Color(0.6, 0.42, 0.26))
		g.draw_rect(Rect2(br.position.x, br.end.y - 1, br.size.x, 1), Color(0.3, 0.2, 0.12))
		if g.season != 3:
			var cols := [Color(1.0, 0.45, 0.55), Color(1.0, 0.85, 0.3), Color(0.75, 0.55, 1.0), Color(1.0, 1.0, 1.0), Color(1.0, 0.6, 0.3)]
			for k in nb * 4:
				var fx := br.position.x + 2.0 + float(k) * (br.size.x - 4.0) / float(nb * 4)
				var sw2 := sin(g.anim_t * 1.8 + fx * 0.3) * 0.6
				g.draw_line(Vector2(fx, br.position.y + 3), Vector2(fx + sw2, br.position.y - 2), Color(0.25, 0.55, 0.2), 1.0)
				g.draw_circle(Vector2(fx + sw2, br.position.y - 2.5), 1.6, cols[(k + int(d["seed"])) % cols.size()])
		return
	if d.has("stall"):
		g._cast_shadow(t, Rect2(0, 0, t.get_width(), t.get_height()), p + Vector2(t.get_width() * 0.5, t.get_height() - 2.0), t.get_width(), t.get_height())
		var sw := roundf(sin(g.anim_t * 1.3 + p.x * 0.05))
		g.draw_texture_rect_region(t, Rect2(p + Vector2(0, 24), Vector2(t.get_width(), t.get_height() - 24)),
				Rect2(0, 24, t.get_width(), t.get_height() - 24))
		g.draw_texture_rect_region(t, Rect2(p + Vector2(sw, 0), Vector2(t.get_width(), 24)), Rect2(0, 0, t.get_width(), 24))
		if d.has("merchant"):
			# Händlerin steht rechts neben ihrem Gemüsestand
			var mf := int(g.anim_t * 6.0) % 9
			var mfoot := p + Vector2(t.get_width() + 6.0, t.get_height() - 2.0)
			g.draw_set_transform(mfoot, 0.0, Vector2(-1.0, 1.0))
			g.draw_texture_rect_region(g.merch_tex, Rect2(-48, -39, 96, 64), Rect2(mf * 96, 0, 96, 64), Color(1.0, 0.9, 1.12))
			g.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			if g.player.distance_to(market_pos) < 60.0:
				g.draw_texture(g.TEX_CHAT, mfoot + Vector2(-8, -36 + roundf(sin(g.anim_t * 4.0))))
		return
	var mod := Color.WHITE
	if d.has("house") and g.season == 3:
		mod = Color(0.93, 0.97, 1.05)
	if not d.has("fl") and not d.has("bed") and not d.has("hedge"):
		# Sonnenschatten für hohe Dinge (Häuser, Laternen, Schilder)
		if t.get_height() >= 20 and not d.has("flat"):
			var tw: float = t.get_width()
			var th: float = t.get_height()
			g._cast_shadow(t, Rect2(0, 0, tw, th), p + Vector2(tw * 0.5, th - 2.0), tw, th)
		g.ol_tex(t, p)
	g.draw_texture(t, p, mod)
	if d.has("light"):
		_lamp_glow(d, p)
	if d.has("house"):
		_house_label(int(d["house"]))
	elif d.has("sign"):
		var f: Font = g.hud._get_font()
		# Schildtext passt sich der Schildbreite an (runde Schrift ist breiter als die alte Pixelschrift)
		var stx := str(d["sign"])
		var sfs := 8
		while sfs > 5 and f.get_string_size(stx, HORIZONTAL_ALIGNMENT_LEFT, -1.0, sfs).x > t.get_width() - 4.0:
			sfs -= 1
		g.draw_string(f, p + Vector2(0, 9.0 - (8.0 - sfs) * 0.3), stx, HORIZONTAL_ALIGNMENT_CENTER, t.get_width(), sfs, Color(0.3, 0.17, 0.1))


## Leuchtende Laterne: warmer Schein um die Lampe, Lichtfleck am Boden, leichtes Flackern
func _lamp_glow(d: Dictionary, p: Vector2) -> void:
	var dusk: float = g.day_time / g.DAY_LENGTH
	var on: float = smoothstep(0.52, 0.72, dusk) + (1.0 - clampf(dusk / 0.08, 0.0, 1.0)) * 0.6
	if g.is_rainy():
		on = maxf(on, 0.5)
	on = clampf(on, 0.0, 1.0)
	if on < 0.02:
		return
	var head := p + Vector2(5.0, 6.0)
	var ph := p.x * 0.37
	var fl := 0.92 + 0.08 * sin(g.anim_t * 9.0 + ph) * sin(g.anim_t * 3.1 + ph * 2.0)
	var warm := Color(1.0, 0.82, 0.5)
	if str(d["t"].resource_path).ends_with("lamp_blue.png"):
		warm = Color(0.7, 0.85, 1.0)
	# Lichtfleck auf dem Boden
	g.draw_set_transform(p + Vector2(5.0, 39.0), 0.0, Vector2(1.0, 0.45))
	g.draw_circle(Vector2.ZERO, 26.0, Color(warm.r, warm.g, warm.b, 0.07 * on * fl))
	g.draw_circle(Vector2.ZERO, 16.0, Color(warm.r, warm.g, warm.b, 0.1 * on * fl))
	g.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	for k in 4:
		var r := 20.0 - float(k) * 4.5
		g.draw_circle(head, r, Color(warm.r, warm.g, warm.b, (0.05 + 0.04 * float(k)) * on * fl))
	g.draw_circle(head, 2.4, Color(1.0, 0.98, 0.85, 0.95 * on))
	g.draw_rect(Rect2(head.x - 1, head.y - 1, 2, 2), Color(1, 1, 1, on))


func _house_label(i: int) -> void:
	# Kleines Namensschild über der Tür; erscheint erst in der Nähe und blendet weich ein.
	var dp := door_pos(i)
	var dist: float = g.player.distance_to(dp)
	var al: float = clampf((150.0 - dist) / 60.0, 0.0, 1.0)
	if al <= 0.01:
		return
	var f: Font = g.hud._get_font()
	var label := str(HOUSES[i]["name"])
	var fs := 8
	var w := f.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1.0, fs).x + 8.0
	var cx := dp.x - 3.0
	var r := Rect2(roundf(cx - w * 0.5), house_foot(i) - 44.0, w, 11.0)
	g.draw_rect(Rect2(r.position + Vector2(0, 1), r.size), Color(0, 0, 0, 0.3 * al))
	g.draw_rect(r, Color(0.06, 0.09, 0.12, 0.8 * al))
	g.draw_rect(Rect2(r.position.x, r.end.y - 1, r.size.x, 1), Color(0.95, 0.72, 0.29, 0.9 * al))
	g.draw_string(f, Vector2(r.position.x, r.position.y + 8.5), label, HORIZONTAL_ALIGNMENT_CENTER, w, fs, Color(0.97, 0.93, 0.84, al))


## Bodenebene: Bauplätze, Gewächshaus-Beete.
func draw_ground_layer(view: Rect2) -> void:
	if view.end.x < 300.0 or view.position.x > 1250.0:
		pass
	draw_plateaus(view)
	for pgd in playgrounds:
		var sr: Rect2i = pgd["sand"]
		var srf := Rect2(sr.position.x * 16.0, sr.position.y * 16.0, sr.size.x * 16.0, sr.size.y * 16.0)
		if srf.intersects(view):
			var st := tx_("tx_sand")
			g.draw_texture_rect(st, srf, true, Color(1.45, 1.3, 1.0))
			g.draw_rect(Rect2(srf.position, Vector2(srf.size.x, 3)), Color(0, 0, 0, 0.12))
			for e in [Rect2(srf.position.x - 3, srf.position.y - 3, srf.size.x + 6, 4), Rect2(srf.position.x - 3, srf.end.y - 1, srf.size.x + 6, 4),
					Rect2(srf.position.x - 3, srf.position.y - 3, 4, srf.size.y + 6), Rect2(srf.end.x - 1, srf.position.y - 3, 4, srf.size.y + 6)]:
				g.draw_rect(e, Color(0.25, 0.16, 0.2))
				g.draw_rect(Rect2(e.position + Vector2(1, 1), e.size - Vector2(2, 2)), Color(0.72, 0.44, 0.31))
	for br in bridges:
		var bp: Vector2 = br["p"]
		var bt: Texture2D = br["t"]
		if Rect2(bp, bt.get_size()).intersects(view):
			g.draw_rect(Rect2(bp.x + 6, bp.y + 26, bt.get_width() - 12, 8), Color(0, 0, 0, 0.2))
			g.draw_texture(bt, bp)
			if g.season == 3:
				g.draw_rect(Rect2(bp.x + 12, bp.y + 3, bt.get_width() - 24, 2), Color(0.95, 0.97, 1.0, 0.9))
				g.draw_rect(Rect2(bp.x + 12, bp.y + 25, bt.get_width() - 24, 2), Color(0.95, 0.97, 1.0, 0.9))
	if bool(built["glass"]):
		var gb := glass_beds()
		var r := Rect2(gb.position.x * 16.0, gb.position.y * 16.0, gb.size.x * 16.0, gb.size.y * 16.0)
		g.draw_rect(r, Color(0.7, 0.9, 1.0, 0.12))
		g.draw_rect(r, Color(0.85, 0.95, 1.0, 0.8), false, 1.0)
		for k in range(1, int(GLASS_BEDS.size.x)):
			g.draw_rect(Rect2(r.position.x + k * 16.0, r.position.y, 1, r.size.y), Color(0.85, 0.95, 1.0, 0.25))
	# Brunnen-Reichweite andeuten, solange man ihn nicht gebaut hat, nicht nötig


## Oberste Ebene: Ausrufezeichen über den Türen der Auftraggeber.
func draw_overlay(view: Rect2) -> void:
	var f: Font = g.hud._get_font()
	for i in HOUSES.size():
		var dp := door_pos(i)
		if dp.x < view.position.x - 20.0 or dp.x > view.end.x + 20.0:
			continue
		var st := npc_state(str(HOUSES[i]["id"]))
		if st == 1 or st == 2:
			var by := house_foot(i) - 66.0 + roundf(sin(g.anim_t * 4.0 + i) * 2.0)
			var col := Color(1.0, 0.85, 0.25) if st == 1 else Color(0.5, 0.95, 0.5)
			g.draw_circle(Vector2(dp.x - 3.0, by), 6.5, Color(0.07, 0.09, 0.13, 0.9))
			g.draw_string(f, Vector2(dp.x - 6.0, by + 5.0), "!" if st == 1 else "?", HORIZONTAL_ALIGNMENT_CENTER, 6, 14, col)
	# Funkeln am Brunnen
	var fp := Vector2(121 * 16 + 8, 37 * 16 - 38)
	if fp.distance_to(g.player) < 400.0:
		var s := int(g.anim_t * 6.0) % 6
		g.draw_rect(Rect2(fp.x - 3.0 + s, fp.y + s % 3, 1, 1), Color(1, 1, 1, 0.9))
		g.draw_rect(Rect2(fp.x + 4.0 - s, fp.y + 6.0 - s % 4, 1, 1), Color(0.8, 0.95, 1.0, 0.9))


func zone_name(_p: Vector2) -> String:
	return ""
