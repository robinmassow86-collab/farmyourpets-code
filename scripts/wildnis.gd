extends RefCounted
## Die Wildnis: eine unendliche, sich selbst erzeugende Welt (wie Minecraft) hinter dem Waldtor im Süden des Hofs.
## Die Welt besteht aus Chunks (32x32 Kacheln), die erst entstehen, wenn man in ihre Nähe kommt.
## Gleicher Seed = gleiche Welt. Gefällte Bäume, abgebaute Steine, geöffnete Truhen werden je Chunk gespeichert.
## Etwa alle 40 Kacheln liegt ein Lagerplatz: Feuer entzünden, Truhe (mit der Haustruhe verbunden) und
## mit einer Portal-Schriftrolle ein Portal zum Portalstein am Haus erschaffen.

const ORIGIN := Vector2(0.0, 50000.0)
const T := 16
const CS := 32                 # Kacheln je Chunk
const RS := 40                 # Kacheln je Lagerplatz-Region
const SPAWN := Vector2i(0, 0)  # Kachel am Waldtor

# Bodenarten
const GR := 0      # Wiese
const FO := 1      # Waldboden
const ME := 2      # Blumenwiese
const WA := 3      # Wasser
const SA := 4      # Sand/Ufer
const ST := 5      # Felsboden
const SW := 6      # Sumpf
const SN := 7      # Schneefeld (seltenes Gebiet weit draußen)
const AU := 8      # Herbstwald (seltenes Gebiet weit draußen)
const MU := 9      # Pilzwald (seltenes Gebiet ganz weit draußen)
const IC := 10     # zugefrorener See im Schneefeld (begehbar)
const BIOME_NAMES := {SN: "Schneefeld", AU: "Herbstwald", MU: "Pilzwald"}

const TREES := ["tree1", "tree2", "pine", "ftree", "apple"]
const SOLID_K := ["tree1", "tree2", "pine", "ftree", "apple", "boulder", "rock", "ore", "berry_r", "berry_o", "bush2", "chest", "stump", "log", "gmush", "snowman"]

var g
var seed_v := 20261206
var n_elev := FastNoiseLite.new()
var n_moist := FastNoiseLite.new()
var n_warp := FastNoiseLite.new()
var n_bio := FastNoiseLite.new()
var _last_bio := -1
var found_bio := {}            # entdeckte seltene Gebiete
var chunks := {}               # Vector2i -> {"tiles": PackedByteArray, "objs": Array}
var removed := {}              # "cx,cy" -> {Index: Tag (-1 = weg, sonst Pflücktag)}
var fires := {}                # "rx,ry" -> {"lit": bool, "portal": bool, "name": String}
var explored := {}             # "cx,cy" -> true
var far_tiles := 0             # weiteste Entfernung vom Tor (Kacheln)
var hold_t := 0.0
var mobs: Array = []          # Tiere und Monster in der Nähe des Spielers
var spawn_t := 0.0
var regen_t := 0.0
var calm_t := 0.0             # Sekunden seit dem letzten Treffer (dann heilt man langsam)
var nests_done := {}          # "rx,ry" -> true (Boss besiegt)
var pops: Array = []          # Schadenszahlen
var rmobs := {}               # Koop: Monster der Mitspieler, Peer -> Array
var rmobs_t := {}             # Peer -> Sekunden seit dem letzten Paket
var _mob_n := 0

## Bauen wie in Minecraft (Taste P in der Wildnis): Böden, Wände, Tür, Fenster, Fackel, Zaun, Truhe, Bett, Dach
## [id, Name, Holz, Stein, Ebene ("f" Boden, "o" Objekt, "r" Dach), fest?]
const BLOCKS := [
	["floor_w", "Holzboden", 2, 0, "f", false],
	["floor_s", "Steinboden", 0, 2, "f", false],
	["wall_w", "Holzwand", 3, 0, "o", true],
	["wall_s", "Steinwand", 0, 3, "o", true],
	["door", "Tür", 4, 0, "o", false],
	["window", "Fenster", 2, 1, "o", true],
	["torch", "Fackel", 1, 0, "o", false],
	["fence", "Zaun", 1, 0, "o", true],
	["chest", "Truhe", 10, 0, "o", true],
	["bed", "Bett", 8, 0, "o", true],
	["roof", "Dach", 2, 0, "r", false],
]
var blocks := {}              # "tx,ty" -> {"f": id, "o": id, "r": id}
var build_on := false
var build_sel := 0
var _last_build := Vector2i(999999, 999999)

## Tiere (greifen nicht an, geben Fleisch) und Monster tagsüber/nachts je Boden
const ANIMALS := ["deer", "bunny", "fox", "deer", "bunny"]
const MEAT := {"deer": 3, "bunny": 1, "fox": 2}
const DAY_FOES := {
	FO: ["wolf", "boar", "snake", "wasp", "spider"],
	SN: ["wolf", "iceblob", "frostguard", "wolf", "iceblob"],
	AU: ["boar", "wolf", "spider", "snake", "bear", "wasp"],
	MU: ["spore", "spore", "kslime", "eye", "slime", "snake"],
	GR: ["kslime", "wasp", "boar", "wolf"],
	ME: ["kslime", "wasp", "slime"],
	ST: ["goblin", "goblin2", "bat", "kobold"],
	SW: ["slime", "snake", "kslime", "eye"],
	SA: ["kslime", "snake"],
}
const NIGHT_FOES := ["skeleton", "skbone", "ghost", "bat", "wolf", "spider", "eye"]
const NIGHT_FAR := ["knight", "skshield", "wizard", "skgold"]
## Boss-Nester: [Art, Name]
const NEST_BOSSES := [["bear", "Alter Waldbär"], ["wolf", "Alphawolf"], ["spider", "Spinnenkönigin"], ["slime", "Schleimkönig"],
	["goblin", "Goblin-Häuptling"], ["boar", "Keilerfürst"], ["skeleton", "Knochenfürst"]]
## Höhlen: [Name, Thema, Gegner]
const CAVES := {
	"normal": ["Höhle", -1, []],
	"goblin": ["Goblin-Höhle", 1, ["goblin", "goblin2", "kobold", "goblin", "rat"]],
	"spider": ["Spinnenhöhle", 0, ["spider", "spider", "bat", "snake", "spider"]],
	"legend": ["Legendäre Höhle", 2, ["knight", "skshield", "imp", "skgold", "eye", "wizard"]],
}
var _gtex := {}
var flash := 0.0


func setup(game) -> void:
	g = game
	cv = game
	_init_noise()


func _init_noise() -> void:
	_camp_cache.clear()
	_poi_cache.clear()
	_fire_cache.clear()
	n_elev.seed = seed_v
	n_elev.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	n_elev.frequency = 0.018
	n_elev.fractal_type = FastNoiseLite.FRACTAL_FBM
	n_elev.fractal_octaves = 4
	n_moist.seed = seed_v + 77
	n_moist.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	n_moist.frequency = 0.011
	n_moist.fractal_octaves = 3
	n_warp.seed = seed_v + 991
	n_warp.frequency = 0.05
	n_bio.seed = seed_v + 4242
	n_bio.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	n_bio.frequency = 0.0075
	n_bio.fractal_octaves = 2


# ---------------------------------------------------------------- Erzeugung

static func _h(x: int, y: int, s: int) -> int:
	var h: int = x * 374761393 + y * 668265263 + s * 2246822519
	h = (h ^ (h >> 13)) * 1274126177
	return absi(h ^ (h >> 16)) & 0x7fffffff


func _tile_kind(tx: int, ty: int) -> int:
	var d := Vector2(tx - SPAWN.x, ty - SPAWN.y).length()
	var e := n_elev.get_noise_2d(tx, ty)
	var m := n_moist.get_noise_2d(tx, ty)
	if d < 9.0:
		e = maxf(e, -0.2) * (d / 9.0)
		m = m * (d / 9.0)
	if e < -0.38:
		if d > 70.0 and n_bio.get_noise_2d(tx, ty) > 0.3 + clampf((110.0 - d) / 40.0, 0.0, 1.0) * 0.2:
			return IC
		return WA
	if e < -0.31:
		if d > 70.0 and n_bio.get_noise_2d(tx, ty) > 0.3 + clampf((110.0 - d) / 40.0, 0.0, 1.0) * 0.2:
			return SN
		return SA
	if e > 0.42:
		return ST
	# seltene Gebiete erst weit draußen: Schnee, Herbstwald, Pilzwald
	if d > 70.0:
		var b := n_bio.get_noise_2d(tx, ty)
		var edge := clampf((110.0 - d) / 40.0, 0.0, 1.0) * 0.2
		if b > 0.3 + edge:
			return SN
		if b < -0.3 - edge:
			return AU
		if d > 95.0 and absf(b) < 0.12 and m > 0.15:
			return MU
	if m > 0.42 and e < -0.12:
		return SW
	if m > 0.12:
		return FO
	if m < -0.3:
		return ME
	return GR


func kind_at(tx: int, ty: int) -> int:
	var c := _chunk(Vector2i(floori(float(tx) / CS), floori(float(ty) / CS)))
	var lx := posmod(tx, CS)
	var ly := posmod(ty, CS)
	return int((c["tiles"] as PackedByteArray)[ly * CS + lx])


## Lagerplatz einer Region (Kachel) oder (-9999,-9999) wenn keiner
func fire_tile(rx: int, ry: int) -> Vector2i:
	if rx == 0 and ry == 0:
		return Vector2i(5, 7)
	var h := _h(rx, ry, seed_v + 5)
	if h % 7 == 0:
		return Vector2i(-9999, -9999)
	var t := Vector2i(rx * RS + 8 + h % (RS - 16), ry * RS + 8 + (h >> 8) % (RS - 16))
	var k := _tile_kind(t.x, t.y)
	if k == WA or k == SA:
		return Vector2i(-9999, -9999)
	return t


## Boss-Nest einer Region (nicht in jeder), sonst (-9999,-9999)
func nest_tile(rx: int, ry: int) -> Vector2i:
	if absi(rx) + absi(ry) == 0:
		return Vector2i(-9999, -9999)
	var h := _h(rx, ry, seed_v + 31)
	if h % 4 != 0:
		return Vector2i(-9999, -9999)
	var t := Vector2i(rx * RS + 6 + h % (RS - 12), ry * RS + 6 + (h >> 7) % (RS - 12))
	var f := fire_tile(rx, ry)
	if absi(f.x - t.x) < 8 and absi(f.y - t.y) < 8:
		t += Vector2i(10, 0) if t.x < rx * RS + RS / 2 else Vector2i(-10, 0)
	var k := _tile_kind(t.x, t.y)
	if k == WA or k == SA:
		return Vector2i(-9999, -9999)
	return t


## Höhleneingang einer Region: [Kachel, Art] oder leer
func cave_at(rx: int, ry: int) -> Array:
	if absi(rx) + absi(ry) == 0:
		return []
	var h := _h(rx, ry, seed_v + 57)
	if h % 3 != 0:
		return []
	var t := Vector2i(rx * RS + 5 + (h >> 3) % (RS - 10), ry * RS + 5 + (h >> 11) % (RS - 10))
	for o in [fire_tile(rx, ry), nest_tile(rx, ry)]:
		if absi(o.x - t.x) < 7 and absi(o.y - t.y) < 7:
			return []
	var k := _tile_kind(t.x, t.y)
	if k == WA or k == SA:
		return []
	var dist := Vector2(t).length()
	var roll := (h >> 5) % 100
	var kind := "normal"
	if roll < 12 and dist > 60.0:
		kind = "legend"
	elif roll < 36:
		kind = "goblin"
	elif roll < 60:
		kind = "spider"
	return [t, kind]


## Monsterlager zum Farmen (wie in Grind-Spielen): feste Plätze mit einem Rudel, das schnell nachwächst.
## Bis zu 2 je Region, nicht auf Wasser/Sand/Eis und nicht direkt an Lagerplatz, Nest oder Höhle.
const CAMP_RESPAWN := 8.0
var camp_rt := {}              # Lager -> {Platz: Sekunden bis Nachwuchs}
var chain_n := 0               # Kette: Siege kurz hintereinander
var chain_t := 0.0


var _camp_cache := {}
var _last_band := -1


func camps_in(rx: int, ry: int) -> Array:
	var ck := Vector2i(rx, ry)
	if _camp_cache.has(ck):
		return _camp_cache[ck]
	var out: Array = []
	for ci in 2:
		var h := _h(rx * 3 + ci, ry * 5 - ci, seed_v + 913)
		if h % 5 == 0:
			continue
		var t := Vector2i(rx * RS + 5 + h % (RS - 10), ry * RS + 5 + (h >> 9) % (RS - 10))
		if rx == 0 and ry == 0 and Vector2(t).length() < 16.0:
			continue
		var k := _tile_kind(t.x, t.y)
		if k == WA or k == SA or k == IC:
			continue
		var bad := false
		for o in [fire_tile(rx, ry), nest_tile(rx, ry)]:
			if absi(o.x - t.x) < 8 and absi(o.y - t.y) < 8:
				bad = true
		var cv := cave_at(rx, ry)
		if not cv.is_empty() and absi((cv[0] as Vector2i).x - t.x) < 8 and absi((cv[0] as Vector2i).y - t.y) < 8:
			bad = true
		for o2 in out:
			if absi((o2["tile"] as Vector2i).x - t.x) < 10 and absi((o2["tile"] as Vector2i).y - t.y) < 10:
				bad = true
		if bad:
			continue
		var pool: Array = []
		for fk in DAY_FOES.get(k, DAY_FOES[GR]):
			if int(g.dungeon.KINDS[fk]["dmg"]) > 0:
				pool.append(fk)
		if pool.is_empty():
			continue
		var kind := str(pool[(h >> 4) % pool.size()])
		out.append({"t": "camp", "key": "c%d,%d,%d" % [rx, ry, ci], "tile": t, "p": ORIGIN + Vector2(t.x * T + 8, t.y * T + 8), "kind": kind,
				"n": 5 + (h >> 13) % 3, "rx": rx, "ry": ry, "name": "%s-Lager" % str(g.dungeon.KINDS[kind]["name"])})
	if _camp_cache.size() > 200:
		_camp_cache.clear()
	_camp_cache[ck] = out
	return out


## Platz eines Rudelmitglieds rund ums Lager
func camp_slot(poi: Dictionary, i: int) -> Vector2:
	var c: Vector2 = poi["p"]
	var n := int(poi["n"])
	var a := float(i) / float(n) * TAU + float(_h(i, n, seed_v) % 100) * 0.01
	for k in 4:
		var q := c + Vector2(cos(a) * (34.0 - k * 7.0), sin(a) * (22.0 - k * 4.0))
		if not blocked(q):
			return q
	return c


func _near_poi(tx: int, ty: int, r: int) -> bool:
	if _near_fire(tx, ty, r):
		return true
	var rx := floori(float(tx) / RS)
	var ry := floori(float(ty) / RS)
	for dy in range(-1, 2):
		for dx in range(-1, 2):
			var n := nest_tile(rx + dx, ry + dy)
			if n.x > -9000 and absi(n.x - tx) <= r + 1 and absi(n.y - ty) <= r + 1:
				return true
			var c := cave_at(rx + dx, ry + dy)
			if not c.is_empty() and absi((c[0] as Vector2i).x - tx) <= r and absi((c[0] as Vector2i).y - ty) <= r:
				return true
	return false


func _near_fire(tx: int, ty: int, r: int) -> bool:
	var rx := floori(float(tx) / RS)
	var ry := floori(float(ty) / RS)
	for dy in range(-1, 2):
		for dx in range(-1, 2):
			var f := fire_tile(rx + dx, ry + dy)
			if f.x > -9000 and absi(f.x - tx) <= r and absi(f.y - ty) <= r:
				return true
	return false


func _chunk(ck: Vector2i) -> Dictionary:
	if chunks.has(ck):
		return chunks[ck]
	var tiles := PackedByteArray()
	tiles.resize(CS * CS)
	for ly in CS:
		for lx in CS:
			tiles[ly * CS + lx] = _tile_kind(ck.x * CS + lx, ck.y * CS + ly)
	var objs: Array = []
	var key := "%d,%d" % [ck.x, ck.y]
	var rem: Dictionary = removed.get(key, {})
	for ly in CS:
		for lx in CS:
			var tx := ck.x * CS + lx
			var ty := ck.y * CS + ly
			var k: int = tiles[ly * CS + lx]
			if k == WA:
				continue
			var dist := Vector2(tx, ty).length()
			if dist < 6.0 or (absi(tx) <= 2 and ty < 0 and ty > -6):
				continue
			if _near_poi(tx, ty, 3):
				continue
			var h := _h(tx, ty, seed_v)
			var r := float(h % 10000) / 10000.0
			var jit := Vector2(float((h >> 4) % 7) - 3.0, float((h >> 9) % 5) - 2.0)
			var p := ORIGIN + Vector2(tx * T + 8, ty * T + 12) + jit
			var o := ""
			var v: int = (h >> 12) % 12
			var grid_ok := (tx % 2 == 0 and ty % 2 == 0)
			match k:
				FO:
					if grid_ok and r < 0.62:
						o = ["ftree", "pine", "tree2", "tree1", "ftree", "pine"][v % 6]
					elif r > 0.97:
						o = "mushroom"
					elif r > 0.94:
						o = "bush2"
					elif r > 0.935 and dist > 25.0:
						o = "berry_r"
				GR:
					if grid_ok and r < 0.09:
						o = ["tree1", "tree2", "apple", "ftree"][v % 4]
					elif r > 0.985:
						o = "boulder"
					elif r > 0.96:
						o = "bush"
					elif r > 0.94:
						o = "flower"
					elif r > 0.935:
						o = "berry_o"
					elif r > 0.93:
						o = "log"
				ME:
					if r < 0.16:
						o = "flower"
					elif r < 0.18:
						o = "berry_r"
					elif grid_ok and r > 0.97:
						o = "apple"
				ST:
					if grid_ok and r < 0.3:
						o = "boulder"
					elif r < 0.2:
						o = "rock"
					elif r > 0.985 and dist > 45.0:
						o = "ore"
					elif r > 0.97 and grid_ok:
						o = "pine"
				SA:
					if r < 0.03:
						o = "rock"
				SN:
					if grid_ok and r < 0.34:
						o = ["pine", "ftree", "pine", "ftree"][v % 4]
					elif r > 0.985:
						o = "boulder"
					elif r > 0.97:
						o = "rock"
					elif r > 0.955:
						o = "icec"
					elif r > 0.95 and grid_ok:
						o = "snowman"
				AU:
					if grid_ok and r < 0.5:
						o = ["tree2", "tree1", "tree2", "apple", "tree2", "tree1"][v % 6]
					elif r > 0.965:
						o = "mushroom"
					elif r > 0.93:
						o = "laub"
					elif r > 0.925:
						o = "kuerbis"
					elif r > 0.915:
						o = "berry_r"
				MU:
					if grid_ok and r < 0.26:
						o = "gmush"
					elif r > 0.86:
						o = "mushroom"
					elif r > 0.84:
						o = "glowcap"
				SW:
					if r < 0.08:
						o = "bush2"
					elif grid_ok and r < 0.14:
						o = "tree2"
					elif r > 0.97:
						o = "mushroom"
			# seltene Schatztruhen, häufiger und reicher je weiter draußen
			if o == "" and k != SA and dist > 30.0 and r > 0.9995 - minf(dist / 400000.0, 0.0006):
				o = "chest"
			if o == "":
				continue
			if o == "bush":
				v = v % g.BUSH_CELLS.size()
			elif o == "flower":
				v = v % g.FLOWER_CELLS.size()
			elif o == "stump":
				v = v % g.STUMP_CELLS.size()
			var idx := objs.size()
			var st = rem.get(idx, null)
			var ob := {"k": o, "p": p, "v": v, "shake": 0.0, "hp": _hp_of(o), "ripe": true, "i": idx, "ck": key, "snow": true}
			if k == SN:
				ob["bio"] = 3
			elif k == AU:
				ob["bio"] = 2
			if st != null:
				if int(st) < 0:
					objs.append({"k": "", "i": idx})
					continue
				ob["ripe"] = int(g.day) - int(st) >= 3
			objs.append(ob)
	# Schneller Zugriff für die Kollision: Objekte nach Kachel
	var sidx := {}
	for ob2 in objs:
		if str(ob2["k"]) != "":
			var otl := tile_of(ob2["p"])
			if not sidx.has(otl):
				sidx[otl] = []
			(sidx[otl] as Array).append(ob2)
	var c := {"tiles": tiles, "objs": objs, "sidx": sidx}
	chunks[ck] = c
	if not explored.has(key):
		explored[key] = true
	if chunks.size() > 90:
		_evict(ck)
	return c


func _hp_of(o: String) -> int:
	match o:
		"tree1", "tree2", "apple", "ftree":
			return 4
		"pine":
			return 3
		"boulder":
			return 5
		"ore":
			return 6
		"rock", "stump", "log", "bush2", "snowman":
			return 2
		"gmush":
			return 4
	return 1


func _evict(keep: Vector2i) -> void:
	var far: Array = []
	for ck in chunks.keys():
		if absi((ck as Vector2i).x - keep.x) > 4 or absi((ck as Vector2i).y - keep.y) > 4:
			far.append(ck)
	for ck in far:
		chunks.erase(ck)


# ---------------------------------------------------------------- Abfragen

func tile_of(p: Vector2) -> Vector2i:
	var l := p - ORIGIN
	return Vector2i(floori(l.x / T), floori(l.y / T))


func blocked(p: Vector2) -> bool:
	var t := tile_of(p)
	if kind_at(t.x, t.y) == WA:
		return true
	var bk: Dictionary = blocks.get("%d,%d" % [t.x, t.y], {})
	if not bk.is_empty() and bk.has("o") and (_bdef(str(bk["o"]))[5] or (str(bk["o"]) == "door" and bool(bk.get("c", false)))):
		return true
	# Waldtor-Pfosten
	var gp := gate_pos()
	if absf(p.y - gp.y) < 5.0 and absf(absf(p.x - gp.x) - 22.0) < 5.0:
		return true
	for oy in range(t.y - 1, t.y + 2):
		for ox in range(t.x - 1, t.x + 2):
			var sc := _chunk(Vector2i(floori(float(ox) / CS), floori(float(oy) / CS)))
			var lst: Array = (sc["sidx"] as Dictionary).get(Vector2i(ox, oy), [])
			for ob in lst:
				if ob["k"] == "" or not SOLID_K.has(str(ob["k"])):
					continue
				var op: Vector2 = ob["p"]
				var rr := 7.0 if TREES.has(str(ob["k"])) or ob["k"] == "boulder" else 5.0
				if absf(p.x - op.x) < rr and absf(p.y - op.y) < 4.0:
					return true
	for poi in _pois_near(p):
		if poi["t"] == "cave" and absf(p.x - poi["p"].x) < 16.0 and p.y < poi["p"].y + 2.0 and p.y > poi["p"].y - 10.0:
			return true
	for f in _fires_near(p, 1):
		var fp: Vector2 = f["p"]
		if p.distance_to(fp) < 7.0:
			return true
		if p.distance_to(fp + Vector2(22, -2)) < 7.0:
			return true
	return false


func _objs_near(p: Vector2, rad: int) -> Array:
	var t := tile_of(p)
	var ck := Vector2i(floori(float(t.x) / CS), floori(float(t.y) / CS))
	var out: Array = []
	for dy in range(-rad, rad + 1):
		for dx in range(-rad, rad + 1):
			var c := _chunk(ck + Vector2i(dx, dy))
			for ob in c["objs"]:
				if ob["k"] != "" and (ob["p"] as Vector2).distance_to(p) < 40.0 + 512.0 * float(rad > 1):
					out.append(ob)
	return out


var _fire_cache := {}


func _fires_near(p: Vector2, rad: int) -> Array:
	var t := tile_of(p)
	var rx := floori(float(t.x) / RS)
	var ry := floori(float(t.y) / RS)
	var fk := Vector3i(rx, ry, rad)
	if _fire_cache.has(fk):
		return _fire_cache[fk]
	if _fire_cache.size() > 64:
		_fire_cache.clear()
	var out: Array = []
	_fire_cache[fk] = out
	for dy in range(-rad, rad + 1):
		for dx in range(-rad, rad + 1):
			var ft := fire_tile(rx + dx, ry + dy)
			if ft.x < -9000:
				continue
			var key := "%d,%d" % [rx + dx, ry + dy]
			out.append({"key": key, "t": ft, "p": ORIGIN + Vector2(ft.x * T + 8, ft.y * T + 10), "rx": rx + dx, "ry": ry + dy})
	return out


func gate_pos() -> Vector2:
	return ORIGIN + Vector2(SPAWN.x * T + 8, SPAWN.y * T - 10)


func spawn_pos() -> Vector2:
	return ORIGIN + Vector2(SPAWN.x * T + 8, SPAWN.y * T + 14)


func fire_name(rx: int, ry: int) -> String:
	var h := _h(rx, ry, 4242)
	var a := ["Moosbach", "Fuchsbau", "Eulenfels", "Birkenhain", "Nebelsee", "Sonnenhang", "Hirschruh", "Wolfsklamm", "Beerengrund",
		"Pilzlichtung", "Bärenhöhle", "Silberquelle", "Krähenwald", "Distelfeld", "Elfenring", "Kieselufer", "Harzwald", "Wildrosen"]
	var b := ["Lager am", "Lager bei der", "Rast am", "Feuer am", "Lager im"]
	var nm: String = a[h % a.size()]
	return "%s %s" % ["Lager", nm] if (h >> 5) % 3 != 0 else "%s-Rast" % nm


# ---------------------------------------------------------------- Ablauf

func enter() -> void:
	g.area = "wild"
	g.player = spawn_pos()
	g.face = Vector2.DOWN
	g._apply_cam_limits_to(g.cam)
	g.cam.position = g.player
	g.cam.reset_smoothing()


func update(delta: float) -> void:
	flash = maxf(0.0, flash - delta * 2.0)
	_update_mobs(delta)
	tick_remote(delta)
	var t := tile_of(g.player)
	far_tiles = maxi(far_tiles, int(Vector2(t).length()))
	var kb := kind_at(t.x, t.y)
	var bio := kb if BIOME_NAMES.has(kb) else -1
	var zl := zone_level(t)
	var band := (zl - 1) / 10
	if band != _last_band:
		if _last_band >= 0 or band > 0:
			g.hud.area_banner(zone_name(zl), zone_band(zl) + ("  ·  Vorsicht!" if zl > g.hero.level + 5 else ""))
			if zl > g.hero.level + 10:
				g._play("boom", -14.0, 0.6)
		_last_band = band
	if bio != _last_bio:
		if bio >= 0:
			var first := not found_bio.has(str(bio))
			g.hud.area_banner(BIOME_NAMES[bio], "Seltenes Gebiet entdeckt!" if first else "Wildnis")
			if first:
				found_bio[str(bio)] = true
				g._play("powerup", -10.0, 1.2)
				g._stat_add("gebiete", 1)
		_last_bio = bio
	for ck in chunks.keys():
		for ob in chunks[ck]["objs"]:
			if float(ob.get("shake", 0.0)) > 0.0:
				ob["shake"] = maxf(0.0, float(ob["shake"]) - delta)
	if build_on:
		if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and not g.menu_open:
			var bt := tile_of(g.get_global_mouse_position())
			if bt != _last_build and g.hud.hit_at(g.get_viewport().get_mouse_position()).is_empty():
				_last_build = bt
				place(bt)
		elif Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) and not g.menu_open:
			var rt := tile_of(g.get_global_mouse_position())
			if rt != _last_build:
				_last_build = rt
				remove_block(rt)
		else:
			_last_build = Vector2i(999999, 999999)
		return
	# Maustaste halten: weiterhacken/-schlagen
	if not g.combat_bar and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and not g.menu_open and g.dlg.is_empty() and g.act_anim == "":
		hold_t += delta
		if hold_t > 0.3:
			var tid: String = g._tool_id(g.selected) if g.selected < g.TOOLS.size() else ""
			if tid == "axe" or tid == "pick":
				var ob := _target()
				if not ob.is_empty() or not _mob_target().is_empty():
					interact(true)
			elif not _mob_target().is_empty():
				interact(true)
	else:
		hold_t = 0.0
	# Ende des Weges zum Hof
	if g.player.distance_to(gate_pos() + Vector2(0, -2)) < 10.0 and g.face.y < 0.0:
		leave()


func leave() -> void:
	g.area = "farm"
	g.player = g.wild_gate_pos() + Vector2(0, -16)
	g.face = Vector2.UP
	g._apply_cam_limits_to(g.cam)
	g.cam.position = g.player
	g.cam.reset_smoothing()
	g._play("cz_shop_door_bell", -10.0, 0.8)


func _aim_point() -> Vector2:
	if g.aim_override != Vector2.INF:
		var od: Vector2 = g.aim_override - g.player
		return g.player + od.normalized() * minf(od.length(), 22.0) if od.length() > 1.0 else g.aim_override
	if g.aim_mouse and not g.pad_mode:
		var mp: Vector2 = g.get_global_mouse_position()
		var d: Vector2 = mp - g.player
		if d.length() > 2.0:
			return g.player + d.normalized() * minf(d.length(), 22.0)
	return g.player + (g.face as Vector2) * 14.0 + Vector2(0, -4)


## Objekt (Baum, Stein, Busch, Kiste ...) unter dem Mauszeiger
func obj_at(p: Vector2, rad: float) -> Dictionary:
	var best: Dictionary = {}
	var bd := rad
	for ob in _objs_near(p, 1):
		if ob["k"] == "" or ob["k"] == "flower":
			continue
		var d: float = ((ob["p"] as Vector2) + Vector2(0, -6)).distance_to(p)
		if d < bd:
			bd = d
			best = ob
	return best


func _target() -> Dictionary:
	var ap := _aim_point()
	var best: Dictionary = {}
	var bd := 18.0
	for ob in _objs_near(g.player, 1):
		if ob["k"] == "" or ob["k"] == "flower":
			continue
		var d: float = (ob["p"] as Vector2).distance_to(ap)
		if d < bd:
			bd = d
			best = ob
	return best


func _fire_target() -> Dictionary:
	for f in _fires_near(g.player, 1):
		if (f["p"] as Vector2).distance_to(g.player) < 30.0 or (f["p"] + Vector2(22, -2) as Vector2).distance_to(g.player) < 18.0:
			return f
	return {}


func hint() -> String:
	if g.player.distance_to(gate_pos()) < 30.0:
		return "Nach oben: zurück zum Hof"
	var poi := _poi_target()
	if not poi.is_empty():
		if poi["t"] == "cave":
			return "E - %s betreten" % CAVES[poi["kind"]][0]
		if poi["t"] == "nest":
			return "Boss-Nest: %s" % ("besiegt - hier ist es ruhig" if nests_done.has(poi["key"]) else "Vorsicht!")
	var f := _fire_target()
	if not f.is_empty():
		var st: Dictionary = fires.get(f["key"], {})
		if not bool(st.get("lit", false)):
			return "E - Lagerfeuer entzünden (%s)" % fire_name(f["rx"], f["ry"])
		return "E - Lagerplatz: Truhe, Portal (%s)" % str(st.get("name", ""))
	var ob := _target()
	if ob.is_empty():
		return ""
	match str(ob["k"]):
		"mushroom":
			return "E - Pilz sammeln"
		"berry_r", "berry_o":
			return "E - Beeren pflücken" if bool(ob["ripe"]) else "Beeren wachsen nach (Axt: Busch entfernen)"
		"chest":
			return "E - Schatztruhe öffnen"
		"boulder", "rock", "ore":
			return "Spitzhacke (4): abbauen"
		"icec":
			return "E - Eiskristall abbrechen"
		"snowman":
			return "E - Schneemann (Axt: umwerfen)"
		"laub":
			return "E - im Laubhaufen wühlen"
		"kuerbis":
			return "E - Wildkürbis ernten"
		"gmush":
			return "Axt (3): Riesenpilz fällen"
		"glowcap":
			return "E - Leuchtpilz pflücken"
	return ""


func interact(from_hold: bool = false) -> void:
	var mb := _mob_target()
	if not mb.is_empty():
		attack(mb)
		return
	if not from_hold:
		var bt := tile_of(_aim_point())
		var bb: Dictionary = blocks.get("%d,%d" % [bt.x, bt.y], {})
		if bb.get("o", "") == "chest":
			g.menu_open = true
			g.menu_page = "vault"
			g.vlt.tab = 0
			g._play("chest", -6.0)
			return
		if bb.get("o", "") == "bed":
			g.sleep_in_bed()
			return
		if bb.get("o", "") == "door" and tile_of(g.player) != bt:
			bb["c"] = not bool(bb.get("c", false))
			g._play("chop", -10.0, 1.6 if bool(bb["c"]) else 1.3)
			g._say("Tür zu" if bool(bb["c"]) else "Tür auf")
			return
		var poi := _poi_target()
		if not poi.is_empty():
			_poi_use(poi)
			return
		var f := _fire_target()
		if not f.is_empty():
			_fire_menu(f)
			return
	var ob := _target()
	if ob.is_empty():
		return
	var k: String = ob["k"]
	var p: Vector2 = ob["p"]
	var tid: String = g._tool_id(g.selected) if g.selected < g.TOOLS.size() else ""
	if _bio_interact(ob, k, p, tid):
		return
	if k == "mushroom":
		var roll := randf()
		if roll < 0.12:
			g.forage["steinpilz"] = int(g.forage["steinpilz"]) + 1
			g._say("Ein Steinpilz!")
		elif roll < 0.3:
			g.forage["pfifferling"] = int(g.forage["pfifferling"]) + 1
			g._say("Pfifferlinge gefunden")
		else:
			g.forage["pilz"] = int(g.forage["pilz"]) + 1
			g._say("+1 Pilz")
		_take(ob)
		g._play("harvest", -6.0, 1.3)
		g._burst(p + Vector2(0, -4), "leaf")
		g.act_anim = "doing"
		g.act_t = 0.0
		return
	if (k == "berry_r" or k == "berry_o") and bool(ob["ripe"]) and tid != "axe":
		var n := 2 + randi() % 3
		g.forage["obst"] = int(g.forage["obst"]) + n
		g._say("+%d Beeren" % n)
		ob["ripe"] = false
		_mark(ob, int(g.day))
		g._play("harvest", -6.0, 1.2)
		g._burst(p + Vector2(0, -10), "leaf")
		g.act_anim = "doing"
		g.act_t = 0.0
		return
	if k == "chest":
		_open_chest(ob)
		return
	var need := ""
	if TREES.has(k) or k in ["stump", "log", "bush2", "berry_r", "berry_o", "bush"]:
		need = "axe"
	elif k in ["boulder", "rock", "ore"]:
		need = "pick"
	if need == "":
		return
	if tid != need:
		g._say("Dafür brauchst du die %s" % ("Axt (3)" if need == "axe" else "Spitzhacke (4)"))
		return
	var dmg: int = int(g.tool_lv[need])
	ob["hp"] = int(ob["hp"]) - dmg
	ob["shake"] = 0.35
	g.face = ((p - g.player) as Vector2).normalized() if p.distance_to(g.player) > 1.0 else g.face
	g.face_left = p.x < g.player.x
	g.act_anim = "axe" if need == "axe" else "mining"
	g.act_t = 0.0
	g._play("chop" if need == "axe" else "stone", -2.0, randf_range(0.9, 1.1))
	if need == "axe":
		g._burst(p + Vector2(0, -8), "chip")
		if TREES.has(k):
			g._burst(p + Vector2(0, -26), "leaf")
	else:
		g._burst(p + Vector2(0, -6), "stone")
	if int(ob["hp"]) > 0:
		return
	var dist := Vector2(tile_of(p)).length()
	var bonus := 1.0 + minf(dist / 300.0, 2.0)
	if need == "axe":
		var w: int = int(g.WOOD_DROP.get(k, 2) * bonus)
		g.wood += w
		var msg := "+%d Holz" % w
		if TREES.has(k) and randf() < 0.14:
			var sk: String = g.CROP_KEYS[randi() % 7]
			g.seeds[sk] = int(g.seeds.get(sk, 0)) + 1 + randi() % 2
			msg += " und Samen (%s)" % g.CROPS[sk]["name"]
		if k == "apple":
			g.forage["obst"] = int(g.forage["obst"]) + 3
			msg += " und 3 Äpfel"
		g._say(msg)
		g.shake_t = 0.25
		g._burst(p + Vector2(0, -18), "fall")
		if TREES.has(k):
			g._stat_add("baeume", 1)
	else:
		var s := int((8 if k == "boulder" else (5 if k == "ore" else 3)) * bonus)
		g.stone += s
		var msg2 := "+%d Stein" % s
		var ore_ch := 0.15 + minf(dist / 400.0, 0.5) + (0.6 if k == "ore" else 0.0)
		if randf() < ore_ch:
			var tier := clampi(1 + int(dist / 120.0), 1, 4)
			var oid: String = g.ItemsScript.ore_of_tier(tier, randi())
			g.add_ore(oid, 1 + (1 if k == "ore" else 0))
			msg2 += " und Erz (%s)" % g.ItemsScript.ORES[oid][0]
		if randf() < minf(dist / 2000.0, 0.15):
			g.forage["juwel"] = int(g.forage["juwel"]) + 1
			msg2 += " und ein Juwel!"
		g._say(msg2)
		g._stat_add("steine", 1)
	_take(ob)


func _mark(ob: Dictionary, tag: int) -> void:
	var key: String = ob["ck"]
	if not removed.has(key):
		removed[key] = {}
	removed[key][int(ob["i"])] = tag


func _take(ob: Dictionary) -> void:
	_mark(ob, -1)
	ob["k"] = ""


func _open_chest(ob: Dictionary) -> void:
	var p: Vector2 = ob["p"]
	var dist := Vector2(tile_of(p)).length()
	var coins := 40 + randi() % 60 + int(dist * 0.4)
	g.coins += coins
	var parts := ["%d Münzen" % coins]
	if randf() < 0.45:
		g.portal_scrolls += 1
		parts.append("Portal-Schriftrolle")
	if randf() < 0.5:
		var sk: String = g.CROP_KEYS[randi() % 12]
		g.seeds[sk] = int(g.seeds.get(sk, 0)) + 3
		parts.append("3 Samen (%s)" % g.CROPS[sk]["name"])
	if dist > 80.0 and randf() < 0.5:
		g.forage["juwel"] = int(g.forage["juwel"]) + 1 + int(dist / 200.0)
		parts.append("Juwelen")
	g._say("Schatztruhe: " + ", ".join(parts))
	g._play("chest", -2.0)
	g.fxe("chest", p)
	g._stat_add("wildtruhen", 1)
	_take(ob)


# ---------------------------------------------------------------- Lagerplätze

func _fire_menu(f: Dictionary) -> void:
	var key: String = f["key"]
	var st: Dictionary = fires.get(key, {})
	if not bool(st.get("lit", false)):
		fires[key] = {"lit": true, "portal": false, "name": fire_name(f["rx"], f["ry"]), "t": [f["t"].x, f["t"].y]}
		g._say("Lagerfeuer entzündet: %s. Die Truhe hier ist mit deiner Haustruhe verbunden." % fire_name(f["rx"], f["ry"]))
		g._play("powerup", -8.0, 1.3)
		g.fxe("campfire", f["p"])
		g._ring(f["p"], Color(1.0, 0.7, 0.3), 0.6, 4.0, 40.0)
		g._stat_add("lagerfeuer", 1)
		return
	var ch: Array = [{"label": "Truhe öffnen (mit Haustruhe verbunden)", "wild": "chest"}]
	if bool(st.get("portal", false)):
		ch.append({"label": "Portal: nach Hause teleportieren", "wild": "home"})
	else:
		ch.append({"label": "Portal erschaffen (1 Portal-Schriftrolle, du hast %d)" % g.portal_scrolls, "wild": "make", "key": key})
	ch.insert(1, {"label": "Kochen und braten (du hast %d Fleisch)" % int(g.forage.get("fleisch", 0)), "wild": "cook"})
	ch.append({"label": "Weiter erkunden", "bye": true})
	g.dlg = {"npc": "wild", "title": str(st.get("name", "Lagerplatz")), "lines": [_fire_line(st)], "i": 0, "t": 99.0, "after": "", "choices": ch, "sel": 0}


func _fire_line(st: Dictionary) -> String:
	if bool(st.get("portal", false)):
		return "Das Portal knistert leise. Von hier kommst du jederzeit nach Hause - und vom Portalstein am Haus wieder hierher."
	return "Ein gemütlicher Lagerplatz. Mit einer Portal-Schriftrolle verbindest du ihn mit dem Portalstein an deinem Haus."


func dlg_action(opt: Dictionary) -> void:
	var a: String = opt["wild"]
	g.dlg = {}
	match a:
		"chest":
			g.menu_open = true
			g.menu_page = "vault"
			g.vlt.tab = 0
			g._play("chest", -6.0)
		"make":
			if g.portal_scrolls <= 0:
				g._say("Du brauchst eine Portal-Schriftrolle (beim Händler oder in Schatztruhen)")
				g._play("nope", -6.0)
				return
			g.portal_scrolls -= 1
			var key: String = opt["key"]
			fires[key]["portal"] = true
			g._say("Portal erschaffen! %s ist jetzt mit dem Portalstein am Haus verbunden." % str(fires[key]["name"]))
			g._play("powerup", -2.0, 0.8)
			g.fxe("portal_make", g.player)
			flash = 1.0
		"home":
			g.teleport_home()
		"cook":
			g.menu_open = true
			g.menu_page = "cooking"
			g.menu_sel = 0
			for ri in g.RECIPES.size():
				if str(g.RECIPES[ri]["id"]) == "wildsteak":
					g.menu_sel = ri
			g.cook_msg = "Am Lagerfeuer: Fleisch braten!"
			g._play("menu", -4.0)
		"goto":
			teleport_to(str(opt["key"]))


func portal_list() -> Array:
	var out: Array = []
	for key in fires.keys():
		if bool(fires[key].get("portal", false)):
			out.append(key)
	return out


func teleport_to(key: String) -> void:
	var st: Dictionary = fires[key]
	var ta: Array = st["t"]
	g.area = "wild"
	g.player = ORIGIN + Vector2(int(ta[0]) * T + 8, int(ta[1]) * T + 30)
	g.face = Vector2.UP
	g._apply_cam_limits_to(g.cam)
	g.cam.position = g.player
	g.cam.reset_smoothing()
	flash = 1.0
	g._play("powerup", -4.0, 1.4)
	g.fxe("teleport", g.player)
	g._say("Willkommen zurück am %s" % str(st["name"]))


func lights() -> Array:
	var out: Array = []
	var pt := tile_of(g.player)
	for key in blocks.keys():
		if blocks[key].get("o", "") == "torch":
			var ps: PackedStringArray = str(key).split(",")
			var tt := Vector2i(int(ps[0]), int(ps[1]))
			if absi(tt.x - pt.x) < 30 and absi(tt.y - pt.y) < 20 and out.size() < 10:
				out.append([ORIGIN + Vector2(tt.x * T + 8, tt.y * T - 4), 80.0, 1.0, Color(1.0, 0.7, 0.35)])
	for f in _fires_near(g.player, 1):
		if bool(fires.get(f["key"], {}).get("lit", false)):
			out.append([f["p"] + Vector2(0, -8), 110.0, 1.2, Color(1.0, 0.7, 0.35)])
	if _night_amt() > 0.05:
		var n := 0
		for ob in _objs_near(g.player, 1):
			if n >= 8:
				break
			if ob["k"] == "gmush" or ob["k"] == "glowcap":
				if (ob["p"] as Vector2).distance_to(g.player) < 260.0:
					out.append([ob["p"] + Vector2(0, -20 if ob["k"] == "gmush" else -4), 70.0 if ob["k"] == "gmush" else 34.0, 0.9,
						Color(0.4, 0.95, 1.0) if int(ob["v"]) % 2 == 0 else Color(1.0, 0.5, 0.95)])
					n += 1
	return out


# ---------------------------------------------------------------- Zeichnen

func _gt(n: String) -> Texture2D:
	if not _gtex.has(n):
		_gtex[n] = load("res://assets/dungeon/ground_%s.png" % n)
	return _gtex[n]


## Boden wird in Stücken (Chunks) einmal gezeichnet und zwischengespeichert (ground_cache.gd) -> flüssiges Laufen
var cv: CanvasItem
var ground_ver := 0


func draw_chunk_over(c: CanvasItem, gx0: int, gy0: int, gx1: int, gy1: int) -> void:
	# Schneewehen: weiche, runde hellere und dunklere Flecken über den Kachelgrenzen
	for ty in range(gy0, gy1 + 1):
		for tx in range(gx0, gx1 + 1):
			if kind_at(tx, ty) != SN:
				continue
			var w := n_warp.get_noise_2d(tx * 3.0, ty * 3.0)
			var cc := ORIGIN + Vector2(tx * T + 8, ty * T + 8)
			if w > 0.15:
				var a2 := 0.13 * minf(1.0, (w - 0.15) * 3.0)
				c.draw_circle(cc, 12.0, Color(1, 1, 1, a2))
				c.draw_circle(cc, 7.0, Color(1, 1, 1, a2))
			elif w < -0.25:
				c.draw_circle(cc, 12.0, Color(0.55, 0.65, 0.85, 0.07))
	g.draw_ground_macro_on(c, Rect2(ORIGIN + Vector2(gx0 * T, gy0 * T), Vector2((gx1 - gx0 + 1) * T, (gy1 - gy0 + 1) * T)))


func draw_ground_chunk(c: CanvasItem, gx0: int, gy0: int, gx1: int, gy1: int) -> void:
	cv = c
	var sn: int = g.season
	var gm: Color = g.GRASS_MODS[sn]
	for ty in range(gy0, gy1 + 1):
		for tx in range(gx0, gx1 + 1):
			var k := kind_at(tx, ty)
			var pos := ORIGIN + Vector2(tx * T, ty * T)
			var h := _h(tx, ty, 7)
			if k == WA:
				continue   # Wasser zeichnet water_fx dahinter
			match k:
				SA:
					cv.draw_texture_rect_region(_gt("shore"), Rect2(pos, Vector2(T, T)), Rect2(float(posmod(tx, 6)) * 16.0, float(posmod(ty, 6)) * 16.0, 16, 16),
							Color(1, 1, 1) if sn != 3 else Color(0.95, 0.97, 1.03))
				ST:
					cv.draw_texture_rect_region(_gt("graveyard"), Rect2(pos, Vector2(T, T)), Rect2(float(posmod(tx, 6)) * 16.0, float(posmod(ty, 6)) * 16.0, 16, 16),
							Color(1.15, 1.1, 1.0))
				SN:
					_draw_snow_tile(pos, tx, ty, h)
				IC:
					_draw_ice_tile(pos, tx, ty, h)
				AU:
					var gca: Vector2i = g.GRASS_PLAIN[h % 4]
					cv.draw_texture_rect_region(g.TEX_TILESET, Rect2(pos, Vector2(T, T)), Rect2(gca.x, gca.y, 16, 16), Color(0.98, 0.74, 0.42))
					for li in 2 + h % 3:
						var lh := _h(tx * 3 + li, ty, 31)
						var lc: Color = [Color(0.92, 0.45, 0.15), Color(0.8, 0.25, 0.12), Color(0.95, 0.7, 0.2), Color(0.62, 0.32, 0.12)][lh % 4]
						cv.draw_rect(Rect2(pos + Vector2(1 + lh % 13, 1 + (lh >> 5) % 13), Vector2(2 + (lh >> 9) % 2, 1 + (lh >> 11) % 2)), lc)
				MU:
					var gcm: Vector2i = g.GRASS_PLAIN[h % 4]
					cv.draw_texture_rect_region(g.TEX_TILESET, Rect2(pos, Vector2(T, T)), Rect2(gcm.x, gcm.y, 16, 16), Color(0.6, 0.5, 0.72))
					if h % 4 == 0:
						var night_a := 0.6
						cv.draw_rect(Rect2(pos + Vector2(2 + h % 11, 3 + (h >> 4) % 10), Vector2(1, 1)), Color(0.5, 1.0, 0.95, night_a))
						cv.draw_rect(Rect2(pos + Vector2(9 - h % 5, 9 + (h >> 6) % 5), Vector2(1, 1)), Color(1.0, 0.6, 1.0, night_a))
				_:
					var gc: Vector2i = g.GRASS_PLAIN[h % 4] if h % 10 < 7 else g.GRASS_DECO[h % 4]
					var mod := gm
					if k == FO:
						mod = gm * Color(0.78, 0.86, 0.74)
					elif k == SW:
						mod = gm * Color(0.7, 0.8, 0.65)
					elif k == ME:
						mod = gm * Color(1.06, 1.04, 0.9)
					cv.draw_texture_rect_region(g.TEX_TILESET, Rect2(pos, Vector2(T, T)), Rect2(gc.x, gc.y, 16, 16), mod)
					if k == ME and sn != 3 and h % 3 == 0:
						var fc: Color = [Color(1, 0.85, 0.3), Color(1, 0.5, 0.6), Color(0.75, 0.6, 1.0), Color(1, 1, 1)][h % 4]
						cv.draw_rect(Rect2(pos + Vector2(2 + h % 11, 3 + (h >> 4) % 10), Vector2(2, 2)), fc)
					if k == SW and h % 5 == 0:
						cv.draw_set_transform(pos + Vector2(8, 9), 0.0, Vector2(1.0, 0.45))
						cv.draw_circle(Vector2.ZERO, 5.0, Color(0.25, 0.4, 0.45, 0.65))
						cv.draw_set_transform(Vector2.ZERO)
			if k != SN and k != WA:
				if kind_at(tx, ty - 1) == SN:
					cv.draw_rect(Rect2(pos.x, pos.y, T, 3), Color(0.93, 0.95, 1.0, 0.8))
					cv.draw_rect(Rect2(pos.x + (h % 5) * 2, pos.y + 3, 5, 1), Color(0.93, 0.95, 1.0, 0.6))
				if kind_at(tx - 1, ty) == SN:
					cv.draw_rect(Rect2(pos.x, pos.y, 2, T), Color(0.93, 0.95, 1.0, 0.7))
				if kind_at(tx + 1, ty) == SN:
					cv.draw_rect(Rect2(pos.x + T - 2, pos.y, 2, T), Color(0.93, 0.95, 1.0, 0.7))
				if kind_at(tx, ty + 1) == SN:
					cv.draw_rect(Rect2(pos.x, pos.y + T - 2, T, 2), Color(0.93, 0.95, 1.0, 0.7))
			# Ufer: nasser Rand neben Wasser
			if kind_at(tx, ty - 1) == WA:
				cv.draw_rect(Rect2(pos.x, pos.y, T, 2), Color(0.9, 0.97, 1.0, 0.6))
			if kind_at(tx, ty + 1) == WA:
				cv.draw_rect(Rect2(pos.x, pos.y + T - 2, T, 2), Color(0.2, 0.3, 0.2, 0.35))
	# Böden aus dem Baumodus
	for ty in range(gy0, gy1 + 1):
		for tx in range(gx0, gx1 + 1):
			var bk: Dictionary = blocks.get("%d,%d" % [tx, ty], {})
			if bk.has("f"):
				_draw_floor(str(bk["f"]), ORIGIN + Vector2(tx * T, ty * T), tx, ty)
	cv = g


func draw(view: Rect2) -> void:
	# Weg vom Tor nach unten
	for k in 8:
		var pp := ORIGIN + Vector2(SPAWN.x * T, (SPAWN.y + k - 1) * T)
		g.draw_rect(Rect2(pp + Vector2(2, 0), Vector2(12, T)), Color(0.7, 0.52, 0.34, 0.75 - k * 0.08))


func collect(view: Rect2, ents: Array) -> void:
	var grown := view.grow(70.0)
	var t0 := tile_of(view.position)
	var t1 := tile_of(view.end)
	for cy in range(floori(float(t0.y - 4) / CS), floori(float(t1.y + 4) / CS) + 1):
		for cx in range(floori(float(t0.x - 4) / CS), floori(float(t1.x + 4) / CS) + 1):
			var c := _chunk(Vector2i(cx, cy))
			for ob in c["objs"]:
				if ob["k"] == "":
					continue
				var p: Vector2 = ob["p"]
				if grown.has_point(p):
					ents.append([p.y, 90, ob])
	for f in _fires_near(g.player, 1):
		var fp: Vector2 = f["p"]
		if grown.has_point(fp):
			ents.append([fp.y, 91, f])
	for poi in _pois_near(g.player):
		if grown.has_point(poi["p"]):
			ents.append([(poi["p"] as Vector2).y - 2.0, 93, poi])
	for m in mobs:
		if grown.has_point(m["p"]):
			ents.append([(m["p"] as Vector2).y, 94, m])
	for rl in rmobs.values():
		for rm in rl:
			if grown.has_point(rm["p"]):
				ents.append([(rm["p"] as Vector2).y, 94, rm])
	if grown.has_point(gate_pos()):
		ents.append([gate_pos().y, 92, {}])
	var bt0 := tile_of(grown.position)
	var bt1 := tile_of(grown.end)
	for key in blocks.keys():
		var bk: Dictionary = blocks[key]
		if not bk.has("o"):
			continue
		var parts2: PackedStringArray = str(key).split(",")
		var tx := int(parts2[0])
		var ty := int(parts2[1])
		if tx < bt0.x or tx > bt1.x or ty < bt0.y or ty > bt1.y:
			continue
		ents.append([ORIGIN.y + ty * T + T - 1.0, 95, [tx, ty, str(bk["o"]) + ("_c" if bool(bk.get("c", false)) else "")]])


func draw_ent(kind: int, d) -> void:
	if kind == 90:
		var ob: Dictionary = d
		var k: String = ob["k"]
		if k == "chest":
			_draw_chest(ob["p"])
		elif k == "ore":
			_draw_ore(ob["p"], int(ob["v"]))
		elif k in ["icec", "snowman", "laub", "kuerbis", "gmush", "glowcap"]:
			_draw_bio_obj(ob)
		elif ob.has("bio"):
			# Gebiets-Jahreszeit: im Schneefeld immer Winter, im Herbstwald immer Herbst
			var sv: int = g.season
			g.season = int(ob["bio"])
			g._draw_decor(ob)
			g.season = sv
		else:
			g._draw_decor(ob)
	elif kind == 91:
		_draw_fire(d)
	elif kind == 92:
		_draw_gate()
	elif kind == 93:
		_draw_poi(d)
	elif kind == 94:
		_draw_mob(d)
	elif kind == 95:
		_draw_block(str(d[2]), int(d[0]), int(d[1]))


func _draw_chest(p: Vector2) -> void:
	g.draw_set_transform(p, 0.0, Vector2(1.0, 0.4))
	g.draw_circle(Vector2.ZERO, 8.0, Color(0, 0, 0, 0.3))
	g.draw_set_transform(Vector2.ZERO)
	var r := Rect2(p.x - 8, p.y - 12, 16, 12)
	g.draw_rect(r.grow(1.0), Color(0.2, 0.12, 0.08))
	g.draw_rect(r, Color(0.62, 0.38, 0.18))
	g.draw_rect(Rect2(r.position, Vector2(16, 4)), Color(0.75, 0.48, 0.24))
	g.draw_rect(Rect2(r.position.x, r.position.y + 4, 16, 1), Color(0.3, 0.18, 0.1))
	g.draw_rect(Rect2(p.x - 1.5, p.y - 9, 3, 4), Color(1.0, 0.82, 0.3))
	var s := 0.5 + 0.5 * sin(g.anim_t * 4.0 + p.x)
	g.draw_rect(Rect2(p.x + 4, p.y - 16 - s * 3.0, 1, 3), Color(1, 1, 0.85, 0.8))


func _draw_ore(p: Vector2, v: int) -> void:
	g.draw_set_transform(p, 0.0, Vector2(1.0, 0.4))
	g.draw_circle(Vector2.ZERO, 9.0, Color(0, 0, 0, 0.3))
	g.draw_set_transform(Vector2.ZERO)
	# Polygone lokal zeichnen (große Weltkoordinaten machen die Dreieckszerlegung ungenau)
	g.draw_set_transform(p.round())
	g.draw_colored_polygon(PackedVector2Array([Vector2(-9, 0), Vector2(-7, -9), Vector2(-1, -13), Vector2(7, -10), Vector2(9, 0)]), Color(0.42, 0.42, 0.48))
	g.draw_colored_polygon(PackedVector2Array([Vector2(-7, -9), Vector2(-1, -13), Vector2(3, -8), Vector2(-4, -6)]), Color(0.58, 0.58, 0.64))
	g.draw_set_transform(Vector2.ZERO)
	var oc: Color = [Color(1.0, 0.6, 0.3), Color(0.8, 0.85, 1.0), Color(1.0, 0.85, 0.3), Color(0.5, 1.0, 0.8)][v % 4]
	for q in 4:
		var op := p + Vector2(-5 + q * 3, -4 - (q * 5) % 7)
		g.draw_rect(Rect2(op, Vector2(2, 2)), oc)
		if int(g.anim_t * 2.0 + q) % 5 == 0:
			g.draw_rect(Rect2(op - Vector2(1, 1), Vector2(4, 4)), Color(oc.r, oc.g, oc.b, 0.35))


func _draw_fire(f: Dictionary) -> void:
	var p: Vector2 = f["p"]
	var st: Dictionary = fires.get(f["key"], {})
	var lit := bool(st.get("lit", false))
	# Steinkreis
	for q in 8:
		var a := float(q) / 8.0 * TAU
		var sp := p + Vector2(cos(a) * 9.0, sin(a) * 4.0)
		g.draw_circle(sp, 2.5, Color(0.35, 0.33, 0.36))
		g.draw_circle(sp + Vector2(-0.5, -0.8), 1.5, Color(0.6, 0.58, 0.62))
	if lit:
		var ff := int(g.anim_t * 7.0) % 3
		g.draw_texture_rect_region(g.TEX_CAMPFIRE, Rect2(p.x - 8, p.y - 26, 16, 32), Rect2(ff * 16, 0, 16, 32))
		g.draw_circle(p + Vector2(0, -8), 16.0 + sin(g.anim_t * 9.0), Color(1.0, 0.6, 0.25, 0.1))
		if randf() < 0.12:
			g._puff(p + Vector2(randf_range(-3, 3), -18), Color(1.0, 0.65, 0.25), Vector2(randf_range(-5, 5), -24), 0.8, 1.0, -0.8)
	else:
		for q in 3:
			g.draw_line(p + Vector2(-6 + q * 4, -1), p + Vector2(-2 + q * 2, -6), Color(0.45, 0.3, 0.18), 2.0)
	# Truhe daneben (verbunden mit der Haustruhe)
	_draw_chest(p + Vector2(22, -2))
	if lit:
		g.draw_circle(p + Vector2(22, -10), 3.0 + sin(g.anim_t * 3.0), Color(0.6, 0.9, 1.0, 0.25))
	# Portal-Bogen, wenn verbunden
	if bool(st.get("portal", false)):
		var pp := p + Vector2(-26, 0)
		var pul := 0.6 + 0.4 * sin(g.anim_t * 2.5)
		for sx in [-9.0, 7.0]:
			g.draw_rect(Rect2(pp.x + sx, pp.y - 24, 3, 24), Color(0.5, 0.48, 0.56))
		g.draw_rect(Rect2(pp.x - 10, pp.y - 27, 21, 4), Color(0.5, 0.48, 0.56))
		for q in 5:
			g.draw_rect(Rect2(pp.x - 6 + q, pp.y - 23 + q, 13 - q * 2, 23 - q), Color(0.55, 0.75, 1.0, (0.08 + q * 0.05) * pul))
	# Schild mit Namen
	if lit and g.player.distance_to(p) < 80.0:
		var nm: String = str(st.get("name", ""))
		var f2: Font = g.hud.world_font()
		var w := f2.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1.0, 7).x + 8.0
		var r := Rect2(p.x - w * 0.5, p.y - 42, w, 10)
		g.draw_rect(r, Color(0.06, 0.06, 0.09, 0.75))
		g.draw_rect(Rect2(r.position.x, r.end.y - 1, r.size.x, 1), Color(1.0, 0.75, 0.35, 0.8))
		g.draw_string(f2, Vector2(r.position.x, r.position.y + 7.5), nm, HORIZONTAL_ALIGNMENT_CENTER, w, 7, Color(1.0, 0.93, 0.8))


func _draw_gate() -> void:
	var p := gate_pos()
	for sx in [-24.0, 20.0]:
		g.draw_rect(Rect2(p.x + sx, p.y - 30, 5, 32), Color(0.36, 0.22, 0.13))
		g.draw_rect(Rect2(p.x + sx + 1, p.y - 30, 2, 32), Color(0.55, 0.36, 0.2))
	g.draw_rect(Rect2(p.x - 27, p.y - 34, 55, 6), Color(0.36, 0.22, 0.13))
	g.draw_rect(Rect2(p.x - 26, p.y - 33, 53, 2), Color(0.62, 0.42, 0.24))
	var f2: Font = g.hud.world_font()
	g.draw_rect(Rect2(p.x - 18, p.y - 46, 37, 11), Color(0.62, 0.42, 0.24))
	g.draw_string(f2, Vector2(p.x - 18, p.y - 37.5), "Zum Hof", HORIZONTAL_ALIGNMENT_CENTER, 37, 7, Color(0.25, 0.14, 0.08))


# ---------------------------------------------------------------- Wasser für water_fx

func water_tiles(view: Rect2) -> Array:
	var out: Array = []
	var gx0 := floori((view.position.x - ORIGIN.x) / T) - 1
	var gy0 := floori((view.position.y - ORIGIN.y) / T) - 1
	var gx1 := floori((view.end.x - ORIGIN.x) / T) + 1
	var gy1 := floori((view.end.y - ORIGIN.y) / T) + 1
	for ty in range(gy0, gy1 + 1):
		for tx in range(gx0, gx1 + 1):
			if kind_at(tx, ty) == WA:
				out.append(Vector2i(tx, ty))
	return out


var _depth := {}
func water_depth(tx: int, ty: int) -> float:
	var key := Vector2i(tx, ty)
	if _depth.has(key):
		return _depth[key]
	if _depth.size() > 6000:
		_depth.clear()
	var best := 4.0
	for dy in range(-3, 4):
		for dx in range(-3, 4):
			if kind_at(tx + dx, ty + dy) != WA:
				best = minf(best, sqrt(float(dx * dx + dy * dy)))
	var dv := clampf((best - 0.7) / 3.0, 0.0, 1.0)
	_depth[key] = dv
	return dv


# ---------------------------------------------------------------- Speichern

func save() -> Dictionary:
	return {"seed": seed_v, "removed": removed, "fires": fires, "explored": explored.size(), "far": far_tiles, "nests": nests_done.keys(), "blocks": blocks, "bio": found_bio.keys()}


func load_from(d: Dictionary) -> void:
	seed_v = int(d.get("seed", seed_v))
	_init_noise()
	removed = {}
	var rm: Dictionary = d.get("removed", {})
	for key in rm.keys():
		var inner := {}
		for ik in (rm[key] as Dictionary).keys():
			inner[int(ik)] = int(rm[key][ik])
		removed[key] = inner
	fires = d.get("fires", {})
	far_tiles = int(d.get("far", 0))
	blocks = {}
	var bl: Dictionary = d.get("blocks", {})
	for bk in bl.keys():
		blocks[str(bk)] = bl[bk]
	ground_ver += 1
	found_bio = {}
	for bk2 in d.get("bio", []):
		found_bio[str(bk2)] = true
	nests_done = {}
	for nk in d.get("nests", []):
		nests_done[str(nk)] = true
	mobs.clear()
	chunks.clear()
	explored.clear()
	_depth.clear()


# ---------------------------------------------------------------- Orte: Boss-Nester und Höhlen

var _poi_cache := {}


func _pois_near(p: Vector2) -> Array:
	var t := tile_of(p)
	var rx := floori(float(t.x) / RS)
	var ry := floori(float(t.y) / RS)
	var pk := Vector2i(rx, ry)
	if _poi_cache.has(pk):
		return _poi_cache[pk]
	if _poi_cache.size() > 64:
		_poi_cache.clear()
	var out: Array = []
	_poi_cache[pk] = out
	for dy in range(-1, 2):
		for dx in range(-1, 2):
			var key := "%d,%d" % [rx + dx, ry + dy]
			var n := nest_tile(rx + dx, ry + dy)
			if n.x > -9000:
				var bi := _h(rx + dx, ry + dy, 77) % NEST_BOSSES.size()
				out.append({"t": "nest", "key": key, "p": ORIGIN + Vector2(n.x * T + 8, n.y * T + 8), "boss": NEST_BOSSES[bi], "rx": rx + dx, "ry": ry + dy})
			var c := cave_at(rx + dx, ry + dy)
			if not c.is_empty():
				var ct: Vector2i = c[0]
				out.append({"t": "cave", "key": key, "kind": c[1], "p": ORIGIN + Vector2(ct.x * T + 8, ct.y * T + 12), "tile": ct})
			out.append_array(camps_in(rx + dx, ry + dy))
	return out


func _poi_target() -> Dictionary:
	for poi in _pois_near(g.player):
		if poi["t"] == "cave" and (poi["p"] as Vector2).distance_to(g.player) < 26.0:
			return poi
		if poi["t"] == "nest" and (poi["p"] as Vector2).distance_to(g.player) < 30.0:
			return poi
	return {}


func _poi_use(poi: Dictionary) -> void:
	if poi["t"] == "cave":
		var ct: Vector2i = poi["tile"]
		var dist := Vector2(ct).length()
		g.enter_wild_cave(str(poi["kind"]), _h(ct.x, ct.y, seed_v), int(dist), poi["p"] + Vector2(0, 18))


func _draw_camp(poi: Dictionary) -> void:
	return   # kein Pfahl, keine Fahne: das Rudel selbst zeigt den Farm-Platz
	var p: Vector2 = poi["p"]
	var h := _h(int(p.x), int(p.y), 3)
	# zertrampelter Boden, Knochen, Pfahl mit Schädel und rotem Wimpel
	g.draw_set_transform(p + Vector2(0, 2), 0.0, Vector2(1.0, 0.5))
	g.draw_circle(Vector2.ZERO, 15.0, Color(0.3, 0.22, 0.14, 0.35))
	g.draw_circle(Vector2.ZERO, 9.0, Color(0.25, 0.18, 0.11, 0.3))
	g.draw_set_transform(Vector2.ZERO)
	for q in 4:
		var bp := p + Vector2(float((h >> q) % 22) - 11.0, float((h >> (q + 3)) % 8) - 2.0)
		g.draw_line(bp - Vector2(2.5, 0.5), bp + Vector2(2.5, -0.5), Color(0.9, 0.87, 0.78), 1.5)
	g.draw_rect(Rect2(p.x - 1.5, p.y - 22, 3, 23), Color(0.42, 0.28, 0.16))
	g.draw_rect(Rect2(p.x - 1.5, p.y - 22, 1, 23), Color(0.55, 0.38, 0.22))
	var wv := sin(g.anim_t * 3.0 + float(h % 10)) * 1.5
	g.draw_colored_polygon(PackedVector2Array([Vector2(p.x + 1.5, p.y - 21), Vector2(p.x + 11 + wv, p.y - 18), Vector2(p.x + 1.5, p.y - 14)]), Color(0.72, 0.16, 0.14))
	g.draw_circle(Vector2(p.x, p.y - 24), 3.5, Color(0.93, 0.9, 0.82))
	g.draw_rect(Rect2(p.x - 2, p.y - 25, 1.5, 1.5), Color(0.15, 0.1, 0.1))
	g.draw_rect(Rect2(p.x + 0.5, p.y - 25, 1.5, 1.5), Color(0.15, 0.1, 0.1))
	if p.distance_to(g.player) < 120.0:
		var f2: Font = g.hud._ui_font(7)
		var nm := str(poi["name"])
		var w := f2.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 7).x + 8.0
		var r := Rect2(p.x - w * 0.5, p.y - 40, w, 10)
		g.draw_rect(r, Color(0.1, 0.05, 0.08, 0.7))
		g.draw_rect(Rect2(r.position.x, r.end.y - 1, r.size.x, 1), Color(0.85, 0.3, 0.25, 0.9))
		g.draw_string(f2, Vector2(r.position.x, r.position.y + 7.5), nm, HORIZONTAL_ALIGNMENT_CENTER, w, 7, Color(1.0, 0.85, 0.78))


func _draw_poi(poi: Dictionary) -> void:
	var p: Vector2 = poi["p"]
	if poi["t"] == "camp":
		_draw_camp(poi)
		return
	if poi["t"] == "nest":
		var done := nests_done.has(poi["key"])
		# Knochen und Zweige im Kreis, in der Mitte Eier
		for q in 10:
			var a := float(q) / 10.0 * TAU
			var bp := p + Vector2(cos(a) * 18.0, sin(a) * 8.0)
			g.draw_line(bp - Vector2(3, 1), bp + Vector2(3, -1), Color(0.45, 0.32, 0.2), 2.0)
			if q % 3 == 0:
				g.draw_rect(Rect2(bp + Vector2(-2, -2), Vector2(4, 2)), Color(0.9, 0.88, 0.8))
		g.draw_set_transform(p, 0.0, Vector2(1.0, 0.45))
		g.draw_circle(Vector2.ZERO, 15.0, Color(0.3, 0.22, 0.14, 0.75))
		g.draw_set_transform(Vector2.ZERO)
		if not done:
			for q in 3:
				var ep := p + Vector2(-5 + q * 5, -2 - (q % 2) * 2)
				g.draw_circle(ep, 2.6, Color(0.92, 0.9, 0.78))
				g.draw_circle(ep + Vector2(-0.8, -0.8), 1.0, Color(1, 1, 1, 0.7))
			var pul := 0.5 + 0.5 * sin(g.anim_t * 3.0)
			g.draw_arc(p + Vector2(0, -1), 22.0, 0.0, TAU, 32, Color(0.9, 0.2, 0.2, 0.25 + 0.2 * pul), 1.0)
		return
	var kind: String = poi["kind"]
	if kind == "legend":
		# goldener, leuchtender Portalbogen
		var pul2 := 0.6 + 0.4 * sin(g.anim_t * 2.2)
		g.draw_set_transform(p.round())
		g.draw_circle(Vector2(0, -16), 22.0 + pul2 * 3.0, Color(1.0, 0.8, 0.3, 0.08))
		for sx in [-14.0, 10.0]:
			g.draw_rect(Rect2(sx, -32, 5, 33), Color(0.6, 0.52, 0.36))
			g.draw_rect(Rect2(sx + 1, -32, 2, 33), Color(0.85, 0.75, 0.5))
		g.draw_rect(Rect2(-17, -37, 35, 6), Color(0.6, 0.52, 0.36))
		g.draw_rect(Rect2(-16, -36, 33, 2), Color(1.0, 0.85, 0.45))
		for q in 6:
			g.draw_rect(Rect2(-9 + q, -30 + q, 19 - q * 2, 30 - q), Color(1.0, 0.75, 0.25, (0.08 + q * 0.06) * pul2))
		g.draw_colored_polygon(PackedVector2Array([Vector2(0, -42), Vector2(4, -38), Vector2(0, -34), Vector2(-4, -38)]), Color(1.0, 0.9, 0.5))
		g.draw_set_transform(Vector2.ZERO)
		if randf() < 0.1:
			g._puff(p + Vector2(randf_range(-8, 8), -randf_range(4, 26)), Color(1.0, 0.85, 0.4), Vector2(0, -16), 0.9, 1.0, 0.0)
		_poi_label(p + Vector2(0, -50), "Legendäre Höhle", Color(1.0, 0.85, 0.4))
		return
	# Felshügel mit dunklem Eingang
	var rc := Color(0.45, 0.43, 0.48)
	if kind == "goblin":
		rc = Color(0.42, 0.48, 0.36)
	elif kind == "spider":
		rc = Color(0.38, 0.36, 0.42)
	g.draw_set_transform(p.round())
	g.draw_set_transform(p.round(), 0.0, Vector2(1.0, 0.5))
	g.draw_circle(Vector2(0, 4), 26.0, Color(0, 0, 0, 0.22))
	g.draw_set_transform(p.round())
	g.draw_colored_polygon(PackedVector2Array([Vector2(-26, 2), Vector2(-22, -14), Vector2(-10, -26), Vector2(6, -28), Vector2(20, -18), Vector2(26, 2)]), rc)
	g.draw_colored_polygon(PackedVector2Array([Vector2(-22, -14), Vector2(-10, -26), Vector2(6, -28), Vector2(2, -18), Vector2(-14, -10)]), rc.lightened(0.18))
	g.draw_colored_polygon(PackedVector2Array([Vector2(-10, 2), Vector2(-9, -10), Vector2(-4, -15), Vector2(4, -15), Vector2(9, -10), Vector2(10, 2)]), Color(0.05, 0.04, 0.06))
	if kind == "spider":
		for q in 4:
			g.draw_line(Vector2(-10, -12 + q * 3), Vector2(10, -10 + q * 2), Color(0.9, 0.9, 0.95, 0.35), 1.0)
		g.draw_line(Vector2(0, -15), Vector2(0, 0), Color(0.9, 0.9, 0.95, 0.3), 1.0)
	elif kind == "goblin":
		g.draw_line(Vector2(-14, 2), Vector2(-14, -16), Color(0.4, 0.28, 0.16), 2.0)
		g.draw_circle(Vector2(-14, -18), 3.0, Color(0.9, 0.88, 0.8))
		g.draw_rect(Rect2(-15.5, -19, 1, 1), Color(0, 0, 0))
		g.draw_rect(Rect2(-13.5, -19, 1, 1), Color(0, 0, 0))
	g.draw_set_transform(Vector2.ZERO)
	_poi_label(p + Vector2(0, -36), CAVES[kind][0], Color(1, 1, 1))


func _poi_label(p: Vector2, txt: String, col: Color) -> void:
	if g.player.distance_to(p) > 110.0:
		return
	var f2: Font = g.hud.world_font()
	var w := f2.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1.0, 7).x + 8.0
	var r := Rect2(p.x - w * 0.5, p.y, w, 10)
	g.draw_rect(r, Color(0.06, 0.06, 0.09, 0.75))
	g.draw_string(f2, Vector2(r.position.x, r.position.y + 7.5), txt, HORIZONTAL_ALIGNMENT_CENTER, w, 7, col)


# ---------------------------------------------------------------- Tiere und Monster

func is_night() -> bool:
	var dk: float = g.day_time / g.DAY_LENGTH
	return dk > 0.7


## Level-Gebiete wie in Online-Rollenspielen: je weiter vom Waldtor, desto stärker die Monster (Stufe 1-200)
const ZONES := ["Grüne Lichtung", "Wolfsforst", "Nebelhain", "Dornenwildnis", "Schattental", "Aschefeld", "Frostgrat", "Sumpf der Stille",
	"Knochenheide", "Kristallschlucht", "Drachenmark", "Sturmzinnen", "Glutkessel", "Mondödnis", "Seelenwald", "Abgrundpfad",
	"Titanenrücken", "Sternenbruch", "Leere Lande", "Thron der Urzeit"]


func zone_level(t: Vector2i) -> int:
	var d := Vector2(t).length()
	var n := int(_h(t.x / RS, t.y / RS, seed_v + 71) % 3) - 1
	return clampi(1 + int(d / 6.0) + (n if d > 30.0 else 0), 1, 200)


func zone_name(lvl: int) -> String:
	return str(ZONES[clampi((lvl - 1) / 10, 0, ZONES.size() - 1)])


func zone_band(lvl: int) -> String:
	var b := (clampi(lvl, 1, 200) - 1) / 10
	return "Stufe %d-%d" % [b * 10 + 1, b * 10 + 10]


## Erfahrung für ein Monster: höher als man selbst = mehr, viel niedriger = kaum noch
static func xp_for(mlvl: int, plvl: int, elite: bool, boss: bool) -> int:
	var x := (8.0 + float(mlvl) * 4.0) * (2.5 if elite else 1.0) * (8.0 if boss else 1.0)
	var diff := mlvl - plvl
	if diff < -8:
		x *= maxf(0.1, 1.0 + float(diff + 8) * 0.1)
	elif diff > 0:
		x *= 1.0 + minf(0.5, float(diff) * 0.05)
	return maxi(1, int(x))


func _danger() -> float:
	return 1.0 + Vector2(tile_of(g.player)).length() / 80.0


func _update_mobs(delta: float) -> void:
	calm_t += delta
	if calm_t > 8.0 and g.hp < g.hp_max:
		regen_t += delta
		if regen_t > 6.0:
			regen_t = 0.0
			g.hp = mini(g.hp_max, g.hp + 1)
	g.inv_t = maxf(0.0, g.inv_t - delta)
	for pp in pops:
		pp["t"] = float(pp["t"]) + delta
	pops = pops.filter(func(x): return float(x["t"]) < 0.9)
	# Boss-Nester wecken
	for poi in _pois_near(g.player):
		if poi["t"] == "nest" and not nests_done.has(poi["key"]) and (poi["p"] as Vector2).distance_to(g.player) < 150.0:
			var has := false
			for m in mobs:
				if str(m.get("nest", "")) == poi["key"]:
					has = true
			for rl in rmobs.values():
				for rm in rl:
					if bool(rm["boss"]) and (rm["p"] as Vector2).distance_to(poi["p"]) < 220.0:
						has = true
			if not has:
				_spawn_boss(poi)
	_update_camps(delta)
	# Nachschub
	spawn_t -= delta
	if spawn_t <= 0.0:
		spawn_t = 1.2
		var cap := 9 if is_night() else 7
		var near := 0
		for m in mobs:
			if (m["p"] as Vector2).distance_to(g.player) < 420.0 and not m.has("camp"):
				near += 1
		for rl in rmobs.values():
			for rm in rl:
				if (rm["p"] as Vector2).distance_to(g.player) < 420.0:
					near += 1
		if near < cap:
			_spawn_one()
	var keep: Array = []
	for m in mobs:
		if m["st"] == "dead":
			m["dt"] = float(m["dt"]) + delta
			if float(m["dt"]) < 0.6:
				keep.append(m)
			continue
		if (m["p"] as Vector2).distance_to(g.player) > 700.0 and not m.has("nest") and not Coop.wild_player_near(m["p"], 500.0):
			continue
		_mob_ai(m, delta)
		keep.append(m)
	mobs = keep


## Lager in der Nähe füllen: tote Rudelmitglieder wachsen nach wenigen Sekunden nach
func _update_camps(delta: float) -> void:
	chain_t -= delta
	if chain_t <= 0.0:
		chain_n = 0
	for poi in _pois_near(g.player):
		if poi["t"] != "camp":
			continue
		var cp: Vector2 = poi["p"]
		if cp.distance_to(g.player) > 460.0:
			continue
		# Im Koop füllt nur der Spieler mit der kleinsten Nummer in der Nähe das Lager (sonst gäbe es es doppelt)
		var mine := true
		for rp in Coop.wild_players():
			if (rp[1] as Vector2).distance_to(cp) < 460.0 and int(rp[0]) < Coop.my_id():
				mine = false
		if not mine:
			continue
		var key: String = poi["key"]
		if not camp_rt.has(key):
			camp_rt[key] = {}
		var rt: Dictionary = camp_rt[key]
		var alive := {}
		for m in mobs:
			if str(m.get("camp", "")) == key and m["st"] != "dead":
				alive[int(m["slot"])] = true
		for i in int(poi["n"]):
			if alive.has(i):
				continue
			var left := float(rt.get(i, 0.0)) - delta
			rt[i] = left
			if left > 0.0:
				continue
			var sp := camp_slot(poi, i)
			var m := _add_mob(str(poi["kind"]), sp, false)
			m["camp"] = key
			m["slot"] = i
			m["home"] = sp
			# Rudelführer: in fernen Lagern ist einer stärker
			if i == 0 and Vector2(poi["tile"]).length() > 50.0 and not bool(m["elite"]):
				m["elite"] = true
				m["hp"] = float(m["hp"]) * 2.0
				m["maxhp"] = float(m["hp"])
				m["dmg"] = int(m["dmg"]) + 1
			rt[i] = CAMP_RESPAWN + randf() * 4.0
			if sp.distance_to(g.player) < 260.0:
				g.vfx.add("puff", sp + Vector2(0, -6), Color(0.8, 0.7, 1.0, 0.8), 0.45)


func _spawn_one() -> void:
	for tries in 6:
		var a := randf() * TAU
		var p: Vector2 = g.player + Vector2(cos(a), sin(a)) * randf_range(240.0, 330.0)
		var t := tile_of(p)
		var k := kind_at(t.x, t.y)
		if k == WA or blocked(p) or p.distance_to(gate_pos()) < 120.0 or blocks.has("%d,%d" % [t.x, t.y]):
			continue
		var night := is_night()
		var kind := ""
		if (not night and randf() < 0.45) or (night and randf() < 0.12):
			kind = ANIMALS[randi() % ANIMALS.size()]
		elif night:
			var pool: Array = NIGHT_FOES.duplicate()
			if Vector2(t).length() > 90.0:
				pool.append_array(NIGHT_FAR)
			kind = pool[randi() % pool.size()]
		else:
			var dp: Array = DAY_FOES.get(k, DAY_FOES[GR])
			kind = dp[randi() % dp.size()]
		_add_mob(kind, p, false)
		return


func _add_mob(kind: String, p: Vector2, boss: bool, nest_key: String = "", bname: String = "") -> Dictionary:
	var info: Dictionary = g.dungeon.KINDS[kind]
	var dz := _danger()
	var elite: bool = not boss and int(info["dmg"]) > 0 and randf() < 0.06
	var lvl: int = clampi(zone_level(tile_of(p)) + randi() % 3 - 1 + (3 if elite else 0) + (5 if boss else 0), 1, 205)
	var hp: float = float(info["hp"]) * (1.0 + float(lvl - 1) * 0.1) * (10.0 if boss else 1.0)
	if elite:
		hp *= 2.0
	var vi := 0
	if int(info["dmg"]) > 0 and not boss:
		vi = g.dungeon.variant_for(lvl, randi())
		hp *= float(g.dungeon.VARIANTS[vi][3])
	var m := {"kind": kind, "p": p, "hp": hp, "maxhp": hp, "st": "wander", "to": p, "wait": randf_range(0.5, 2.5), "flip": randf() < 0.5,
		"ph": randf() * 10.0, "atk": 0.0, "hurt": 0.0, "moving": false, "boss": boss, "elite": elite, "dt": 0.0,
		"dmg": maxi(int(info["dmg"]), 0) + (lvl / 9 if int(info["dmg"]) > 0 else 0) + (2 if boss else 0) + (1 if elite else 0), "lvl": lvl,
		"speed": float(info["speed"]) * (0.85 if boss else 1.0), "peace": int(info["dmg"]) == 0, "name": bname if bname != "" else g.dungeon.variant_name(str(info["name"]), vi), "var": vi}
	m["dmg"] = int(m["dmg"]) + int(g.dungeon.VARIANTS[vi][4])
	if nest_key != "":
		m["nest"] = nest_key
		m["home"] = p
	_mob_n += 1
	m["id"] = "%d:%d" % [Coop.my_id(), _mob_n]
	mobs.append(m)
	return m


func _spawn_boss(poi: Dictionary) -> void:
	var b: Array = poi["boss"]
	var m := _add_mob(str(b[0]), poi["p"] + Vector2(0, -2), true, str(poi["key"]), str(b[1]))
	g._say("Ein Boss bewacht dieses Nest: %s!" % str(b[1]))
	g._play("boom", -10.0, 0.7)


func _mob_ai(m: Dictionary, delta: float) -> void:
	m["ph"] = float(m["ph"]) + delta
	m["hurt"] = maxf(0.0, float(m["hurt"]) - delta)
	m["atk"] = maxf(0.0, float(m["atk"]) - delta)
	var p: Vector2 = m["p"]
	var victim := 0
	var vpos: Vector2 = g.player
	for rp in Coop.wild_players():
		if (rp[1] as Vector2).distance_to(p) < vpos.distance_to(p):
			vpos = rp[1]
			victim = int(rp[0])
	var to_pl: Vector2 = vpos - p
	var d := to_pl.length()
	var target: Vector2 = m["to"]
	var spd: float = m["speed"]
	if bool(m["peace"]):
		if float(m["hurt"]) > 0.0 or (d < 50.0 and str(m["st"]) == "flee"):
			m["st"] = "flee"
			target = p - to_pl.normalized() * 40.0
			spd *= 1.3
		elif str(m["st"]) == "flee" and d > 140.0:
			m["st"] = "wander"
	else:
		var aggro := (170.0 if is_night() else 120.0) * (1.6 if bool(m["boss"]) else 1.0)
		if m.has("camp"):
			aggro = 78.0 if is_night() else 62.0
		if m.has("home") and (m["home"] as Vector2).distance_to(vpos) > 260.0:
			aggro = 0.0
		# Rudel lässt sich nicht weit weglocken: zurück zum Lager und wieder heil
		if m.has("camp") and p.distance_to(m["home"]) > 230.0:
			m["hurt"] = 0.0
			m["hp"] = m["maxhp"]
			m["st"] = "wander"
			m["wait"] = 3.0
			m["to"] = m["home"]
			aggro = 0.0
		if d < aggro or float(m["hurt"]) > 0.0:
			m["st"] = "chase"
			target = vpos
			if d < (24.0 if bool(m["boss"]) else 16.0):
				target = p
				if float(m["atk"]) <= 0.0 and g.area == "wild":
					m["atk"] = 1.2 if not bool(m["boss"]) else 1.6
					if victim != 0:
						Coop.hurt_peer(victim, int(m["dmg"]), p)
					else:
						g.hurt_player(int(m["dmg"]), p)
						calm_t = 0.0
					if bool(m["boss"]):
						g._ring(p, Color(1.0, 0.4, 0.3), 0.5, 4.0, 40.0)
						g.shake_t = maxf(g.shake_t, 0.2)
		elif str(m["st"]) == "chase":
			m["st"] = "wander"
			m["wait"] = 1.0
	if str(m["st"]) == "wander":
		m["wait"] = float(m["wait"]) - delta
		if p.distance_to(target) < 2.0 or float(m["wait"]) <= 0.0:
			var c: Vector2 = m.get("home", p)
			target = c + Vector2(randf_range(-70, 70), randf_range(-50, 50))
			m["wait"] = randf_range(2.0, 5.0)
		spd *= 0.45
	m["to"] = target
	var step := (target - p)
	if step.length() > 1.0:
		var np := p + step.normalized() * minf(spd * delta, step.length())
		if not blocked(np) or blocked(p):
			m["p"] = np
			m["moving"] = true
		else:
			m["to"] = p + Vector2(randf_range(-40, 40), randf_range(-40, 40))
			m["moving"] = false
		if absf(step.x) > 0.5:
			m["flip"] = step.x < 0.0
	else:
		m["moving"] = false


func _mob_target() -> Dictionary:
	var ap := _aim_point()
	var best: Dictionary = {}
	var bd := 26.0
	var all: Array = mobs.duplicate()
	for rl in rmobs.values():
		all.append_array(rl)
	for m in all:
		if m["st"] == "dead":
			continue
		var dd: float = minf((m["p"] as Vector2).distance_to(ap), (m["p"] as Vector2).distance_to(g.player) + 4.0)
		if dd < bd:
			bd = dd
			best = m
	return best


func attack(m: Dictionary) -> void:
	if g.act_anim != "":
		return
	var p: Vector2 = m["p"]
	g.face = (p - g.player).normalized() if p.distance_to(g.player) > 1.0 else g.face
	g.face_left = p.x < g.player.x
	g.act_anim = "attack"
	g.act_t = 0.0
	g._play("chop", -4.0, 1.5)
	var dmg: float = g.weapon_dmg(g.weapon)
	# Krit (Waffe + Topas) und Lebensraub (Smaragd)
	if randf() < float(g.WEAPONS[g.weapon].get("crit", 0.0)) + g.gear.crit_bonus(g.weapon) + g.klassen.crit_bonus():
		dmg *= 2.0
		g._float_text("Kritisch!")
	if randf() < g.gear.leech_chance(g.weapon):
		g.heal(1)
	if m.has("owner"):
		# Monster eines Mitspielers: Treffer an ihn melden, hier nur die Wirkung zeigen
		g.get_tree().create_timer(0.12).timeout.connect(func() -> void:
			Coop.hit_remote(int(m["owner"]), str(m["id"]), dmg, g.player)
			m["hurt"] = 2.5
			pops.append({"p": (m["p"] as Vector2) + Vector2(0, -24), "text": str(int(roundf(dmg))), "t": 0.0, "col": Color(1, 0.9, 0.6)})
			g._burst((m["p"] as Vector2) + Vector2(0, -8), "dust"))
		return
	g.get_tree().create_timer(0.12).timeout.connect(func() -> void: _hit_mob(m, dmg))


## Treffer einer Klassen-Fertigkeit
func skill_hit(m: Dictionary, dmg: float) -> void:
	if m["st"] == "dead":
		return
	if m.has("owner"):
		Coop.hit_remote(int(m["owner"]), str(m["id"]), dmg, g.player)
		m["hurt"] = 2.5
		pops.append({"p": (m["p"] as Vector2) + Vector2(0, -24), "text": str(int(roundf(dmg))), "t": 0.0, "col": Color(1, 0.9, 0.6)})
		return
	_hit_mob(m, dmg)


func _hit_mob(m: Dictionary, dmg: float, by_peer: int = 0, from: Vector2 = Vector2.INF) -> void:
	if m["st"] == "dead" or g.area != "wild":
		return
	var p: Vector2 = m["p"]
	m["hp"] = float(m["hp"]) - dmg
	m["hurt"] = 2.5
	# Rudel hilft sich: Nachbarn aus demselben Lager greifen mit an
	if m.has("camp"):
		for o in mobs:
			if o != m and str(o.get("camp", "")) == str(m["camp"]) and o["st"] != "dead" and (o["p"] as Vector2).distance_to(p) < 70.0:
				o["hurt"] = maxf(float(o["hurt"]), 1.6)
	var src: Vector2 = g.player if from == Vector2.INF else from
	var kb: Vector2 = (p - src).normalized() * (3.0 if bool(m["boss"]) else 10.0)
	if not blocked(p + kb):
		m["p"] = p + kb
	pops.append({"p": p + Vector2(0, -24), "text": str(int(roundf(dmg))), "t": 0.0, "col": Color(1, 0.9, 0.6)})
	g._burst(p + Vector2(0, -8), "dust")
	g.fxe("hit_phys", p, 0.5)
	if float(m["hp"]) <= 0.0:
		if by_peer != 0:
			m["st"] = "dead"
			g.fxe("kill", p, 0.7)
			if bool(m["boss"]) and m.has("nest"):
				nests_done[str(m["nest"])] = true
			Coop.send_reward(by_peer, [str(m["kind"]), bool(m["boss"]), bool(m["elite"]), bool(m["peace"]), p.x, p.y, float(m["maxhp"]), str(m["name"]), str(m.get("nest", ""))])
		else:
			_kill(m)


## Koop: ein Mitspieler meldet, dass ich sein Monster besiegt habe -> Belohnung für mich
func coop_reward(r: Array) -> void:
	var m := {"kind": str(r[0]), "boss": bool(r[1]), "elite": bool(r[2]), "peace": bool(r[3]), "p": Vector2(float(r[4]), float(r[5])),
		"maxhp": float(r[6]), "name": str(r[7]), "st": "dead"}
	if str(r[8]) != "":
		m["nest"] = str(r[8])
	_kill(m)


## Koop: Treffer von einem Mitspieler auf eines meiner Monster
func coop_hit(id: String, dmg: float, by_peer: int, from: Vector2) -> void:
	for m in mobs:
		if str(m.get("id", "")) == id:
			_hit_mob(m, dmg, by_peer, from)
			return


## Koop: meine Monster kurz beschreiben (für die Mitspieler)
func mob_packet() -> Array:
	var out: Array = []
	for m in mobs:
		var fl := (1 if bool(m["boss"]) else 0) | (2 if bool(m["elite"]) else 0) | (4 if bool(m["peace"]) else 0) | (8 if bool(m["moving"]) else 0) \
			| (16 if bool(m["flip"]) else 0) | (32 if m["st"] == "dead" else 0)
		out.append([str(m["id"]), str(m["kind"]), snappedf((m["p"] as Vector2).x, 0.1), snappedf((m["p"] as Vector2).y, 0.1),
			snappedf(float(m["hp"]), 0.1), float(m["maxhp"]), fl, str(m["name"]) if bool(m["boss"]) else "", snappedf(float(m["hurt"]), 0.1), int(m.get("lvl", 1)), int(m.get("var", 0))])
		if out.size() >= 40:
			break
	return out


func coop_mobs(peer: int, pk: Array) -> void:
	var old := {}
	for om in rmobs.get(peer, []):
		old[str(om["id"])] = om
	var lst: Array = []
	for e in pk:
		var ea: Array = e
		var fl := int(ea[6])
		var id := str(ea[0])
		var m: Dictionary = old.get(id, {"ph": randf() * 10.0, "dt": 0.0})
		var np := Vector2(float(ea[2]), float(ea[3]))
		m["p"] = (m["p"] as Vector2).lerp(np, 0.5) if m.has("p") and (m["p"] as Vector2).distance_to(np) < 40.0 else np
		m["tp"] = np
		m["id"] = id
		m["owner"] = peer
		m["kind"] = str(ea[1])
		m["hp"] = float(ea[4])
		m["maxhp"] = float(ea[5])
		m["boss"] = fl & 1 != 0
		m["elite"] = fl & 2 != 0
		m["peace"] = fl & 4 != 0
		m["moving"] = fl & 8 != 0
		m["flip"] = fl & 16 != 0
		m["st"] = "dead" if fl & 32 != 0 else "remote"
		m["name"] = str(ea[7]) if str(ea[7]) != "" else str(g.dungeon.KINDS.get(str(ea[1]), {}).get("name", ""))
		m["hurt"] = maxf(float(m.get("hurt", 0.0)), float(ea[8]))
		if ea.size() > 9:
			m["lvl"] = int(ea[9])
		if ea.size() > 10:
			m["var"] = int(ea[10])
			if not m["boss"]:
				m["name"] = g.dungeon.variant_name(str(g.dungeon.KINDS.get(str(ea[1]), {}).get("name", "")), int(ea[10]))
		lst.append(m)
	rmobs[peer] = lst
	rmobs_t[peer] = 0.0


## Koop: fremde Monster weich weiterbewegen (zwischen den Paketen)
func tick_remote(delta: float) -> void:
	for pid in rmobs.keys():
		rmobs_t[pid] = float(rmobs_t.get(pid, 0.0)) + delta
		if not Coop.players.has(pid) or float(rmobs_t[pid]) > 1.0:
			rmobs.erase(pid)
			rmobs_t.erase(pid)
			continue
		for m in rmobs[pid]:
			m["ph"] = float(m["ph"]) + delta
			m["hurt"] = maxf(0.0, float(m["hurt"]) - delta)
			if m.has("tp"):
				m["p"] = (m["p"] as Vector2).lerp(m["tp"], minf(1.0, delta * 12.0))
			if m["st"] == "dead":
				m["dt"] = minf(0.59, float(m["dt"]) + delta)


func _kill(m: Dictionary) -> void:
	m["st"] = "dead"
	var p: Vector2 = m["p"]
	var kind: String = m["kind"]
	g.fxe("kill", p, 0.7)
	if int(m.get("var", 0)) > 0:
		g._stat_add("kv_%s@%d" % [kind, int(m["var"])], 1)
	if not bool(m["peace"]):
		g.klassen.roll_card(p, bool(m.get("elite", false)), bool(m.get("boss", false)))
	if bool(m["peace"]):
		var meat: int = int(MEAT.get(kind, 1))
		g.forage["fleisch"] = int(g.forage.get("fleisch", 0)) + meat
		g._say("+%d Fleisch" % meat)
		g._stat_add("jagd", 1)
		return
	var dz := _danger()
	var coins := int((3 + randi() % 5) * dz * (8.0 if bool(m["boss"]) else 1.0) * (2.0 if bool(m["elite"]) else 1.0))
	g.coins += coins
	var msg := "+%d Münzen" % coins
	# Kette: wer schnell hintereinander besiegt, bekommt mehr Erfahrung und alle 10 Siege Bonusmünzen
	chain_n += 1
	chain_t = 7.0
	var cbonus := 0
	if chain_n % 10 == 0:
		cbonus = chain_n * 2
		g.coins += cbonus
		g._ring(p, Color(1.0, 0.8, 0.35), 0.6, 4.0, 50.0)
		g._play("powerup", -8.0, 1.2)
	if g.gear.perk("coins") > 0.0:
		var cb := int(ceilf(float(coins) * g.gear.perk("coins")))
		g.coins += cb
		coins += cb
	pops.append({"p": p + Vector2(0, -34), "text": "+%d" % coins, "t": 0.0, "col": Color(1.0, 0.82, 0.35)})
	# Aufwertsteine und Edelsteine
	var gf: Array = g.gear.roll_drop(p, int(dz * 12.0) + (10 if m.has("camp") else 0), bool(m["elite"]), bool(m["boss"]))
	for gi in gf.size():
		pops.append({"p": p + Vector2(0, -54 - gi * 10), "text": g.gear.name_of(gf[gi]), "t": 0.0, "col": g.gear.col_of(gf[gi])})
	if bool(m["boss"]):
		g.gear.roll_wings("schatten" if is_night() else "drache", 0.2)
	if randf() < 0.08 * dz or bool(m["boss"]):
		var oid: String = g.ItemsScript.ore_of_tier(clampi(int(dz), 1, 4), randi())
		g.add_ore(oid, 1 + (2 if bool(m["boss"]) else 0))
		msg += ", Erz"
		pops.append({"p": p + Vector2(10, -44), "text": "Erz", "t": 0.0, "col": Color(0.75, 0.85, 1.0)})
	if randf() < 0.03 * dz or bool(m["boss"]):
		g.forage["juwel"] = int(g.forage["juwel"]) + (3 if bool(m["boss"]) else 1)
		msg += ", Juwel"
		pops.append({"p": p + Vector2(-10, -44), "text": "Juwel", "t": 0.0, "col": Color(1.0, 0.55, 0.9)})
	if bool(m["boss"]):
		g.portal_scrolls += 1
		msg += ", Portal-Schriftrolle"
		nests_done[str(m["nest"])] = true
		g._say("%s besiegt! %s" % [str(m["name"]), msg])
		g.fxe("boss_kill", p)
		g.play_jingle("victory")
		g._stat_add("wildbosse", 1)
	elif cbonus > 0:
		g._say("Kette x%d! +%d Bonusmünzen" % [chain_n, cbonus])
	g.hero.gain_xp(int(float(xp_for(int(m.get("lvl", 1)), g.hero.level, bool(m["elite"]), bool(m["boss"]))) * (1.0 + minf(float(chain_n), 25.0) * 0.02) * float(g.dungeon.VARIANTS[int(m.get("var", 0))][5])))
	if m.has("camp"):
		g._stat_add("lager", 1)
	g._stat_add("kills", 1)
	# seltene Zähmchance wie im Dungeon
	var e := {"kind": kind, "boss": bool(m["boss"]), "elite": bool(m["elite"]), "p": p}
	g.tame.roll(e, str(m["name"]) if bool(m["boss"]) else "")


func _draw_mob(m: Dictionary) -> void:
	var p: Vector2 = m["p"]
	var a := 1.0
	if m["st"] == "dead":
		a = 1.0 - float(m["dt"]) / 0.6
		if a <= 0.0:
			return
	var hurt: float = m["hurt"]
	var lp := p.round()
	g.draw_set_transform(Vector2.ZERO)
	if float(hurt) > 2.3:
		g.draw_circle(lp + Vector2(0, -8), 8.0, Color(1, 1, 1, 0.35))
	g.tame.draw_monster(g, str(m["kind"]), bool(m["boss"]), lp, bool(m["flip"]), bool(m["moving"]), float(m["ph"]), 0.0, 0, g.dungeon.VARIANTS[int(m.get("var", 0))][2])
	if bool(m["elite"]):
		g.draw_arc(lp + Vector2(0, 1), 9.0, 0.0, TAU, 18, Color(1.0, 0.8, 0.3, 0.6), 1.0)
	# Lebensbalken
	if float(m["hp"]) < float(m["maxhp"]) and m["st"] != "dead":
		var w := 26.0 if bool(m["boss"]) else 16.0
		var y := lp.y - (44.0 if bool(m["boss"]) else 30.0)
		g.draw_rect(Rect2(lp.x - w * 0.5 - 1, y - 1, w + 2, 4), Color(0, 0, 0, 0.6))
		g.draw_rect(Rect2(lp.x - w * 0.5, y, w * clampf(float(m["hp"]) / float(m["maxhp"]), 0.0, 1.0), 2), Color(0.9, 0.25, 0.25) if not bool(m["peace"]) else Color(0.5, 0.9, 0.5))
	if bool(m["boss"]) and m["st"] != "dead" and g.player.distance_to(p) < 200.0:
		var f2: Font = g.hud.world_font()
		g.draw_string(f2, lp + Vector2(-60, -50), "%s  Lv %d" % [str(m["name"]), int(m.get("lvl", 1))], HORIZONTAL_ALIGNMENT_CENTER, 120, 8, Color(1.0, 0.5, 0.4))
	elif not bool(m["peace"]) and m["st"] != "dead" and (g.player.distance_to(p) < 110.0 or float(hurt) > 0.0):
		# Stufe über dem Monster: grau = viel schwächer, weiß = passend, orange/rot = stärker
		var ml := int(m.get("lvl", 1))
		var dl := ml - int(g.hero.level)
		var lc := Color(0.65, 0.65, 0.7) if dl < -8 else (Color(1, 1, 1) if dl <= 2 else (Color(1.0, 0.7, 0.3) if dl <= 8 else Color(1.0, 0.35, 0.3)))
		var f3: Font = g.hud.world_font()
		var ly := lp.y - (36.0 if float(m["hp"]) < float(m["maxhp"]) else 32.0)
		var lt := "Lv %d %s" % [ml, str(m["name"])] if int(m.get("var", 0)) > 0 or bool(m["elite"]) else "Lv %d" % ml
		g.draw_string_outline(f3, Vector2(lp.x - 50, ly), lt, HORIZONTAL_ALIGNMENT_CENTER, 100, 7, 2, Color(0, 0, 0, 0.7))
		g.draw_string(f3, Vector2(lp.x - 50, ly), lt, HORIZONTAL_ALIGNMENT_CENTER, 100, 7, lc)


func draw_pops() -> void:
	var f2: Font = g.hud.world_font()
	for pp in pops:
		var k: float = float(pp["t"]) / 0.9
		var pos: Vector2 = pp["p"] + Vector2(0, -k * 14.0)
		g.draw_string_outline(f2, pos - Vector2(20, 0), str(pp["text"]), HORIZONTAL_ALIGNMENT_CENTER, 40, 9, 2, Color(0, 0, 0, 0.7 * (1.0 - k)))
		g.draw_string(f2, pos - Vector2(20, 0), str(pp["text"]), HORIZONTAL_ALIGNMENT_CENTER, 40, 9, Color(pp["col"].r, pp["col"].g, pp["col"].b, 1.0 - k))


# ---------------------------------------------------------------- Bauen

func _bdef(id: String) -> Array:
	for b in BLOCKS:
		if b[0] == id:
			return b
	return ["", "", 0, 0, "o", false]


func toggle_build() -> void:
	build_on = not build_on
	g._say("Baumodus: Linksklick setzen, Rechtsklick abbauen, Mausrad/1-9 wählen, P beenden" if build_on else "Baumodus beendet")
	g._play("menu", -6.0)


func build_key(key: int) -> bool:
	if not build_on:
		return false
	if key == KEY_ESCAPE or key == KEY_P:
		toggle_build()
		return true
	if key >= KEY_1 and key <= KEY_9:
		build_sel = mini(key - KEY_1, BLOCKS.size() - 1)
		g._play("select", -10.0)
		return true
	if key == KEY_0:
		build_sel = mini(9, BLOCKS.size() - 1)
		return true
	if key == KEY_MINUS:
		build_sel = BLOCKS.size() - 1
		return true
	return false


func build_wheel(dir: int) -> void:
	build_sel = (build_sel + dir + BLOCKS.size()) % BLOCKS.size()
	g._play("select", -12.0)


func can_place(t: Vector2i) -> String:
	var b: Array = BLOCKS[build_sel]
	if kind_at(t.x, t.y) == WA:
		return "Nicht auf Wasser"
	var key := "%d,%d" % [t.x, t.y]
	var bk: Dictionary = blocks.get(key, {})
	if bk.has(str(b[4])):
		return "Hier ist schon etwas"
	var c := ORIGIN + Vector2(t.x * T + 8, t.y * T + 8)
	if str(b[4]) == "o":
		for ob in _objs_near(c, 1):
			if ob["k"] != "" and ob["k"] != "flower" and (ob["p"] as Vector2).distance_to(c + Vector2(0, 4)) < 11.0:
				return "Da steht etwas im Weg (erst abbauen)"
		if bool(b[5]) and tile_of(g.player) == t:
			return "Du stehst im Weg"
		if c.distance_to(gate_pos()) < 40.0:
			return "Nicht am Tor"
	if g.wood < int(b[2]) or g.stone < int(b[3]):
		return "Dafür fehlen %d Holz, %d Stein" % [maxi(0, int(b[2]) - g.wood), maxi(0, int(b[3]) - g.stone)]
	return ""


func place(t: Vector2i) -> void:
	var why := can_place(t)
	if why != "":
		g._say(why)
		return
	var b: Array = BLOCKS[build_sel]
	g.wood -= int(b[2])
	g.stone -= int(b[3])
	var key := "%d,%d" % [t.x, t.y]
	var bk: Dictionary = blocks.get(key, {})
	bk[str(b[4])] = str(b[0])
	blocks[key] = bk
	ground_ver += 1
	g._play("stone" if int(b[3]) > 0 else "chop", -6.0, 1.3)
	g._burst(ORIGIN + Vector2(t.x * T + 8, t.y * T + 10), "dust")
	g.fxe("place", ORIGIN + Vector2(t.x * T + 8, t.y * T + 10))
	g._stat_add("bloecke", 1)


func remove_block(t: Vector2i) -> void:
	var key := "%d,%d" % [t.x, t.y]
	if not blocks.has(key):
		return
	var bk: Dictionary = blocks[key]
	for layer in ["r", "o", "f"]:
		if bk.has(layer):
			var b := _bdef(str(bk[layer]))
			g.wood += int(b[2])
			g.stone += int(b[3])
			bk.erase(layer)
			g._play("chop", -8.0, 0.9)
			g._burst(ORIGIN + Vector2(t.x * T + 8, t.y * T + 8), "chip")
			g.fxe("stone_hit", ORIGIN + Vector2(t.x * T + 8, t.y * T + 8))
			break
	if bk.is_empty():
		blocks.erase(key)
		ground_ver += 1


## Steht der Spieler unter einem Dach? Dann werden Dächer in der Nähe durchsichtig.
func under_roof() -> bool:
	var t := tile_of(g.player + Vector2(0, -4))
	return str(blocks.get("%d,%d" % [t.x, t.y], {}).get("r", "")) != ""


func draw_roofs(view: Rect2) -> void:
	var inside := under_roof()
	var pt := tile_of(g.player)
	var t0 := tile_of(view.position)
	var t1 := tile_of(view.end)
	for key in blocks.keys():
		var bk: Dictionary = blocks[key]
		if not bk.has("r"):
			continue
		var ps: PackedStringArray = str(key).split(",")
		var tx := int(ps[0])
		var ty := int(ps[1])
		if tx < t0.x - 1 or tx > t1.x + 1 or ty < t0.y - 1 or ty > t1.y + 2:
			continue
		var a := 1.0
		if inside and absi(tx - pt.x) < 10 and absi(ty - pt.y) < 8:
			a = 0.18
		var p := ORIGIN + Vector2(tx * T, ty * T - 12)
		var c := Color(0.62, 0.26, 0.2, a)
		g.draw_rect(Rect2(p, Vector2(T, T)), c)
		for r in 4:
			g.draw_rect(Rect2(p.x, p.y + r * 4 + 3, T, 1), Color(0.42, 0.16, 0.12, a))
			var off := 0.0 if r % 2 == 0 else 4.0
			for x in range(0, T, 8):
				g.draw_rect(Rect2(p.x + x + off, p.y + r * 4, 1, 3), Color(0.5, 0.2, 0.15, a))
		g.draw_rect(Rect2(p.x, p.y, T, 1), Color(0.85, 0.45, 0.35, a))
		if not blocks.get("%d,%d" % [tx, ty + 1], {}).has("r"):
			g.draw_rect(Rect2(p.x, p.y + T, T, 3), Color(0.3, 0.12, 0.08, a * 0.9))


func _draw_floor(id: String, p: Vector2, tx: int, ty: int) -> void:
	if id == "floor_w":
		cv.draw_rect(Rect2(p, Vector2(T, T)), Color(0.66, 0.46, 0.28))
		for r in 4:
			cv.draw_rect(Rect2(p.x, p.y + r * 4 + 3, T, 1), Color(0.48, 0.32, 0.18))
			var off := ((tx + r) % 2) * 8.0
			cv.draw_rect(Rect2(p.x + off, p.y + r * 4, 1, 3), Color(0.5, 0.34, 0.2))
		cv.draw_rect(Rect2(p.x + 3, p.y + 1, 4, 1), Color(0.78, 0.58, 0.36))
	else:
		cv.draw_rect(Rect2(p, Vector2(T, T)), Color(0.58, 0.58, 0.6))
		cv.draw_rect(Rect2(p.x, p.y + 7, T, 1), Color(0.42, 0.42, 0.46))
		cv.draw_rect(Rect2(p.x + 7 + (ty % 2) * 4, p.y, 1, 7), Color(0.42, 0.42, 0.46))
		cv.draw_rect(Rect2(p.x + 3 + (ty % 2) * 6, p.y + 8, 1, 8), Color(0.42, 0.42, 0.46))
		cv.draw_rect(Rect2(p.x + 1, p.y + 1, 5, 1), Color(0.7, 0.7, 0.72))


## Block in 2,5D: Vorderseite plus hellere Oberseite (wirkt wie ein Minecraft-Block von schräg oben)
func _draw_block(id: String, tx: int, ty: int) -> void:
	var p := ORIGIN + Vector2(tx * T, ty * T)
	draw_block_at(g, id, p, 1.0, tx, ty)


func draw_block_at(c: CanvasItem, id: String, p: Vector2, a: float, tx: int = 0, ty: int = 0) -> void:
	var H := 14.0
	match id:
		"wall_w", "wall_s", "window":
			var stone := id == "wall_s"
			var front := Color(0.55, 0.36, 0.2, a) if not stone else Color(0.5, 0.5, 0.54, a)
			var top := Color(0.74, 0.52, 0.3, a) if not stone else Color(0.7, 0.7, 0.74, a)
			c.draw_rect(Rect2(p.x, p.y - H, T, T), top)
			c.draw_rect(Rect2(p.x, p.y + T - H, T, H), front)
			c.draw_rect(Rect2(p.x, p.y + T - H, T, 1), Color(0, 0, 0, 0.25 * a))
			if stone:
				c.draw_rect(Rect2(p.x, p.y + T - 7, T, 1), Color(0.36, 0.36, 0.4, a))
				c.draw_rect(Rect2(p.x + 5 + (ty % 2) * 4, p.y + T - H, 1, 7), Color(0.36, 0.36, 0.4, a))
				c.draw_rect(Rect2(p.x + 9 - (ty % 2) * 4, p.y + T - 7, 1, 7), Color(0.36, 0.36, 0.4, a))
				c.draw_rect(Rect2(p.x + 2, p.y - H + 2, 5, 1), Color(0.85, 0.85, 0.88, a))
			else:
				for x in range(3, T, 5):
					c.draw_rect(Rect2(p.x + x, p.y + T - H, 1, H), Color(0.42, 0.27, 0.14, a))
				c.draw_rect(Rect2(p.x, p.y - H, T, 1), Color(0.86, 0.66, 0.42, a))
			if id == "window":
				c.draw_rect(Rect2(p.x + 3, p.y + T - H + 3, 10, 8), Color(0.3, 0.2, 0.12, a))
				c.draw_rect(Rect2(p.x + 4, p.y + T - H + 4, 8, 6), Color(0.6, 0.82, 0.95, a))
				c.draw_rect(Rect2(p.x + 8, p.y + T - H + 4, 1, 6), Color(0.3, 0.2, 0.12, a))
				c.draw_rect(Rect2(p.x + 5, p.y + T - H + 5, 2, 1), Color(1, 1, 1, 0.7 * a))
		"door_c":
			c.draw_rect(Rect2(p.x, p.y - H, T, T + H - 2), Color(0.42, 0.27, 0.14, a))
			c.draw_rect(Rect2(p.x + 2, p.y - H + 2, T - 4, T + H - 5), Color(0.62, 0.42, 0.24, a))
			for yy in [p.y - H + 5, p.y + 5]:
				c.draw_rect(Rect2(p.x + 2, yy, T - 4, 1), Color(0.48, 0.3, 0.16, a))
			c.draw_rect(Rect2(p.x + 7, p.y - H + 2, 1, T + H - 5), Color(0.5, 0.32, 0.17, a))
			c.draw_rect(Rect2(p.x + 11, p.y - 1, 2, 2), Color(1.0, 0.85, 0.3, a))
		"door":
			c.draw_rect(Rect2(p.x, p.y - H, 2, T + H - 2), Color(0.42, 0.27, 0.14, a))
			c.draw_rect(Rect2(p.x + T - 2, p.y - H, 2, T + H - 2), Color(0.42, 0.27, 0.14, a))
			c.draw_rect(Rect2(p.x, p.y - H, T, 2), Color(0.42, 0.27, 0.14, a))
			# offene Tür, an die Seite geklappt
			c.draw_rect(Rect2(p.x + 2, p.y - H + 2, 3, T + H - 5), Color(0.62, 0.42, 0.24, a))
			c.draw_rect(Rect2(p.x + 3, p.y + 2, 1, 1), Color(1.0, 0.85, 0.3, a))
		"torch":
			c.draw_rect(Rect2(p.x + 7, p.y + 2, 2, 12), Color(0.45, 0.3, 0.16, a))
			var fl := 0.5 + 0.5 * sin(g.anim_t * 12.0 + tx)
			c.draw_circle(p + Vector2(8, 1), 3.0 + fl, Color(1.0, 0.6, 0.2, 0.9 * a))
			c.draw_circle(p + Vector2(8, 1.5), 1.6, Color(1.0, 0.95, 0.6, a))
			c.draw_circle(p + Vector2(8, 2), 9.0, Color(1.0, 0.7, 0.3, 0.12 * a))
		"fence":
			for x in [2.0, 12.0]:
				c.draw_rect(Rect2(p.x + x, p.y + 2, 3, 12), Color(0.5, 0.33, 0.18, a))
				c.draw_rect(Rect2(p.x + x, p.y + 2, 3, 1), Color(0.72, 0.52, 0.32, a))
			c.draw_rect(Rect2(p.x, p.y + 5, T, 2), Color(0.6, 0.4, 0.22, a))
			c.draw_rect(Rect2(p.x, p.y + 10, T, 2), Color(0.6, 0.4, 0.22, a))
		"chest":
			c.draw_rect(Rect2(p.x + 1, p.y + 3, 14, 12), Color(0.2, 0.12, 0.08, a))
			c.draw_rect(Rect2(p.x + 2, p.y + 4, 12, 10), Color(0.62, 0.38, 0.18, a))
			c.draw_rect(Rect2(p.x + 2, p.y + 4, 12, 3), Color(0.75, 0.48, 0.24, a))
			c.draw_rect(Rect2(p.x + 2, p.y + 7, 12, 1), Color(0.3, 0.18, 0.1, a))
			c.draw_rect(Rect2(p.x + 7, p.y + 7, 2, 3), Color(1.0, 0.82, 0.3, a))
		"bed":
			c.draw_rect(Rect2(p.x + 1, p.y - 6, 14, 21), Color(0.35, 0.22, 0.12, a))
			c.draw_rect(Rect2(p.x + 2, p.y - 5, 12, 19), Color(0.85, 0.25, 0.25, a))
			c.draw_rect(Rect2(p.x + 3, p.y - 4, 10, 5), Color(0.96, 0.94, 0.9, a))
			c.draw_rect(Rect2(p.x + 2, p.y + 2, 12, 1), Color(0.65, 0.15, 0.15, a))
		"floor_w", "floor_s":
			c.draw_rect(Rect2(p, Vector2(T, T)), Color(0.66, 0.46, 0.28, a) if id == "floor_w" else Color(0.58, 0.58, 0.6, a))
			c.draw_rect(Rect2(p.x, p.y + 7, T, 1), Color(0, 0, 0, 0.2 * a))
		"roof":
			c.draw_rect(Rect2(p, Vector2(T, T)), Color(0.62, 0.26, 0.2, a))
			for r in 4:
				c.draw_rect(Rect2(p.x, p.y + r * 4 + 3, T, 1), Color(0.42, 0.16, 0.12, a))


## Vorschau am Mauszeiger
func draw_ghost() -> void:
	if not build_on:
		return
	var t := tile_of(g.get_global_mouse_position())
	var p := ORIGIN + Vector2(t.x * T, t.y * T)
	var ok := can_place(t) == ""
	var b: Array = BLOCKS[build_sel]
	draw_block_at(g, str(b[0]), p + (Vector2(0, -12) if str(b[4]) == "r" else Vector2.ZERO), 0.55)
	g.draw_rect(Rect2(p, Vector2(T, T)), Color(0.4, 1.0, 0.5, 0.9) if ok else Color(1.0, 0.35, 0.3, 0.9), false, 1.0)


# ---------------------------------------------------------------- Seltene Gebiete

func _night_amt() -> float:
	return 1.0 if is_night() else 0.0


func _draw_snow_tile(pos: Vector2, tx: int, ty: int, h: int) -> void:
	var sh := 0.975 + float(h % 7) * 0.003
	cv.draw_rect(Rect2(pos, Vector2(T, T)), Color(0.86 * sh, 0.9 * sh, 0.98 * sh))

	if h % 3 == 0:
		cv.draw_rect(Rect2(pos + Vector2(3 + h % 9, 4 + (h >> 4) % 9), Vector2(3, 1)), Color(0.72, 0.78, 0.92, 0.7))
	if h % 5 == 1:
		var tw := 0.5 + 0.5 * sin(g.anim_t * 3.0 + float(h % 50))
		cv.draw_rect(Rect2(pos + Vector2(2 + (h >> 3) % 12, 2 + (h >> 7) % 12), Vector2(1, 1)), Color(1, 1, 1, tw))


func _draw_bio_obj(ob: Dictionary) -> void:
	var p: Vector2 = ob["p"]
	var v: int = int(ob["v"])
	var sx := roundf(sin(float(ob.get("shake", 0.0)) * 70.0) * 1.5) if float(ob.get("shake", 0.0)) > 0.0 else 0.0
	p.x += sx
	match str(ob["k"]):
		"icec":
			g.draw_set_transform(p + Vector2(0, -2), 0.0, Vector2(1.0, 0.4))
			g.draw_circle(Vector2.ZERO, 6.0, Color(0, 0, 0, 0.18))
			g.draw_set_transform(Vector2.ZERO)
			var tw := 0.6 + 0.4 * sin(g.anim_t * 2.5 + v)
			for c in [[-4.0, 9.0, 3.0], [0.0, 13.0, 4.0], [4.0, 8.0, 3.0]]:
				var bx: float = p.x + c[0]
				var hh: float = c[1]
				var ww: float = c[2]
				g.draw_colored_polygon(PackedVector2Array([Vector2(bx - ww * 0.5, p.y - 1), Vector2(bx, p.y - 1 - hh), Vector2(bx + ww * 0.5, p.y - 1)]), Color(0.6, 0.85, 1.0, 0.92))
				g.draw_line(Vector2(bx - 0.5, p.y - 2), Vector2(bx - 0.5, p.y - hh + 1), Color(1, 1, 1, 0.7 * tw), 1.0)
			g.draw_circle(p + Vector2(0, -8), 7.0, Color(0.6, 0.9, 1.0, 0.1 * tw))
		"snowman":
			g.draw_set_transform(p + Vector2(0, -1), 0.0, Vector2(1.0, 0.4))
			g.draw_circle(Vector2.ZERO, 8.0, Color(0, 0, 0, 0.2))
			g.draw_set_transform(Vector2.ZERO)
			g.draw_circle(p + Vector2(0, -6), 7.0, Color(0.94, 0.96, 1.0))
			g.draw_circle(p + Vector2(0, -16), 5.0, Color(0.97, 0.98, 1.0))
			g.draw_arc(p + Vector2(0, -6), 7.0, 0.3, 2.8, 10, Color(0.75, 0.8, 0.92), 1.0)
			g.draw_rect(Rect2(p.x - 2, p.y - 18, 1, 1), Color(0.1, 0.1, 0.1))
			g.draw_rect(Rect2(p.x + 1, p.y - 18, 1, 1), Color(0.1, 0.1, 0.1))
			g.draw_rect(Rect2(p.x, p.y - 16, 3, 1), Color(1.0, 0.55, 0.15))
			var sc: Color = [Color(0.85, 0.2, 0.2), Color(0.25, 0.45, 0.85), Color(0.2, 0.65, 0.35)][v % 3]
			g.draw_rect(Rect2(p.x - 4, p.y - 12, 8, 2), sc)
			g.draw_rect(Rect2(p.x + 2, p.y - 11, 2, 4), sc)
			g.draw_rect(Rect2(p.x - 4, p.y - 22, 8, 2), Color(0.15, 0.15, 0.18))
			g.draw_rect(Rect2(p.x - 3, p.y - 26, 6, 4), Color(0.15, 0.15, 0.18))
			g.draw_line(p + Vector2(-6, -8), p + Vector2(-11, -12), Color(0.4, 0.26, 0.14), 1.0)
			g.draw_line(p + Vector2(6, -8), p + Vector2(11, -13), Color(0.4, 0.26, 0.14), 1.0)
		"laub":
			var cols := [Color(0.9, 0.42, 0.14), Color(0.78, 0.24, 0.12), Color(0.95, 0.68, 0.2), Color(0.6, 0.3, 0.12)]
			g.draw_set_transform(p + Vector2(0, -2), 0.0, Vector2(1.0, 0.5))
			g.draw_circle(Vector2.ZERO, 9.0, Color(0, 0, 0, 0.15))
			g.draw_circle(Vector2(0, -2), 8.0, cols[3])
			g.draw_set_transform(Vector2.ZERO)
			for i in 14:
				var lh := _h(v * 31 + i, int(p.x), 5)
				g.draw_rect(Rect2(p.x - 7 + lh % 14, p.y - 7 + (lh >> 4) % 6, 3, 2), cols[lh % 4])
		"kuerbis":
			g.draw_set_transform(p + Vector2(0, -1), 0.0, Vector2(1.0, 0.4))
			g.draw_circle(Vector2.ZERO, 7.0, Color(0, 0, 0, 0.2))
			g.draw_set_transform(Vector2.ZERO)
			g.draw_set_transform(p + Vector2(0, -5), 0.0, Vector2(1.25, 1.0))
			g.draw_circle(Vector2.ZERO, 5.0, Color(0.9, 0.48, 0.1))
			g.draw_set_transform(Vector2.ZERO)
			g.draw_line(p + Vector2(-2, -9), p + Vector2(-2, -1), Color(0.72, 0.34, 0.06), 1.0)
			g.draw_line(p + Vector2(2, -9), p + Vector2(2, -1), Color(0.72, 0.34, 0.06), 1.0)
			g.draw_rect(Rect2(p.x - 3, p.y - 8, 2, 1), Color(1.0, 0.72, 0.35))
			g.draw_rect(Rect2(p.x, p.y - 12, 1, 3), Color(0.35, 0.45, 0.15))
			g.draw_rect(Rect2(p.x + 1, p.y - 12, 3, 2), Color(0.35, 0.6, 0.2))
		"gmush":
			var big := 1.0 + float(v % 3) * 0.18
			var glow := _night_amt()
			var cap: Color = [Color(0.85, 0.22, 0.25), Color(0.55, 0.35, 0.85), Color(0.95, 0.55, 0.2), Color(0.3, 0.6, 0.85)][v % 4]
			var sway: float = g._wind_tilt(p.x, 0.6)
			g.draw_set_transform(p + Vector2(0, -1), 0.0, Vector2(1.0, 0.4))
			g.draw_circle(Vector2.ZERO, 11.0 * big, Color(0, 0, 0, 0.22))
			g.draw_set_transform(Vector2.ZERO)
			g.draw_rect(Rect2(p.x - 3 * big, p.y - 22 * big, 6 * big, 22 * big), Color(0.93, 0.88, 0.78))
			g.draw_rect(Rect2(p.x - 3 * big, p.y - 22 * big, 2, 22 * big), Color(0.8, 0.74, 0.64))
			g.draw_rect(Rect2(p.x - 4 * big, p.y - 14 * big, 8 * big, 2), Color(0.98, 0.95, 0.88))
			var cp := p + Vector2(sway * 2.0, -24.0 * big)
			g.draw_set_transform(cp, 0.0, Vector2(1.0, 0.62))
			g.draw_circle(Vector2(0, 2), 15.0 * big, cap.darkened(0.35))
			g.draw_circle(Vector2.ZERO, 14.0 * big, cap)
			g.draw_circle(Vector2(-4, -5), 6.0 * big, cap.lightened(0.18))
			for i in 6:
				var dh := _h(v * 7 + i, i, 9)
				var dp := Vector2(float(dh % 20) - 10.0, float((dh >> 5) % 12) - 7.0) * big
				g.draw_circle(dp, 1.6 + float(dh % 3) * 0.6, Color(1, 1, 0.92, 0.95))
			g.draw_set_transform(Vector2.ZERO)
			if glow > 0.0:
				g.draw_circle(cp, 18.0 * big, Color(cap.r, cap.g, cap.b, 0.12 * glow))
				g.draw_circle(cp, 26.0 * big, Color(cap.r, cap.g, cap.b, 0.06 * glow))
		"glowcap":
			var gc: Color = Color(0.4, 0.95, 1.0) if v % 2 == 0 else Color(1.0, 0.5, 0.95)
			var pl := 0.6 + 0.4 * sin(g.anim_t * 2.0 + v)
			for i in 3:
				var o := Vector2(float(i) * 4.0 - 4.0, float(i % 2) * 2.0)
				g.draw_rect(Rect2(p.x + o.x - 0.5, p.y + o.y - 5, 1, 5), Color(0.85, 0.85, 0.8))
				g.draw_set_transform(p + o + Vector2(0, -5), 0.0, Vector2(1.0, 0.6))
				g.draw_circle(Vector2.ZERO, 2.5, gc)
				g.draw_set_transform(Vector2.ZERO)
				g.draw_circle(p + o + Vector2(0, -5), 5.0, Color(gc.r, gc.g, gc.b, 0.15 * pl + 0.2 * _night_amt()))


func _bio_interact(ob: Dictionary, k: String, p: Vector2, tid: String) -> bool:
	match k:
		"icec":
			if randf() < 0.35:
				g.forage["juwel"] = int(g.forage["juwel"]) + 1
				g._say("Im Eiskristall steckt ein Juwel!")
				g.fxe("ice_crystal", p)
			else:
				g.stone += 2
				g._say("+2 Stein (gefrorener Kristall)")
			g._play("stone", -4.0, 1.5)
			g._burst(p + Vector2(0, -6), "stone")
			_take(ob)
			return true
		"snowman":
			if tid != "axe":
				g._say(["Der Schneemann grinst dich an.", "Schöner Schal!", "Brrr, hier ist es kalt."][randi() % 3])
				ob["shake"] = 0.3
				return true
			g._say("Plopp! Unter dem Schneemann lag etwas: %d Münzen" % (20 + randi() % 40))
			g.coins += 20 + randi() % 40
			g._burst(p + Vector2(0, -10), "dust")
			g._play("chop", -4.0, 0.8)
			_take(ob)
			return true
		"laub":
			var roll := randf()
			if roll < 0.3:
				var sk: String = g.CROP_KEYS[randi() % 12]
				g.seeds[sk] = int(g.seeds.get(sk, 0)) + 2
				g._say("Im Laub: 2 Samen (%s)" % g.CROPS[sk]["name"])
			elif roll < 0.55:
				g.forage["pfifferling"] = int(g.forage["pfifferling"]) + 1
				g._say("Im Laub versteckt: ein Pfifferling")
			elif roll < 0.62:
				g.forage["trueffel"] = int(g.forage["trueffel"]) + 1
				g._say("Ein Trüffel unter dem Laub!")
			elif roll < 0.8:
				var cn := 10 + randi() % 30
				g.coins += cn
				g._say("+%d Münzen im Laub" % cn)
			else:
				g._say("Nur raschelndes Laub")
			g._stat_add("laub", 1)
			for i in 8:
				g._puff(p + Vector2(randf_range(-6, 6), -4), [Color(0.9, 0.42, 0.14), Color(0.95, 0.68, 0.2)][i % 2], Vector2(randf_range(-30, 30), randf_range(-40, -15)), 0.9, 1.0, 0.6)
			g._play("harvest", -6.0, 0.8)
			g.act_anim = "doing"
			g.act_t = 0.0
			_take(ob)
			return true
		"kuerbis":
			g.harvest_inv["kuerbis"] = int(g.harvest_inv.get("kuerbis", 0)) + 1
			g._say("+1 Kürbis (wild gewachsen)")
			g._play("harvest", -6.0, 1.0)
			g._burst(p + Vector2(0, -6), "leaf")
			g.act_anim = "doing"
			g.act_t = 0.0
			_take(ob)
			return true
		"glowcap":
			g.forage["pilz"] = int(g.forage["pilz"]) + 2
			if randf() < 0.15:
				g.forage["trueffel"] = int(g.forage["trueffel"]) + 1
				g._say("Leuchtpilze und ein Trüffel!")
			else:
				g._say("+2 Pilze (sie leuchten noch ein bisschen)")
			g._play("harvest", -6.0, 1.4)
			g.act_anim = "doing"
			g.act_t = 0.0
			_take(ob)
			return true
		"gmush":
			if tid != "axe":
				g._say("Dafür brauchst du die Axt (3)")
				return true
			ob["hp"] = int(ob["hp"]) - int(g.tool_lv["axe"])
			ob["shake"] = 0.35
			g.face_left = p.x < g.player.x
			g.act_anim = "axe"
			g.act_t = 0.0
			g._play("chop", -3.0, 0.75)
			g.fxe("chop", p)
			if int(ob["hp"]) > 0:
				return true
			var n := 3 + randi() % 3
			g.forage["pilz"] = int(g.forage["pilz"]) + n
			g.wood += 2
			var msg := "Riesenpilz gefällt: +%d Pilze, +2 Holz" % n
			if randf() < 0.3:
				g.forage["steinpilz"] = int(g.forage["steinpilz"]) + 1
				msg += ", ein Steinpilz"
			if randf() < 0.1:
				g.forage["trueffel"] = int(g.forage["trueffel"]) + 1
				msg += " und ein Trüffel!"
			g._say(msg)
			g.shake_t = 0.2
			_take(ob)
			return true
	return false


## Wetter je Gebiet: Schneeflocken, fallendes Laub, schwebende Sporen (über allem, an der Kamera)
func draw_overlay(view: Rect2) -> void:
	var t := tile_of(g.player)
	var k := kind_at(t.x, t.y)
	if not BIOME_NAMES.has(k):
		return
	var at: float = g.anim_t
	for i in 70:
		var hx := float(_h(i, 1, 77) % 1000) / 1000.0
		var hy := float(_h(i, 2, 77) % 1000) / 1000.0
		var sp := 0.5 + float(_h(i, 3, 77) % 100) / 100.0
		var x := 0.0
		var y := 0.0
		match k:
			SN:
				x = fposmod(hx * view.size.x + sin(at * 0.8 + i) * 12.0 + at * 8.0, view.size.x)
				y = fposmod(hy * view.size.y + at * 22.0 * sp, view.size.y)
				g.draw_rect(Rect2(view.position + Vector2(x, y), Vector2(1 + i % 2, 1 + i % 2)), Color(1, 1, 1, 0.85))
			AU:
				if i >= 22:
					break
				x = fposmod(hx * view.size.x + at * 14.0 * sp + sin(at * 1.3 + i) * 18.0, view.size.x)
				y = fposmod(hy * view.size.y + at * 16.0 * sp, view.size.y)
				var lc: Color = [Color(0.92, 0.45, 0.15), Color(0.8, 0.25, 0.12), Color(0.95, 0.7, 0.2)][i % 3]
				var fl := absf(sin(at * 3.0 + i))
				g.draw_rect(Rect2(view.position + Vector2(x, y), Vector2(1.0 + 2.0 * fl, 2)), lc)
			MU:
				if i >= 40:
					break
				x = fposmod(hx * view.size.x + sin(at * 0.5 + i) * 20.0, view.size.x)
				y = fposmod(hy * view.size.y - at * 6.0 * sp, view.size.y)
				var sc: Color = Color(0.5, 1.0, 0.95) if i % 2 == 0 else Color(1.0, 0.6, 1.0)
				var pa := 0.35 + 0.35 * sin(at * 2.0 + i) + 0.3 * _night_amt()
				g.draw_circle(view.position + Vector2(x, y), 1.2, Color(sc.r, sc.g, sc.b, clampf(pa, 0.1, 1.0)))


## Für Tests: nächste Kachel eines Gebiets suchen (spiralförmig)
func find_kind(kind: int, from_d: int = 60, to_d: int = 400) -> Vector2i:
	for r in range(from_d, to_d, 6):
		for a in 48:
			var ang := TAU * float(a) / 48.0
			var t := Vector2i(int(cos(ang) * r), int(sin(ang) * r))
			if _tile_kind(t.x, t.y) == kind and _tile_kind(t.x + 3, t.y) == kind and _tile_kind(t.x, t.y + 3) == kind and _tile_kind(t.x - 3, t.y) == kind:
				return t
	return Vector2i(999999, 999999)


func _draw_ice_tile(pos: Vector2, tx: int, ty: int, h: int) -> void:
	var deep := clampf(-n_elev.get_noise_2d(tx, ty) - 0.38, 0.0, 0.3) / 0.3
	cv.draw_rect(Rect2(pos, Vector2(T, T)), Color(0.66, 0.82, 0.94).lerp(Color(0.45, 0.66, 0.86), deep))
	# Glanzstreifen und Risse
	var sh := fposmod(float(tx + ty) * 3.0 - g.anim_t * 6.0, 40.0)
	if sh < 6.0:
		cv.draw_line(pos + Vector2(sh * 2.0, T), pos + Vector2(sh * 2.0 + 6.0, 0), Color(1, 1, 1, 0.25), 2.0)
	if h % 4 == 0:
		var a := pos + Vector2(2 + h % 10, 3 + (h >> 4) % 10)
		cv.draw_line(a, a + Vector2(4, 2), Color(1, 1, 1, 0.55), 1.0)
		cv.draw_line(a + Vector2(4, 2), a + Vector2(6, 6), Color(1, 1, 1, 0.45), 1.0)
	if h % 7 == 3:
		cv.draw_rect(Rect2(pos + Vector2(3 + (h >> 3) % 10, 3 + (h >> 6) % 10), Vector2(2, 1)), Color(0.9, 0.97, 1.0, 0.8))
	# Schneerand am Ufer
	for dv in [Vector2i(0, -1), Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, 1)]:
		var nk := kind_at(tx + dv.x, ty + dv.y)
		if nk != IC and nk != WA:
			var rr := Rect2(pos, Vector2(T, 2)) if dv.y < 0 else (Rect2(pos + Vector2(0, T - 2), Vector2(T, 2)) if dv.y > 0 else (Rect2(pos, Vector2(2, T)) if dv.x < 0 else Rect2(pos + Vector2(T - 2, 0), Vector2(2, T))))
			cv.draw_rect(rr, Color(0.95, 0.97, 1.0, 0.85))



## Ist ein angriffslustiges Monster in der Nähe? Dann trägt man die Waffe sichtbar in der Hand.
func danger_near(rad: float = 130.0) -> bool:
	for m in mobs:
		if not bool(m["peace"]) and str(m["st"]) != "dead" and (m["p"] as Vector2).distance_to(g.player) < rad:
			return true
	return false


## Koop: gefällte/gesammelte Objekte eines Stücks vom Mitspieler übernehmen
func coop_removed(key: String, inner: Dictionary) -> void:
	removed[key] = inner
	var ps: PackedStringArray = key.split(",")
	if ps.size() == 2:
		var c := Vector2i(int(ps[0]), int(ps[1]))
		if chunks.has(c):
			for ob in chunks[c]["objs"]:
				var tag: int = int(inner.get(int(ob["i"]), 0))
				if tag == -1 and str(ob["k"]) != "":
					ob["k"] = ""
