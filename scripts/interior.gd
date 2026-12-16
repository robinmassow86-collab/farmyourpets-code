extends RefCounted
## Hausinneres: ein Raum weit ausserhalb der Karte. Kueche, Wohnbereich, Bad und Schlafzimmer.
## Gezeichnet wird ueber das Spiel-Node (g), damit Spieler und Moebel gemeinsam nach Tiefe sortiert werden.

const ORIGIN := Vector2(-1400.0, -900.0)
const RW := 448.0
const RH := 256.0
const WALL := 48.0

const TIPS := [
	"Tipp: Haustiere säen, gießen und ernten für dich.",
	"Tipp: Mit besseren Werkzeugen bearbeitest du mehrere Felder auf einmal.",
	"Tipp: Kochen macht dich schneller - Gerichte gibt es am Herd.",
	"Tipp: Im Winter wächst fast nichts. Plane voraus!",
	"Tipp: Steine und Holz bringen beim Händler Münzen.",
]

var g
var mode := "home"
var rw := RW
var rh := RH
var npc_tex: Dictionary = {}
var tex: Dictionary = {}
var items: Array = []
var blocks: Array = []
var spots: Array = []
var hint := ""
var bath_day := -1
var tip_i := 0

const SPRITES := ["bed_white", "shelf1", "shelf3", "table", "rug_blue", "rug_red", "sofa_grey", "window", "curtain",
		"painting", "plant_big", "palm", "plant_small", "wardrobe", "dresser", "lamp", "fireplace", "counter",
		"counter_sink", "stove", "fridge", "tub", "toilet", "basin", "bathmat", "doormat", "shelf4", "mirror",
		"shelf2", "bench", "bed_teal", "sofa_brown", "chairs", "workbench",
		"pl_armchair", "pl_armchair_side", "pl_bed_blue", "pl_bed_green", "pl_bookcase", "pl_table_big", "pl_plant_tall",
		"pl_pot_flower", "pl_pot_green", "pl_pic1", "pl_pic2", "pl_sofa_red", "pl_sofa_side", "pl_sofa_back", "pl_chair_green",
		"pl_curtain_win", "pl_nightstand", "pl_stool", "pl_rug_teal", "pl_rug_carpet", "weaponrack", "lagertruhe",
		"rt_nightstand", "rt_cabinet_tall", "rt_cabinet", "rt_chair_white", "rt_chair", "rt_table_round", "rt_stool", "rt_desk", "rt_desk_green", "rt_tvshelf", "rt_coffeetable", "rt_rug_round", "rt_rug_round_green", "rt_rug_big", "rt_rug_big_green", "rt_bookcase", "rt_bookcase_big", "rt_rug_long", "rt_rug_long_green", "rt_dresser", "rt_coatrack", "rt_clock", "rt_lamp", "rt_lamp_on", "rt_mirror", "rt_stove", "rt_stove_on", "rt_armchair_side", "rt_armchair_side_green", "rt_plant", "rt_sofa", "rt_sofa_green", "rt_sofa_cushion", "rt_sofa_cushion_green", "rt_armchair", "rt_armchair_green", "rt_sofa_side", "rt_sofa_side_green", "rt_fridge", "rt_oven", "rt_kitchen", "rt_petbed", "rt_lamp_small", "rt_lamp_small_on", "rt_basin", "rt_ironing", "rt_bathtub", "rt_toilet", "rt_radio", "pet_catbed", "pet_dogbed", "pet_bowl0", "pet_bowl1", "pet_bowl2", "pet_bowl3",
		"pet_ball", "pet_mouse", "pet_bone", "pet_cattree", "pet_doghouse", "pet_litter"]


## Räume der Stadtbewohner: Möbel [Sprite, x, y], feste Flächen, Position des Bewohners und Bodenfarbe.
const ROOMS := {
	"rosa": {"items": [["pl_bookcase", 12, 22], ["pl_plant_tall", 50, 36], ["pl_sofa_red", 186, 38],
			["pl_pot_flower", 234, 52], ["table", 108, 98], ["pl_chair_green", 150, 96], ["pl_armchair", 196, 108],
			["plant_big", 18, 128], ["lamp", 176, 92], ["pl_stool", 60, 120]],
		"wall": [["pl_pic1", 92, 14], ["pl_pic2", 146, 14]], "deco": [["pl_rug_carpet", 104, 86]],
		"npc": Vector2(84, 122), "floor": Color(0.62, 0.42, 0.30), "wall_col": Color(0.80, 0.55, 0.55), "title": "Rosa"},
	"bruno": {"items": [["fridge", 12, 18], ["counter", 32, 30], ["stove", 48, 30], ["counter_sink", 66, 30],
			["counter", 82, 30], ["pl_bookcase", 170, 22], ["pl_plant_tall", 210, 36], ["pl_table_big", 36, 96],
			["pl_chair_green", 18, 98], ["pl_chair_green", 86, 98], ["plant_small", 222, 132], ["lamp", 222, 92]],
		"wall": [["pl_pic2", 116, 16]], "deco": [["pl_rug_teal", 160, 110]],
		"npc": Vector2(150, 112), "floor": Color(0.78, 0.62, 0.40), "wall_col": Color(0.95, 0.85, 0.65), "title": "Bruno"},
	"tom": {"items": [["shelf4", 12, 18], ["shelf3", 52, 18], ["wardrobe", 176, 18], ["dresser", 212, 22],
			["workbench", 36, 100], ["pl_stool", 90, 112], ["lamp", 222, 98], ["plant_small", 222, 140],
			["pl_armchair_side", 18, 128]],
		"wall": [["pl_pic1", 112, 14]], "deco": [["rug_red", 150, 112]],
		"npc": Vector2(150, 116), "floor": Color(0.66, 0.48, 0.30), "wall_col": Color(0.70, 0.78, 0.62), "title": "Tom"},
	"fiona": {"items": [["pl_bookcase", 12, 22], ["pl_nightstand", 168, 44], ["pl_bed_green", 188, 26],
			["pl_nightstand", 220, 44], ["pl_table_big", 50, 96], ["pl_chair_green", 32, 98], ["palm", 20, 130],
			["pl_pot_green", 238, 150], ["lamp", 140, 96], ["pl_pot_flower", 60, 88]],
		"wall": [["pl_pic2", 110, 14]], "deco": [["pl_rug_teal", 112, 126]],
		"npc": Vector2(126, 118), "floor": Color(0.58, 0.46, 0.34), "wall_col": Color(0.62, 0.78, 0.86), "title": "Fiona"},
	"tina": {"items": [["shelf1", 12, 18], ["pl_plant_tall", 50, 36], ["pl_sofa_back", 184, 132], ["pl_sofa_side", 226, 84],
			["pl_armchair", 150, 96], ["pl_bookcase", 206, 22], ["plant_big", 18, 118], ["lamp", 100, 92],
			["pl_pot_flower", 184, 118]],
		"wall": [["pl_pic1", 112, 14], ["pl_pic2", 150, 14]], "deco": [["pl_rug_carpet", 176, 92]],
		"npc": Vector2(110, 110), "floor": Color(0.74, 0.54, 0.38), "wall_col": Color(0.78, 0.70, 0.88), "title": "Tina"},
}

# Möbel, die keine feste Fläche haben (der Spieler läuft davor/darüber)
const NO_BLOCK := ["pl_pot_flower", "pl_pot_green"]

# ---------------------------------------------------------------- Eigenes Haus einrichten
const FLOOR_DECO := ["rug_red", "rug_blue", "bathmat", "pl_rug_teal", "pl_rug_carpet", "pet_catbed", "pet_dogbed",
		"pet_bowl0", "pet_bowl1", "pet_bowl2", "pet_bowl3", "pet_ball", "pet_mouse", "pet_bone", "rt_rug_round", "rt_rug_round_green",
		"rt_rug_big", "rt_rug_big_green", "rt_rug_long", "rt_rug_long_green", "rt_petbed"]
const WALL_DECO := ["painting", "pl_pic1", "pl_pic2", "mirror", "pl_curtain_win", "window", "curtain"]
## Diese Möbel leuchten abends von selbst (zweites Bild aus dem Retro-Paket)
const NIGHT_ON := ["rt_lamp", "rt_lamp_small", "rt_stove"]
## Diese Möbel braucht man - sie lassen sich verschieben, aber nicht einlagern
const KEEP := ["bed_white", "stove", "fridge"]
const SPOT_MAP := {
	"stove": ["stove", "Herd - Kochen"], "counter_sink": ["sink", "Waschbecken"], "basin": ["sink", "Waschbecken"],
	"fridge": ["fridge", "Kühlschrank - Essen"], "fireplace": ["fire", "Kamin"],
	"shelf1": ["books", "Bücherregal"], "shelf2": ["books", "Bücherregal"], "shelf3": ["books", "Bücherregal"],
	"shelf4": ["books", "Bücherregal"], "pl_bookcase": ["books", "Bücherregal"],
	"tub": ["tub", "Badewanne - Baden"], "toilet": ["toilet", "Toilette"],
	"dresser": ["mirror", "Spiegel - Aussehen ändern"], "mirror": ["mirror", "Spiegel - Aussehen ändern"],
	"bed_white": ["bed", "Bett - Schlafen"], "bed_teal": ["bed", "Bett - Schlafen"], "pl_bed_blue": ["bed", "Bett - Schlafen"],
	"pl_bed_green": ["bed", "Bett - Schlafen"], "workbench": ["build", "Werkbank - Bauen"],
	"weaponrack": ["rack", "Waffenständer - Waffen lagern"],
	"lagertruhe": ["vault", "Lagertruhe - alles lagern (unendlich)"],
}
## Bei Tom (Tischlerei) bestellbar: [Sprite, Name, Münzen, Holz]
const FURN_SHOP := [
	["plant_small", "Topfpflanze", 15, 0], ["pl_pot_flower", "Blumentopf", 15, 0], ["pl_pot_green", "Kräutertopf", 15, 0],
	["plant_big", "Große Pflanze", 30, 0], ["pl_plant_tall", "Palmlilie", 35, 0], ["palm", "Zimmerpalme", 40, 0],
	["lamp", "Stehlampe", 35, 2], ["pl_stool", "Hocker", 20, 3], ["pl_chair_green", "Stuhl", 30, 4],
	["pl_nightstand", "Nachttisch", 35, 5], ["table", "Tisch", 50, 8], ["pl_table_big", "Esstisch", 80, 12],
	["chairs", "Stuhlreihe", 60, 8], ["bench", "Bank", 50, 8], ["pl_armchair", "Sessel", 70, 4],
	["pl_armchair_side", "Ohrensessel", 70, 4], ["sofa_grey", "Graues Sofa", 110, 6], ["sofa_brown", "Braunes Sofa", 110, 6],
	["pl_sofa_red", "Rotes Sofa", 130, 6], ["pl_sofa_back", "Rotes Sofa (Rücken)", 130, 6], ["pl_sofa_side", "Rotes Sofa (Seite)", 130, 6],
	["shelf1", "Regal", 60, 10], ["shelf2", "Vorratsregal", 60, 10], ["shelf3", "Weinregal", 70, 10], ["shelf4", "Bücherbord", 70, 10],
	["pl_bookcase", "Bücherschrank", 90, 14], ["wardrobe", "Kleiderschrank", 90, 14], ["dresser", "Frisierkommode", 80, 10],
	["workbench", "Werkbank", 90, 16], ["bed_teal", "Türkises Bett", 120, 12], ["pl_bed_blue", "Doppelbett", 180, 16],
	["pl_bed_green", "Grünes Bett", 120, 12], ["counter", "Küchenzeile", 40, 6], ["counter_sink", "Spüle", 50, 6],
	["fireplace", "Kamin", 150, 0], ["rug_red", "Roter Teppich", 45, 0], ["rug_blue", "Blauer Teppich", 45, 0],
	["pl_rug_teal", "Kleiner Teppich", 30, 0], ["pl_rug_carpet", "Perserteppich", 70, 0], ["bathmat", "Badematte", 15, 0],
	["painting", "Landschaftsbild", 40, 0], ["pl_pic1", "Bild: Hütte", 35, 0], ["pl_pic2", "Bild: Blumen", 35, 0],
	["mirror", "Spiegel", 50, 0], ["pl_curtain_win", "Gardinenfenster", 40, 2], ["window", "Fenster", 40, 0], ["curtain", "Vorhang", 25, 0],
	# Retro-Einrichtung
	["rt_sofa", "Retro-Sofa", 120, 6], ["rt_sofa_green", "Retro-Sofa Oliv", 120, 6], ["rt_sofa_cushion", "Kuschelsofa", 140, 6],
	["rt_sofa_cushion_green", "Kuschelsofa Oliv", 140, 6], ["rt_sofa_side", "Sofa (Seite)", 120, 6], ["rt_sofa_side_green", "Sofa Oliv (Seite)", 120, 6],
	["rt_armchair", "Clubsessel", 80, 5], ["rt_armchair_green", "Clubsessel Oliv", 80, 5], ["rt_armchair_side", "Sessel (Seite)", 75, 5],
	["rt_armchair_side_green", "Sessel Oliv (Seite)", 75, 5], ["rt_coffeetable", "Couchtisch", 45, 5], ["rt_table_round", "Bistrotisch", 40, 4],
	["rt_desk", "Langer Tisch", 70, 8], ["rt_desk_green", "Tisch mit Decke", 75, 8], ["rt_chair", "Holzstuhl", 25, 4], ["rt_chair_white", "Weißer Stuhl", 25, 4],
	["rt_stool", "Barhocker", 20, 3], ["rt_nightstand", "Beistelltisch", 30, 5], ["rt_cabinet", "Kommode", 50, 6], ["rt_cabinet_tall", "Schmaler Schrank", 40, 6],
	["rt_dresser", "Schubladenschrank", 55, 7], ["rt_bookcase", "Großes Bücherregal", 110, 10], ["rt_bookcase_big", "Bibliotheksschrank", 140, 10],
	["rt_tvshelf", "Plattenregal", 60, 8], ["rt_radio", "Plattenspieler", 90, 6], ["rt_clock", "Standuhr", 120, 5], ["rt_coatrack", "Garderobe", 30, 3],
	["rt_lamp", "Retro-Stehlampe", 45, 3], ["rt_lamp_small", "Tischlampe", 25, 3], ["rt_mirror", "Standspiegel", 55, 4], ["rt_plant", "Bonsai", 20, 3],
	["rt_stove", "Holzofen", 130, 6], ["rt_kitchen", "Retro-Küchenzeile", 220, 10], ["rt_oven", "Retro-Herd", 110, 8], ["rt_fridge", "Retro-Kühlschrank", 120, 8],
	["rt_basin", "Waschbecken", 50, 4], ["rt_bathtub", "Retro-Badewanne", 140, 6], ["rt_toilet", "Toilette", 60, 5], ["rt_ironing", "Bügelbrett", 25, 3],
	["rt_rug_big", "Rautenteppich", 70, 0], ["rt_rug_big_green", "Olivteppich", 70, 0], ["rt_rug_long", "Langer Teppich", 65, 0],
	["rt_rug_long_green", "Langer Olivteppich", 65, 0], ["rt_rug_round", "Runder Teppich", 35, 0], ["rt_rug_round_green", "Runder Olivteppich", 35, 0],
	["rt_petbed", "Haustierkörbchen", 40, 0],
	["weaponrack", "Waffenständer", 80, 8],
	# Für Katzen und Hunde
	["pet_catbed", "Katzenbett", 45, 0], ["pet_dogbed", "Hundebett", 55, 0], ["pet_cattree", "Kratzbaum", 90, 5],
	["pet_doghouse", "Hundehütte", 110, 8], ["pet_litter", "Katzenklo", 30, 4], ["pet_bowl0", "Napf (grün)", 15, 0],
	["pet_bowl1", "Napf (blau)", 15, 0], ["pet_bowl2", "Napf (lila)", 15, 0], ["pet_bowl3", "Napf (rot)", 15, 0],
	["pet_ball", "Spielball", 10, 0], ["pet_mouse", "Spielmaus", 15, 0], ["pet_bone", "Kauknochen", 15, 0],
]
const FLOORS := [["Holzdielen", Color(0.70, 0.50, 0.30)], ["Dunkles Holz", Color(0.46, 0.31, 0.19)],
	["Kirschholz", Color(0.66, 0.36, 0.26)], ["Helle Fliesen", Color(0.86, 0.84, 0.78)],
	["Blauer Teppich", Color(0.44, 0.54, 0.74)], ["Grüner Teppich", Color(0.44, 0.6, 0.42)], ["Steinboden", Color(0.6, 0.58, 0.55)],
	["Parkett", Color(0.85, 0.7, 0.5), "parkett"], ["Eichendielen", Color(0.7, 0.45, 0.3), "planks"], ["Landhausdielen", Color(0.78, 0.52, 0.35), "dielen"],
	["Ahorn hell", Color(0.92, 0.8, 0.64), "hell"], ["Terrakotta", Color(0.8, 0.4, 0.15), "terrakotta"], ["Olivteppich", Color(0.47, 0.42, 0.1), "olive"]]
const WALLS := [["Creme", Color(0.93, 0.85, 0.7)], ["Mint", Color(0.72, 0.87, 0.77)], ["Rosa", Color(0.92, 0.72, 0.74)],
	["Himmelblau", Color(0.7, 0.82, 0.93)], ["Lavendel", Color(0.8, 0.74, 0.91)], ["Holzvertäfelung", Color(0.62, 0.43, 0.27)],
	["Sonnengelb", Color(0.96, 0.86, 0.5)]]
## Haustür: verschiebbar entlang der unteren Wand (linke Kante der 56 px breiten Öffnung)
var door_x := 112.0
var win_v2 := false


func door_zone() -> Rect2:
	return Rect2(door_x - 12.0, RH - 34, 80, 34)


## Gedrehte (Teppiche) oder gespiegelte (andere Möbel) Bilder, einmal erzeugt und gemerkt
func _tx(nm: String, r: int = 0) -> Texture2D:
	if r == 0 or not tex.has(nm):
		return tex.get(nm)
	var key := "%s@%d" % [nm, r]
	if not tex.has(key):
		var img: Image = (tex[nm] as Texture2D).get_image()
		if FLOOR_DECO.has(nm):
			for i in r:
				img.rotate_90(CLOCKWISE)
		else:
			img.flip_x()
		tex[key] = ImageTexture.create_from_image(img)
	return tex[key]


func max_rot(nm: String) -> int:
	if FLOOR_DECO.has(nm):
		return 4
	if WALL_DECO.has(nm) or nm == "_door":
		return 1
	return 2


func rotate_held() -> bool:
	if held.is_empty() or max_rot(str(held["n"])) <= 1:
		return false
	held["r"] = (int(held.get("r", 0)) + 1) % max_rot(str(held["n"]))
	return true
const DIVIDERS := [Rect2(288, 48, 8, 112), Rect2(336, 112, 112, 8)]

var home_list: Array = []
var floor_items: Array = []
var wall_items: Array = []
var furn_inv: Dictionary = {}
var floor_i := 0
var wall_i := 0
var held: Dictionary = {}
# Hauskatze: schläft, putzt sich und springt ab und zu woandershin
var cat := {"p": Vector2(180, 130), "to": Vector2(180, 130), "st": "idle", "t": 0.0, "wait": 4.0, "prog": 0.0,
	"from": Vector2.ZERO, "flip": false}
var cat_tex: Array = []
var glint_tex: Texture2D
var drops: Array = []
const PLANTS := ["plant_big", "plant_small", "palm", "pl_plant_tall", "pl_pot_flower", "pl_pot_green"]
var hover_k := -1


func setup(game) -> void:
	g = game
	for n in SPRITES:
		tex[n] = load("res://assets/interior/%s.png" % n)
	cat_tex = [load("res://assets/cats/classic_idle.png"), load("res://assets/cats/classic_jump.png")]
	glint_tex = load("res://assets/sunnyside/vfx_spr_deco_glint_01_strip6.png")
	set_mode("home")


func set_mode(m: String) -> void:
	mode = m
	items = []
	blocks = []
	spots = []
	hint = ""
	if m == "home":
		rw = RW
		rh = RH
		_build_home()
	else:
		rw = 256.0
		rh = 176.0
		_build_npc(m)


func _build_npc(id: String) -> void:
	var room: Dictionary = ROOMS[id]
	var list: Array = room["items"]
	for e in list:
		var nm: String = e[0]
		var t: Texture2D = tex[nm]
		var p := Vector2(float(e[1]), float(e[2]))
		items.append({"t": t, "p": p, "y": p.y + t.get_height(), "n": nm})
	blocks = [Rect2(0, 0, rw, 52)]
	for it in items:
		if NO_BLOCK.has(str(it["n"])):
			continue
		var it_t: Texture2D = it["t"]
		var ip: Vector2 = it["p"]
		var fh := minf(float(it_t.get_height()) * 0.35, 12.0)
		blocks.append(Rect2(ip.x + 1.0, ip.y + it_t.get_height() - fh, it_t.get_width() - 2.0, fh))
	var np: Vector2 = room["npc"]
	var away: bool = g.folk != null and g.folk.is_out(id)
	if not away:
		items.append({"npc": id, "p": np, "y": np.y})
	var hair: String = g.town.NPCS[id]["hair"]
	if not npc_tex.has(hair):
		npc_tex[hair] = load("res://assets/sunnyside/hd/player_%s_idle.png" % hair)
	var nm2: String = g.town.NPCS[id]["name"]
	if not away:
		spots.append([Rect2(np.x - 26.0, np.y - 14.0, 52.0, 40.0), "talk:" + id, "Mit %s sprechen" % nm2])
	if id == "tom":
		spots.append([Rect2(36, 104, 47, 24), "build", "Werkbank - Bauen"])
	for it in items:
		if str(it.get("n", "")) == "pl_bookcase":
			var bp: Vector2 = it["p"]
			spots.append([Rect2(bp.x, bp.y + 10.0, 33.0, 35.0), "books", "Bücherregal"])
	spots.append([Rect2(rw * 0.5 - 28.0, rh - 18.0, 56.0, 24.0), "exit", "Nach draußen"])


func spawn_npc_room() -> Vector2:
	return ORIGIN + Vector2(rw * 0.5, rh - 22.0)


func default_home() -> Array:
	var l: Array = [
		["fridge", 8, 18], ["counter", 26, 30], ["stove", 42, 30], ["counter_sink", 60, 30], ["counter", 76, 30],
		["fireplace", 150, 12], ["shelf1", 192, 18], ["shelf3", 232, 18], ["palm", 266, 20],
		["table", 30, 100], ["sofa_grey", 158, 98], ["lamp", 212, 84], ["plant_big", 252, 108],
		["plant_small", 100, 196], ["shelf4", 20, 196],
		["basin", 306, 18], ["toilet", 336, 30], ["tub", 392, 26],
		["wardrobe", 300, 150], ["dresser", 336, 150], ["lamp", 372, 150], ["bed_white", 392, 148],
		["plant_big", 424, 206],
		["rug_red", 150, 106], ["rug_blue", 350, 192], ["bathmat", 340, 70], ["painting", 66, 8],
	]
	var out: Array = []
	for e in l:
		out.append({"n": e[0], "x": float(e[1]), "y": float(e[2])})
	return out


func _build_home() -> void:
	if home_list.is_empty():
		home_list = default_home()
	var has_vault := false
	for he in home_list:
		if he["n"] == "lagertruhe":
			has_vault = true
	if not has_vault:
		home_list.append({"n": "lagertruhe", "x": 188.0, "y": 186.0})
	if not win_v2:
		# alte Spielstände: feste Fenster werden zu verschiebbaren Wandteilen
		win_v2 = true
		home_list.append({"n": "window", "x": 112.0, "y": 8.0})
		home_list.append({"n": "curtain", "x": 105.0, "y": 4.0})
		home_list.append({"n": "window", "x": 350.0, "y": 6.0})
	items = []
	floor_items = []
	wall_items = []
	for k in home_list.size():
		var e: Dictionary = home_list[k]
		var nm: String = e["n"]
		if not tex.has(nm):
			continue
		var rr := int(e.get("r", 0))
		var t: Texture2D = _tx(nm, rr)
		var p := Vector2(float(e["x"]), float(e["y"]))
		if FLOOR_DECO.has(nm):
			floor_items.append({"t": t, "p": p, "n": nm, "k": k, "r": rr})
		elif WALL_DECO.has(nm):
			wall_items.append({"t": t, "p": p, "n": nm, "k": k, "r": rr})
		else:
			items.append({"t": t, "p": p, "y": p.y + t.get_height(), "n": nm, "k": k, "r": rr})
	blocks = [Rect2(0, 0, RW, 58)]
	for d in DIVIDERS:
		blocks.append(d)
	for it in items:
		if NO_BLOCK.has(str(it["n"])):
			continue
		blocks.append(_foot(str(it["n"]), it["p"], int(it.get("r", 0))))
	spots = []
	for it in items + wall_items:
		var nm2: String = it["n"]
		if SPOT_MAP.has(nm2):
			var tt: Texture2D = it["t"]
			var sd: Array = SPOT_MAP[nm2]
			spots.append([Rect2(it["p"], tt.get_size()), sd[0], sd[1]])
	spots.append([Rect2(door_x, 232, 56, 24), "exit", "Nach draußen"])


## Standfläche eines Möbelstücks (unterer Teil des Bildes)
func _foot(nm: String, p: Vector2, r: int = 0) -> Rect2:
	var t: Texture2D = _tx(nm, r)
	var fh := minf(float(t.get_height()) * 0.35, 12.0)
	return Rect2(p.x + 1.0, p.y + t.get_height() - fh, t.get_width() - 2.0, fh)


func rebuild_home() -> void:
	if mode == "home":
		items = []
		_build_home()


# ---- Einrichten (Bearbeiten-Modus) ----

func item_at(lp: Vector2) -> int:
	var best := -1
	var by := -9999.0
	for it in items:
		if it.has("cat"):
			continue
		var t: Texture2D = it["t"]
		if Rect2(it["p"], t.get_size()).has_point(lp) and float(it["y"]) > by:
			by = float(it["y"])
			best = int(it["k"])
	if best >= 0:
		return best
	for it in wall_items + floor_items:
		var t2: Texture2D = it["t"]
		if Rect2(it["p"], t2.get_size()).has_point(lp):
			return int(it["k"])
	return -1


func can_place(nm: String, p: Vector2, r: int = 0) -> bool:
	if nm == "_door":
		var dz := Rect2(p.x - 12.0, RH - 34, 80, 34)
		if p.x < 8.0 or p.x + 56.0 > RW - 8.0:
			return false
		for it0 in items:
			if it0.has("cat") or NO_BLOCK.has(str(it0["n"])):
				continue
			if dz.intersects(_foot(str(it0["n"]), it0["p"], int(it0.get("r", 0)))):
				return false
		return true
	var t: Texture2D = _tx(nm, r)
	var sz := t.get_size()
	if p.x < 2.0 or p.x + sz.x > RW - 2.0:
		return false
	if WALL_DECO.has(nm):
		return p.y >= 2.0 and p.y + sz.y <= 46.0
	if FLOOR_DECO.has(nm):
		return p.y >= 50.0 and p.y + sz.y <= RH - 2.0 and not Rect2(p, sz).intersects(door_zone().grow(-6.0))
	var f := _foot(nm, p, r)
	if p.y + sz.y < 46.0 or p.y + sz.y > RH - 2.0:
		return false
	if f.intersects(door_zone()):
		return false
	for d in DIVIDERS:
		if f.intersects(d):
			return false
	for it in items:
		if it.has("cat") or NO_BLOCK.has(str(it["n"])) or NO_BLOCK.has(nm):
			continue
		if f.intersects(_foot(str(it["n"]), it["p"], int(it.get("r", 0)))):
			return false
	return true


func edit_pos(world: Vector2) -> Vector2:
	if held.is_empty():
		return Vector2.ZERO
	if str(held["n"]) == "_door":
		return Vector2(roundf((world.x - ORIGIN.x - 28.0) / 8.0) * 8.0, RH - 16.0)
	var t: Texture2D = _tx(str(held["n"]), int(held.get("r", 0)))
	var lp := world - ORIGIN - Vector2(t.get_width() * 0.5, t.get_height() - 4.0)
	if WALL_DECO.has(str(held["n"])):
		lp = world - ORIGIN - t.get_size() * 0.5
	return Vector2(roundf(lp.x / 2.0) * 2.0, roundf(lp.y / 2.0) * 2.0)


## Klick in den Raum: Möbel aufnehmen oder abstellen. Gibt eine Meldung zurück.
func edit_click(world: Vector2) -> String:
	if held.is_empty():
		var lp := world - ORIGIN
		if Rect2(door_x, RH - 18.0, 56.0, 26.0).has_point(lp):
			held = {"n": "_door", "ox": door_x, "oy": 0.0, "new": false, "r": 0}
			return "pick"
		var k := item_at(lp)
		if k < 0:
			return ""
		var e: Dictionary = home_list[k]
		held = {"n": e["n"], "ox": e["x"], "oy": e["y"], "new": false, "r": int(e.get("r", 0))}
		home_list.remove_at(k)
		rebuild_home()
		return "pick"
	var nm: String = held["n"]
	var p := edit_pos(world)
	var hr := int(held.get("r", 0))
	if not can_place(nm, p, hr):
		return "nope"
	if nm == "_door":
		door_x = p.x
		held = {}
		rebuild_home()
		return "place"
	home_list.append({"n": nm, "x": p.x, "y": p.y, "r": hr})
	held = {}
	rebuild_home()
	return "place"


func edit_cancel() -> void:
	if held.is_empty():
		return
	if str(held["n"]) == "_door":
		pass
	elif bool(held["new"]):
		furn_inv[held["n"]] = int(furn_inv.get(held["n"], 0)) + 1
	else:
		home_list.append({"n": held["n"], "x": held["ox"], "y": held["oy"], "r": int(held.get("r", 0))})
	held = {}
	rebuild_home()


## Gehaltenes Möbelstück ins Lager legen
func edit_store() -> bool:
	if held.is_empty() or KEEP.has(str(held["n"])) or str(held["n"]) == "_door":
		return false
	furn_inv[held["n"]] = int(furn_inv.get(held["n"], 0)) + 1
	held = {}
	return true


func take_from_store(nm: String) -> bool:
	if int(furn_inv.get(nm, 0)) <= 0:
		return false
	edit_cancel()
	furn_inv[nm] = int(furn_inv[nm]) - 1
	if int(furn_inv[nm]) <= 0:
		furn_inv.erase(nm)
	held = {"n": nm, "ox": 0.0, "oy": 0.0, "new": true, "r": 0}
	return true


func store_list() -> Array:
	var out: Array = []
	for e in FURN_SHOP:
		if int(furn_inv.get(e[0], 0)) > 0:
			out.append(e[0])
	for k in furn_inv.keys():
		if not out.has(k) and int(furn_inv[k]) > 0:
			out.append(k)
	return out


func center() -> Vector2:
	return ORIGIN + Vector2(rw * 0.5, rh * 0.5 + 6.0)


func spawn() -> Vector2:
	if mode != "home":
		return spawn_npc_room()
	return ORIGIN + Vector2(door_x + 28.0, 236.0)


func blocked(p: Vector2) -> bool:
	var f := Rect2(p - ORIGIN - Vector2(4.0, 3.0), Vector2(8.0, 4.0))
	if f.position.x < 4.0 or f.end.x > rw - 4.0 or f.end.y > rh + 6.0 or f.position.y < 0.0:
		return true
	for b in blocks:
		var r: Rect2 = b
		if r.intersects(f):
			return true
	return false


func _update_cat(dt: float) -> void:
	if mode != "home":
		return
	cat["t"] = float(cat["t"]) + dt
	if cat["st"] == "idle":
		cat["wait"] = float(cat["wait"]) - dt
		var cp: Vector2 = cat["p"]
		if float(cat["wait"]) <= 0.0 or cp.distance_to(g.player - ORIGIN) < 14.0:
			for tries in 8:
				var nt := cp + Vector2(randf_range(-60.0, 60.0), randf_range(-30.0, 30.0))
				if not blocked(ORIGIN + nt) and nt.distance_to(g.player - ORIGIN) > 30.0:
					cat["from"] = cp
					cat["to"] = nt
					cat["st"] = "jump"
					cat["prog"] = 0.0
					cat["flip"] = nt.x < cp.x
					break
			cat["wait"] = randf_range(5.0, 14.0)
	else:
		cat["prog"] = float(cat["prog"]) + dt / 1.1
		cat["p"] = (cat["from"] as Vector2).lerp(cat["to"], minf(float(cat["prog"]), 1.0))
		if float(cat["prog"]) >= 1.0:
			cat["st"] = "idle"
	for it in items:
		if it.has("cat"):
			it["p"] = cat["p"]
			it["y"] = (cat["p"] as Vector2).y
	for n in range(drops.size() - 1, -1, -1):
		drops[n]["t"] = float(drops[n]["t"]) + dt
		if float(drops[n]["t"]) > 0.6:
			drops.remove_at(n)


func _near_spot() -> int:
	var lp: Vector2 = g.player - ORIGIN
	var best := -1
	var bd := 9999.0
	for n in spots.size():
		var r: Rect2 = spots[n][0]
		var c := r.get_center()
		var grown := r.grow(10.0)
		if grown.has_point(lp):
			var d: float = lp.distance_to(c)
			if d < bd:
				bd = d
				best = n
	return best


func update() -> void:
	_update_cat(g.get_process_delta_time())
	var n := _near_spot()
	hint = ""
	if n >= 0:
		hint = "E - %s" % str(spots[n][2])
	elif mode == "home":
		hint = "R - Haus einrichten"


func interact() -> void:
	var n := _near_spot()
	if n < 0:
		return
	var id: String = spots[n][1]
	if id.begins_with("talk:"):
		g.talk(id.substr(5))
	elif id == "build":
		g.open_build_menu()
	elif id == "vault":
		g.menu_open = true
		g.menu_page = "vault"
		g.vlt.sel = 0
		g._play("menu", -4.0)
	elif id == "rack":
		g.menu_open = true
		g.menu_page = "held"
		g._play("menu", -4.0)
	elif id == "exit":
		g.leave_house()
	elif id == "stove":
		g.menu_open = true
		g.menu_page = "cooking"
		g.menu_sel = 0
		g.cook_msg = ""
		g._play("menu", -4.0)
	elif id == "fridge":
		g._eat()
	elif id == "sink":
		g._say("Hände gewaschen - schön frisch!")
		g._play("harvest", -10.0)
	elif id == "fire":
		g._say("Das Feuer knistert - gemütlich warm hier")
	elif id == "books":
		g._say(str(TIPS[tip_i % TIPS.size()]))
		tip_i += 1
	elif id == "toilet":
		g._say("Das stille Örtchen. Mehr gibt es dazu nicht zu sagen.")
	elif id == "tub":
		if bath_day == g.day:
			g._say("Du hast heute schon gebadet")
			g._play("nope", -6.0)
		else:
			bath_day = g.day
			g.eat_buff = maxf(g.eat_buff, 120.0)
			g._say("Schön warm gebadet: 120 s schneller!")
			g._play("hatch", -4.0)
	elif id == "mirror":
		g.menu_open = true
		g.menu_page = "look"
		g.menu_sel = maxi(0, g.HAIRS.find(g.hair))
		g._play("menu", -4.0)
	elif id == "bed":
		g.sleep_in_bed()


# ---------------------------------------------------------------- Zeichnen

func _r(x: float, y: float, w: float, h: float) -> Rect2:
	return Rect2(ORIGIN + Vector2(x, y), Vector2(w, h))


func draw_back() -> void:
	if mode != "home":
		_draw_back_npc()
		return
	# Dunkler Hintergrund rund um den Raum
	g.draw_rect(Rect2(ORIGIN - Vector2(400, 300), Vector2(RW + 800, RH + 600)), Color(0.07, 0.05, 0.05))
	var fc: Color = FLOORS[floor_i][1]
	if (FLOORS[floor_i] as Array).size() > 2:
		var ftex: Texture2D = tex.get("floor_" + str(FLOORS[floor_i][2]))
		if ftex == null:
			ftex = load("res://assets/interior/floor_%s.png" % FLOORS[floor_i][2])
			tex["floor_" + str(FLOORS[floor_i][2])] = ftex
		for row in range(3, 16):
			for col in 28:
				if col >= 18 and row < 7:
					continue
				g.draw_texture_rect_region(ftex, _r(float(col) * 16.0, float(row) * 16.0, 16, 16), Rect2((col % 2) * 16, (row % 2) * 16, 16, 16))
	var tiles := floor_i == 3 or floor_i == 6
	var carpet := floor_i == 4 or floor_i == 5
	for row in range(3, 16 if (FLOORS[floor_i] as Array).size() <= 2 else 3):
		var y := float(row) * 16.0
		for col in 28:
			if col >= 18 and row < 7:
				continue
			var x := float(col) * 16.0
			var shade := 0.0
			if (row + col) % 3 == 0:
				shade = 0.04
			elif (row * 7 + col) % 5 == 0:
				shade = -0.03
			if tiles:
				shade = 0.04 if (row + col) % 2 == 0 else -0.02
			elif carpet:
				shade = 0.015 if (row * 3 + col) % 4 == 0 else 0.0
			g.draw_rect(_r(x, y, 16, 16), Color(fc.r + shade, fc.g + shade, fc.b + shade))
			if tiles:
				g.draw_rect(_r(x, y + 15, 16, 1), fc.darkened(0.25))
				g.draw_rect(_r(x + 15, y, 1, 16), fc.darkened(0.25))
			elif not carpet:
				g.draw_rect(_r(x, y + 15, 16, 1), fc.darkened(0.4))
				g.draw_rect(_r(x + (7.0 if row % 2 == 0 else 0.0), y, 1, 15), fc.darkened(0.3))
	# Bad: helle Fliesen
	for row in range(3, 7):
		for col in range(18, 28):
			var chk := (row + col) % 2 == 0
			g.draw_rect(_r(col * 16.0, row * 16.0, 16, 16), Color(0.82, 0.93, 0.95) if chk else Color(0.7, 0.86, 0.9))
	# Rueckwand
	var wcl: Color = WALLS[wall_i][1]
	for col in 28:
		var bath := col >= 18
		var wc := Color(0.62, 0.84, 0.88) if bath else wcl
		var wc2 := Color(0.56, 0.78, 0.82) if bath else wcl.darkened(0.06)
		g.draw_rect(_r(col * 16.0, 0, 16, 34), wc if col % 2 == 0 else wc2)
		if not bath and wall_i == 5:
			for vx in 4:
				g.draw_rect(_r(col * 16.0 + vx * 4.0, 2, 1, 32), wcl.darkened(0.22))
		g.draw_rect(_r(col * 16.0, 34, 16, 14), Color(0.55, 0.37, 0.22) if not bath else Color(0.85, 0.95, 0.97))
		g.draw_rect(_r(col * 16.0, 34, 16, 2), Color(0.72, 0.52, 0.32) if not bath else Color(1, 1, 1))
		g.draw_rect(_r(col * 16.0, 46, 16, 2), Color(0.3, 0.2, 0.12) if not bath else Color(0.5, 0.7, 0.75))
	g.draw_rect(_r(0, 0, RW, 3), Color(0.35, 0.22, 0.13))
	# Seitenwaende
	g.draw_rect(_r(-8, 0, 8, RH + 8), Color(0.35, 0.22, 0.13))
	g.draw_rect(_r(RW, 0, 8, RH + 8), Color(0.35, 0.22, 0.13))
	g.draw_rect(_r(0, RH, door_x, 8), Color(0.35, 0.22, 0.13))
	g.draw_rect(_r(door_x + 56.0, RH, RW - door_x - 56.0, 8), Color(0.35, 0.22, 0.13))
	# Niedrige Trennwaende
	g.draw_rect(_r(288, 48, 8, 112), Color(0.5, 0.33, 0.2))
	g.draw_rect(_r(288, 48, 8, 3), Color(0.72, 0.52, 0.32))
	g.draw_rect(_r(336, 112, 112, 8), Color(0.5, 0.33, 0.2))
	g.draw_rect(_r(336, 112, 112, 3), Color(0.72, 0.52, 0.32))
	# Teppiche, Matten und Wandschmuck (verschiebbar)
	for it in floor_items:
		g.draw_texture(it["t"], ORIGIN + (it["p"] as Vector2))
	g.draw_texture(tex["doormat"], ORIGIN + Vector2(door_x + 15.0, 238))
	var wxs: Array = []
	for it in wall_items:
		if str(it["n"]) == "window":
			g.draw_texture(it["t"], ORIGIN + (it["p"] as Vector2))
			wxs.append((it["p"] as Vector2).x)
	for it in wall_items:
		if str(it["n"]) != "window":
			g.draw_texture(it["t"], ORIGIN + (it["p"] as Vector2))
	_window_rays(wxs, 26.0)
	g.draw_rect(_r(150, 52, 31, 22), Color(1.0, 0.6, 0.25, 0.10 + 0.04 * sin(float(Time.get_ticks_msec()) / 220.0)))


## Geburtstag: Luftballons an der Wand und eine Girlande
func _draw_birthday() -> void:
	if not g.BIRTHDAYS.has(mode) or not g.birthday_today(mode):
		return
	var cols := [Color(1.0, 0.4, 0.45), Color(0.45, 0.7, 1.0), Color(1.0, 0.85, 0.3), Color(0.6, 0.9, 0.5), Color(0.9, 0.55, 1.0)]
	# Girlande
	for k in 14:
		var x := 20.0 + float(k) * (rw - 40.0) / 13.0
		var y := 14.0 + sin(float(k) / 13.0 * PI) * 8.0
		g.draw_colored_polygon(PackedVector2Array([ORIGIN + Vector2(x - 4, y), ORIGIN + Vector2(x + 4, y), ORIGIN + Vector2(x, y + 7)]), cols[k % 5])
	g.draw_polyline(PackedVector2Array([ORIGIN + Vector2(16, 14), ORIGIN + Vector2(rw * 0.5, 22), ORIGIN + Vector2(rw - 16, 14)]), Color(0.4, 0.3, 0.25), 1.0)
	# Ballons
	for k in 5:
		var bx := 30.0 + float(k) * 22.0 + (rw - 170.0 if k > 2 else 0.0)
		var by := 34.0 + sin(g.anim_t * 1.5 + float(k)) * 2.0
		var c: Color = cols[k]
		var bp := ORIGIN + Vector2(bx, by)
		g.draw_line(bp + Vector2(0, 7), bp + Vector2(sin(g.anim_t + float(k)) * 2.0, 24), Color(0.9, 0.9, 0.9, 0.7), 1.0)
		g.draw_set_transform(bp, 0.0, Vector2(0.85, 1.0))
		g.draw_circle(Vector2.ZERO, 7.0, c.darkened(0.25))
		g.draw_circle(Vector2(-0.5, -0.5), 6.0, c)
		g.draw_circle(Vector2(-2.5, -2.5), 1.6, Color(1, 1, 1, 0.7))
		g.draw_set_transform(Vector2.ZERO)


func _draw_back_npc() -> void:
	var room: Dictionary = ROOMS[mode]
	var fl: Color = room["floor"]
	var wl: Color = room["wall_col"]
	g.draw_rect(Rect2(ORIGIN - Vector2(400, 300), Vector2(rw + 800, rh + 600)), Color(0.07, 0.05, 0.05))
	for row in range(3, int(rh / 16.0)):
		for col in int(rw / 16.0):
			var shade := 0.0
			if (row + col) % 3 == 0:
				shade = 0.04
			elif (row * 7 + col) % 5 == 0:
				shade = -0.03
			var x := col * 16.0
			var y := row * 16.0
			g.draw_rect(_r(x, y, 16, 16), Color(fl.r + shade, fl.g + shade, fl.b + shade))
			g.draw_rect(_r(x, y + 15, 16, 1), Color(0.42, 0.28, 0.16, 0.6))
			g.draw_rect(_r(x + (7.0 if row % 2 == 0 else 0.0), y, 1, 15), Color(0.5, 0.34, 0.2, 0.5))
	for col in int(rw / 16.0):
		g.draw_rect(_r(col * 16.0, 0, 16, 34), wl if col % 2 == 0 else wl.darkened(0.06))
		g.draw_rect(_r(col * 16.0, 34, 16, 14), Color(0.55, 0.37, 0.22))
		g.draw_rect(_r(col * 16.0, 34, 16, 2), Color(0.72, 0.52, 0.32))
		g.draw_rect(_r(col * 16.0, 46, 16, 2), Color(0.3, 0.2, 0.12))
	g.draw_rect(_r(0, 0, rw, 3), Color(0.35, 0.22, 0.13))
	g.draw_rect(_r(-8, 0, 8, rh + 8), Color(0.35, 0.22, 0.13))
	g.draw_rect(_r(rw, 0, 8, rh + 8), Color(0.35, 0.22, 0.13))
	g.draw_rect(_r(0, rh, rw * 0.5 - 28.0, 8), Color(0.35, 0.22, 0.13))
	g.draw_rect(_r(rw * 0.5 + 28.0, rh, rw * 0.5 - 28.0, 8), Color(0.35, 0.22, 0.13))
	var deco: Array = room["deco"]
	for d in deco:
		g.draw_texture(tex[str(d[0])], ORIGIN + Vector2(float(d[1]), float(d[2])))
	g.draw_texture(tex["doormat"], ORIGIN + Vector2(rw * 0.5 - 13.0, rh - 12.0))
	for wx in [rw * 0.5 - 62.0, rw * 0.5 + 38.0]:
		g.draw_texture(tex["window"], ORIGIN + Vector2(wx, 8))
	var wall: Array = room["wall"]
	for d in wall:
		g.draw_texture(tex[str(d[0])], ORIGIN + Vector2(float(d[1]), float(d[2])))
	_window_rays([rw * 0.5 - 62.0, rw * 0.5 + 38.0], 26.0)
	_draw_birthday()


# Tageslicht fällt schräg durch die Fenster, mit tanzendem Staub

func _window_rays(xs: Array, w: float) -> void:
	var dk: float = g.day_time / g.DAY_LENGTH
	var day := clampf(1.0 - absf(dk - 0.32) / 0.34, 0.0, 1.0)
	var warm := smoothstep(0.45, 0.62, dk)
	var col := Color(1.0, 0.95, 0.75).lerp(Color(1.0, 0.65, 0.35), warm)
	if day <= 0.02:
		return
	var tm := float(Time.get_ticks_msec()) / 1000.0
	var lean := 18.0 + 10.0 * warm
	for xv in xs:
		var x0: float = xv
		for k in 5:
			var f := float(k) / 5.0
			var y0 := 26.0
			var y1 := 112.0 - f * 30.0
			var pts := PackedVector2Array([ORIGIN + Vector2(x0 + 2.0, y0), ORIGIN + Vector2(x0 + w - 2.0, y0),
				ORIGIN + Vector2(x0 + w + lean - 2.0, y1), ORIGIN + Vector2(x0 + lean + 2.0, y1)])
			g.draw_colored_polygon(pts, Color(col.r, col.g, col.b, 0.045 * day))
		# Lichtfleck auf dem Boden
		g.draw_set_transform(ORIGIN + Vector2(x0 + w * 0.5 + lean, 108.0), 0.0, Vector2(1.0, 0.45))
		g.draw_circle(Vector2.ZERO, 20.0, Color(col.r, col.g, col.b, 0.11 * day))
		g.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		for m in 7:
			var ph := fmod(tm * 0.05 + float(m) * 0.137 + x0 * 0.01, 1.0)
			var mx := x0 + 4.0 + fmod(float(m) * 7.3, w - 6.0) + ph * lean + sin(tm * 0.8 + float(m)) * 2.0
			var my := 30.0 + ph * 70.0
			g.draw_rect(Rect2(ORIGIN + Vector2(mx, my), Vector2(1, 1)), Color(1.0, 0.97, 0.85, 0.55 * day * sin(ph * PI)))


func _draw_cat() -> void:
	var p: Vector2 = ORIGIN + (cat["p"] as Vector2)
	g.draw_set_transform(p.round(), 0.0, Vector2(1.0, 0.4))
	g.draw_circle(Vector2.ZERO, 6.0, Color(0, 0, 0, 0.2))
	var tex: Texture2D = cat_tex[0]
	var f := 0
	var z := 0.0
	if cat["st"] == "jump":
		tex = cat_tex[1]
		var prog: float = minf(float(cat["prog"]), 0.999)
		f = int(prog * 13.0)
		z = sin(prog * PI) * 5.0
	else:
		f = int(float(cat["t"]) * 3.0) % 7
	g.draw_set_transform((p + Vector2(0, -z)).round(), 0.0, Vector2(-1.0 if cat["flip"] else 1.0, 1.0))
	g.draw_texture_rect_region(tex, Rect2(-16, -29, 32, 32), Rect2(f * 32, 0, 32, 32))
	g.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if cat["st"] == "idle" and float(cat["wait"]) > 8.0:
		# schläft: kleine z
		var zt := fmod(float(cat["t"]) * 0.6, 1.0)
		var f2: Font = g.hud.world_font()
		g.draw_string(f2, p + Vector2(4.0 + zt * 4.0, -16.0 - zt * 10.0), "z", HORIZONTAL_ALIGNMENT_LEFT, -1, 8,
				Color(1, 1, 1, 0.8 * sin(zt * PI)))


func _lights_on() -> bool:
	var k: float = g.day_time / g.DAY_LENGTH
	return k > 0.68 or k < 0.08


## Kleine Animationen an Möbeln: Feuer, Dampf, Lampenschein, Blasen, Tropfen, Glitzern
func _animate_item(nm: String, o: Vector2, sz: Vector2) -> void:
	var tm := float(Time.get_ticks_msec()) / 1000.0
	match nm:
		"weaponrack":
			var st: Array = g.hero.stored
			for k in mini(st.size(), 3):
				var wc: Color = g.WEAPONS[st[k]]["col"]
				var bx := o.x + 12.0 + float(k) * 6.0
				g.draw_line(Vector2(bx, o.y + 9.0), Vector2(bx, o.y + 19.0), wc, 1.5)
				g.draw_line(Vector2(bx - 1.5, o.y + 18.0), Vector2(bx + 1.5, o.y + 18.0), Color(0.9, 0.8, 0.4), 1.0)
				if k == 0:
					g.draw_circle(Vector2(bx, o.y + 9.0), 1.2, Color(wc.r, wc.g, wc.b, 0.5 + 0.3 * sin(tm * 3.0)))
		"rt_lamp", "rt_lamp_small":
			if _lights_on():
				var lp := 0.85 + 0.15 * sin(tm * 2.1 + o.x)
				g.draw_circle(o + Vector2(sz.x * 0.5, 5), 14.0 * lp, Color(1.0, 0.85, 0.5, 0.10))
				g.draw_circle(o + Vector2(sz.x * 0.5, 5), 6.0, Color(1.0, 0.92, 0.6, 0.18 * lp))
		"rt_stove":
			if _lights_on():
				_fire(o + Vector2(7, 30), 10, 4.0, tm)
				g.draw_circle(o + Vector2(12, 30), 16.0, Color(1.0, 0.55, 0.2, 0.08 + 0.04 * sin(tm * 9.0)))
				if randf() < 0.05:
					g._puff(o + Vector2(12, 0), Color(0.7, 0.7, 0.72, 0.35), Vector2(randf_range(-3, 3), -14), 1.6, 2.0, 2.5)
		"rt_clock":
			# Pendel schwingt
			var sw := sin(tm * 3.1) * 3.0
			g.draw_line(o + Vector2(10.5, 25), o + Vector2(10.5 + sw, 36), Color(0.85, 0.7, 0.3), 1.0)
			g.draw_circle(o + Vector2(10.5 + sw, 37), 1.6, Color(0.95, 0.8, 0.35))
		"rt_radio":
			# Schallplatte dreht sich, Noten steigen auf
			var ang := tm * 4.0
			g.draw_line(o + Vector2(21, 5) - Vector2.from_angle(ang) * 3.0, o + Vector2(21, 5) + Vector2.from_angle(ang) * 3.0, Color(0.9, 0.9, 0.9, 0.5), 1.0)
			var nph := fmod(tm * 0.6 + o.x * 0.01, 1.0)
			var np := o + Vector2(20 + sin(nph * 6.0) * 3.0, -2 - nph * 14.0)
			var nc := Color(1.0, 0.85, 0.5, 1.0 - nph)
			g.draw_circle(np, 1.3, nc)
			g.draw_line(np + Vector2(1, 0), np + Vector2(1, -4), nc, 1.0)
			g.draw_line(np + Vector2(1, -4), np + Vector2(3, -3), nc, 1.0)
		"rt_bathtub":
			for k in 3:
				var bph := fmod(tm * 0.7 + float(k) * 0.33, 1.0)
				g.draw_circle(Vector2(o.x + 10.0 + float(k) * 9.0, o.y + 8.0 - bph * 6.0), 1.0 + bph, Color(1, 1, 1, 0.6 * (1.0 - bph)))
		"rt_oven":
			if _lights_on() and randf() < 0.04:
				g._puff(o + Vector2(randf_range(6, 22), 4), Color(1, 1, 1, 0.4), Vector2(randf_range(-4, 4), -16), 1.2, 1.6, 2.5)
		"fireplace":
			_fire(o + Vector2(10, 35), 11, 7.0, tm)
			if randf() < 0.08:
				g._puff(o + Vector2(randf_range(11, 20), 28), Color(1.0, randf_range(0.5, 0.8), 0.2, 0.9),
						Vector2(randf_range(-6, 6), randf_range(-26, -12)), 0.7, 0.8, -0.5)
			if randf() < 0.05:
				g._puff(o + Vector2(15, -2), Color(0.7, 0.7, 0.72, 0.35), Vector2(randf_range(-3, 3), -14), 1.6, 2.0, 2.5)
		"stove":
			_fire(o + Vector2(5, 20), 8, 2.5, tm * 1.3)
			if randf() < 0.06:
				g._puff(o + Vector2(randf_range(4, 14), 4), Color(1, 1, 1, 0.45), Vector2(randf_range(-4, 4), -18), 1.2, 1.6, 2.5)
		"lamp":
			var pl := 0.85 + 0.15 * sin(tm * 2.3 + o.x)
			g.draw_circle(o + Vector2(7.5, 6), 9.0 * pl, Color(1.0, 0.85, 0.5, 0.10))
			g.draw_circle(o + Vector2(7.5, 6), 5.0, Color(1.0, 0.9, 0.6, 0.14 * pl))
		"tub":
			for k in 4:
				var ph := fmod(tm * 0.7 + float(k) * 0.29, 1.0)
				var bx := o.x + 8.0 + fmod(float(k) * 9.7 + floorf(tm * 0.7 + float(k) * 0.29) * 5.3, 30.0)
				g.draw_circle(Vector2(bx, o.y + 10.0 - ph * 6.0), 1.0 + ph, Color(1, 1, 1, 0.6 * (1.0 - ph)))
			var sh := int(tm * 3.0) % 3
			g.draw_rect(Rect2(o.x + 6 + sh * 9, o.y + 8, 5, 1), Color(1, 1, 1, 0.55))
		"counter_sink", "basin":
			var dp := fmod(tm + o.x * 0.01, 3.0)
			if dp < 0.5:
				g.draw_rect(Rect2(o.x + sz.x * 0.5, o.y + 6.0 + dp * 10.0, 1, 2), Color(0.7, 0.9, 1.0, 0.8))
		"shelf1", "shelf2", "shelf3", "shelf4", "pl_bookcase":
			var gp := fmod(tm * 0.35 + o.x * 0.013, 4.0)
			if gp < 0.6:
				var gf := int(gp / 0.1) % 6
				g.draw_texture_rect_region(glint_tex, Rect2(o + Vector2(fmod(o.x * 1.7, sz.x - 6.0), 6.0 + fmod(o.y, sz.y - 14.0)), Vector2(7, 7)),
						Rect2(gf * 7, 0, 7, 7), Color(1, 1, 1, 0.9))
		"curtain", "pl_curtain_win":
			pass


## Flackerndes Pixel-Feuer
func _fire(base: Vector2, w: int, h: float, tm: float) -> void:
	for k in w:
		var n := 0.5 + 0.5 * sin(tm * 9.0 + float(k) * 1.7) * cos(tm * 5.3 + float(k) * 0.9)
		var fh := maxf(1.0, h * (0.45 + 0.55 * n) * (1.0 - absf(float(k) - float(w - 1) * 0.5) / float(w) * 0.9))
		for yy in int(fh):
			var q := float(yy) / maxf(fh, 1.0)
			var c := Color(1.0, 0.95, 0.55).lerp(Color(1.0, 0.55, 0.12), q).lerp(Color(0.85, 0.2, 0.08), maxf(0.0, q - 0.55) * 2.0)
			g.draw_rect(Rect2(base.x + k, base.y - 1.0 - yy, 1, 1), c)


# Lichtquellen im Raum (Lampen, Kamin, Herd) für das Beleuchtungssystem
func lights() -> Array:
	var out: Array = []
	var fl := 0.92 + 0.08 * sin(float(Time.get_ticks_msec()) / 90.0)
	for it in items:
		var n: String = str(it.get("n", ""))
		var p: Vector2 = it.get("p", Vector2.ZERO)
		if n == "lamp":
			out.append([ORIGIN + p + Vector2(8.0, 4.0), 70.0, 1.0, Color(1.0, 0.78, 0.45)])
		elif n == "fireplace":
			out.append([ORIGIN + p + Vector2(16.0, 34.0), 90.0 * fl, 1.0, Color(1.0, 0.5, 0.2)])
		elif n == "stove":
			out.append([ORIGIN + p + Vector2(8.0, 12.0), 36.0, 0.6, Color(1.0, 0.55, 0.25)])
	return out


func draw_item(n: int) -> void:
	var it: Dictionary = items[n]
	if it.has("npc"):
		var id: String = it["npc"]
		var hair: String = g.town.NPCS[id]["hair"]
		var tint: Color = g.town.NPCS[id]["tint"]
		var t: Texture2D = npc_tex[hair]
		var fr := int(g.anim_t * 6.0) % 9
		var pp: Vector2 = it["p"]
		var foot := (ORIGIN + pp).round()
		g.draw_set_transform(foot, 0.0, Vector2(1.25, 1.25))
		g.draw_texture_rect_region(t, Rect2(Vector2(-48, -39), Vector2(96, 64)), Rect2(fr * 192, 0, 192, 128), tint)
		g.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		return
	if it.has("cat"):
		_draw_cat()
		return
	var t: Texture2D = it["t"]
	var p: Vector2 = it["p"]
	var nm: String = it.get("n", "")
	if NIGHT_ON.has(nm) and _lights_on():
		t = tex[nm + "_on"]
	if PLANTS.has(nm):
		# Pflanzen wiegen sich ganz leicht
		var base := ORIGIN + p + Vector2(t.get_width() * 0.5, t.get_height())
		var sw := sin(float(Time.get_ticks_msec()) / 1000.0 * 1.4 + p.x * 0.1) * 0.035
		g.draw_set_transform(base, sw, Vector2.ONE)
		g.draw_texture(t, -Vector2(t.get_width() * 0.5, t.get_height()))
		g.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	else:
		g.draw_texture(t, ORIGIN + p)
	_animate_item(nm, ORIGIN + p, t.get_size())


func draw_front() -> void:
	if g.decor_edit and mode == "home":
		_draw_edit()
		return
	# Markierung der Bedienstelle in der Naehe
	var n := _near_spot()
	if n >= 0:
		var r: Rect2 = spots[n][0]
		var pulse := 0.5 + 0.5 * sin(float(Time.get_ticks_msec()) / 160.0)
		var rr := Rect2(ORIGIN + r.position, r.size).grow(1.0)
		g.draw_rect(rr, Color(1.0, 0.9, 0.4, 0.10 + 0.08 * pulse), true)
		g.draw_rect(rr, Color(1.0, 0.9, 0.4, 0.7), false, 1.0)


func _draw_edit() -> void:
	var mw: Vector2 = g.get_global_mouse_position()
	var pulse := 0.5 + 0.5 * sin(float(Time.get_ticks_msec()) / 160.0)
	if held.is_empty():
		if Rect2(door_x, RH - 18.0, 56.0, 26.0).has_point(mw - ORIGIN):
			var dr := Rect2(ORIGIN + Vector2(door_x, RH - 18.0), Vector2(56, 26))
			g.draw_rect(dr, Color(1.0, 0.9, 0.4, 0.12 + 0.1 * pulse), true)
			g.draw_rect(dr, Color(1.0, 0.9, 0.4, 0.9), false, 1.0)
			return
		var k := item_at(mw - ORIGIN)
		hover_k = k
		if k >= 0:
			var e: Dictionary = home_list[k]
			var t: Texture2D = _tx(str(e["n"]), int(e.get("r", 0)))
			var r := Rect2(ORIGIN + Vector2(float(e["x"]), float(e["y"])), t.get_size()).grow(1.0)
			g.draw_rect(r, Color(1.0, 0.9, 0.4, 0.12 + 0.1 * pulse), true)
			g.draw_rect(r, Color(1.0, 0.9, 0.4, 0.9), false, 1.0)
		return
	var nm: String = held["n"]
	var hr := int(held.get("r", 0))
	var p := edit_pos(mw)
	var ok := can_place(nm, p, hr)
	var col := Color(0.5, 1.0, 0.5, 0.85) if ok else Color(1.0, 0.45, 0.4, 0.75)
	if nm == "_door":
		var dr2 := Rect2(ORIGIN + Vector2(p.x, RH - 18.0), Vector2(56, 26))
		g.draw_rect(dr2, Color(col.r, col.g, col.b, 0.3), true)
		g.draw_rect(dr2, Color(col.r, col.g, col.b, 0.9), false, 1.0)
		return
	var tx: Texture2D = _tx(nm, hr)
	if not WALL_DECO.has(nm) and not FLOOR_DECO.has(nm):
		var f := _foot(nm, p, hr)
		g.draw_rect(Rect2(ORIGIN + f.position, f.size), Color(col.r, col.g, col.b, 0.35), true)
	g.draw_texture(tx, ORIGIN + p, col)
	g.draw_rect(Rect2(ORIGIN + p, tx.get_size()).grow(1.0), Color(col.r, col.g, col.b, 0.5 + 0.4 * pulse), false, 1.0)
