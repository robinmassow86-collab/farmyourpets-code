extends RefCounted
## Mondhöhle: jedes Mal neu erzeugte Räume und Gänge mit Gegnern, Truhen und Fundstellen.
## Gegner: Sunnyside World (Daniel Diggle). Waffen-Icons: Raven Fantasy Icons.

const T := 16
const DW := 110
const DH := 76
const ORIGIN := Vector2(-9000.0, -9000.0)
const FR := Vector2(96.0, 64.0)
const ANC := Vector2(48.0, 41.0)
const THEMES := [
	{"name": "Katakomben", "fa": Color("4b4f66"), "fb": Color("444860"), "wf": Color("2e3248"), "wt": Color("151722"),
		"mo": Color("1d2030"), "gl": Color(0.55, 0.65, 1.0), "fl": Color(0.75, 0.85, 1.0),
		"tf": Color(0.86, 0.86, 0.98), "tw": Color(0.82, 0.82, 1.0)},
	{"name": "Moosgrotte", "fa": Color("3f5d3c"), "fb": Color("385536"), "wf": Color("2a4130"), "wt": Color("101c14"),
		"mo": Color("1a2c1f"), "gl": Color(0.5, 1.0, 0.6), "fl": Color(0.85, 1.0, 0.7),
		"tf": Color(0.72, 0.9, 0.7), "tw": Color(0.66, 0.86, 0.66)},
	{"name": "Glutkammer", "fa": Color("5b403a"), "fb": Color("533a35"), "wf": Color("40272a"), "wt": Color("1c1011"),
		"mo": Color("2a1819"), "gl": Color(1.0, 0.55, 0.3), "fl": Color(1.0, 0.7, 0.4),
		"tf": Color(1.0, 0.76, 0.66), "tw": Color(0.98, 0.66, 0.58)},
	{"name": "Eishöhle", "fa": Color("607f96"), "fb": Color("58778e"), "wf": Color("3a566c"), "wt": Color("182737"),
		"mo": Color("26394c"), "gl": Color(0.6, 0.9, 1.0), "fl": Color(0.8, 0.95, 1.0),
		"tf": Color(0.86, 1.0, 1.12), "tw": Color(0.8, 0.95, 1.12)},
	{"name": "Wildwald", "fa": Color("5d8c3a"), "fb": Color("557f35"), "wf": Color("1f3a1c"), "wt": Color("122313"),
		"mo": Color("1a2e17"), "gl": Color(1.0, 0.95, 0.7), "fl": Color(1.0, 0.9, 0.6),
		"tf": Color(1, 1, 1), "tw": Color(1, 1, 1)},
	{"name": "Versunkene Tiefe", "fa": Color("c8b27a"), "fb": Color("b9a36d"), "wf": Color("1d3a3a"), "wt": Color("0d1f22"),
		"mo": Color("123030"), "gl": Color(0.4, 0.95, 1.0), "fl": Color(0.6, 1.0, 1.0),
		"tf": Color(1, 1, 1), "tw": Color(1, 1, 1)},
	{"name": "Alien-Raumstation", "fa": Color("4a5a78"), "fb": Color("43526e"), "wf": Color("2a3550"), "wt": Color("0d111c"),
		"mo": Color("1a2236"), "gl": Color(0.35, 0.95, 1.0), "fl": Color(0.5, 1.0, 1.0),
		"tf": Color(1, 1, 1), "tw": Color(1, 1, 1)},
]
## Deko je Thema (Free Undead Tileset, craftpix): klein = Boden, groß = steht im Raum.
const DECO_SMALL := [
	["bone_0", "bone_1", "bone_2", "bone_3", "bone_4", "bone_5", "grave_a", "grave_b", "grave_c", "grave_d"],
	["plant_s", "plant_b", "bone_1", "bone_6", "rock_a", "rock_b", "dry_b", "bush_dead"],
	["dry_b", "dry_c", "bone_0", "bone_2", "bone_7", "rock_a", "rock_b"],
	["rock_a", "rock_b", "bone_3", "bone_5", "bone_6"],
	["plant_s", "plant_b", "plant_s", "dry_b", "rock_a", "rock_b"],
	["rock_a", "rock_b", "bone_1", "bone_3"],
	["st_rocks1", "st_rocks2", "st_rocks3", "st_rocks4"],
	["st_rocks1", "st_rocks2", "st_rocks3", "st_rocks4"],
]
const DECO_BIG := [
	["ribs", "ruin_a", "ruin_b", "statue", "bonepile", "skelrem"],
	["plant_a", "stump", "rock_big", "bush_dead2", "plant_a"],
	["bush_dead", "dry_a", "skelrem", "bonepile", "bush_dead2"],
	["hands_ice", "rock_big", "ruin_b", "statue"],
	["stump", "rock_big", "plant_a", "bush_dead2", "stump"],
	["s_totem", "s_totem_moss", "s_arch", "s_rockchunk"],
	["st_shelf1", "st_shelf2", "st_shelf3", "st_shelf4", "st_term2", "st_table2", "st_shelf5", "st_shelf6", "st_cab", "st_sofa"],
]
## fw/fh: Bildgröße, ax/ay: Fußpunkt im Bild, ds: Zeichen-Maßstab, afps: Angriffstempo, lift: schwebt.
## Leuchtende Höhlen-Objekte je Thema: [Bild, Lichtfarbe] (craftpix Cave Objects)
const GLOW_SET := [
	[["crys_w", Color(0.75, 0.85, 1.0)], ["crys_wv", Color(0.75, 0.85, 1.0)], ["statue", Color(0, 0, 0, 0)], ["rockspire", Color(0, 0, 0, 0)]],
	[["mush_blue", Color(0.4, 0.8, 1.0)], ["mush_teal", Color(0.3, 1.0, 0.75)], ["mush_red", Color(1.0, 0.5, 0.45)], ["crys_bg", Color(0.3, 1.0, 0.85)],
		["crys_bg2", Color(0.3, 1.0, 0.85)], ["crys_bgv", Color(0.3, 1.0, 0.85)], ["rockspire", Color(0, 0, 0, 0)], ["statue", Color(0, 0, 0, 0)]],
	[["bonefire", Color(1.0, 0.55, 0.2)], ["rockspire", Color(0, 0, 0, 0)], ["crys_bg2", Color(0.3, 1.0, 0.85)]],
	[["crys_bg", Color(0.35, 0.95, 1.0)], ["crys_bg2", Color(0.35, 0.95, 1.0)], ["crys_bgv", Color(0.35, 0.95, 1.0)], ["crys_w", Color(0.8, 0.9, 1.0)]],
	[["mush_blue", Color(0.4, 0.8, 1.0)], ["mush_red", Color(1.0, 0.45, 0.4)], ["mush_teal", Color(0.3, 1.0, 0.75)]],
	[["crys_bg", Color(0.35, 1.0, 0.9)], ["crys_bgv", Color(0.35, 1.0, 0.9)], ["crys_w", Color(0.8, 0.95, 1.0)]],
	[["st_server_g", Color(0.4, 1.0, 0.5)], ["st_server_r", Color(1.0, 0.35, 0.3)], ["st_term1", Color(0.4, 0.8, 1.0)], ["st_console", Color(0.4, 0.9, 1.0)]],
]
## Leuchtende Objekte der Wald-Gebiete (Pilze nur ein Teil davon)
const GLOW_FOREST := {
	"wood": [["mush_blue", Color(0.4, 0.8, 1.0)], ["mush_red", Color(1.0, 0.45, 0.4)], ["mush_teal", Color(0.3, 1.0, 0.75)],
		["rockspire", Color(0, 0, 0, 0)], ["statue", Color(0, 0, 0, 0)], ["rockspire", Color(0, 0, 0, 0)]],
	"shore": [["crys_bg", Color(0.35, 1.0, 0.9)], ["crys_w", Color(0.8, 0.95, 1.0)], ["crys_bgv", Color(0.35, 1.0, 0.9)], ["rockspire", Color(0, 0, 0, 0)]],
	"desert": [["bonefire", Color(1.0, 0.55, 0.2)], ["rockspire", Color(0, 0, 0, 0)], ["statue", Color(0, 0, 0, 0)], ["crys_bg2", Color(1.0, 0.7, 0.3)]],
	"graveyard": [["crys_bgv", Color(0.7, 0.5, 1.0)], ["statue", Color(0, 0, 0, 0)], ["bonefire", Color(0.6, 0.7, 1.0)], ["rockspire", Color(0, 0, 0, 0)]],
}
## Monster-Varianten (MMO-Gebiete): je Grundart 9 Abarten, stärker und anders gefärbt.
## [Kennung, Vorsilbe, Farbe, Leben x, Schaden +, EP x]
const VARIANTS := [
	["", "", Color(1, 1, 1, 1), 1.0, 0, 1.0],
	["wild", "Wild-", Color(1.0, 0.82, 0.68, 1), 1.15, 0, 1.1],
	["frost", "Frost-", Color(0.62, 0.84, 1.25, 1), 1.3, 1, 1.2],
	["glut", "Glut-", Color(1.3, 0.72, 0.5, 1), 1.35, 1, 1.25],
	["gift", "Gift-", Color(0.68, 1.22, 0.55, 1), 1.4, 1, 1.3],
	["schatten", "Schatten-", Color(0.58, 0.48, 0.85, 1), 1.55, 1, 1.4],
	["kristall", "Kristall-", Color(0.8, 1.15, 1.3, 1), 1.7, 2, 1.5],
	["sturm", "Sturm-", Color(1.2, 1.2, 0.62, 1), 1.85, 2, 1.6],
	["blut", "Blut-", Color(1.25, 0.45, 0.48, 1), 2.0, 2, 1.75],
	["ur", "Ur-", Color(1.1, 0.95, 1.3, 1), 2.4, 3, 2.0],
]


## Abart für eine Gebietsstufe: alle 20 Stufen eine neue (mit etwas Zufall)
static func variant_for(lvl: int, h: int) -> int:
	var v := clampi((lvl - 1) / 20, 0, VARIANTS.size() - 1)
	if v > 0 and h % 10 < 3:
		v -= 1
	return v


static func variant_name(base: String, v: int) -> String:
	if v <= 0:
		return base
	return str(VARIANTS[v][1]) + base


const KINDS := {
	"goblin": {"hp": 4.0, "dmg": 1, "speed": 40.0, "sight": 100.0, "reach": 17.0, "hitf": 5, "name": "Goblin",
		"fw": 96, "fh": 64, "ax": 48.0, "ay": 41.0, "ds": 1.0, "afps": 12.0, "lift": 0.0},
	"skeleton": {"hp": 6.0, "dmg": 2, "speed": 30.0, "sight": 110.0, "reach": 19.0, "hitf": 4, "name": "Skelett",
		"fw": 96, "fh": 64, "ax": 48.0, "ay": 41.0, "ds": 1.0, "afps": 12.0, "lift": 0.0},
	"slime": {"hp": 5.0, "dmg": 1, "speed": 24.0, "sight": 90.0, "reach": 18.0, "hitf": 10, "name": "Schleim",
		"fw": 156, "fh": 156, "ax": 78.0, "ay": 87.0, "ds": 0.5, "afps": 22.0, "lift": 0.0},
	"rat": {"hp": 2.0, "dmg": 1, "speed": 62.0, "sight": 120.0, "reach": 14.0, "hitf": 6, "name": "Ratte",
		"fw": 70, "fh": 70, "ax": 35.0, "ay": 45.0, "ds": 0.55, "afps": 18.0, "lift": 0.0},
	"bat": {"hp": 3.0, "dmg": 1, "speed": 52.0, "sight": 130.0, "reach": 15.0, "hitf": 5, "name": "Fledermaus",
		"fw": 87, "fh": 87, "ax": 48.0, "ay": 71.0, "ds": 0.36, "afps": 16.0, "lift": 9.0},
	"worm": {"hp": 7.0, "dmg": 2, "speed": 20.0, "sight": 150.0, "reach": 110.0, "hitf": 9, "name": "Feuerwurm",
		"fw": 90, "fh": 90, "ax": 43.0, "ay": 58.0, "ds": 0.45, "afps": 16.0, "lift": 0.0, "ranged": true},
	"wolf": {"hp": 5.0, "dmg": 1, "speed": 58.0, "sight": 130.0, "reach": 15.0, "hitf": 2, "name": "Wolf",
		"fw": 32, "fh": 32, "ax": 16.0, "ay": 31.0, "ds": 1.0, "afps": 10.0, "lift": 0.0},
	"boar": {"hp": 6.0, "dmg": 2, "speed": 46.0, "sight": 110.0, "reach": 15.0, "hitf": 2, "name": "Wildschwein",
		"fw": 32, "fh": 32, "ax": 16.0, "ay": 31.0, "ds": 1.0, "afps": 10.0, "lift": 0.0},
	"bear": {"hp": 10.0, "dmg": 2, "speed": 32.0, "sight": 110.0, "reach": 18.0, "hitf": 3, "name": "Bär",
		"fw": 32, "fh": 32, "ax": 16.0, "ay": 31.0, "ds": 1.0, "afps": 9.0, "lift": 0.0},
	"deer": {"hp": 1.0, "dmg": 0, "speed": 56.0, "sight": 70.0, "reach": 1.0, "hitf": 99, "name": "Reh",
		"fw": 32, "fh": 32, "ax": 16.0, "ay": 31.0, "ds": 1.0, "afps": 8.0, "lift": 0.0, "peaceful": true},
	"bunny": {"hp": 1.0, "dmg": 0, "speed": 60.0, "sight": 60.0, "reach": 1.0, "hitf": 99, "name": "Hase",
		"fw": 32, "fh": 32, "ax": 16.0, "ay": 31.0, "ds": 1.0, "afps": 8.0, "lift": 0.0, "peaceful": true},
	"fox": {"hp": 1.0, "dmg": 0, "speed": 58.0, "sight": 70.0, "reach": 1.0, "hitf": 99, "name": "Fuchs",
		"fw": 32, "fh": 32, "ax": 16.0, "ay": 31.0, "ds": 1.0, "afps": 8.0, "lift": 0.0, "peaceful": true},
	"fish": {"hp": 3.0, "dmg": 1, "speed": 44.0, "sight": 120.0, "reach": 15.0, "hitf": 2, "name": "Beißfisch",
		"fw": 32, "fh": 32, "ax": 16.0, "ay": 26.0, "ds": 0.8, "afps": 10.0, "lift": 7.0},
	"dart": {"hp": 2.0, "dmg": 1, "speed": 78.0, "sight": 140.0, "reach": 14.0, "hitf": 2, "name": "Pfeilfisch",
		"fw": 39, "fh": 20, "ax": 20.0, "ay": 16.0, "ds": 0.8, "afps": 12.0, "lift": 7.0},
	"bigfish": {"hp": 12.0, "dmg": 2, "speed": 28.0, "sight": 130.0, "reach": 20.0, "hitf": 2, "name": "Schlundfisch",
		"fw": 54, "fh": 49, "ax": 27.0, "ay": 42.0, "ds": 0.8, "afps": 8.0, "lift": 8.0},
	"mine": {"hp": 1.0, "dmg": 3, "speed": 0.0, "sight": 34.0, "reach": 34.0, "hitf": 3, "name": "Seemine",
		"fw": 82, "fh": 82, "ax": 41.0, "ay": 58.0, "ds": 0.45, "afps": 6.0, "lift": 4.0, "mine": true},
	"frostguard": {"hp": 12.0, "dmg": 2, "speed": 26.0, "sight": 130.0, "reach": 30.0, "hitf": 8, "name": "Frostwächter",
		"fw": 192, "fh": 128, "ax": 96.0, "ay": 110.0, "ds": 0.4, "afps": 14.0, "lift": 0.0, "flip": true},
	"kobold": {"hp": 5.0, "dmg": 2, "speed": 48.0, "sight": 120.0, "reach": 20.0, "hitf": 2, "name": "Kobold-Krieger",
		"fw": 148, "fh": 96, "ax": 72.0, "ay": 89.0, "ds": 0.42, "afps": 11.0, "lift": 0.0},
	"spore": {"hp": 2.0, "dmg": 1, "speed": 0.0, "sight": 90.0, "reach": 80.0, "hitf": 2, "name": "Sporenpflanze",
		"fw": 16, "fh": 16, "ax": 8.0, "ay": 15.0, "ds": 1.2, "afps": 6.0, "lift": 0.0, "ranged": true, "shot": "acid"},
	# Einzelbild-Monster (Free Mythic Monsters), prozedural animiert
	"spider": {"hp": 5.0, "dmg": 1, "speed": 44.0, "sight": 120.0, "reach": 17.0, "hitf": 2, "name": "Höhlenspinne",
		"fw": 64, "fh": 64, "ax": 32.0, "ay": 63.0, "ds": 0.36, "afps": 6.0, "lift": 0.0, "static": true},
	"wasp": {"hp": 3.0, "dmg": 1, "speed": 60.0, "sight": 130.0, "reach": 15.0, "hitf": 2, "name": "Riesenwespe",
		"fw": 64, "fh": 64, "ax": 32.0, "ay": 60.0, "ds": 0.32, "afps": 6.0, "lift": 10.0, "static": true},
	"snake": {"hp": 3.0, "dmg": 1, "speed": 38.0, "sight": 100.0, "reach": 85.0, "hitf": 2, "name": "Giftnatter",
		"fw": 64, "fh": 64, "ax": 32.0, "ay": 63.0, "ds": 0.3, "afps": 6.0, "lift": 0.0, "static": true, "ranged": true, "shot": "acid"},
	"octo": {"hp": 6.0, "dmg": 2, "speed": 30.0, "sight": 120.0, "reach": 18.0, "hitf": 2, "name": "Tiefseekrake",
		"fw": 64, "fh": 64, "ax": 32.0, "ay": 63.0, "ds": 0.38, "afps": 6.0, "lift": 6.0, "static": true},
	"ghost": {"hp": 4.0, "dmg": 1, "speed": 36.0, "sight": 160.0, "reach": 100.0, "hitf": 2, "name": "Gruftgeist",
		"fw": 64, "fh": 64, "ax": 32.0, "ay": 63.0, "ds": 0.36, "afps": 6.0, "lift": 8.0, "static": true, "ranged": true, "shot": "dark"},
	"iceblob": {"hp": 6.0, "dmg": 1, "speed": 26.0, "sight": 100.0, "reach": 17.0, "hitf": 2, "name": "Frostschleim",
		"fw": 64, "fh": 64, "ax": 32.0, "ay": 63.0, "ds": 0.38, "afps": 6.0, "lift": 0.0, "static": true},
	"demon": {"hp": 14.0, "dmg": 2, "speed": 30.0, "sight": 140.0, "reach": 120.0, "hitf": 2, "name": "Glutdämon",
		"fw": 64, "fh": 64, "ax": 32.0, "ay": 63.0, "ds": 0.5, "afps": 6.0, "lift": 0.0, "static": true, "ranged": true, "shot": "dark"},
	# Weltraum: Toaster Bot, Outer Buddies (Alien mit Blaster), Aliens aus 2D Space Shooter
	"toaster": {"hp": 6.0, "dmg": 1, "speed": 44.0, "sight": 120.0, "reach": 26.0, "hitf": 6, "name": "Toaster-Bot",
		"fw": 106, "fh": 22, "ax": 16.0, "ay": 19.0, "ds": 1.4, "afps": 14.0, "lift": 0.0},
	"buddy": {"hp": 5.0, "dmg": 1, "speed": 36.0, "sight": 150.0, "reach": 110.0, "hitf": 2, "name": "Alien-Soldat",
		"fw": 32, "fh": 32, "ax": 16.0, "ay": 31.0, "ds": 1.0, "afps": 8.0, "lift": 0.0, "ranged": true, "shot": "laser"},
	"alien1": {"hp": 7.0, "dmg": 1, "speed": 34.0, "sight": 120.0, "reach": 18.0, "hitf": 2, "name": "Panzerkäfer",
		"fw": 64, "fh": 64, "ax": 32.0, "ay": 63.0, "ds": 0.42, "afps": 6.0, "lift": 0.0, "static": true},
	"alien2": {"hp": 6.0, "dmg": 1, "speed": 40.0, "sight": 130.0, "reach": 18.0, "hitf": 2, "name": "Horn-Alien",
		"fw": 64, "fh": 64, "ax": 32.0, "ay": 63.0, "ds": 0.42, "afps": 6.0, "lift": 0.0, "static": true},
	"alien3": {"hp": 4.0, "dmg": 1, "speed": 54.0, "sight": 140.0, "reach": 90.0, "hitf": 2, "name": "Glubschauge",
		"fw": 64, "fh": 64, "ax": 32.0, "ay": 63.0, "ds": 0.4, "afps": 6.0, "lift": 8.0, "static": true, "ranged": true, "shot": "laser"},
	"alien4": {"hp": 8.0, "dmg": 1, "speed": 30.0, "sight": 120.0, "reach": 20.0, "hitf": 2, "name": "Krallen-Alien",
		"fw": 64, "fh": 64, "ax": 32.0, "ay": 63.0, "ds": 0.45, "afps": 6.0, "lift": 0.0, "static": true},
	"turret": {"hp": 8.0, "dmg": 1, "speed": 0.0, "sight": 170.0, "reach": 120.0, "hitf": 2, "name": "Laser-Geschütz",
		"fw": 64, "fh": 64, "ax": 32.0, "ay": 32.0, "ds": 0.55, "afps": 5.0, "lift": 0.0, "static": true, "ranged": true,
		"shot": "laser", "turret": true},
	"turret2": {"hp": 10.0, "dmg": 1, "speed": 0.0, "sight": 180.0, "reach": 130.0, "hitf": 2, "name": "Schweres Geschütz",
		"fw": 64, "fh": 64, "ax": 32.0, "ay": 32.0, "ds": 0.6, "afps": 4.0, "lift": 0.0, "static": true, "ranged": true,
		"shot": "laser", "turret": true},
	"alienqueen": {"hp": 24.0, "dmg": 2, "speed": 26.0, "sight": 160.0, "reach": 130.0, "hitf": 2, "name": "Alien-Königin",
		"fw": 64, "fh": 64, "ax": 32.0, "ay": 63.0, "ds": 0.55, "afps": 6.0, "lift": 4.0, "static": true, "ranged": true, "shot": "laser"},
	# Skeletons Free Pack (Schwertskelette)
	"skbone": {"hp": 7.0, "dmg": 2, "speed": 34.0, "sight": 120.0, "reach": 20.0, "hitf": 5, "name": "Knochenkrieger",
		"fw": 96, "fh": 64, "ax": 48.0, "ay": 63.0, "ds": 0.55, "afps": 14.0, "lift": 0.0},
	"skgold": {"hp": 11.0, "dmg": 2, "speed": 40.0, "sight": 140.0, "reach": 21.0, "hitf": 5, "name": "Goldskelett",
		"fw": 96, "fh": 64, "ax": 48.0, "ay": 63.0, "ds": 0.6, "afps": 15.0, "lift": 0.0},
	# Free Characters Animations Pack (96x96)
	"kslime": {"hp": 6.0, "dmg": 1, "speed": 30.0, "sight": 110.0, "reach": 16.0, "hitf": 3, "name": "Hüpfschleim",
		"fw": 96, "fh": 96, "ax": 48.0, "ay": 58.0, "ds": 1.4, "afps": 12.0, "lift": 0.0},
	"knight": {"hp": 10.0, "dmg": 2, "speed": 36.0, "sight": 130.0, "reach": 20.0, "hitf": 4, "name": "Verfluchter Ritter",
		"fw": 96, "fh": 96, "ax": 48.0, "ay": 58.0, "ds": 1.25, "afps": 14.0, "lift": 0.0},
	"mimic": {"hp": 9.0, "dmg": 2, "speed": 34.0, "sight": 140.0, "reach": 20.0, "hitf": 7, "name": "Mimic",
		"fw": 146, "fh": 146, "ax": 76.0, "ay": 83.0, "ds": 0.72, "afps": 18.0, "lift": 0.0},
	# Katalog-Packs: Monsters Creatures Fantasy 1/2, Evil Wizard 2, Flying Demon, Free Enemies
	"eye": {"hp": 6.0, "dmg": 1, "speed": 46.0, "sight": 130.0, "reach": 17.0, "hitf": 5, "name": "Wurzelauge",
		"fw": 150, "fh": 150, "ax": 75.0, "ay": 92.0, "ds": 0.788, "afps": 12.0, "lift": 8.0},
	"goblin2": {"hp": 5.0, "dmg": 1, "speed": 54.0, "sight": 120.0, "reach": 17.0, "hitf": 5, "name": "Dolchgoblin",
		"fw": 150, "fh": 150, "ax": 75.0, "ay": 100.0, "ds": 0.833, "afps": 14.0, "lift": 0.0, "flip": true},
	"skshield": {"hp": 9.0, "dmg": 2, "speed": 28.0, "sight": 120.0, "reach": 20.0, "hitf": 5, "name": "Schildskelett",
		"fw": 150, "fh": 150, "ax": 75.0, "ay": 100.0, "ds": 0.627, "afps": 12.0, "lift": 0.0},
	"maw": {"hp": 10.0, "dmg": 2, "speed": 34.0, "sight": 130.0, "reach": 20.0, "hitf": 8, "name": "Schlund",
		"fw": 146, "fh": 146, "ax": 73.0, "ay": 82.0, "ds": 1.0, "afps": 14.0, "lift": 0.0},
	"wizard": {"hp": 10.0, "dmg": 2, "speed": 30.0, "sight": 160.0, "reach": 110.0, "hitf": 5, "name": "Nekromant",
		"fw": 250, "fh": 250, "ax": 125.0, "ay": 166.0, "ds": 0.327, "afps": 12.0, "lift": 0.0, "ranged": true, "shot": "dark"},
	"imp": {"hp": 6.0, "dmg": 1, "speed": 44.0, "sight": 140.0, "reach": 100.0, "hitf": 4, "name": "Teufelchen",
		"fw": 81, "fh": 71, "ax": 40.5, "ay": 68.0, "ds": 0.394, "afps": 12.0, "lift": 10.0, "ranged": true},
	"cactus": {"hp": 4.0, "dmg": 1, "speed": 40.0, "sight": 100.0, "reach": 17.0, "hitf": 2, "name": "Kaktusling",
		"fw": 64, "fh": 64, "ax": 32.0, "ay": 61.0, "ds": 0.5, "afps": 6.0, "lift": 0.0, "static": true},
}
## Gegner je Höhlen-Thema
const THEME_FOES := [
	["skeleton", "skbone", "goblin", "bat", "rat", "kobold", "ghost", "spider", "skbone", "skgold", "knight", "skshield", "goblin2"],
	["goblin", "slime", "kslime", "rat", "bat", "spore", "kslime", "snake", "spider", "eye", "goblin2"],
	["worm", "goblin", "kobold", "bat", "worm", "kobold", "imp", "imp", "goblin2"],
	["skeleton", "slime", "bat", "bat", "skbone", "iceblob", "iceblob", "skbone", "skshield"],
	["wolf", "boar", "kslime", "wolf", "rat", "boar", "spore", "wasp", "snake", "kslime"],
	["fish", "fish", "dart", "mine", "dart", "fish", "octo"],
	["toaster", "buddy", "alien1", "alien2", "toaster", "buddy", "alien3", "alien4", "turret", "turret2"],
]
## Topffarbe je Höhlen-Thema: 0 grün, 1 rot, 2 weiß, 3 gelb
## Gegner der Wald-Biome (Untergebiete) und der Treppenräume
const BIOME_FOES := {
	"wood": ["wolf", "boar", "kslime", "rat", "spore", "wasp", "snake", "bear", "eye", "goblin2", "fox", "deer", "bunny"],
	"shore": ["slime", "kslime", "rat", "snake", "wasp", "boar", "eye", "goblin2", "fox", "bunny", "deer"],
	"desert": ["snake", "spider", "kobold", "wasp", "worm", "goblin2", "cactus", "imp", "fox", "bunny", "deer"],
	"graveyard": ["skeleton", "ghost", "skbone", "bat", "skgold", "knight", "skshield", "imp"],
	"deep": ["fish", "dart", "octo", "mine", "fish", "dart", "maw", "snake"],
	"ice": ["iceblob", "skeleton", "bat", "skbone", "wolf", "skshield", "ghost", "bear", "iceblob"],
	"lava": ["worm", "kobold", "imp", "goblin2", "spider", "bat", "kobold", "worm", "skgold"],
}
## Gebiets-Namen (Anzeige)
const BIOME_NAMES := {"wood": "Wildwald", "shore": "Seeufer", "desert": "Wüste", "graveyard": "Friedhof",
		"deep": "Unterwasser", "ice": "Eisgrotte", "lava": "Lavakessel"}
const GRUFT_BIOMES := ["wood", "shore", "desert", "graveyard", "deep", "ice", "lava"]
## 20 Hüter der Uralten Gruft: [Name, Titel, Gegnerart, Gebiet]. Die Reihenfolge wird pro Lauf gemischt, der letzte ist fix.
const GRUFT_BOSSES := [
	["Nekromant Morvain", "Hüter des Friedhofs", "wizard", "graveyard"],
	["Grimmast der Wurzelblick", "Herr des Wildwalds", "eye", "wood"],
	["Gezeitenschlund Gorgul", "Schrecken des Seeufers", "maw", "shore"],
	["Sandteufel Azkar", "König der Wüste", "imp", "desert"],
	["Urs der Zottelige", "Bärenfürst der Wälder", "bear", "wood"],
	["Leviathan Brakk", "Herr der Tiefe", "bigfish", "deep"],
	["Frostwächter Iskar", "Wächter des ewigen Eises", "frostguard", "ice"],
	["Aurum der Knochenfürst", "Goldener Totenkönig", "skgold", "graveyard"],
	["Schleimkönig Glibber", "Fürst der Pfützen", "slime", "shore"],
	["Glutwurm Pyrax", "Fresser der Lava", "worm", "lava"],
	["Sir Maldrek", "Verfluchter Ritter ohne Gnade", "knight", "graveyard"],
	["Krakenmutter Thalassa", "Herrin der Strudel", "octo", "deep"],
	["Rotznase der Häuptling", "Goblinkönig vom Waldrand", "goblin", "wood"],
	["Rattelbein der Alte", "Skelett-König der Dünen", "skeleton", "desert"],
	["Webmeisterin Arachna", "Königin der Fäden", "spider", "wood"],
	["Funkenfaust", "Kobold-Hauptmann der Esse", "kobold", "lava"],
	["Bollwerk Aegis", "Unbezwingbarer Schildträger", "skshield", "ice"],
	["Phantasmus", "Flüsterer der Gräber", "ghost", "ice"],
	["Bzzzara die Stachlige", "Schwarmkönigin", "wasp", "shore"],
	["Malgorath", "Ur-Dämon der Uralten Gruft", "demon", "lava"],
]
const WATER_FOES := ["fish", "dart", "octo", "mine"]
## Endbosse der Wald-Welten: [Name, Titel, Gegnerart]
const FOREST_BOSS := {
	"wood": ["Grimmast der Wurzelblick", "Herr des Wildwalds", "eye"],
	"shore": ["Gezeitenschlund Gorgul", "Schrecken des Seeufers", "maw"],
	"desert": ["Sandteufel Azkar", "König der Wüste", "imp"],
	"graveyard": ["Nekromant Morvain", "Hüter des Friedhofs", "wizard"],
	"deep": ["Leviathan Brakk", "Herr der Tiefe", "bigfish"],
	"ice": ["Frostwächter Iskar", "Wächter des ewigen Eises", "frostguard"],
	"lava": ["Glutwurm Pyrax", "Fresser der Lava", "worm"],
}
const POT_COL := [3, 0, 1, 2, 0, 2, 2]
const POT_RECTS := [Rect2(3, 1, 11, 14), Rect2(16, 9, 16, 22), Rect2(1, 16, 14, 15)]
const SHOT_COL := {"laser": Color(0.4, 1.0, 0.6), "fire": Color(1.0, 0.55, 0.15), "dark": Color(0.75, 0.25, 0.85), "acid": Color(0.5, 1.0, 0.3)}
const ANIM_FPS := {"idle": 8.0, "walk": 10.0, "attack": 12.0, "hurt": 14.0, "death": 12.0, "rise": 12.0}

var g
var seed_v := 0
var mode := "cave"
var trees: Array = []
var tex_shroom: Texture2D
var tex_lava: Texture2D
var tex_rock: Texture2D
var tex_bubbles: Texture2D
var bubbles: Array = []
var debris: Array = []
var shards: Array = []
var weapon_found := false
var holos: Array = []
## Zauber des Spielers (Pixel Magic Effects, Foozle, CC0)
var spells: Array = []
const SPELL_TEX := ["fire_ball", "water", "earth_spike", "tornado", "portal", "wind", "explosion"]
## Tiefen-Höhle: Ebene 1-100, jede Ebene schwerer
var depth := 1
var descend_pos := Vector2.ZERO
var lift_pos := Vector2.ZERO
const MAX_DEPTH := 100
var tex_destruct: Texture2D
var tex_water: Texture2D
var pools: Array = []
var theme := 0
var tiles := PackedByteArray()
var seen := PackedByteArray()
var rooms: Array = []
var spawn := Vector2.ZERO
var exit_pos := Vector2.ZERO
var boss_room := -1
var enemies: Array = []
var chests: Array = []
var props: Array = []
var decor: Array = []
var braziers: Array = []
var bigdeco: Array = []
var glows: Array = []
var shots: Array = []
var strikes: Array = []   # angekündigte Spezialattacken der Hüter: {p, t, t0, r, k, dmg}
## Spezialattacke je Gebiet: [Effekt, Farbe des Warnkreises, Radius, Name]
const BOSS_SKILL := {
	"graveyard": ["gp_strike", Color(0.75, 0.45, 1.0), 26.0, "Blitzschlag"],
	"wood": ["gp_poison", Color(0.45, 1.0, 0.4), 30.0, "Giftwolke"],
	"shore": ["gp_bubbles", Color(0.4, 0.85, 1.0), 30.0, "Flutwelle"],
	"deep": ["gp_bubbles", Color(0.4, 0.85, 1.0), 32.0, "Strudel"],
	"desert": ["gp_epic", Color(1.0, 0.6, 0.2), 28.0, "Sandexplosion"],
	"lava": ["gp_epic", Color(1.0, 0.4, 0.15), 30.0, "Lavaausbruch"],
	"ice": ["gp_frostaura", Color(0.6, 0.9, 1.0), 30.0, "Frostring"],
	"cave": ["gp_death", Color(1.0, 0.3, 0.35), 26.0, "Fluch"],
}
var booms: Array = []
var tex_tiles: Texture2D
var tex_cracks: Texture2D
var tex_torch: Texture2D
var tex_braz: Texture2D
var tex_chests: Texture2D
var obj: Dictionary = {}
var digs: Array = []
var loot: Array = []
var torches: Array = []
var pops: Array = []
var amb_t := 0.0
var dust_t := 0.0
var tex := {}
var kills := 0
var boss_dead := false
var boss_intro := false
## Portal zum nächsten Untergebiet: versteckt, bis genug Gegner besiegt sind
var pending_portal := Vector2.ZERO
var mob_total := 0
var mob_dead := 0
const PORTAL_NEED := 0.8
## Endboss-Arena (Wald-Welten): Mittelpunkt und Radius, Zeichen sind biomabhängig
var arena := Vector2.ZERO
var arena_r := 0.0
var hit_done := false
var hint := ""
var t := 0.0
var run_coins := 0
var run_gems := 0
var tex_crate: Texture2D
var tex_station: Texture2D
var tex_barrel: Texture2D
var gem_tex: Array = []
var wp_tex: Array = []


func setup(game) -> void:
	g = game
	for kind in KINDS.keys():
		for an in ["idle", "walk", "attack", "hurt", "death"]:
			tex["%s_%s" % [kind, an]] = load("res://assets/dungeon/%s_%s.png" % [kind, an])
	tex["mimic_rise"] = load("res://assets/dungeon/mimic_rise.png")
	tex_shroom = load("res://assets/sunnyside/mushroom_blue_01_strip4.png")
	tex_lava = load("res://assets/dungeon/lava.png")
	tex_rock = load("res://assets/sea/rock.png")
	tex_destruct = load("res://assets/dungeon/destruct.png")
	tex_bubbles = load("res://assets/sea/bubbles.png")
	for k in ["coral_y", "coral_p", "kelp", "totem", "totem_moss", "arch", "rockchunk"]:
		obj["s_" + k] = load("res://assets/sea/%s.png" % k)
	tex_water = load("res://assets/dungeon/water.png")
	tex["fireball"] = load("res://assets/dungeon/fireball.png")
	tex["fireball_boom"] = load("res://assets/dungeon/fireball_boom.png")
	tex["shot_dark"] = load("res://assets/dungeon/shot_dark.png")
	tex["shot_acid"] = load("res://assets/dungeon/shot_acid.png")
	tex["pots"] = load("res://assets/dungeon/pots.png")
	for sn in SPELL_TEX:
		tex["sp_" + sn] = load("res://assets/magic/%s.png" % sn)
	tex_crate = load("res://assets/town/crate_a.png")
	tex_barrel = load("res://assets/town/barrel_a.png")
	tex_tiles = load("res://assets/dungeon/tiles.png")
	tex_cracks = load("res://assets/dungeon/cracks.png")
	tex_torch = load("res://assets/dungeon/torch.png")
	tex_braz = load("res://assets/dungeon/brazier.png")
	tex_chests = load("res://assets/dungeon/chests.png")
	for k in ["vase_a", "vase_b", "vase_c", "vase_d", "vase_e", "gold_a", "gold_b", "gold_c", "crates", "barrels", "shield"]:
		obj[k] = load("res://assets/dungeon/obj_%s.png" % k)
	for k in ["throne", "ribs", "ruin_a", "ruin_b", "statue", "rock_big", "bonepile", "skelrem", "bush_dead", "bush_dead2",
			"plant_a", "plant_b", "plant_s", "dry_a", "dry_b", "dry_c", "rock_a", "rock_b", "stump", "hands_ice", "hands",
			"grave_a", "grave_b", "grave_c", "grave_d", "bone_0", "bone_1", "bone_2", "bone_3", "bone_4", "bone_5", "bone_6",
			"bone_7", "st_chair1", "st_chair2", "st_term1", "st_term2", "st_server_g", "st_table", "st_crate_o", "st_crate_g",
			"st_shelf1", "st_shelf2", "st_shelf3", "st_shelf4", "st_table2", "st_server_r", "st_rocks1", "st_rocks2", "st_rocks3",
			"st_rocks4", "st_shelf5", "st_shelf6", "st_sofa", "st_cab", "st_chair3", "st_chair4", "st_console"]:
		obj[k] = load("res://assets/dungeon/u_%s.png" % k)
		if k.begins_with("st_"):
			obj["c_" + k] = obj[k]
	tex_station = load("res://assets/space/station.png")
	for k in ["crys_bg", "crys_bg2", "crys_bgv", "crys_w", "crys_wv", "mush_blue", "mush_red", "mush_teal", "statue",
			"gate_fire", "bonefire", "rockspire"]:
		obj["c_" + k] = load("res://assets/dungeon/c_%s.png" % k)
	# Untoten-Set (Friedhof, Wüste): zugeschnitten und passend verkleinert
	for i in range(1, 18):
		obj["ug_%d" % i] = _undead("grave_%d" % i, 1.0)
	for i in range(1, 4):
		obj["ut_%d" % i] = _undead("tree_%d" % i, 0.5)
		obj["ud_%d" % i] = _undead("dead_%d" % i, 0.5)
	for i in range(1, 5):
		obj["ur_%d" % i] = _undead("ruin_%d" % i, 0.5)
	obj["lich"] = _undead("lich", 0.5)
	obj["skdoor"] = _undead("skulldoor", 0.5)
	for i in 8:
		gem_tex.append(load("res://assets/dungeon/gem_%d.png" % i))
	for i in 12 + g.ItemsScript.WEAPON_DEFS.size():
		wp_tex.append(load("res://assets/dungeon/wp_%d.png" % i))


func _undead(name: String, sc: float) -> Texture2D:
	var raw := load("res://assets/undead/%s.png" % name) as Texture2D
	var img := raw.get_image()
	if img.is_compressed():
		img.decompress()
	var ur := img.get_used_rect()
	if ur.size.x > 0 and ur.size.y > 0:
		img = img.get_region(ur)
	if sc != 1.0:
		img.resize(maxi(1, int(roundf(img.get_width() * sc))), maxi(1, int(roundf(img.get_height() * sc))), Image.INTERPOLATE_NEAREST)
	return ImageTexture.create_from_image(img)


# ---------------------------------------------------------------- Erzeugung

func _tset(x: int, y: int, v: int) -> void:
	if x > 0 and y > 0 and x < DW - 1 and y < DH - 1:
		tiles[y * DW + x] = v


func _hline(x0: int, x1: int, y: int) -> void:
	for x in range(mini(x0, x1), maxi(x0, x1) + 1):
		_tset(x, y, 1)
		_tset(x, y + 1, 1)


func _vline(y0: int, y1: int, x: int) -> void:
	for y in range(mini(y0, y1), maxi(y0, y1) + 1):
		_tset(x, y, 1)
		_tset(x + 1, y, 1)


func _wpos(tx: int, ty: int) -> Vector2:
	return ORIGIN + Vector2((tx + 0.5) * T, (ty + 0.5) * T)


func _rpt(r: Rect2i, rng: RandomNumberGenerator, margin: int) -> Vector2:
	for k in 30:
		var x := rng.randi_range(r.position.x + margin, r.end.x - 1 - margin)
		var y := rng.randi_range(r.position.y + margin, r.end.y - 1 - margin)
		if tiles[y * DW + x] == 1:
			return _wpos(x, y) + Vector2(0.0, 6.0)
	return _wpos(r.position.x + r.size.x / 2, r.position.y + r.size.y / 2) + Vector2(0.0, 6.0)


var biome := "wood"
const SUB_MAX := 5          # Untergebiete pro Welt, das letzte hat den Endboss
const SUB_BASE := {"wood": 0, "shore": 2, "desert": 4, "graveyard": 5}
var sub := 1
var descend_end := false    # Portal nach dem Endboss: zurück zum Anfang


const GRUFT_FLOORS := 100


func is_final() -> bool:
	if mode == "cave":
		return true
	if g.gruft2d:
		return sub % 5 == 0   # Uralte Gruft: alle 5 Ebenen ein Hüter
	return sub >= SUB_MAX


## Letzte Ebene des aktuellen Laufs (Gruft: 100, Welten: 5)
func last_sub() -> int:
	return GRUFT_FLOORS if g.gruft2d else SUB_MAX


## Welcher Wald-Boss gilt gerade? In der Gruft wechseln die Hüter alle 5 Ebenen durch.
func boss_biome() -> String:
	if g.gruft2d:
		return str(gruft_boss()[3])
	return biome


## Lauf-Plan der Gruft: Gebiet je Ebene und Reihenfolge der Hüter (aus dem Lauf-Startwert)
var gruft_biomes: Array = []
var gruft_order: Array = []
var foe_pool: Array = []
## Höhlen aus der Wildnis: feste Gegnerauswahl, festes Thema, Beute-Faktor
var force_foes: Array = []
var force_theme := -1
var loot_mult := 1.0


func gruft_plan(run_seed: int) -> void:
	var r := RandomNumberGenerator.new()
	r.seed = run_seed
	gruft_order = []
	for i in range(GRUFT_BOSSES.size() - 1):
		gruft_order.append(i)
	for i in range(gruft_order.size() - 1, 0, -1):
		var j := r.randi() % (i + 1)
		var tmp = gruft_order[i]
		gruft_order[i] = gruft_order[j]
		gruft_order[j] = tmp
	gruft_order.append(GRUFT_BOSSES.size() - 1)
	gruft_biomes = [""]
	var prev := ""
	for fl in range(1, GRUFT_FLOORS + 1):
		var b := ""
		if fl % 5 == 0:
			b = str(GRUFT_BOSSES[int(gruft_order[fl / 5 - 1])][3])
		else:
			for tries in 8:
				b = str(GRUFT_BIOMES[r.randi() % GRUFT_BIOMES.size()])
				if b != prev:
					break
		gruft_biomes.append(b)
		prev = b


func gruft_biome(fl: int) -> String:
	if fl >= 1 and fl < gruft_biomes.size():
		return str(gruft_biomes[fl])
	return "graveyard"


func gruft_boss_id() -> int:
	if gruft_order.is_empty():
		gruft_plan(1)
	return int(gruft_order[clampi(sub / 5, 1, 20) - 1])


func gruft_boss() -> Array:
	return GRUFT_BOSSES[gruft_boss_id()]


## Gegnerauswahl dieser Ebene: Gebietsgegner, einige weggelassen, dazu Gäste aus anderen Gebieten
func _make_foe_pool(sd: int) -> void:
	foe_pool = []
	if not (mode == "forest" and bool(g.gruft2d)):
		return
	var base: Array = _hostile(BIOME_FOES.get(biome, BIOME_FOES["wood"])).duplicate()
	var r := RandomNumberGenerator.new()
	r.seed = sd + 77
	var uniq: Array = []
	for k in base:
		if not (k in uniq):
			uniq.append(k)
	while uniq.size() > 5 and r.randf() < 0.7:
		uniq.remove_at(r.randi() % uniq.size())
	var guests: Array = []
	if biome == "deep":
		guests = ["maw", "kslime", "slime", "ghost", "skbone", "snake"]
	else:
		for b in BIOME_FOES:
			for k in _hostile(BIOME_FOES[b]):
				if not (k in guests) and not (k in WATER_FOES) and k != "maw":
					guests.append(k)
	for n in 3:
		var cand: Array = []
		for k in guests:
			if not (k in uniq):
				cand.append(k)
		if cand.is_empty():
			break
		uniq.append(cand[r.randi() % cand.size()])
	foe_pool = uniq


func _foes() -> Array:
	if not foe_pool.is_empty():
		return foe_pool
	return _hostile(BIOME_FOES[biome] if BIOME_FOES.has(biome) else BIOME_FOES["wood"])


## Treppe ins nächste Untergebiet statt Boss (Untergebiete 1-4)
func _stairs_room(_r: Rect2i, rng: RandomNumberGenerator, foes: Array) -> void:
	var r0: Rect2i = rooms[0]
	var c0 := _wpos(r0.position.x + r0.size.x / 2, r0.position.y + r0.size.y / 2)
	var cand: Array = []
	for i in range(1, rooms.size()):
		var ri: Rect2i = rooms[i]
		var ci := _wpos(ri.position.x + ri.size.x / 2, ri.position.y + ri.size.y / 2)
		cand.append([c0.distance_to(ci), i])
	cand.sort_custom(func(x, y): return float(x[0]) > float(y[0]))
	var pick: Array = cand[rng.randi() % maxi(1, mini(cand.size(), maxi(2, cand.size() / 2)))] if not cand.is_empty() else [0.0, boss_room]
	var pr: Rect2i = rooms[int(pick[1])]
	var c := _wpos(pr.position.x + pr.size.x / 2, pr.position.y + pr.size.y / 2)
	pending_portal = c + Vector2(0.0, -4.0)
	descend_pos = Vector2.ZERO
	descend_end = false
	for k in 3:
		_spawn_enemy(foes[rng.randi() % foes.size()], _rpt(pr, rng, 1), false)


## So viele Gegner müssen fallen, bis sich das Portal öffnet
func mob_need() -> int:
	return ceili(float(mob_total) * PORTAL_NEED)


## Das Portal ist noch versiegelt (Untergebiete ohne Boss)
func portal_sealed() -> bool:
	return pending_portal != Vector2.ZERO and descend_pos == Vector2.ZERO


## Portal im aktuellen Gebiet (offen oder noch versteckt) - für Tests
func portal_pos() -> Vector2:
	return descend_pos if descend_pos != Vector2.ZERO else pending_portal


## Koop: Startwert des Laufs (alle Ebenen leiten sich davon ab), Gegner-Nummern, Abgleich
var root_seed := 0
var _eid := 0
var _mir_ok := false
var _party: Array = []      # [[Peer, Position]] der Mitspieler in derselben Ebene
var _master := true         # steuere ich die Gegner dieser Ebene?
var _master_id := 0
var lvl_t := 0.0            # Sekunden in dieser Ebene
## Stufe der Höhle: immer stärker als die Wildnis draußen. Wird beim Erzeugen gesetzt (wild_lvl von außen für Wildnis-Höhlen).
var area_lvl := 1
var wild_lvl := 0
var respawns: Array = []    # {kind, p, t}: Monster wachsen nach (zum Leveln und Farmen)
const RESPAWN_T := 35.0


## Kennung der Ebene: Mitspieler mit gleicher Kennung spielen zusammen
func inst_key() -> String:
	return "%s|%s|%d|%d|%d" % [mode, biome, sub, depth, seed_v]


## Startwert einer tieferen Ebene: für alle Mitspieler gleich
func level_seed(n: int) -> int:
	return absi(hash([root_seed, n])) | 1


func gen(sd: int, forest: bool = false, sea: bool = false, floor_n: int = 1, space: bool = false, biome_p: String = "wood", sub_p: int = 1) -> void:
	# Gleicher Startwert = gleiche Ebene (auch Gegner-Zufall), danach wieder echter Zufall
	seed(sd)
	_eid = 0
	_mir_ok = false
	lvl_t = 0.0
	respawns.clear()
	_gen_body(sd, forest, sea, floor_n, space, biome_p, sub_p)
	randomize()


func _gen_body(sd: int, forest: bool, sea: bool, floor_n: int, space: bool, biome_p: String, sub_p: int) -> void:
	seed_v = sd
	biome = biome_p if forest else "wood"
	mode = "sea" if sea else ("forest" if forest else ("space" if space else "cave"))
	sub = sub_p
	_make_foe_pool(sd)
	descend_end = false
	var base_d: int = int(SUB_BASE.get(biome, 0)) + (3 if sea else 0) + (6 if space else 0)
	depth = floor_n if mode == "cave" else (sub_p if (forest and g.gruft2d) else 1 + base_d + (sub_p - 1) * 2)
	if wild_lvl > 0:
		area_lvl = wild_lvl + 8
	elif mode == "forest" and g.gruft2d:
		area_lvl = 5 + int(float(sub_p) * 1.5)
	else:
		area_lvl = 5 + depth * 2
	descend_pos = Vector2.ZERO
	lift_pos = Vector2.ZERO
	var organic := forest or sea
	var rng := RandomNumberGenerator.new()
	rng.seed = sd
	theme = 5 if sea else (4 if forest else rng.randi() % 4)
	if force_theme >= 0 and mode == "cave":
		theme = force_theme
	if space:
		theme = 6
	bubbles.clear()
	debris.clear()
	shards.clear()
	weapon_found = false
	holos.clear()
	spells.clear()
	trees.clear()
	pools.clear()
	tiles.resize(DW * DH)
	tiles.fill(0)
	seen.resize(DW * DH)
	seen.fill(0)
	rooms.clear()
	enemies.clear()
	chests.clear()
	props.clear()
	decor.clear()
	braziers.clear()
	bigdeco.clear()
	glows.clear()
	shots.clear()
	strikes.clear()
	booms.clear()
	digs.clear()
	loot.clear()
	torches.clear()
	pops.clear()
	kills = 0
	boss_dead = false
	boss_intro = false
	arena_r = 0.0
	pending_portal = Vector2.ZERO
	mob_total = 0
	mob_dead = 0
	hit_done = false
	run_coins = 0
	run_gems = 0
	var want := rng.randi_range(22, 28) + mini(depth / 12, 4)
	var tries := 0
	while rooms.size() < want and tries < 1500:
		tries += 1
		var w := rng.randi_range(6, 13)
		var h := rng.randi_range(5, 9)
		var x := rng.randi_range(2, DW - w - 3)
		var y := rng.randi_range(2, DH - h - 3)
		var r := Rect2i(x, y, w, h)
		var ok := true
		for o in rooms:
			var orr: Rect2i = o
			if r.grow(3).intersects(orr):
				ok = false
				break
		if ok:
			rooms.append(r)
	rooms.sort_custom(func(a, b): return a.position.x < b.position.x)
	for rv in rooms:
		var r: Rect2i = rv
		for y in range(r.position.y, r.end.y):
			for x in range(r.position.x, r.end.x):
				if organic:
					var ex := (float(x) + 0.5 - (r.position.x + r.size.x * 0.5)) / (r.size.x * 0.5 + 0.6)
					var ey := (float(y) + 0.5 - (r.position.y + r.size.y * 0.5)) / (r.size.y * 0.5 + 0.6)
					if ex * ex + ey * ey > 1.0:
						continue
				tiles[y * DW + x] = 1
	# Gänge: Kette von links nach rechts plus ein paar Abkürzungen
	for i in range(rooms.size() - 1):
		_connect(rooms[i], rooms[i + 1], rng)
	for k in 8:
		var a := rng.randi_range(0, rooms.size() - 1)
		var b := rng.randi_range(0, rooms.size() - 1)
		if a != b:
			_connect(rooms[a], rooms[b], rng)
	if organic:
		_erode(rng, forest)
	# Säulen in großen Räumen
	for rv in rooms:
		if organic:
			break
		var r: Rect2i = rv
		if r.size.x >= 9 and r.size.y >= 7 and rng.randf() < 0.7:
			for p in [Vector2i(r.position.x + 2, r.position.y + 2), Vector2i(r.end.x - 3, r.position.y + 2),
					Vector2i(r.position.x + 2, r.end.y - 3), Vector2i(r.end.x - 3, r.end.y - 3)]:
				tiles[p.y * DW + p.x] = 0
	# Start- und Bossraum
	var r0: Rect2i = rooms[0]
	spawn = _wpos(r0.position.x + r0.size.x / 2, r0.position.y + r0.size.y / 2)
	exit_pos = spawn + Vector2(0.0, -4.0)
	if mode == "cave" and depth == 1 and int(g.deep_cp) > 1:
		lift_pos = spawn + Vector2(36.0 if r0.size.x >= 7 else 0.0, 0.0 if r0.size.x >= 7 else 30.0)
	var dist := _bfs(Vector2i(r0.position.x + r0.size.x / 2, r0.position.y + r0.size.y / 2))
	var best := -1
	for i in range(1, rooms.size()):
		var rr: Rect2i = rooms[i]
		var d: int = dist[(rr.position.y + rr.size.y / 2) * DW + rr.position.x + rr.size.x / 2]
		if d > best:
			best = d
			boss_room = i
	# Inhalt
	for i in rooms.size():
		var r: Rect2i = rooms[i]
		if forest:
			_fill_forest_room(r, rng, i)
			continue
		if sea:
			_fill_sea_room(r, rng, i)
			continue
		_torches_for(r, rng)
		if i == 0:
			continue
		if i == boss_room and mode == "space" and not is_final():
			_stairs_room(r, rng, ["buddy", "toaster", "alien3"])
			continue
		if i == boss_room:
			if space:
				_spawn_enemy("alienqueen", _wpos(r.position.x + r.size.x / 2, r.position.y + r.size.y / 2 + 1), true)
				for k2 in 3:
					_spawn_enemy(["buddy", "toaster", "alien3"][k2], _rpt(r, rng, 1), false)
				_add_big("st_console", r.position.x + r.size.x / 2, r.position.y)
			else:
				_spawn_boss(r, rng)
			continue
		var area := r.size.x * r.size.y
		var n := clampi(area / 22 + rng.randi_range(0, 1) + depth / 8, 1, 5 + depth / 15)
		for k in n:
			var foes: Array = force_foes if not force_foes.is_empty() else THEME_FOES[theme]
			var kind: String = foes[rng.randi() % foes.size()]
			_spawn_enemy(kind, _rpt(r, rng, 1), false)
		if rng.randf() < minf(0.16 * loot_mult, 0.6):
			var cpos := _wpos(r.position.x + rng.randi_range(1, r.size.x - 2), r.position.y) + Vector2(0.0, 6.0)
			var ctier := 1 if rng.randf() < (0.28 if loot_mult <= 1.0 else 0.7) else 0
			chests.append({"p": cpos, "open": false, "tier": ctier, "mimic": ctier == 0 and rng.randf() < 0.22})
			for k in rng.randi_range(1, 2) + ctier:
				decor.append({"p": cpos + Vector2(rng.randf_range(-22.0, 22.0), rng.randf_range(4.0, 14.0)),
						"k": ["gold_a", "gold_b", "gold_c"][rng.randi() % 3]})
		# Breakable Pots: kleine Gruppen von Töpfen in der Raumecke
		if rng.randf() < 0.6:
			var pc0 := _rpt(r, rng, 0)
			var pcol: int = POT_COL[theme] if theme < POT_COL.size() else 0
			for k in rng.randi_range(2, 4):
				var pp0 := pc0 + Vector2(rng.randf_range(-14.0, 14.0), rng.randf_range(-6.0, 6.0))
				props.append({"p": pp0, "kind": "pot", "v": rng.randi() % 3, "c": pcol, "hp": 1.0, "shake": 0.0})
		for k in rng.randi_range(1, 4):
			var roll2 := rng.randf()
			var pk := "vase" if roll2 < 0.45 else ("crate" if roll2 < 0.75 else "barrel")
			if space:
				pk = "stcrate"
			props.append({"p": _rpt(r, rng, 0), "kind": pk, "v": rng.randi() % 5, "hp": 1.0 if pk == "vase" else 2.0,
					"shake": 0.0})
		if r.size.x >= 8 and r.size.y >= 6 and rng.randf() < 0.55 and not space:
			_add_brazier(r.position.x + 1, r.end.y - 2)
			_add_brazier(r.end.x - 2, r.end.y - 2)
		if rng.randf() < 0.3 and not space:
			decor.append({"p": _rpt(r, rng, 1), "k": "shield"})
		var smalls: Array = DECO_SMALL[theme]
		for k in rng.randi_range(2, 5):
			decor.append({"p": _rpt(r, rng, 0) + Vector2(rng.randf_range(-5, 5), 0), "k": smalls[rng.randi() % smalls.size()]})
		if rng.randf() < 0.7:
			var bigs: Array = DECO_BIG[theme]
			_add_big(bigs[rng.randi() % bigs.size()], r.position.x + rng.randi_range(1, r.size.x - 2), r.position.y)
		if rng.randf() < 0.45:
			digs.append({"p": _rpt(r, rng, 1), "done": false})
		if space and rng.randf() < 0.45:
			holos.append({"p": _rpt(r, rng, 1), "k": rng.randi() % 4})
	_add_pools(rng)
	var gset: Array = GLOW_SET[theme]
	if forest and GLOW_FOREST.has(biome):
		gset = GLOW_FOREST[biome]
	elif forest:
		gset = GLOW_SET[{"deep": 5, "ice": 3, "lava": 2}.get(biome, 0)]
	for gi in range(1, rooms.size()):
		var gr: Rect2i = rooms[gi]
		var gcount: int = rng.randi_range(1, 3 if theme == 3 else 2)
		if forest:
			gcount = 1 if rng.randf() < 0.45 else 0
		for k in gcount:
			var gp := _rpt(gr, rng, 0) + Vector2(rng.randf_range(-6, 6), 0)
			if _tile_at(gp) != 1:
				continue
			var gd: Array = gset[rng.randi() % gset.size()]
			glows.append({"p": gp, "k": "c_" + str(gd[0]), "col": gd[1], "ph": rng.randf() * TAU})
	if theme == 2 and boss_room > 0:
		var brr: Rect2i = rooms[boss_room]
		glows.append({"p": _wpos(brr.position.x + brr.size.x / 2, brr.end.y - 2) + Vector2(0, 6), "k": "c_gate_fire",
				"col": Color(1.0, 0.5, 0.2), "ph": 0.0})
	_place_ores(rng)
	if not pools.is_empty():
		for arr in [props, decor, bigdeco]:
			for n in range(arr.size() - 1, -1, -1):
				var q: Vector2 = arr[n]["p"]
				if _tile_at(q) == 2 or _tile_at(q + Vector2(0, -8)) == 2:
					arr.remove_at(n)
		for n in range(trees.size() - 1, -1, -1):
			if not trees[n]["edge"] and _tile_at(trees[n]["p"]) == 2:
				trees.remove_at(n)


## Tropenfrüchte: in der Gruft öfter, am Ufer/Unterwasser/Wüste am meisten
func trop_chance() -> float:
	if mode == "sea":
		return 0.2
	if mode != "forest":
		return 0.0
	var c := 0.3 if bool(g.gruft2d) else 0.12
	if biome in ["shore", "deep", "desert"]:
		c += 0.15
	return c


func _trop_pick() -> String:
	var lst: Array = g.ItemsScript.TROPIC_ORDER
	match biome:
		"shore", "deep":
			lst = ["tf_kokos", "tf_ananas", "tf_banane", "tf_melone"]
		"desert":
			lst = ["tf_melone", "tf_ananas", "tf_kiwi", "tf_avocado"]
		"wood", "graveyard":
			lst = ["tf_erdbeere", "tf_pfirsich", "tf_kiwi", "tf_avocado", "tf_banane"]
	return str(lst[randi() % lst.size()])


## Schwierigkeit der Gegend (1-100) für Erz-Stufen
func ore_level() -> int:
	if mode == "forest" and bool(g.gruft2d):
		return sub
	if mode == "cave":
		return depth
	if mode == "forest":
		return 4 + sub * 5
	return 25 + sub * 6


## Erzadern: glitzernde Felsen, die mit der Waffe abgebaut werden
func _place_ores(rng: RandomNumberGenerator) -> void:
	if rooms.size() < 2:
		return
	var lvl := ore_level()
	for k in rng.randi_range(2, 4):
		var rr: Rect2i = rooms[1 + rng.randi() % (rooms.size() - 1)]
		var op := _rpt(rr, rng, 1)
		if _tile_at(op) != 1:
			continue
		var tr := clampi(1 + lvl / 25, 1, 4)
		if tr > 1 and rng.randf() < 0.35:
			tr -= 1
		var oid: String = g.ItemsScript.ore_of_tier(tr, rng.randi())
		props.append({"p": op, "kind": "ore", "ore": oid, "v": rng.randi() % 2, "hp": 3.0 + float(tr), "shake": 0.0})


func _tile_at(q: Vector2) -> int:
	var tx := floori((q.x - ORIGIN.x) / T)
	var ty := floori((q.y - ORIGIN.y) / T)
	if tx < 0 or ty < 0 or tx >= DW or ty >= DH:
		return 0
	return tiles[ty * DW + tx]


## Lava- und Wasserbecken in größeren Räumen (nicht im Start- und Bossraum).
func _add_pools(rng: RandomNumberGenerator) -> void:
	if theme == 0 or theme == 5 or theme == 6:
		return
	var placed: Array = []
	for i in range(1, rooms.size()):
		if i == boss_room:
			continue
		var r: Rect2i = rooms[i]
		if r.size.x < 8 or r.size.y < 6 or rng.randf() > (0.9 if biome == "shore" else (0.12 if biome in ["desert", "graveyard", "deep", "lava"] else 0.55)):
			continue
		var cx := r.position.x + (2 if rng.randf() < 0.5 else r.size.x - 4)
		var cy := r.position.y + r.size.y / 2
		var rw := rng.randi_range(1, 2)
		var cells: Array = []
		for y in range(cy - 1, cy + 2):
			for x in range(cx - rw, cx + rw + 1):
				if x <= r.position.x or x >= r.end.x - 1 or y <= r.position.y or y >= r.end.y - 1:
					continue
				if absi(x - cx) == rw and absi(y - cy) == 1:
					continue
				if tiles[y * DW + x] == 1:
					cells.append(y * DW + x)
		for c in cells:
			tiles[int(c)] = 2
		placed.append(cells)
		pools.append(_wpos(cx, cy))
	if not reachable_all() or _blocked_stuff():
		for cells in placed:
			for c in cells:
				tiles[int(c)] = 1
		pools.clear()


func _blocked_stuff() -> bool:
	for e in enemies:
		if blocked(e["p"]):
			return true
	for c in chests:
		if blocked(c["p"]):
			return true
	for d in digs:
		if blocked(d["p"]):
			return true
	return false


## Wald: Ränder ausfransen, damit die Lichtungen natürlich wirken.
func _erode(rng: RandomNumberGenerator, edge_trees: bool = true) -> void:
	for pass_n in 2:
		var add: Array = []
		for y in range(2, DH - 2):
			for x in range(2, DW - 2):
				var i := y * DW + x
				if tiles[i] == 1:
					continue
				var nb := 0
				for dy in range(-1, 2):
					for dx in range(-1, 2):
						if tiles[(y + dy) * DW + x + dx] == 1:
							nb += 1
				if nb >= 5 or (nb >= 3 and rng.randf() < 0.18):
					add.append(i)
		for i in add:
			tiles[int(i)] = 1
	# Randbäume auf Wandfeldern, die an Boden grenzen
	if not edge_trees:
		return
	for y in range(1, DH - 1):
		for x in range(1, DW - 1):
			var i := y * DW + x
			if tiles[i] == 1:
				continue
			if is_floor(x, y + 1) or is_floor(x - 1, y) or is_floor(x + 1, y) or is_floor(x, y - 1):
				if rng.randf() < 0.75:
					trees.append({"p": _wpos(x, y) + Vector2(rng.randf_range(-3, 3), 7.0), "k": (3 + rng.randi() % 3) if biome == "deep" else rng.randi() % 3,
							"v": rng.randi() % 4, "edge": true})


func _fill_sea_room(r: Rect2i, rng: RandomNumberGenerator, i: int) -> void:
	# Seetang und Korallen (wiegen sich, blockieren nicht)
	for k in rng.randi_range(4, 9):
		trees.append({"p": _rpt(r, rng, 0) + Vector2(rng.randf_range(-5, 5), 0), "k": 3 + rng.randi() % 3,
				"v": rng.randi() % 4, "edge": false, "soft": true})
	for k in rng.randi_range(1, 3):
		decor.append({"p": _rpt(r, rng, 0), "k": DECO_SMALL[5][rng.randi() % DECO_SMALL[5].size()]})
	for k in rng.randi_range(1, 4):
		props.append({"p": _rpt(r, rng, 0), "kind": "clam" if rng.randf() < 0.6 else "crate", "v": rng.randi() % 4,
				"hp": 2.0, "shake": 0.0})
	if i == 0:
		return
	if i == boss_room and not is_final():
		_stairs_room(r, rng, ["fish", "fish", "jelly"] if KINDS.has("jelly") else ["fish"])
		return
	if i == boss_room:
		_spawn_enemy("bigfish", _wpos(r.position.x + r.size.x / 2, r.position.y + r.size.y / 2), true)
		for k in 3:
			_spawn_enemy("fish", _rpt(r, rng, 1), false)
		_add_big("s_totem_moss", r.position.x + 2, r.position.y + 1)
		_add_big("s_totem", r.end.x - 3, r.position.y + 1)
		return
	var n := clampi(r.size.x * r.size.y / 24 + rng.randi_range(0, 1), 1, 5)
	for k in n:
		var foes: Array = THEME_FOES[5]
		_spawn_enemy(foes[rng.randi() % foes.size()], _rpt(r, rng, 1), false)
	if rng.randf() < 0.14:
		chests.append({"p": _rpt(r, rng, 1), "open": false, "tier": 1 if rng.randf() < 0.35 else 0, "mimic": rng.randf() < 0.1})
	if rng.randf() < 0.5:
		digs.append({"p": _rpt(r, rng, 1), "done": false})
	if rng.randf() < 0.6:
		var bigs: Array = DECO_BIG[5]
		_add_big(bigs[rng.randi() % bigs.size()], r.position.x + rng.randi_range(1, r.size.x - 2), r.position.y + 1)


## Zerstörbare Deko je Gebiet - viel Abwechslung, Pilze nur selten
func _forest_prop(rng: RandomNumberGenerator) -> String:
	var w: Array
	match biome:
		"desert":
			w = [["bush", 30], ["rockp", 30], ["log", 20], ["stump", 12], ["shroom", 0]]
		"graveyard":
			w = [["rockp", 30], ["stump", 25], ["log", 20], ["bush", 15], ["shroom", 4]]
		"shore":
			w = [["bush", 24], ["flower", 22], ["rockp", 26], ["log", 18], ["stump", 6], ["shroom", 4]]
		"deep":
			w = [["rockp", 38], ["flower", 24], ["bush", 20], ["log", 14], ["shroom", 4]]
		"ice":
			w = [["rockp", 40], ["stump", 22], ["log", 16], ["bush", 16], ["shroom", 6]]
		"lava":
			w = [["rockp", 46], ["stump", 22], ["log", 14], ["bush", 12], ["shroom", 0]]
		_:
			w = [["bush", 26], ["flower", 24], ["log", 16], ["stump", 14], ["rockp", 12], ["shroom", 5]]
	var tot := 0
	for e in w:
		tot += int(e[1])
	var roll := rng.randi() % tot
	for e in w:
		roll -= int(e[1])
		if roll < 0:
			return str(e[0])
	return "bush"


func _ambient_kind(rng: RandomNumberGenerator) -> String:
	match biome:
		"wood":
			return ["deer", "bunny", "fox", "bunny"][rng.randi() % 4]
		"graveyard":
			return ["bat", "ghost", "bat", "skeleton"][rng.randi() % 4]
		"deep":
			return ["fish", "fish", "dart"][rng.randi() % 3]
		"ice":
			return ["bat", "bunny", "bat", "wolf"][rng.randi() % 4]
		"lava":
			return ["bat", "bat", "imp"][rng.randi() % 3]
	return ["fox", "bunny", "fox", "deer"][rng.randi() % 4]


func _fill_forest_room(r: Rect2i, rng: RandomNumberGenerator, i: int) -> void:
	if r.size.x >= 7 and r.size.y >= 6:
		for k in (rng.randi_range(0, 1) if biome == "desert" else rng.randi_range(1, 3)):
			var tp := _rpt(r, rng, 2)
			if tp.distance_to(spawn) > 40.0:
				if biome == "deep":
					trees.append({"p": tp, "k": 3 + rng.randi() % 3, "v": rng.randi() % 4, "edge": false, "soft": true})
				else:
					trees.append({"p": tp, "k": rng.randi() % 3, "v": rng.randi() % 4, "edge": false})
	var smalls: Array = DECO_SMALL[4]
	if biome == "desert":
		smalls = ["rock_a", "rock_b", "bone_0", "bone_2", "dry_b", "dry_c", "rock_a"]
	elif biome == "shore":
		smalls = ["rock_a", "rock_b", "plant_s", "bone_1", "plant_b"]
	elif biome == "deep":
		smalls = DECO_SMALL[5].duplicate()
		smalls.append_array(["plant_s", "plant_b", "rock_a", "bone_1"])
	elif biome == "ice":
		smalls = DECO_SMALL[3].duplicate()
		smalls.append_array(["rock_b", "bone_3"])
	elif biome == "lava":
		smalls = DECO_SMALL[2].duplicate()
		smalls.append_array(["bone_7", "dry_c", "rock_a"])
	elif biome == "graveyard":
		smalls = []
		for gi in range(1, 18):
			smalls.append("ug_%d" % gi)
		smalls.append_array(["ur_3", "ur_4", "bone_0", "bone_2", "bone_3", "ug_9", "ug_10", "ug_12"])
	if biome == "desert":
		smalls.append_array(["bone_6", "bone_7", "bone_3", "ur_4"])
	for k in rng.randi_range(3, 7):
		decor.append({"p": _rpt(r, rng, 0) + Vector2(rng.randf_range(-5, 5), 0), "k": smalls[rng.randi() % smalls.size()]})
	if biome == "graveyard" and rng.randf() < 0.5:
		decor.append({"p": _rpt(r, rng, 1), "k": "ur_%d" % (1 + rng.randi() % 2)})
	for k in rng.randi_range(2, 4):
		var pk := _forest_prop(rng)
		props.append({"p": _rpt(r, rng, 0), "kind": pk, "v": rng.randi() % 6, "hp": 1.0 if (pk == "shroom" or pk == "flower") else 2.0, "shake": 0.0})
	for k in rng.randi_range(0, 2):
		_spawn_enemy(_ambient_kind(rng), _rpt(r, rng, 1), false)
	if i == 0:
		return
	if i == boss_room and not is_final():
		var sf: Array = _foes()
		_stairs_room(r, rng, sf)
		return
	if i == boss_room:
		var bc := _wpos(r.position.x + r.size.x / 2, r.position.y + r.size.y / 2)
		var boss_kind: String = str(gruft_boss()[2]) if g.gruft2d else str((FOREST_BOSS.get(boss_biome(), FOREST_BOSS["wood"]) as Array)[2])
		_spawn_enemy(boss_kind, bc, true)
		_build_arena(bc, rng)
		if biome == "graveyard":
			decor.append({"p": bc + Vector2(-34, 18), "k": "lich"})
			decor.append({"p": bc + Vector2(30, -22), "k": "skdoor"})
		var hf := _foes()
		for k in 3:
			_spawn_enemy(hf[rng.randi() % hf.size()], _rpt(r, rng, 1), false)
		return
	var n := clampi(r.size.x * r.size.y / 26 + rng.randi_range(0, 1), 1, 4)
	for k in n:
		var foes: Array = _foes()
		_spawn_enemy(foes[rng.randi() % foes.size()], _rpt(r, rng, 1), false)
	if rng.randf() < 0.1:
		var cpos := _rpt(r, rng, 1)
		chests.append({"p": cpos, "open": false, "tier": 1 if rng.randf() < 0.25 else 0, "mimic": rng.randf() < 0.12})
	if rng.randf() < 0.5:
		digs.append({"p": _rpt(r, rng, 1), "done": false})
	if rng.randf() < 0.5:
		var bigs: Array = DECO_BIG[4]
		_add_big(bigs[rng.randi() % bigs.size()], r.position.x + rng.randi_range(1, r.size.x - 2), r.position.y + 1)


func _add_big(k: String, tx: int, ty: int) -> void:
	if tiles[ty * DW + tx] != 1:
		return
	var bp := _wpos(tx, ty) + Vector2(0.0, 7.0)
	for c in chests:
		if (c["p"] as Vector2).distance_to(bp) < 30.0:
			return
	for b in braziers:
		if (b as Vector2).distance_to(bp) < 24.0:
			return
	var w: float = float((obj[k] as Texture2D).get_width())
	var half := int(ceil(w * 0.32 / 16.0)) + 1
	for dx in range(-half, half + 1):
		var xx := tx + dx
		if xx < 1 or xx >= DW - 1 or (mode == "cave" and tiles[(ty - 1) * DW + xx] == 1):
			return
		if mode != "cave" and tiles[ty * DW + xx] != 1:
			return
	bigdeco.append({"p": bp, "k": k, "w": w})


func _add_brazier(tx: int, ty: int) -> void:
	if tiles[ty * DW + tx] != 1:
		return
	var bp := _wpos(tx, ty) + Vector2(0.0, 4.0)
	for c in chests:
		if (c["p"] as Vector2).distance_to(bp) < 24.0:
			return
	braziers.append(bp)


func _connect(ra: Rect2i, rb: Rect2i, rng: RandomNumberGenerator) -> void:
	var ca := Vector2i(ra.position.x + ra.size.x / 2, ra.position.y + ra.size.y / 2)
	var cb := Vector2i(rb.position.x + rb.size.x / 2, rb.position.y + rb.size.y / 2)
	if rng.randf() < 0.5:
		_hline(ca.x, cb.x, ca.y)
		_vline(ca.y, cb.y, cb.x)
	else:
		_vline(ca.y, cb.y, ca.x)
		_hline(ca.x, cb.x, cb.y)


func _bfs(start: Vector2i) -> PackedInt32Array:
	var dist := PackedInt32Array()
	dist.resize(DW * DH)
	dist.fill(-1)
	var queue: Array = [start]
	dist[start.y * DW + start.x] = 0
	var head := 0
	while head < queue.size():
		var c: Vector2i = queue[head]
		head += 1
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var n: Vector2i = c + d
			if n.x < 0 or n.y < 0 or n.x >= DW or n.y >= DH:
				continue
			var ni := n.y * DW + n.x
			if tiles[ni] == 1 and dist[ni] < 0:
				dist[ni] = dist[c.y * DW + c.x] + 1
				queue.append(n)
	return dist


func reachable_all() -> bool:
	var r0: Rect2i = rooms[0]
	var dist := _bfs(Vector2i(r0.position.x + r0.size.x / 2, r0.position.y + r0.size.y / 2))
	for rv in rooms:
		var r: Rect2i = rv
		if dist[(r.position.y + r.size.y / 2) * DW + r.position.x + r.size.x / 2] < 0:
			return false
	return true


func _torches_for(r: Rect2i, rng: RandomNumberGenerator) -> void:
	var xs: Array = [r.position.x + 1, r.end.x - 2]
	if r.size.x >= 9:
		xs.append(r.position.x + r.size.x / 2)
	for x in xs:
		var ty := r.position.y - 1
		if ty > 0 and tiles[ty * DW + int(x)] == 0 and rng.randf() < 0.85:
			torches.append(_wpos(int(x), ty))


## Nur feindliche Arten aus einer Liste (ohne Rehe, Hasen, Füchse)
static func _hostile(list: Array) -> Array:
	var out: Array = []
	for k in list:
		if not KINDS[k].has("peaceful"):
			out.append(k)
	return out


## Leben eines Hüters/Endbosses (Basiswert auf Ebene 1)
static func boss_hp(kind: String, world: bool) -> float:
	var hp := 26.0 if kind == "goblin" else 32.0
	if kind == "slime" or kind == "worm":
		hp = 30.0
	elif kind == "bear":
		hp = 34.0
	elif kind == "frostguard":
		hp = 40.0
	elif kind == "demon":
		hp = 38.0
	elif kind == "bigfish":
		hp = 36.0
	if world:
		hp *= 1.6
	return hp


func _spawn_enemy(kind: String, pos: Vector2, boss: bool) -> void:
	var info: Dictionary = KINDS[kind]
	var hp: float = info["hp"]
	var sc := 1.0
	var spd: float = info["speed"]
	if boss:
		hp = boss_hp(kind, mode != "cave")
		sc = 1.7
		spd *= 0.9
	# Stufe der Höhle: mehr Leben und Schaden je Stufe (etwas stärker als draußen); ab Ebene 3 manchmal Elite
	var dl := float(depth - 1)
	spd *= 1.0 + minf(0.45, dl * 0.012)
	var elite := false
	if not boss and depth >= 3 and not KINDS[kind].has("peaceful") and randf() < minf(0.3, float(depth) * 0.012):
		elite = true
		hp *= 2.0
		sc *= 1.25
	var lvl: int = clampi(area_lvl + randi() % 3 + (3 if elite else 0) + (5 if boss else 0), 1, 215)
	hp *= 1.0 + float(lvl - 1) * 0.12
	var vi := 0
	if not boss and not info.has("peaceful") and not info.has("mine"):
		vi = variant_for(lvl + 10, randi())
		hp *= float(VARIANTS[vi][3])
	if not boss and not info.has("peaceful") and not _respawning:
		mob_total += 1
	enemies.append({"p": pos, "kind": kind, "hp": hp, "max": hp, "st": "idle", "ft": randf() * 2.0, "face": 1.0,
			"cd": 0.0, "boss": boss, "sc": sc, "speed": spd, "kv": Vector2.ZERO, "hit": false, "flash": 0.0,
			"dmg_add": lvl / 8 + int(VARIANTS[vi][4]), "elite": elite, "id": _eid, "lvl": lvl, "home": pos, "var": vi})
	_eid += 1


var _respawning := false


## Besiegte Monster wachsen nach einer Weile am selben Platz nach - aber nicht direkt vor der Nase
func _update_respawns(delta: float) -> void:
	if not _master:
		return
	for n in range(respawns.size() - 1, -1, -1):
		var rs: Dictionary = respawns[n]
		rs["t"] = float(rs["t"]) - delta
		if float(rs["t"]) > 0.0:
			continue
		var rp: Vector2 = rs["p"]
		var near: bool = rp.distance_to(g.player) < 200.0
		for pr in _party:
			if rp.distance_to(pr[1]) < 200.0:
				near = true
		if near:
			rs["t"] = 4.0
			continue
		_respawning = true
		_spawn_enemy(str(rs["kind"]), rp, false)
		_respawning = false
		respawns.remove_at(n)


func _spawn_boss(r: Rect2i, rng: RandomNumberGenerator) -> void:
	var kind := "goblin" if rng.randf() < 0.5 else "skeleton"
	if theme == 1 and rng.randf() < 0.6:
		kind = "slime"
	elif theme == 2 and rng.randf() < 0.6:
		kind = "worm"
	elif theme == 3 and rng.randf() < 0.75:
		kind = "frostguard"
	if theme == 2 and kind != "worm" and rng.randf() < 0.5:
		kind = "demon"
	if kind == "skeleton" and rng.randf() < 0.6:
		kind = "skgold"
	_spawn_enemy(kind, _wpos(r.position.x + r.size.x / 2, r.position.y + r.size.y / 2 + 1), true)
	var foes: Array = force_foes if not force_foes.is_empty() else THEME_FOES[theme]
	for k in 3:
		_spawn_enemy(foes[rng.randi() % foes.size()], _rpt(r, rng, 1), false)
	for x in [r.position.x + 1, r.end.x - 2, r.position.x + r.size.x / 2 - 2, r.position.x + r.size.x / 2 + 2]:
		var ty := r.position.y - 1
		if ty > 0 and tiles[ty * DW + int(x)] == 0:
			torches.append(_wpos(int(x), ty))
	_add_big("throne", r.position.x + r.size.x / 2, r.position.y)
	_add_brazier(r.position.x + 1, r.position.y + 1)
	_add_brazier(r.end.x - 2, r.position.y + 1)
	_add_brazier(r.position.x + 1, r.end.y - 2)
	_add_brazier(r.end.x - 2, r.end.y - 2)


## Endboss-Arena: Ring aus Wahrzeichen des Gebiets, Runenkreis am Boden
func _build_arena(bc: Vector2, rng: RandomNumberGenerator) -> void:
	arena = bc
	arena_r = 52.0
	var ring: Array = {
		"wood": ["stump", "plant_b", "rock_a", "rock_b", "stump", "plant_b"],
		"shore": ["rock_a", "rock_b", "plant_b", "bone_1", "rock_a", "plant_b"],
		"desert": ["bone_0", "bone_2", "bone_7", "dry_b", "bone_3", "dry_c"],
		"graveyard": ["ug_3", "ug_9", "ug_12", "ur_3", "ug_5", "ug_10"],
		"deep": ["rock_a", "plant_b", "rock_b", "bone_1", "plant_s", "rock_a"],
		"ice": ["rock_a", "rock_b", "bone_3", "bone_5", "rock_a", "bone_6"],
		"lava": ["bone_0", "dry_c", "bone_7", "rock_a", "dry_b", "bone_2"],
	}.get(biome, ["rock_a"])
	for k in 10:
		var ang := TAU * float(k) / 10.0 + 0.2
		var rp := bc + Vector2(cos(ang) * 58.0, sin(ang) * 40.0)
		var tx := floori((rp.x - ORIGIN.x) / T)
		var ty := floori((rp.y - ORIGIN.y) / T)
		if is_floor(tx, ty) and rp.distance_to(bc) > 30.0:
			decor.append({"p": rp, "k": ring[k % ring.size()]})


## Runenkreis der Endboss-Arena (Boden, unter allem anderen)
func _draw_arena() -> void:
	if arena_r <= 0.0:
		return
	var col: Color = {"wood": Color(0.55, 1.0, 0.5), "shore": Color(0.45, 0.9, 1.0), "desert": Color(1.0, 0.7, 0.3),
			"graveyard": Color(0.75, 0.5, 1.0), "deep": Color(0.4, 0.85, 1.0), "ice": Color(0.7, 0.9, 1.0),
			"lava": Color(1.0, 0.4, 0.2)}.get(biome, Color(1, 1, 1))
	var pu := 0.55 + 0.45 * sin(t * 2.2)
	g.draw_set_transform(arena + Vector2(0, 6), 0.0, Vector2(1.0, 0.7))
	g.draw_circle(Vector2.ZERO, arena_r, Color(col.r, col.g, col.b, 0.06 + 0.03 * pu))
	g.draw_arc(Vector2.ZERO, arena_r, 0.0, TAU, 48, Color(col.r, col.g, col.b, 0.35 + 0.25 * pu), 1.0)
	g.draw_arc(Vector2.ZERO, arena_r * 0.62, 0.0, TAU, 36, Color(col.r, col.g, col.b, 0.25), 1.0)
	for k in 8:
		var a := TAU * float(k) / 8.0 + t * 0.15
		var p1 := Vector2(cos(a), sin(a)) * arena_r * 0.62
		var p2 := Vector2(cos(a), sin(a)) * arena_r
		g.draw_line(p1, p2, Color(col.r, col.g, col.b, 0.28), 1.0)
		g.draw_rect(Rect2(p2 - Vector2(1.5, 1.5), Vector2(3, 3)), Color(col.r, col.g, col.b, 0.5 + 0.3 * pu))
	g.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## Namen der Hüter in den Höhlen (nach Gegnerart)
const CAVE_BOSS := {"goblin": "Goblin-Häuptling", "skeleton": "Skelett-König", "slime": "Schleimkönig",
		"worm": "Glutwurm", "bear": "Alter Waldbär", "bigfish": "Tiefsee-Schlund", "frostguard": "Frostwächter",
		"demon": "Glutdämon", "skgold": "Goldener Knochenfürst", "alienqueen": "Alien-Königin"}


## Schlüssel für Statistik und Monsterbuch: "wood", "shore", ... für Wald-Endbosse, sonst die Gegnerart
func boss_key(e: Dictionary) -> String:
	if mode == "forest" and bool(g.gruft2d):
		return "gb%d" % gruft_boss_id()
	if mode == "forest" and FOREST_BOSS.has(biome):
		return biome
	return str(e["kind"])


func boss_name() -> String:
	for e in enemies:
		if e["boss"]:
			if mode == "forest" and bool(g.gruft2d):
				return str(gruft_boss()[0])
			if mode == "forest" and FOREST_BOSS.has(biome):
				return str((FOREST_BOSS[boss_biome()] as Array)[0])
			return str(CAVE_BOSS.get(e["kind"], "Hüter"))
	return ""


func boss_title() -> String:
	if mode == "forest" and bool(g.gruft2d):
		return str(gruft_boss()[1])
	if mode == "forest" and FOREST_BOSS.has(biome):
		return str((FOREST_BOSS[boss_biome()] as Array)[1])
	return "Hüter der Tiefe"


## Fundorte einer Gegnerart (für das Monsterbuch)
static func habitats(kind: String) -> Array:
	var out: Array = []
	for i in THEME_FOES.size():
		if i == 4:
			continue
		if kind in THEME_FOES[i]:
			out.append(str(THEMES[i]["name"]))
	var bn := BIOME_NAMES
	for b in ["wood", "shore", "desert", "graveyard", "deep", "ice", "lava"]:
		if kind in BIOME_FOES[b]:
			out.append(bn[b])
	if kind == "mimic":
		out.append("in Truhen")
	return out


func boss_alive() -> Dictionary:
	for e in enemies:
		if e["boss"] and e["st"] != "dead":
			return e
	return {}


## Gebietsname für Anzeigen (Wildwald, Seeufer, Wüste ...)
func area_name() -> String:
	if mode == "forest" and bool(g.gruft2d):
		return "Gruft: %s" % str(BIOME_NAMES.get(biome, "Friedhof"))
	if mode == "forest":
		return str(BIOME_NAMES.get(biome, "Wildwald"))
	return str(THEMES[theme]["name"])


func theme_name() -> String:
	if mode == "forest":
		return area_name()
	if mode == "cave":
		return "%s · Ebene %d" % [str(THEMES[theme]["name"]), depth]
	return str(THEMES[theme]["name"])


# ---------------------------------------------------------------- Kollision

func is_floor(tx: int, ty: int) -> bool:
	if tx < 0 or ty < 0 or tx >= DW or ty >= DH:
		return false
	return tiles[ty * DW + tx] == 1


func blocked(p: Vector2) -> bool:
	var x0 := floori((p.x - 4.0 - ORIGIN.x) / T)
	var x1 := floori((p.x + 3.99 - ORIGIN.x) / T)
	var y0 := floori((p.y - 3.0 - ORIGIN.y) / T)
	var y1 := floori((p.y + 0.99 - ORIGIN.y) / T)
	for ty in range(y0, y1 + 1):
		for tx in range(x0, x1 + 1):
			if not is_floor(tx, ty):
				return true
	for bp in braziers:
		if absf((bp as Vector2).x - p.x) < 10.0 and absf((bp as Vector2).y - 2.0 - p.y) < 6.0:
			return true
	for tr in trees:
		if not tr["edge"] and not tr.has("soft"):
			var tp: Vector2 = tr["p"]
			if absf(tp.x - p.x) < 7.0 and absf(tp.y - 2.0 - p.y) < 4.0:
				return true
	for bd in bigdeco:
		var dp: Vector2 = bd["p"]
		if absf(dp.x - p.x) < float(bd["w"]) * 0.32 and absf(dp.y - 3.0 - p.y) < 5.0:
			return true
	return false


func _move_enemy(e: Dictionary, step: Vector2) -> void:
	if KINDS[e["kind"]].has("turret"):
		return
	if float(e.get("slow", 0.0)) > 0.0:
		step *= 0.45
	var p: Vector2 = e["p"]
	var nx := Vector2(p.x + step.x, p.y)
	if not blocked(nx):
		p = nx
	var ny := Vector2(p.x, p.y + step.y)
	if not blocked(ny):
		p = ny
	e["p"] = p


# ---------------------------------------------------------------- Ablauf

func _frames(kind: String, an: String) -> int:
	var tx: Texture2D = tex["%s_%s" % [kind, an]]
	return int(tx.get_width() / int(KINDS[kind]["fw"]))


func _set_state(e: Dictionary, st: String) -> void:
	e["st"] = st
	e["ft"] = 0.0
	e["hit"] = false


## Zauber wirken: Art hängt von der Waffe ab
func cast(kind: String, from: Vector2, dir: Vector2, dmg: float) -> void:
	match kind:
		"fire":
			spells.append({"k": kind, "p": from, "v": dir * 170.0, "t": 0.0, "dmg": dmg, "hit": [], "boom": -1.0})
		"water":
			spells.append({"k": kind, "p": from, "v": dir * 150.0, "t": 0.0, "dmg": dmg, "hit": [], "boom": -1.0})
		"earth":
			for k in 4:
				spells.append({"k": kind, "p": from + dir * (22.0 + k * 20.0) + Vector2(0, 8), "v": Vector2.ZERO,
						"t": -float(k) * 0.09, "dmg": dmg, "hit": [], "boom": -1.0})
		"tornado":
			spells.append({"k": kind, "p": from + dir * 10.0 + Vector2(0, 8), "v": dir * 70.0, "t": 0.0, "dmg": dmg * 0.5, "hit": [],
					"boom": -1.0, "tick": 0.0})
		"portal":
			var tp: Vector2 = g.get_global_mouse_position() if not g.pad_mode else from + dir * 60.0
			if tp.distance_to(from) > 110.0:
				tp = from + (tp - from).normalized() * 110.0
			spells.append({"k": kind, "p": tp, "v": Vector2.ZERO, "t": 0.0, "dmg": dmg * 1.5, "hit": [], "boom": -1.0})
		_:
			spells.append({"k": "wind", "p": from, "v": dir * 200.0, "t": 0.0, "dmg": dmg, "hit": [], "boom": -1.0})


func _spell_hits(sp: Dictionary, rad: float) -> Array:
	var out: Array = []
	var pp: Vector2 = sp["p"]
	for e in enemies:
		if e["st"] == "dead" or KINDS[e["kind"]].has("peaceful"):
			continue
		if ((e["p"] as Vector2) + Vector2(0, -6)).distance_to(pp) < rad + 6.0 * float(e["sc"]):
			out.append(e)
	return out


func _update_spells(delta: float) -> void:
	for n in range(spells.size() - 1, -1, -1):
		var sp: Dictionary = spells[n]
		sp["t"] = float(sp["t"]) + delta
		var tt: float = sp["t"]
		var k: String = sp["k"]
		var pp: Vector2 = sp["p"]
		var hitlist: Array = sp["hit"]
		if float(sp["boom"]) >= 0.0:
			sp["boom"] = float(sp["boom"]) + delta
			if float(sp["boom"]) > 0.5:
				spells.remove_at(n)
			continue
		if k == "fire" or k == "water" or k == "wind":
			var np: Vector2 = pp + (sp["v"] as Vector2) * delta
			sp["p"] = np
			var hits := _spell_hits(sp, 9.0)
			var wall := not is_floor(floori((np.x - ORIGIN.x) / T), floori((np.y + 6.0 - ORIGIN.y) / T))
			if k == "wind":
				for e in hits:
					if not hitlist.has(e):
						hitlist.append(e)
						_damage_enemy(e, float(sp["dmg"]), (sp["v"] as Vector2).normalized())
				if wall or tt > 0.8:
					spells.remove_at(n)
				continue
			if not hits.is_empty() or wall or tt > 1.6:
				sp["boom"] = 0.0
				var br := 30.0 if k == "fire" else 22.0
				for e in _spell_hits(sp, br):
					_damage_enemy(e, float(sp["dmg"]), ((e["p"] as Vector2) - np).normalized())
					if k == "water":
						e["slow"] = 2.5
				g.shake_t = maxf(g.shake_t, 0.15)
				g._play("stone" if k == "fire" else "water", -4.0, 0.8 if k == "fire" else 1.2)
				g.flash_light(np, 0.8)
		elif k == "earth":
			if tt >= 0.12 and tt - delta < 0.12:
				for e in _spell_hits(sp, 14.0):
					_damage_enemy(e, float(sp["dmg"]), Vector2(0, -1))
				g._play("stone", -8.0, randf_range(0.8, 1.0))
				g.shake_t = maxf(g.shake_t, 0.08)
			if tt > 0.75:
				spells.remove_at(n)
		elif k == "tornado":
			var np2: Vector2 = pp + (sp["v"] as Vector2) * delta
			if is_floor(floori((np2.x - ORIGIN.x) / T), floori((np2.y - 2.0 - ORIGIN.y) / T)):
				sp["p"] = np2
			sp["tick"] = float(sp["tick"]) - delta
			for e in _spell_hits(sp, 18.0):
				_move_enemy(e, (pp - (e["p"] as Vector2)).normalized() * 30.0 * delta)
				if float(sp["tick"]) <= 0.0:
					_damage_enemy(e, float(sp["dmg"]), Vector2.UP)
			if float(sp["tick"]) <= 0.0:
				sp["tick"] = 0.35
			if tt > 2.2:
				spells.remove_at(n)
		elif k == "portal":
			for e in _spell_hits(sp, 46.0):
				_move_enemy(e, (pp - (e["p"] as Vector2)).normalized() * 55.0 * delta)
			if tt >= 1.0 and tt - delta < 1.0:
				for e in _spell_hits(sp, 30.0):
					_damage_enemy(e, float(sp["dmg"]), ((e["p"] as Vector2) - pp).normalized())
				g.shake_t = maxf(g.shake_t, 0.25)
				g._play("hatch", -4.0, 0.6)
				g.flash_light(pp, 1.0)
			if tt > 1.5:
				spells.remove_at(n)


func spell_lights(out: Array) -> void:
	var cols := {"fire": Color(1.0, 0.55, 0.2), "water": Color(0.4, 0.75, 1.0), "earth": Color(0.8, 0.6, 0.45),
		"tornado": Color(0.8, 1.0, 0.95), "portal": Color(0.7, 0.4, 1.0), "wind": Color(0.85, 0.95, 1.0)}
	for sp in spells:
		out.append([sp["p"], 56.0, 1.0, cols.get(sp["k"], Color.WHITE)])


func draw_spells() -> void:
	for sp in spells:
		var k: String = sp["k"]
		var tt: float = sp["t"]
		var pp: Vector2 = sp["p"]
		var bm: float = sp["boom"]
		var tx: Texture2D
		var f := 0
		var ang := 0.0
		var sc := 0.5
		var off := Vector2(-32, -32)
		match k:
			"fire":
				tx = tex["sp_fire_ball"]
				f = int(tt * 14.0) % 5 if bm < 0.0 else mini(5 + int(bm * 12.0), 9)
				ang = (sp["v"] as Vector2).angle()
				sc = 0.55 if bm < 0.0 else 0.8
			"water":
				tx = tex["sp_water"]
				f = int(tt * 12.0) % 5 if bm < 0.0 else mini(5 + int(bm * 12.0), 9)
				ang = (sp["v"] as Vector2).angle()
			"wind":
				tx = tex["sp_wind"]
				f = mini(int(tt * 14.0), 4) if tt < 0.6 else mini(5 + int((tt - 0.6) * 20.0), 9)
				ang = (sp["v"] as Vector2).angle()
				sc = 0.55
			"earth":
				if tt < 0.0:
					continue
				tx = tex["sp_earth_spike"]
				f = mini(int(tt * 12.0), 8)
				off = Vector2(-32, -58)
			"tornado":
				tx = tex["sp_tornado"]
				f = int(tt * 12.0) % 6 if tt < 1.9 else mini(6 + int((tt - 1.9) * 10.0), 8)
				off = Vector2(-32, -60)
			"portal":
				tx = tex["sp_portal"]
				f = int(tt * 12.0) % 5 if tt < 1.0 else mini(5 + int((tt - 1.0) * 10.0), 9)
				sc = 0.9
		if tx == null:
			continue
		g.draw_set_transform(pp, ang, Vector2(sc, sc))
		g.draw_texture_rect_region(tx, Rect2(off, Vector2(64, 64)), Rect2(f * 64, 0, 64, 64))
		g.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func update(delta: float) -> void:
	lvl_t += delta
	_party = Coop.dun_players()
	# Wer zuerst in der Ebene war, steuert die Gegner (bei Gleichstand die kleinste Nummer)
	var best_id := Coop.my_id()
	var best_t := lvl_t
	for rp in _party:
		var pt := float(rp[2])
		if pt > best_t + 2.0 or (absf(pt - best_t) <= 2.0 and int(rp[0]) < best_id):
			best_id = int(rp[0])
			best_t = pt
	_master = best_id == Coop.my_id()
	_master_id = 0 if _master else best_id
	_update_spells(delta)
	t += delta
	if not boss_intro and mode == "forest" and is_final():
		var bi := boss_alive()
		if not bi.is_empty() and (bi["p"] as Vector2).distance_to(g.player) < 150.0:
			boss_intro = true
			g._boss_banner(boss_name(), boss_title())
	if portal_sealed() and mob_dead >= mob_need():
		descend_pos = pending_portal
		if mob_total > 0:
			g.portal_reveal(descend_pos)
	# Karte aufdecken
	var pt := Vector2i(floori((g.player.x - ORIGIN.x) / T), floori((g.player.y - ORIGIN.y) / T))
	for dy in range(-6, 7):
		for dx in range(-9, 10):
			if float(dx * dx) / 81.0 + float(dy * dy) / 36.0 <= 1.0:
				var x := pt.x + dx
				var y := pt.y + dy
				if x >= 0 and y >= 0 and x < DW and y < DH:
					seen[y * DW + x] = 1
	# Atmosphäre: Funken von den Fackeln, Staub im Licht
	amb_t -= delta
	if amb_t <= 0.0 and not torches.is_empty():
		amb_t = 0.1
		for k in 4:
			var tp: Vector2 = torches[randi() % torches.size()]
			if tp.distance_to(g.player) < 220.0:
				g._puff(tp + Vector2(randf_range(-2.0, 2.0), -9.0), Color(1.0, 0.7, 0.3, 1.0),
						Vector2(randf_range(-6.0, 6.0), randf_range(-26.0, -12.0)), 0.9, 1.0, -0.8)
				break
	if mode == "sea" or (mode == "forest" and biome == "deep"):
		if randf() < delta * 10.0:
			bubbles.append({"p": g.player + Vector2(randf_range(-170, 170), randf_range(0, 110)), "r": randf_range(1.0, 2.5),
					"v": randf_range(14.0, 30.0)})
		if randf() < delta * 2.5:
			bubbles.append({"p": g.player + Vector2(4.0 if not g.face_left else -4.0, -16.0), "r": 1.2, "v": 26.0})
		for n in range(bubbles.size() - 1, -1, -1):
			var bb: Dictionary = bubbles[n]
			bb["p"] = (bb["p"] as Vector2) + Vector2(sin(t * 3.0 + float(n)) * 6.0, -float(bb["v"])) * delta
			if (bb["p"] as Vector2).y < g.player.y - 200.0 or bubbles.size() > 70:
				bubbles.remove_at(n)
	if not pools.is_empty() and randf() < delta * 6.0:
		var pp0: Vector2 = pools[randi() % pools.size()]
		if pp0.distance_to(g.player) < 240.0:
			var bp0 := pp0 + Vector2(randf_range(-14, 14), randf_range(-8, 8))
			if theme == 2:
				g._puff(bp0, Color(1.0, 0.6, 0.2), Vector2(0, -14), 0.7, 1.2, 1.5)
			else:
				g._ring(bp0, Color(0.85, 0.95, 1.0, 0.7), 0.8, 1.0, 8.0)
	dust_t -= delta
	if dust_t <= 0.0:
		dust_t = 0.22
		var gl: Color = THEMES[theme]["gl"]
		g._puff(g.player + Vector2(randf_range(-150.0, 150.0), randf_range(-90.0, 70.0)), Color(gl.r, gl.g, gl.b, 0.9),
				Vector2(randf_range(-5.0, 5.0), randf_range(-5.0, 1.0)), 2.6, 0.9, 0.0)
	for c in chests:
		if c["open"]:
			c["ot"] = float(c.get("ot", 0.0)) + delta
	# Schlag des Spielers
	if g.act_anim == "attack":
		if not hit_done and g.act_t >= 0.17:
			hit_done = true
			_player_hit()
	else:
		hit_done = false
	var mirror := not _master
	for n in range(enemies.size() - 1, -1, -1):
		var e: Dictionary = enemies[n]
		if mirror:
			_mirror_enemy(e, delta)
		else:
			_update_enemy(e, delta)
		if e["st"] == "dead" and float(e["ft"]) > 2.2:
			enemies.remove_at(n)
	if not mirror:
		_update_strikes(delta)
		_update_respawns(delta)
	# Feuerbälle
	for n in range(shots.size() - 1, -1, -1):
		if mirror:
			break
		var sh: Dictionary = shots[n]
		sh["t"] = float(sh["t"]) + delta
		var shk: String = sh.get("k", "fire")
		if shk == "dark":
			# Totenkopf sucht sich langsam den Spieler
			var want: Vector2 = (g.player + Vector2(0, -6) - (sh["p"] as Vector2)).normalized() * 75.0
			sh["v"] = (sh["v"] as Vector2).lerp(want, delta * 1.2)
		var np: Vector2 = (sh["p"] as Vector2) + (sh["v"] as Vector2) * delta
		sh["p"] = np
		var hitp := np.distance_to(g.player + Vector2(0, -6)) < 8.0
		for rp in _party:
			if not hitp and np.distance_to((rp[1] as Vector2) + Vector2(0, -6)) < 8.0:
				Coop.dun_hurt(int(rp[0]), int(sh["dmg"]), np)
				booms.append({"p": np, "t": 0.0, "k": shk})
				sh["t"] = 99.0
		var tile_ok := is_floor(floori((np.x - ORIGIN.x) / T), floori((np.y + 6.0 - ORIGIN.y) / T))
		if hitp or not tile_ok or float(sh["t"]) > 3.0:
			if hitp:
				g.hurt_player(int(sh["dmg"]), np)
			booms.append({"p": np, "t": 0.0, "k": shk})
			g._puff(np, SHOT_COL[shk], Vector2.ZERO, 0.4, 3.0, 20.0)
			shots.remove_at(n)
		elif randf() < 0.5:
			var tc: Color = SHOT_COL[shk]
			g._puff(np + Vector2(randf_range(-2, 2), randf_range(-2, 2)), Color(tc.r, tc.g, tc.b, 0.8), Vector2(0, -10), 0.35, 1.2, -1.5)
	for n in range(shards.size() - 1, -1, -1):
		var sd: Dictionary = shards[n]
		sd["t"] = float(sd["t"]) + delta
		if float(sd["z"]) > 0.0 or float(sd["vz"]) > 0.0:
			sd["vz"] = float(sd["vz"]) - 380.0 * delta
			sd["z"] = float(sd["z"]) + float(sd["vz"]) * delta
			sd["p"] = (sd["p"] as Vector2) + (sd["v"] as Vector2) * delta
			sd["r"] = float(sd["r"]) + float(sd["vr"]) * delta
			if float(sd["z"]) <= 0.0:
				sd["z"] = 0.0
				if float(sd["vz"]) < -40.0:
					sd["vz"] = -float(sd["vz"]) * 0.35
					sd["v"] = (sd["v"] as Vector2) * 0.5
					sd["vr"] = float(sd["vr"]) * 0.5
				else:
					sd["vz"] = 0.0
		if float(sd["t"]) > 6.0:
			shards.remove_at(n)
	for n in range(debris.size() - 1, -1, -1):
		debris[n]["t"] = float(debris[n]["t"]) + delta
		if float(debris[n]["t"]) > 0.6:
			debris.remove_at(n)
	for n in range(booms.size() - 1, -1, -1):
		booms[n]["t"] = float(booms[n]["t"]) + delta
		if float(booms[n]["t"]) > 0.5:
			booms.remove_at(n)
	for n in range(props.size() - 1, -1, -1):
		props[n]["shake"] = maxf(0.0, float(props[n]["shake"]) - delta)
	for tr2 in trees:
		if tr2.has("shake"):
			tr2["shake"] = maxf(0.0, float(tr2["shake"]) - delta)
	# Beute einsammeln
	for n in range(loot.size() - 1, -1, -1):
		var l: Dictionary = loot[n]
		l["t"] = float(l["t"]) + delta
		var lv: Vector2 = l["vel"]
		l["p"] = (l["p"] as Vector2) + lv * delta
		l["vel"] = lv.move_toward(Vector2.ZERO, 160.0 * delta)
		var d: float = (l["p"] as Vector2).distance_to(g.player)
		if float(l["t"]) > 0.35 and d < 44.0:
			l["p"] = (l["p"] as Vector2).move_toward(g.player, 110.0 * delta)
		# der Beute-Drache schnappt sich, was er erreicht
		if (float(l["t"]) > 0.25 and d < 10.0) or (float(l["t"]) > 0.3 and g.gear.pet_grabs(l["p"])):
			_pickup(l)
			loot.remove_at(n)
	for n in range(pops.size() - 1, -1, -1):
		pops[n]["t"] = float(pops[n]["t"]) + delta
		if float(pops[n]["t"]) > 0.8:
			pops.remove_at(n)
	# Hinweis
	hint = ""
	for c in chests:
		if not c["open"] and (c["p"] as Vector2).distance_to(g.player) < 22.0:
			hint = "Truhe öffnen"
	for d in digs:
		if not d["done"] and (d["p"] as Vector2).distance_to(g.player) < 16.0:
			hint = "Ausgraben"
	if exit_pos.distance_to(g.player) < 22.0:
		hint = "Zurück zum Hof" if mode == "forest" else ("Auftauchen" if mode == "sea" else ("Zurück zur Erde" if mode == "space" else "Mondportal verlassen"))
	if descend_pos != Vector2.ZERO and descend_pos.distance_to(g.player) < 22.0:
		if descend_end:
			hint = "Portal: zurück zum Anfang"
		elif mode != "cave":
			hint = ("Hinab in Ebene %d" % (sub + 1)) if g.gruft2d else ("Weiter zu Untergebiet %d von %d" % [sub + 1, SUB_MAX])
		else:
			hint = "Hinab in Ebene %d" % (depth + 1)
	if lift_pos != Vector2.ZERO and lift_pos.distance_to(g.player) < 22.0:
		hint = "Zum Kontrollpunkt: Ebene %d" % int(g.deep_cp)


func boss_skill() -> Array:
	var bk: String = boss_biome() if mode == "forest" else "cave"
	if mode == "sea":
		bk = "deep"
	return BOSS_SKILL.get(bk, BOSS_SKILL["cave"])


## Hüter: alle paar Sekunden eine angekündigte Attacke auf die Stelle des Helden (unter halber Kraft öfter und doppelt)
func _boss_skill_tick(e: Dictionary, delta: float) -> void:
	e["sk_t"] = float(e.get("sk_t", 3.5)) - delta
	var bt := _tgt(e["p"])
	if float(e["sk_t"]) > 0.0 or (e["p"] as Vector2).distance_to(bt[0]) > 260.0:
		return
	var half := float(e["hp"]) < float(e["max"]) * 0.5
	e["sk_t"] = randf_range(3.2, 4.5) if half else randf_range(5.0, 6.5)
	var sk := boss_skill()
	var dmg := 1 + int(e.get("dmg_add", 0)) + (1 if half else 0)
	var n := 2 if half else 1
	for k in n:
		var at: Vector2 = (bt[0] as Vector2) + (Vector2.ZERO if k == 0 else Vector2(randf_range(-40, 40), randf_range(-30, 30)))
		strikes.append({"p": at, "t": 1.0 + 0.25 * k, "t0": 1.0 + 0.25 * k, "r": float(sk[2]), "k": str(sk[0]), "col": sk[1], "dmg": dmg})
	if not bool(e.get("sk_said", false)):
		e["sk_said"] = true
		pops.append({"p": (e["p"] as Vector2) + Vector2(0, -50.0 * float(e["sc"])), "text": str(sk[3]) + "!", "t": 0.0, "col": sk[1]})
	g._play("hatch", -10.0, 0.6)


func _update_strikes(delta: float) -> void:
	for n in range(strikes.size() - 1, -1, -1):
		var sk: Dictionary = strikes[n]
		sk["t"] = float(sk["t"]) - delta
		if float(sk["t"]) > 0.0:
			continue
		var at: Vector2 = sk["p"]
		g.vfx.add(str(sk["k"]), at + Vector2(0, -14), Color(1, 1, 1, 1), 1.1 if str(sk["k"]) != "gp_death" else 1.6)
		g.shake_t = maxf(g.shake_t, 0.18)
		g._play("stone", -4.0, 0.6)
		if g.player.distance_to(at) < float(sk["r"]):
			g.hurt_player(int(sk["dmg"]), at)
		for rp in _party:
			if (rp[1] as Vector2).distance_to(at) < float(sk["r"]):
				Coop.dun_hurt(int(rp[0]), int(sk["dmg"]), at)
		strikes.remove_at(n)


func _draw_strikes() -> void:
	for sk in strikes:
		var at: Vector2 = sk["p"]
		var f := 1.0 - float(sk["t"]) / float(sk["t0"])
		var c: Color = sk["col"]
		var r: float = sk["r"]
		g.draw_set_transform(at, 0.0, Vector2(1.0, 0.55))
		g.draw_circle(Vector2.ZERO, r, Color(c.r, c.g, c.b, 0.12 + 0.12 * f))
		g.draw_circle(Vector2.ZERO, r * f, Color(c.r, c.g, c.b, 0.22))
		g.draw_arc(Vector2.ZERO, r, 0.0, TAU, 32, Color(c.r, c.g, c.b, 0.6 + 0.4 * sin(t * 18.0)), 1.5)
		g.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _update_enemy(e: Dictionary, delta: float) -> void:
	e["ft"] = float(e["ft"]) + delta
	# Schlafende Gegner weit weg von allen Spielern: nichts berechnen (große Höhlen bleiben flüssig)
	if str(e["st"]) == "idle" and not e["boss"] and float(e["flash"]) <= 0.0:
		var ep: Vector2 = e["p"]
		var far := ep.distance_squared_to(g.player) > 380.0 * 380.0
		if far:
			for rp in _party:
				if ep.distance_squared_to(rp[1]) < 380.0 * 380.0:
					far = false
					break
		if far:
			return
	e["flash"] = maxf(0.0, float(e["flash"]) - delta)
	if e.has("slow"):
		e["slow"] = maxf(0.0, float(e["slow"]) - delta)
	var stunned := _tick_status(e, delta)
	var st: String = e["st"]
	var kv: Vector2 = e["kv"]
	if kv.length() > 1.0:
		_move_enemy(e, kv * delta)
		e["kv"] = kv.move_toward(Vector2.ZERO, 420.0 * delta)
	if st == "dead" or stunned:
		return
	e["cd"] = maxf(0.0, float(e["cd"]) - delta)
	if e["boss"] and st != "idle":
		_boss_skill_tick(e, delta)
	var info: Dictionary = KINDS[e["kind"]]
	var pp: Vector2 = e["p"]
	var tg := _tgt(pp)
	var tpos: Vector2 = tg[0]
	var tpeer: int = tg[1]
	var to: Vector2 = tpos - pp
	var dist := to.length()
	var sc: float = e["sc"]
	var reach: float = float(info["reach"]) * sc
	if info.has("mine"):
		e["face"] = 1.0
		if st == "idle" and dist < float(info["sight"]):
			_set_state(e, "attack")
			g._play("select", -4.0, 0.6)
		elif st == "attack" and float(e["ft"]) > 0.6:
			if pp.distance_to(g.player) < 36.0:
				g.hurt_player(int(info["dmg"]) + int(e.get("dmg_add", 0)), pp)
			for rp in _party:
				if pp.distance_to(rp[1]) < 36.0:
					Coop.dun_hurt(int(rp[0]), int(info["dmg"]) + int(e.get("dmg_add", 0)), pp)
			g.shake_t = maxf(g.shake_t, 0.3)
			g._play("stone", -2.0, 0.6)
			g.vfx.add("explosion", pp + Vector2(0, -10), Color(1, 1, 1, 1), 0.5)
			e["hp"] = 0.0
			_set_state(e, "dead")
		return
	if info.has("peaceful"):
		if st == "hurt" and float(e["ft"]) > 0.3:
			_set_state(e, "idle")
		if dist < float(info["sight"]):
			if st != "chase":
				_set_state(e, "chase")
			var away := -to / maxf(dist, 1.0)
			e["face"] = signf(away.x) if absf(away.x) > 0.1 else float(e["face"])
			_move_enemy(e, away * float(e["speed"]) * delta)
		else:
			if st == "chase" and float(e["ft"]) > 0.6 and not e.has("wander"):
				_set_state(e, "idle")
			if st == "idle" and float(e["ft"]) > 2.0 + fmod(absf(pp.x), 2.0):
				e["wander"] = Vector2.from_angle(randf() * TAU)
				_set_state(e, "chase")
			elif st == "chase" and e.has("wander"):
				var wv: Vector2 = e["wander"]
				e["face"] = signf(wv.x) if absf(wv.x) > 0.1 else float(e["face"])
				_move_enemy(e, wv * 18.0 * delta)
				if float(e["ft"]) > 1.5:
					e.erase("wander")
					_set_state(e, "idle")
		return
	if st == "rise":
		if float(e["ft"]) * ANIM_FPS["rise"] >= float(_frames("mimic", "rise")):
			_set_state(e, "chase")
		return
	if st == "hurt":
		if float(e["ft"]) > 0.3:
			_set_state(e, "chase")
	elif st == "idle":
		if dist < float(info["sight"]):
			_set_state(e, "chase")
	elif st == "chase":
		if absf(to.x) > 1.0:
			e["face"] = signf(to.x)
		if dist > float(info["sight"]) * 2.2:
			_set_state(e, "idle")
		elif dist < reach and float(e["cd"]) <= 0.0:
			_set_state(e, "attack")
		elif dist > reach * 0.7:
			_move_enemy(e, to / maxf(dist, 1.0) * float(e["speed"]) * delta)
	elif st == "attack":
		var frames := _frames(e["kind"], "attack")
		var cur := int(float(e["ft"]) * float(info["afps"]))
		if cur >= int(info["hitf"]) and not e["hit"]:
			e["hit"] = true
			if info.has("ranged"):
				var sp := pp + Vector2(float(e["face"]) * 8.0 * sc, -10.0 * sc)
				var n_shots := 3 if e["boss"] else 1
				for k in n_shots:
					var dirv: Vector2 = (tpos + Vector2(0, -6) - sp).normalized().rotated((k - (n_shots - 1) * 0.5) * 0.3)
					var sk: String = info.get("shot", "fire")
					var spd := 95.0 if sk == "fire" else (75.0 if sk == "dark" else (150.0 if sk == "laser" else 110.0))
					shots.append({"p": sp, "v": dirv * spd, "t": 0.0, "dmg": int(info["dmg"]) + int(e.get("dmg_add", 0)), "k": sk})
				if info.get("shot", "") == "laser":
					g._play("laser", -18.0, randf_range(0.9, 1.15))
				else:
					g._play("hatch", -12.0, 1.6 if info.get("shot", "fire") == "fire" else (0.7 if info.get("shot", "") == "dark" else 2.0))
			elif dist < reach + 8.0 * sc:
				var hd: int = int(info["dmg"]) + (1 if e["boss"] else 0) + int(e.get("dmg_add", 0)) + (1 if e.get("elite", false) else 0)
				if tpeer == 0:
					g.hurt_player(hd, pp)
				else:
					Coop.dun_hurt(tpeer, hd, pp)
		if cur >= frames:
			e["cd"] = 0.8 if not KINDS[e["kind"]].has("turret") else 1.6
			_set_state(e, "chase")


## Nächster Spieler (ich oder ein Mitspieler in derselben Ebene): [Position, Peer (0 = ich)]
func _tgt(pp: Vector2) -> Array:
	var best: Vector2 = g.player
	var bp := 0
	var bd := pp.distance_squared_to(g.player)
	for rp in _party:
		var d2 := pp.distance_squared_to(rp[1])
		if d2 < bd:
			bd = d2
			best = rp[1]
			bp = int(rp[0])
	return [best, bp]


## Als Mitspieler: Gegner folgen nur dem, was der steuernde Spieler schickt
func _mirror_enemy(e: Dictionary, delta: float) -> void:
	e["ft"] = float(e["ft"]) + delta
	e["flash"] = maxf(0.0, float(e["flash"]) - delta)
	if e["st"] == "dead" or not e.has("tp"):
		return
	var tp: Vector2 = e["tp"]
	var cur: Vector2 = e["p"]
	e["p"] = tp if cur.distance_to(tp) > 80.0 else cur.lerp(tp, minf(1.0, delta * 12.0))


## Zustand der Ebene für die Mitspieler (nur der steuernde Spieler schickt)
func net_packet() -> Array:
	var el: Array = []
	for e in enemies:
		var p: Vector2 = e["p"]
		el.append([int(e.get("id", -1)), str(e["kind"]), snappedf(p.x, 0.1), snappedf(p.y, 0.1), snappedf(float(e["hp"]), 0.01),
				float(e["max"]), str(e["st"]), float(e["face"]), float(e["sc"]), bool(e["boss"]), bool(e.get("elite", false)), snappedf(float(e["ft"]), 0.01), int(e.get("var", 0)), int(e.get("lvl", area_lvl))])
	var sl: Array = []
	for sh in shots:
		var sp: Vector2 = sh["p"]
		var sv: Vector2 = sh["v"]
		sl.append([snappedf(sp.x, 0.1), snappedf(sp.y, 0.1), snappedf(sv.x, 0.1), snappedf(sv.y, 0.1), str(sh.get("k", "fire"))])
	var kl: Array = []
	for sk in strikes:
		var kp: Vector2 = sk["p"]
		kl.append([kp.x, kp.y, float(sk["t"]), float(sk["t0"]), float(sk["r"]), str(sk["k"]), (sk["col"] as Color).to_html()])
	return [el, sl, kl, mob_dead, descend_pos.x, descend_pos.y]


## Zustand vom steuernden Spieler übernehmen. Stirbt ein Gegner, bekommt jeder in der Ebene Beute.
func net_apply(pk: Array) -> void:
	if _master or pk.size() < 6:
		return
	var byid := {}
	for e in enemies:
		byid[int(e.get("id", -1))] = e
	var here := {}
	for a0 in pk[0]:
		var a: Array = a0
		var id := int(a[0])
		here[id] = true
		var hp := float(a[4])
		var kind := str(a[1])
		if not KINDS.has(kind):
			continue
		var e: Dictionary = byid.get(id, {})
		if e.is_empty():
			if hp <= 0.0:
				continue
			e = {"p": Vector2(float(a[2]), float(a[3])), "kind": kind, "hp": hp, "max": float(a[5]), "st": str(a[6]), "ft": float(a[11]),
					"face": float(a[7]), "cd": 0.0, "boss": bool(a[9]), "sc": float(a[8]), "speed": float(KINDS[kind]["speed"]),
					"kv": Vector2.ZERO, "hit": false, "flash": 0.0, "dmg_add": int(depth - 1) / 15, "elite": bool(a[10]), "id": id}
			if a.size() > 13:
				e["var"] = int(a[12])
				e["lvl"] = int(a[13])
			enemies.append(e)
			continue
		if e["st"] == "dead":
			continue
		if hp <= 0.0:
			if _mir_ok:
				e["hp"] = 0.001
				_damage_enemy(e, 0.01, Vector2.ZERO, true)
			else:
				e["hp"] = 0.0
				_set_state(e, "dead")
				e["ft"] = 3.0
			continue
		if hp < float(e["hp"]) - 0.01:
			e["flash"] = 0.15
		e["tp"] = Vector2(float(a[2]), float(a[3]))
		e["hp"] = hp
		e["max"] = float(a[5])
		e["face"] = float(a[7])
		if str(e["st"]) != str(a[6]):
			e["st"] = str(a[6])
			e["ft"] = float(a[11])
			e["hit"] = false
	for n in range(enemies.size() - 1, -1, -1):
		var en: Dictionary = enemies[n]
		if not here.has(int(en.get("id", -1))) and en["st"] != "dead":
			enemies.remove_at(n)
	shots.clear()
	for s0 in pk[1]:
		var sa: Array = s0
		shots.append({"p": Vector2(float(sa[0]), float(sa[1])), "v": Vector2(float(sa[2]), float(sa[3])), "t": 0.0, "dmg": 0, "k": str(sa[4])})
	strikes.clear()
	for k0 in pk[2]:
		var ka: Array = k0
		strikes.append({"p": Vector2(float(ka[0]), float(ka[1])), "t": float(ka[2]), "t0": float(ka[3]), "r": float(ka[4]), "k": str(ka[5]),
				"col": Color.html(str(ka[6])), "dmg": 0})
	mob_dead = maxi(mob_dead, int(pk[3]))
	var dp := Vector2(float(pk[4]), float(pk[5]))
	if dp != Vector2.ZERO and descend_pos == Vector2.ZERO and not portal_sealed():
		descend_pos = dp
	_mir_ok = true


## Treffer eines Mitspielers (ich steuere die Gegner)
func net_hit(id: int, dmg: float, dir: Vector2) -> void:
	if not _master:
		return
	for e in enemies:
		if int(e.get("id", -1)) == id and e["st"] != "dead":
			_damage_enemy(e, dmg, dir)
			return


func _player_hit() -> void:
	var w: Dictionary = g.WEAPONS[g.weapon]
	var reach: float = w["reach"]
	var dmg: float = g.weapon_dmg(g.weapon)
	var crit_hit := false
	if randf() < float(w.get("crit", 0.0)) + g.gear.crit_bonus(g.weapon) + g.klassen.crit_bonus():
		dmg *= 2.0
		crit_hit = true
		g._float_text("Kritisch!")
	var wide: bool = w["wide"]
	var origin: Vector2 = g.player + Vector2(0.0, -6.0)
	var fdir: Vector2 = g.face
	var any := false
	for e in enemies:
		if e["st"] == "dead" or KINDS[e["kind"]].has("peaceful"):
			continue
		var d: Vector2 = (e["p"] as Vector2) + Vector2(0.0, -6.0) - origin
		var rr: float = reach + 6.0 * float(e["sc"])
		if d.length() <= rr and (wide or d.length() < 8.0 or d.normalized().dot(fdir) > -0.15):
			var hdir: Vector2 = d.normalized() if d.length() > 0.1 else fdir
			_damage_enemy(e, dmg, hdir)
			if randf() < g.gear.leech_chance(g.weapon):
				g.heal(1)
			if not _master:
				Coop.dun_hit(_master_id, inst_key(), int(e.get("id", -1)), dmg, hdir)
			else:
				_apply_status(e, dmg)
			if crit_hit:
				g.fxe("hit_crit", (e["p"] as Vector2) + Vector2(0, 2.0 - 14.0 * float(e["sc"])), 0.9)
			any = true
	for p in props:
		var d2: Vector2 = (p["p"] as Vector2) + Vector2(0.0, -6.0) - origin
		if d2.length() <= reach and (wide or d2.normalized().dot(fdir) > -0.15):
			p["hp"] = float(p["hp"]) - dmg
			p["shake"] = 0.2
			any = true
	for n in range(props.size() - 1, -1, -1):
		if float(props[n]["hp"]) <= 0.0:
			_break_prop(n)
	# Bäume abhacken (nicht die Randbäume, die bilden die Wände) und Steine zerschlagen
	for n in range(trees.size() - 1, -1, -1):
		var tr: Dictionary = trees[n]
		if tr["edge"] or tr.has("soft"):
			continue
		var d3: Vector2 = (tr["p"] as Vector2) + Vector2(0.0, -8.0) - origin
		if d3.length() <= reach + 4.0 and (wide or d3.normalized().dot(fdir) > -0.15):
			tr["hits"] = int(tr.get("hits", 0)) + 1
			tr["shake"] = 0.25
			any = true
			for k in 4:
				g._puff((tr["p"] as Vector2) + Vector2(randf_range(-8, 8), -22.0), _leaf_col(), Vector2(randf_range(-30, 30), randf_range(-20, 20)), 0.6, 1.4, 1.5)
			g._play("chop", -4.0, randf_range(0.9, 1.1))
			if int(tr["hits"]) >= 3:
				_fell_tree(n)
	for n in range(decor.size() - 1, -1, -1):
		var dk: String = str(decor[n]["k"])
		if not (dk == "rock_a" or dk == "rock_b"):
			continue
		var d4: Vector2 = (decor[n]["p"] as Vector2) + Vector2(0.0, -4.0) - origin
		if d4.length() <= reach and (wide or d4.normalized().dot(fdir) > -0.15):
			var dp: Vector2 = decor[n]["p"]
			for k in 6:
				g._puff(dp + Vector2(randf_range(-4, 4), -4.0), Color(0.6, 0.6, 0.66), Vector2(randf_range(-50, 50), randf_range(-60, -10)), 0.5, 1.5, -2.5)
			g._play("stone", -4.0, randf_range(0.9, 1.2))
			loot.append({"p": dp, "kind": "stone", "v": 1, "t": 0.0, "vel": Vector2(randf_range(-30, 30), randf_range(-40, 0)), "idx": 0})
			decor.remove_at(n)
			any = true
	if any:
		g.shake_t = maxf(g.shake_t, 0.08)
		g._play("stone", -6.0, randf_range(1.0, 1.3))


## Zustand der aktuellen Waffe auf den getroffenen Gegner legen
func _apply_status(e: Dictionary, dmg: float) -> void:
	if e["st"] == "dead":
		return
	var it = g.ItemsScript
	var stt: String = str(it.STATUS_OF.get(g.weapon, ""))
	if stt == "" and bool(g.WEAPONS[g.weapon].get("burn", false)):
		stt = "burn"
	if stt == "" or randf() > float(it.STATUS_CHANCE[stt]):
		return
	var first := float(e.get("st_" + stt, 0.0)) <= 0.0
	match stt:
		"burn", "bleed":
			e["st_" + stt] = 3.0
			e["dot"] = maxf(float(e.get("dot", 0.0)), maxf(1.0, dmg * 0.15))
			e["dot_t"] = float(e.get("dot_t", 1.0))
		"freeze":
			e["st_freeze"] = 2.5
			e["slow"] = maxf(float(e.get("slow", 0.0)), 2.5)
		"shock":
			e["st_shock"] = 0.3 if e["boss"] else 0.8
	if first:
		pops.append({"p": (e["p"] as Vector2) + Vector2(0.0, -40.0 * float(e["sc"])), "text": str(it.STATUS_NAMES[stt]), "t": 0.0,
				"col": {"burn": Color(1.0, 0.55, 0.2), "freeze": Color(0.6, 0.9, 1.0), "shock": Color(1.0, 0.95, 0.4), "bleed": Color(1.0, 0.35, 0.35)}[stt]})


## Zustände ablaufen lassen, Schaden über Zeit. Gibt true zurück, wenn der Gegner betäubt ist.
func _tick_status(e: Dictionary, delta: float) -> bool:
	var dotting := false
	for stt in ["burn", "bleed"]:
		var k: String = "st_" + stt
		if float(e.get(k, 0.0)) > 0.0:
			e[k] = maxf(0.0, float(e[k]) - delta)
			dotting = true
	if dotting and e["st"] != "dead":
		e["dot_t"] = float(e.get("dot_t", 1.0)) - delta
		if float(e["dot_t"]) <= 0.0:
			e["dot_t"] = 1.0
			var dd: float = float(e.get("dot", 1.0))
			e["hp"] = float(e["hp"]) - dd
			pops.append({"p": (e["p"] as Vector2) + Vector2(randf_range(-4, 4), -26.0 * float(e["sc"])), "text": str(int(maxf(1.0, dd))), "t": 0.0,
					"col": Color(1.0, 0.6, 0.3) if float(e.get("st_burn", 0.0)) > 0.0 else Color(1.0, 0.4, 0.4)})
			if float(e["hp"]) <= 0.0:
				e["hp"] = 0.001
				_damage_enemy(e, 0.01, Vector2.ZERO, true)
	elif not dotting:
		e["dot"] = 0.0
	if float(e.get("st_freeze", 0.0)) > 0.0:
		e["st_freeze"] = maxf(0.0, float(e["st_freeze"]) - delta)
	if float(e.get("st_shock", 0.0)) > 0.0:
		e["st_shock"] = maxf(0.0, float(e["st_shock"]) - delta)
		return e["st"] != "dead"
	return false


## Zustands-Effekte über dem Gegner zeichnen
func _draw_status_fx(e: Dictionary) -> void:
	if e["st"] == "dead":
		return
	var sc: float = e["sc"]
	var at: Vector2 = (e["p"] as Vector2) + Vector2(0.0, -10.0 * sc)
	var ph := float(int(e.get("id", 0)) % 7) * 0.13
	if float(e.get("st_burn", 0.0)) > 0.0:
		g.draw_status("burn", at, 0.45 * sc, 0.9, ph)
	if float(e.get("st_bleed", 0.0)) > 0.0:
		g.draw_status("bleed", at, 0.45 * sc, 0.9, ph)
	if float(e.get("st_freeze", 0.0)) > 0.0:
		g.draw_status("freeze", at + Vector2(0.0, 4.0), 0.5 * sc, 0.85, ph)
	if float(e.get("st_shock", 0.0)) > 0.0:
		g.draw_status("stun", at + Vector2(0.0, -14.0 * sc), 0.45 * sc, 1.0, ph)


## Perfekter Block: Gegner in der Nähe taumeln zurück
func stagger_near(p: Vector2) -> void:
	for e in enemies:
		if e["st"] == "dead":
			continue
		var d: Vector2 = (e["p"] as Vector2) - p
		if d.length() < 34.0:
			_set_state(e, "hurt")
			e["kv"] = d.normalized() * 160.0


func _bleed(e: Dictionary, pos: Vector2, big: bool) -> void:
	if not g.blood_on:
		return
	var k: String = e["kind"]
	if k == "skeleton" or k == "skbone" or k == "skgold" or k == "mine" or k == "mimic" or k == "toaster":
		return
	var col := Color(1, 1, 1, 1)
	if k.begins_with("alien") or k == "buddy":
		col = Color(0.5, 1.6, 0.6, 1)
	elif k == "slime" or k == "spore" or k == "kslime":
		col = Color(0.4, 1.6, 0.4, 1) if theme != 3 else Color(0.5, 0.9, 1.6, 1)
	elif k == "worm":
		col = Color(1.4, 0.9, 0.3, 1)
	var sc: float = e["sc"]
	g.vfx.add("blood%d" % randi_range(1, 5), pos + Vector2(randf_range(-3, 3), -10.0 * sc), col, (0.5 if big else 0.32) * sc)
	if big:
		g.vfx.add("blood%d" % randi_range(1, 5), pos + Vector2(0, -4.0 * sc), col, 0.42 * sc)


## Treffer einer Klassen-Fertigkeit (im Koop an den Höhlen-Leiter melden)
func skill_hit(e: Dictionary, dmg: float, dir: Vector2) -> void:
	if e["st"] == "dead":
		return
	_damage_enemy(e, dmg, dir)
	if not _master:
		Coop.dun_hit(_master_id, inst_key(), int(e.get("id", -1)), dmg, dir)
	else:
		_apply_status(e, dmg)


func _damage_enemy(e: Dictionary, dmg: float, dir: Vector2, silent: bool = false) -> void:
	e["hp"] = float(e["hp"]) - dmg
	e["flash"] = 0.15
	var pos: Vector2 = e["p"]
	var gcol: Color = g.WEAPONS[g.weapon]["col"]
	for k in 6:
		g._puff(pos + Vector2(randf_range(-4, 4), -12.0), gcol.lerp(Color(1, 1, 1), 0.4),
				dir * randf_range(30.0, 70.0) + Vector2(randf_range(-20, 20), randf_range(-30, 0)), 0.4, 1.5, -2.0)
	if not silent:
		pops.append({"p": pos + Vector2(0.0, -28.0 * float(e["sc"])), "text": str(int(dmg)), "t": 0.0,
				"col": Color(1.0, 0.95, 0.6)})
	var el: String = g.ItemsScript.element(g.weapon, g.WEAPONS[g.weapon])
	var esc := float(e["sc"])
	if not silent:
		g.vfx.add("fx_spike" if el == "nature" else "gp_" + el, pos + Vector2(randf_range(-3, 3), -12.0 * esc + randf_range(-3, 3)), Color(1, 1, 1, 1),
				{"phys": 0.55, "fire": 0.9, "ice": 0.6, "bolt": 0.9, "nature": 0.85, "blood": 0.8, "holy": 0.42, "dark": 0.6}.get(el, 0.6) * esc)
		if el == "ice":
			g.vfx.add("gp_frost", pos + Vector2(0.0, -14.0 * esc), Color(1, 1, 1, 0.9), 0.7 * esc)
	var ek: String = e["kind"]
	if ek == "toaster" or KINDS[ek].has("turret"):
		g._play("robohit", -16.0, randf_range(0.9, 1.1))
	_bleed(e, pos, false)

	g.hitstop = maxf(g.hitstop, 0.05)
	if float(e["hp"]) <= 0.0:
		e["hp"] = 0.0
		_set_state(e, "dead")
		kills += 1
		if not e["boss"] and not KINDS[e["kind"]].has("peaceful"):
			mob_dead += 1
		g.hitstop = 0.12
		g.fxe("kill", pos, 0.8 * esc)
		if not e["boss"] and _master:
			respawns.append({"kind": e["kind"], "p": e.get("home", pos), "t": RESPAWN_T + randf() * 15.0})
		_bleed(e, pos, true)
		if e["kind"] == "toaster" or KINDS[e["kind"]].has("turret") or e["kind"] == "alienqueen":
			g._play("boom", -10.0, randf_range(0.8, 1.0))
			g.vfx.add("explosion", pos + Vector2(0.0, -10.0), Color(1, 1, 1, 1), 0.45 * float(e["sc"]))
		_drop(pos, (1.0 if not e["boss"] else 3.0) * (2.0 if e.get("elite", false) else 1.0) * ((2.0 if g.tame.ult("glueck") else 1.0 + 0.5 * g.tame.pw()) if g.tame.has("glueck") else 1.0), e["boss"])
		g.tame.roll(e, boss_name() if e["boss"] else "")
		# Aufwertsteine, Edelsteine, Runen, Dracheneier
		if not KINDS[e["kind"]].has("peaceful"):
			g.gear.roll_drop(pos, ore_level() + (20 if g.gruft2d else 0), bool(e.get("elite", false)), bool(e["boss"]))
			g.klassen.roll_card(pos, bool(e.get("elite", false)), bool(e["boss"]))
			if e["boss"] and g.gruft2d:
				g.gear.roll_wings("kristall", 0.1)
				if sub >= 30:
					g.gear.roll_wings("phoenix", 0.05)
		g._stat_add("kills", 1)
		g.stats["kill_" + str(e["kind"])] = int(g.stats.get("kill_" + str(e["kind"]), 0)) + 1
		var xpv := int(float(g.wildnis.xp_for(int(e.get("lvl", area_lvl)), g.hero.level, bool(e.get("elite", false)), bool(e["boss"]))) * 1.25 * float(VARIANTS[int(e.get("var", 0))][5]))
		if int(e.get("var", 0)) > 0:
			g._stat_add("kv_%s@%d" % [str(e["kind"]), int(e["var"])], 1)
		if KINDS[e["kind"]].has("peaceful"):
			xpv = maxi(1, xpv / 5)
		g.hero.gain_xp(xpv)
		if e.get("elite", false):
			g._stat_add("elite", 1)
		if e["kind"] == "mimic":
			g._stat_add("mimics", 1)
		if e["kind"] == "mimic":
			g.roll_treasure(1, pos, true)
		if g.weapon == "smaragd" or bool(g.WEAPONS[g.weapon].get("leech", false)):
			g.heal(1)
		if g.gruft2d and e.get("elite", false) and not e["boss"] and randf() < 0.07:
			g.gruft_loot(sub, pos)
		if e.get("elite", false) and not e["boss"] and randf() < 0.02:
			g.find_fantasy_egg()
		if e["boss"] and not g.gruft2d and randf() < 0.2:
			g.find_fantasy_egg()
		if e["boss"]:
			boss_dead = true
			g._stat_add("bosse", 1)
			g._stat_add("boss_" + boss_key(e), 1)
			var r: Rect2i = rooms[boss_room]
			var bc := _wpos(r.position.x + r.size.x / 2, r.position.y + r.size.y / 2)
			var ctier: int = 3 if (depth % 10 == 0 or mode != "cave") else 2
			if g.gruft2d:
				ctier = 3 if sub >= GRUFT_FLOORS else (2 if sub % 10 == 0 else 1)
			chests.append({"p": bc + Vector2(0.0, 8.0), "open": false, "tier": ctier})
			if g.gruft2d and sub < GRUFT_FLOORS:
				g.gruft_boss_drop(boss_name())
				g.floor_cleared(sub)
				descend_pos = bc + Vector2(30.0 if r.size.x >= 7 else 0.0, -18.0)
				g._say("Hüter besiegt! Der Weg hinab in Ebene %d ist offen" % (sub + 1))
				if sub % 10 == 0:
					g.gruft_cp = sub
					g.gruft_cp_t = g.gruft_t
					g.gruft_cp_pow = g.gruft_pow
					g._say("Speicherstand! Beim nächsten Mal geht es ab Ebene %d weiter." % (sub + 1))
					g.fxe("boss_kill", g.player)
					g._save_game()
			elif mode == "cave":
				g.floor_cleared(depth)
				if depth < MAX_DEPTH:
					descend_pos = bc + Vector2(30.0 if r.size.x >= 7 else 0.0, -18.0)
					g._say("Der Hüter ist besiegt! Der Weg hinab in Ebene %d ist offen" % (depth + 1))
				else:
					g._say("Du hast die tiefste Ebene bezwungen!")
			else:
				descend_pos = bc + Vector2(30.0 if r.size.x >= 7 else 0.0, -18.0)
				descend_end = true
				g._say("Endboss besiegt! Ein Portal bringt dich zurück zum Anfang. Die Truhe birgt vielleicht eine Waffe!")
			g.play_jingle("victory")
			g.fxe("boss_kill", pos)
			g._play("hatch", -2.0)
			g.shake_t = 0.5
			g._ring(pos, Color(0.7, 0.8, 1.0, 0.9), 0.8, 4.0, 90.0)
	else:
		e["kv"] = dir * (120.0 if not e["boss"] else 60.0)
		if not e["boss"] or randf() < 0.35:
			_set_state(e, "hurt")


func _drop(pos: Vector2, mult: float, boss: bool) -> void:
	mult *= loot_mult
	var coins := int(randi_range(2, 5) * mult)
	var cv := 1 + (3 if boss else 0) + depth / 8
	for k in clampi(coins, 1, 8):
		loot.append({"p": pos + Vector2(0, -4), "kind": "coin", "v": cv, "t": 0.0,
				"vel": Vector2(randf_range(-50, 50), randf_range(-60, 30)), "idx": 0})
	if randf() < 0.3 * mult:
		loot.append({"p": pos, "kind": "gem", "v": 1, "t": 0.0, "vel": Vector2(randf_range(-40, 40), randf_range(-40, 20)),
				"idx": randi() % 8})
	if randf() < 0.14 or (boss and randf() < 0.9):
		loot.append({"p": pos, "kind": "heart", "v": 2, "t": 0.0, "vel": Vector2(randf_range(-40, 40), randf_range(-40, 20)),
				"idx": 0})
	if boss and bool(g.gruft2d):
		for k in 2:
			loot.append({"p": pos, "kind": "trop", "trop": _trop_pick(), "v": 1, "t": 0.0,
					"vel": Vector2(randf_range(-40, 40), randf_range(-40, 20)), "idx": 0})
	if randf() < (0.6 if boss else 0.05 * mult):
		for k in (3 if boss else 1):
			loot.append({"p": pos, "kind": "ore", "ore": g.ItemsScript.ore_of_tier(g.ItemsScript.ore_tier(ore_level() + (15 if boss else 0)), randi()),
					"v": 1, "t": 0.0, "vel": Vector2(randf_range(-40, 40), randf_range(-40, 20)), "idx": 0})


func _leaf_col() -> Color:
	match biome:
		"desert", "lava":
			return Color(0.6, 0.45, 0.3)
		"graveyard":
			return Color(0.45, 0.42, 0.5)
		"ice":
			return Color(0.9, 0.95, 1.0)
	return [Color(0.35, 0.65, 0.3), Color(0.75, 0.55, 0.2), Color(0.8, 0.4, 0.2), Color(0.9, 0.95, 1.0)][int(g.season) % 4]


## Baum fällt: Holz (2-4), manchmal Frucht oder Pilz; nichts wächst nach (der Lauf ist ja nicht gespeichert)
func _fell_tree(n: int) -> void:
	var tp: Vector2 = trees[n]["p"]
	for k in 14:
		g._puff(tp + Vector2(randf_range(-10, 10), randf_range(-30, -6)), _leaf_col().lightened(randf_range(0.0, 0.25)),
				Vector2(randf_range(-60, 60), randf_range(-60, 10)), 0.7, 1.8, 2.0)
	g.fxe("tree_fall", tp)
	g.shake_t = maxf(g.shake_t, 0.15)
	g._play("chop", -1.0, 0.7)
	for k in randi_range(2, 4):
		loot.append({"p": tp, "kind": "wood", "v": 1, "t": 0.0, "vel": Vector2(randf_range(-50, 50), randf_range(-50, 10)), "idx": 0})
	if randf() < trop_chance():
		loot.append({"p": tp, "kind": "trop", "trop": _trop_pick(), "v": 1, "t": 0.0, "vel": Vector2(randf_range(-40, 40), randf_range(-50, 10)), "idx": 0})
	elif randf() < 0.15:
		loot.append({"p": tp, "kind": "berry", "v": 1, "t": 0.0, "vel": Vector2(randf_range(-40, 40), randf_range(-50, 10)), "idx": 0})
	trees.remove_at(n)
	g._stat_add("baeume", 1)


func _break_prop(n: int) -> void:
	var p: Dictionary = props[n]
	var pos: Vector2 = p["p"]
	var drow := {"barrel": 1, "crate": 3, "vase": 5}.get(p["kind"], -1) as int
	if drow >= 0:
		debris.append({"p": pos, "row": drow, "t": 0.0})
	var pc := Color("3b4a6e") if p["kind"] == "vase" else Color("a9773f")
	if p["kind"] == "pot":
		pc = [Color("8fa07a"), Color("c26a5e"), Color("cfc7c0"), Color("d79a45")][int(p.get("c", 0)) % 4]
	if p["kind"] == "bush":
		pc = Color("4f8a3a")
	elif p["kind"] == "clam":
		pc = Color("e8d7c8")
	elif p["kind"] == "shroom":
		pc = Color("6fb6e6")
	for k in 10:
		g._puff(pos + Vector2(randf_range(-5, 5), -6.0), pc.lightened(randf_range(0.0, 0.3)),
				Vector2(randf_range(-50, 50), randf_range(-60, -10)), 0.5, 1.6, -2.5)
	g.fxe("prop_break", pos)
	if p["kind"] == "pot":
		var pcl: int = p.get("c", 0)
		for k in 6:
			shards.append({"p": pos + Vector2(randf_range(-4, 4), 0.0), "z": randf_range(4.0, 12.0),
					"v": Vector2(randf_range(-55, 55), randf_range(-25, 25)), "vz": randf_range(60.0, 120.0),
					"r": randf() * TAU, "vr": randf_range(-12.0, 12.0), "i": k, "c": pcl, "t": 0.0})
		g._play("stone", -4.0, randf_range(1.8, 2.2))
	elif p["kind"] == "vase":
		g._play("stone", -6.0, 1.6)
	else:
		g._play("chop", -8.0, 1.4)
	var pk: String = p["kind"]
	if pk == "ore":
		var oc: Color = g.ItemsScript.ORES[p["ore"]][2]
		for k in 8:
			g._puff(pos + Vector2(randf_range(-5, 5), -8.0), oc, Vector2(randf_range(-60, 60), randf_range(-70, -10)), 0.6, 1.8, -2.5)
		g._play("stone", -2.0, 0.8)
		for k in randi_range(1, 3):
			loot.append({"p": pos, "kind": "ore", "ore": p["ore"], "v": 1, "t": 0.0, "vel": Vector2(randf_range(-40, 40), randf_range(-50, 10)), "idx": 0})
		props.remove_at(n)
		return
	if pk == "clam":
		loot.append({"p": pos, "kind": "pearl", "v": 1, "t": 0.0, "vel": Vector2(randf_range(-30, 30), randf_range(-40, 0)), "idx": 0})
		if randf() < 0.5:
			_drop(pos, 0.5, false)
	elif pk == "shroom" and randf() < 0.35:
		g.find_shroom(ore_level())
	elif (pk == "bush" or pk == "clam") and randf() < trop_chance():
		loot.append({"p": pos, "kind": "trop", "trop": _trop_pick(), "v": 1, "t": 0.0, "vel": Vector2(randf_range(-40, 40), randf_range(-50, 10)), "idx": 0})
	elif pk == "bush" or pk == "log" or pk == "shroom" or pk == "rockp" or pk == "stump":
		var lk := {"bush": "berry", "log": "wood", "shroom": "pilz", "rockp": "stone", "stump": "wood"}[pk] as String
		for k in (randi_range(2, 3) if pk == "log" else randi_range(1, 2)):
			loot.append({"p": pos, "kind": lk, "v": 1, "t": 0.0, "vel": Vector2(randf_range(-40, 40), randf_range(-50, 10)),
					"idx": 0})
		if randf() < 0.2:
			_drop(pos, 0.4, false)
	elif randf() < 0.6:
		_drop(pos, 0.6, false)
	props.remove_at(n)


func _pickup(l: Dictionary) -> void:
	var kind: String = l["kind"]
	if kind == "coin":
		var cv := int(l["v"])
		if g.gear.perk("coins") > 0.0 and randf() < g.gear.perk("coins") * 3.0:
			cv += maxi(1, int(ceilf(float(cv) * 0.34)))
		g.coins += cv
		run_coins += cv
		g._play("select", -10.0, 1.4)
	elif kind == "gem":
		g.forage["juwel"] = int(g.forage["juwel"]) + 1
		run_gems += 1
		g._play("select", -6.0, 1.7)
		g._ring(l["p"], Color(0.7, 0.9, 1.0, 0.9), 0.5, 3.0, 40.0)
		pops.append({"p": (l["p"] as Vector2) + Vector2(0, -12), "text": "Juwel", "t": 0.0, "col": Color(0.6, 0.9, 1.0)})
	elif kind == "heart":
		g.heal(int(l["v"]))
		g._play("harvest", -6.0)
	elif kind == "wood":
		g.wood += 1
		g._play("select", -10.0, 1.1)
		pops.append({"p": (l["p"] as Vector2) + Vector2(0, -12), "text": "+1 Holz", "t": 0.0, "col": Color(0.9, 0.75, 0.5)})
	elif kind == "berry":
		g.forage["obst"] = int(g.forage["obst"]) + 1
		g._play("harvest", -8.0, 1.3)
		pops.append({"p": (l["p"] as Vector2) + Vector2(0, -12), "text": "+1 Obst", "t": 0.0, "col": Color(1.0, 0.5, 0.55)})
	elif kind == "trop":
		var tid: String = l["trop"]
		g.forage[tid] = int(g.forage.get(tid, 0)) + 1
		g._play("cz_harvest_pluck_01", -6.0, 1.2)
		pops.append({"p": (l["p"] as Vector2) + Vector2(0, -12), "text": "+1 " + str(g.ItemsScript.TROPICS[tid][0]), "t": 0.0, "col": Color(1.0, 0.85, 0.4)})
	elif kind == "ore":
		var oid: String = l["ore"]
		g.add_ore(oid, 1)
		var od: Array = g.ItemsScript.ORES[oid]
		g._play("select", -6.0, 1.5)
		pops.append({"p": (l["p"] as Vector2) + Vector2(0, -12), "text": "+1 " + str(od[0]), "t": 0.0, "col": od[2]})
	elif kind == "pearl":
		g.forage["perle"] = int(g.forage.get("perle", 0)) + 1
		g._play("select", -6.0, 1.9)
		g._ring(l["p"], Color(1.0, 0.95, 1.0, 0.9), 0.5, 3.0, 30.0)
		pops.append({"p": (l["p"] as Vector2) + Vector2(0, -12), "text": "Perle", "t": 0.0, "col": Color(1.0, 0.92, 1.0)})
	elif kind == "stone":
		g.stone += 1
		g._play("select", -10.0, 0.9)
		pops.append({"p": (l["p"] as Vector2) + Vector2(0, -12), "text": "+1 Stein", "t": 0.0, "col": Color(0.8, 0.85, 0.9)})
	elif kind == "gear":
		var gid: String = l["gid"]
		g.gear.add(gid, 1)
		g._play("powerup", -10.0, 1.6)
		g._ring(l["p"], g.gear.col_of(gid), 0.5, 3.0, 36.0)
		pops.append({"p": (l["p"] as Vector2) + Vector2(0, -12), "text": g.gear.name_of(gid), "t": 0.0, "col": g.gear.col_of(gid)})
	elif kind == "pilz":
		g.forage["pilz"] = int(g.forage["pilz"]) + 1
		g._play("harvest", -8.0, 1.1)
		pops.append({"p": (l["p"] as Vector2) + Vector2(0, -12), "text": "+1 Pilz", "t": 0.0, "col": Color(0.6, 0.85, 1.0)})


func try_interact() -> bool:
	for c in chests:
		if not c["open"] and (c["p"] as Vector2).distance_to(g.player) < 22.0:
			if c.get("mimic", false):
				var mp: Vector2 = c["p"]
				chests.erase(c)
				_spawn_enemy("mimic", mp, false)
				var mm: Dictionary = enemies[enemies.size() - 1]
				_set_state(mm, "rise")
				mm["face"] = signf(g.player.x - mp.x) if absf(g.player.x - mp.x) > 1.0 else 1.0
				g._say("Die Truhe lebt - ein Mimic!")
				g.shake_t = 0.3
				g._play("hatch", -4.0, 0.7)
				return true
			c["open"] = true
			c["ot"] = 0.0
			g.roll_treasure(int(c["tier"]), c["p"], true)
			return true
	for d in digs:
		if not d["done"] and (d["p"] as Vector2).distance_to(g.player) < 16.0:
			d["done"] = true
			g.act_anim = "dig"
			g.act_t = 0.0
			g._play("dig")
			g.roll_treasure(1, d["p"], true)
			return true
	if descend_pos != Vector2.ZERO and descend_pos.distance_to(g.player) < 22.0:
		g._start_trans("cave_out" if descend_end else "descend")
		return true
	if lift_pos != Vector2.ZERO and lift_pos.distance_to(g.player) < 22.0:
		g._start_trans("lift")
		return true
	if exit_pos.distance_to(g.player) < 22.0:
		g._start_trans("cave_out")
		return true
	return false


# ---------------------------------------------------------------- Zeichnen

func _h(x: int, y: int) -> int:
	return absi((x * 73856093) ^ (y * 19349663) ^ (seed_v * 83492791)) % 1000


func _draw_space_ground(view: Rect2) -> void:
	var x0 := maxi(0, floori((view.position.x - ORIGIN.x) / T))
	var x1 := mini(DW - 1, floori((view.end.x - ORIGIN.x) / T))
	var y0 := maxi(0, floori((view.position.y - ORIGIN.y) / T))
	var y1 := mini(DH - 1, floori((view.end.y - ORIGIN.y) / T))
	for ty in range(y0, y1 + 1):
		for tx in range(x0, x1 + 1):
			var i := ty * DW + tx
			var pos := ORIGIN + Vector2(tx * T, ty * T)
			var rc := Rect2(pos, Vector2(T, T))
			var h := _h(tx / 2, ty / 2)
			if tiles[i] == 1:
				# 32er-Platten aus 4 Kacheln, ab und zu Gitter, Warnstreifen oder Beschädigung
				var px := (h % 3) * 32
				var py := ((h / 3) % 3) * 32
				var k := h % 23
				if k == 0:
					px = 0
					py = 96
				elif k == 1:
					px = 64
					py = 96
				elif k < 5:
					py = 128 + ((h / 5) % 3) * 32
				g.draw_texture_rect_region(tex_station, rc, Rect2(px + (tx % 2) * 16, py + (ty % 2) * 16, 16, 16))
				if ty > 0 and tiles[i - DW] == 0:
					g.draw_rect(Rect2(pos, Vector2(T, 5)), Color(0, 0, 0, 0.35))
				if tx > 0 and tiles[i - 1] == 0:
					g.draw_rect(Rect2(pos, Vector2(3, T)), Color(0, 0, 0, 0.25))
				if tx < DW - 1 and tiles[i + 1] == 0:
					g.draw_rect(Rect2(pos + Vector2(T - 3, 0), Vector2(3, T)), Color(0, 0, 0, 0.25))
			else:
				var below := ty < DH - 1 and tiles[i + DW] == 1
				var below2 := ty < DH - 2 and tiles[i + DW] == 0 and tiles[i + DW * 2] == 1
				if below:
					g.draw_texture_rect_region(tex_station, rc, Rect2(192 + (tx % 2) * 16, 16, 16, 16))
				elif below2:
					g.draw_texture_rect_region(tex_station, rc, Rect2(192 + (tx % 2) * 16, 0, 16, 16))
				else:
					var near := false
					for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 1), Vector2i(-1, 1),
							Vector2i(1, -1), Vector2i(-1, -1)]:
						if is_floor(tx + d.x, ty + d.y):
							near = true
							break
					if near:
						g.draw_rect(rc, Color("1c2438"))
						g.draw_rect(Rect2(pos + Vector2(1, 1), Vector2(T - 2, T - 2)), Color("232d45"))
					else:
						# Weltall mit Sternen
						g.draw_rect(rc, Color(0.01, 0.01, 0.04))
						var sh := _h(tx, ty)
						if sh % 9 == 0:
							var tw := 0.5 + 0.5 * sin(t * 2.0 + float(sh))
							g.draw_rect(Rect2(pos + Vector2(sh % 13, (sh / 13) % 13), Vector2(1, 1)), Color(0.8, 0.9, 1.0, 0.3 + 0.6 * tw))
	for dc in decor:
		var dp0: Vector2 = dc["p"]
		if view.has_point(dp0):
			var dtx: Texture2D = obj[dc["k"]]
			g.draw_texture(dtx, dp0 - Vector2(dtx.get_width() * 0.5, dtx.get_height() - 2.0))
	# Warnleuchten an der Wand
	for tp in torches:
		var p: Vector2 = tp
		if not view.grow(16.0).has_point(p):
			continue
		var on := int(t * 2.0 + p.x * 0.05) % 2 == 0
		g.draw_rect(Rect2(p.x - 3, p.y - 6, 6, 4), Color("2a3550"))
		g.draw_rect(Rect2(p.x - 2, p.y - 5, 4, 2), Color(1.0, 0.3, 0.25) if on else Color(0.35, 0.1, 0.1))
	var gl: Color = THEMES[theme]["gl"]
	for d in digs:
		if not d["done"]:
			draw_dig_spot(g, d["p"], t, gl)
	draw_holos()


func draw_world(view: Rect2) -> void:
	if mode == "space":
		_draw_space_ground(view)
		return
	if mode == "forest":
		_draw_forest_ground(view)
		return
	if mode == "sea":
		_draw_sea_ground(view)
		return
	var th: Dictionary = THEMES[theme]
	var x0 := maxi(0, floori((view.position.x - ORIGIN.x) / T))
	var x1 := mini(DW - 1, floori((view.end.x - ORIGIN.x) / T))
	var y0 := maxi(0, floori((view.position.y - ORIGIN.y) / T))
	var y1 := mini(DH - 1, floori((view.end.y - ORIGIN.y) / T))
	var fa: Color = th["fa"]
	var fb: Color = th["fb"]
	var wf: Color = th["wf"]
	var wt: Color = th["wt"]
	var mo: Color = th["mo"]
	var tf: Color = th["tf"]
	var tw: Color = th["tw"]
	for ty in range(y0, y1 + 1):
		for tx in range(x0, x1 + 1):
			var i := ty * DW + tx
			var pos := ORIGIN + Vector2(tx * T, ty * T)
			var rc := Rect2(pos, Vector2(T, T))
			var h := _h(tx, ty)
			if tiles[i] == 1:
				var ft: Color = tf.darkened(0.05) if (tx + ty) % 2 == 0 else tf
				g.draw_texture_rect_region(tex_tiles, rc, Rect2((h % 4) * 16, 0, 16, 16), ft)
				if h % 6 == 0:
					g.draw_texture_rect_region(tex_cracks, rc, Rect2(((h / 6) % 8) * 16, 192 + ((h / 48) % 3) * 16, 16, 16),
							Color(tf.r, tf.g, tf.b, 0.85))
				if ty > 0 and tiles[i - DW] == 0:
					g.draw_rect(Rect2(pos, Vector2(T, 6)), Color(0, 0, 0, 0.32))
					g.draw_rect(Rect2(pos, Vector2(T, 2)), Color(0, 0, 0, 0.25))
				if tx > 0 and tiles[i - 1] == 0:
					g.draw_rect(Rect2(pos, Vector2(3, T)), Color(0, 0, 0, 0.22))
				if tx < DW - 1 and tiles[i + 1] == 0:
					g.draw_rect(Rect2(pos + Vector2(T - 3, 0), Vector2(3, T)), Color(0, 0, 0, 0.22))
			elif tiles[i] == 2:
				_draw_pool_tile(tx, ty, pos)
			else:
				var below := ty < DH - 1 and tiles[i + DW] == 1
				var below2 := ty < DH - 2 and tiles[i + DW] == 0 and tiles[i + DW * 2] == 1
				if below:
					g.draw_texture_rect_region(tex_tiles, rc, Rect2((6 + h % 2) * 16, 0, 16, 16), tw)
					if h % 7 == 0:
						g.draw_texture_rect_region(tex_cracks, rc, Rect2(((h / 7) % 8) * 16, 0, 16, 16), Color(tw.r, tw.g, tw.b, 0.5))
				elif below2:
					g.draw_texture_rect_region(tex_tiles, rc, Rect2((4 + h % 2) * 16, 0, 16, 16), tw.darkened(0.12))
					g.draw_rect(Rect2(pos, Vector2(T, 2)), Color(wf.r, wf.g, wf.b, 1.0).lightened(0.25))
				else:
					var near := false
					for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 1), Vector2i(-1, 1),
							Vector2i(1, -1), Vector2i(-1, -1)]:
						if is_floor(tx + d.x, ty + d.y):
							near = true
							break
					if near:
						g.draw_rect(rc, wt)
						for d2 in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1)]:
							if is_floor(tx + d2.x, ty + d2.y):
								var ex := pos + Vector2(T - 2 if d2.x == 1 else 0, T - 2 if d2.y == 1 else 0)
								var es := Vector2(2, T) if d2.y == 0 else Vector2(T, 2)
								g.draw_rect(Rect2(ex, es), wf.lightened(0.3))
						if h % 4 == 0:
							g.draw_rect(Rect2(pos + Vector2(h % 10 + 2, (h / 10) % 10 + 2), Vector2(3, 2)), wt.lightened(0.08))
					else:
						g.draw_rect(rc, Color(0.02, 0.02, 0.03))
	# Deko am Boden (Goldhaufen, Schilde)
	for dc in decor:
		var dp0: Vector2 = dc["p"]
		if view.has_point(dp0):
			var dtx: Texture2D = obj[dc["k"]]
			g.draw_texture(dtx, dp0 - Vector2(dtx.get_width() * 0.5, dtx.get_height() - 2.0), tf.lerp(Color(1, 1, 1), 0.5))
	# Fackeln
	for tp in torches:
		var p: Vector2 = tp
		if p.x < view.position.x - 16.0 or p.x > view.end.x + 16.0 or p.y < view.position.y - 16.0 or p.y > view.end.y + 16.0:
			continue
		var fl: Color = th["fl"]
		var tf2 := posmod(int(t * 10.0 + p.x * 0.13), 6)
		g.draw_rect(Rect2(p.x - 1.0, p.y - 7.0, 2, 8), Color("4a3524"))
		g.draw_rect(Rect2(p.x - 3.0, p.y - 7.0, 6, 2), Color("2e2a33"))
		g.draw_rect(Rect2(p.x - 2.0, p.y + 1.0, 4, 1), Color("2e2a33"))
		g.draw_texture_rect_region(tex_torch, Rect2(p.x - 15.0, p.y - 33.0, 32, 48), Rect2(tf2 * 32, 0, 32, 48),
				Color(1, 1, 1, 1).lerp(fl, 0.25))
	# Mondportal
	var ep := exit_pos
	var pulse := 0.5 + 0.5 * sin(t * 3.0)
	var gl: Color = th["gl"]
	g.draw_set_transform(ep + Vector2(0, 8), 0.0, Vector2(1.0, 0.5))
	g.draw_circle(Vector2.ZERO, 13.0, Color(gl.r, gl.g, gl.b, 0.25 + pulse * 0.1))
	g.draw_circle(Vector2.ZERO, 9.0, Color(gl.r, gl.g, gl.b, 0.35))
	g.draw_circle(Vector2.ZERO, 5.0, Color(1, 1, 1, 0.5 + pulse * 0.2))
	g.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# Fundstellen am Boden
	for d in digs:
		if not d["done"]:
			draw_dig_spot(g, d["p"], t, gl)


func _draw_pool_tile(tx: int, ty: int, pos: Vector2) -> void:
	var lava := theme == 2
	var f := posmod(int(t * (4.0 if lava else 3.0)) + (tx + ty) % 2, 4)
	var mod := Color(1, 1, 1)
	if theme == 3:
		mod = Color(0.8, 0.95, 1.15)
	elif theme == 1:
		mod = Color(0.75, 1.0, 0.85)
	g.draw_texture_rect_region(tex_lava if lava else tex_water, Rect2(pos, Vector2(T, T)), Rect2(f * 48 + 16, 48, 16, 16), mod)
	var rim := Color(0.25, 0.1, 0.05, 0.9) if lava else Color(0.85, 0.95, 1.0, 0.8)
	var dark := Color(0, 0, 0, 0.35)
	if _tile_xy(tx, ty - 1) != 2:
		g.draw_rect(Rect2(pos, Vector2(T, 3)), dark)
		g.draw_rect(Rect2(pos + Vector2(0, 3), Vector2(T, 1)), rim)
	if _tile_xy(tx, ty + 1) != 2:
		g.draw_rect(Rect2(pos + Vector2(0, T - 1), Vector2(T, 1)), rim)
	if _tile_xy(tx - 1, ty) != 2:
		g.draw_rect(Rect2(pos, Vector2(1, T)), rim)
	if _tile_xy(tx + 1, ty) != 2:
		g.draw_rect(Rect2(pos + Vector2(T - 1, 0), Vector2(1, T)), rim)


func _tile_xy(tx: int, ty: int) -> int:
	if tx < 0 or ty < 0 or tx >= DW or ty >= DH:
		return 0
	return tiles[ty * DW + tx]


func _draw_sea_ground(view: Rect2) -> void:
	var x0 := maxi(0, floori((view.position.x - ORIGIN.x) / T))
	var x1 := mini(DW - 1, floori((view.end.x - ORIGIN.x) / T))
	var y0 := maxi(0, floori((view.position.y - ORIGIN.y) / T))
	var y1 := mini(DH - 1, floori((view.end.y - ORIGIN.y) / T))
	g.draw_rect(view.grow(64.0), Color("0d1f22"))
	for ty in range(y0, y1 + 1):
		for tx in range(x0, x1 + 1):
			var i := ty * DW + tx
			var pos := ORIGIN + Vector2(tx * T, ty * T)
			var h := _h(tx, ty)
			if tiles[i] == 2:
				_draw_pool_tile(tx, ty, pos)
			elif tiles[i] == 1:
				var sc: Vector2i = Vector2i(80, 16) if h % 5 != 0 else Vector2i(112, 16)
				g.draw_texture_rect_region(g.TEX_TILESET, Rect2(pos, Vector2(T, T)), Rect2(sc.x, sc.y, 16, 16), Color(0.78, 0.86, 0.95))
				# Sandrippel
				var ry := pos.y + float((h / 3) % 10) + 3.0
				g.draw_rect(Rect2(pos.x + float(h % 5), ry, 6, 1), Color(0.95, 0.9, 0.75, 0.35))
				var edge := 0
				for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
					if not is_floor(tx + d.x, ty + d.y) and _tile_xy(tx + d.x, ty + d.y) != 2:
						edge += 1
				if edge > 0:
					g.draw_rect(Rect2(pos, Vector2(T, T)), Color(0.0, 0.08, 0.1, 0.05 * edge))
			else:
				var below := ty < DH - 1 and tiles[i + DW] == 1
				g.draw_rect(Rect2(pos, Vector2(T, T)), Color("10282b"))
				g.draw_circle(pos + Vector2(4 + h % 8, 4 + (h / 8) % 8), 7.5, Color("163a3a"))
				g.draw_circle(pos + Vector2(4 + (h / 3) % 8, 3 + (h / 5) % 6), 4.5, Color("1d4a45"))
				if h % 7 == 0:
					g.draw_circle(pos + Vector2(3 + (h / 7) % 10, 4 + (h / 11) % 8), 2.0, Color("2f6b4f"))
				if below:
					g.draw_rect(Rect2(pos + Vector2(0, T - 5), Vector2(T, 5)), Color("0b1d20"))
					for k in 3:
						g.draw_circle(pos + Vector2(3 + k * 5 + (h % 3), T - 5), 2.5, Color("2c5f48"))
	for dc in decor:
		var dp0: Vector2 = dc["p"]
		if view.has_point(dp0):
			var dtx: Texture2D = obj[dc["k"]]
			g.draw_texture(dtx, dp0 - Vector2(dtx.get_width() * 0.5, dtx.get_height() - 2.0), Color(0.75, 0.9, 0.95))
	for d in digs:
		if not d["done"]:
			draw_dig_spot(g, d["p"], t, Color(0.6, 1.0, 1.0))
	# Rückweg: Luftblasen-Säule
	var ep := exit_pos
	for k in 6:
		var by := fmod(t * 30.0 + float(k) * 9.0, 54.0)
		g.draw_circle(ep + Vector2(sin(t * 3.0 + float(k)) * 3.0, -by), 1.5 + float(k % 3), Color(0.8, 1.0, 1.0, 0.7 * (1.0 - by / 54.0)))


## Weiche Kanten zwischen Weg und Rand: Schattenverlauf auf dem Weg und unregelmäßig überstehende Randstücke
func _draw_soft_edges(x0: int, x1: int, y0: int, y1: int, wc_dark: Color, wc_mid: Color) -> void:
	var wtx: Texture2D = _wall_tex()
	for ty in range(y0, y1 + 1):
		for tx in range(x0, x1 + 1):
			if tiles[ty * DW + tx] != 1:
				continue
			var pos := ORIGIN + Vector2(tx * T, ty * T)
			var h := _h(tx, ty)
			for dd in [Vector2i(0, -1), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(1, 0)]:
				var nx: int = tx + int(dd.x)
				var ny: int = ty + int(dd.y)
				if is_floor(nx, ny) or nx < 0 or ny < 0 or nx >= DW or ny >= DH or tiles[ny * DW + nx] == 2:
					continue
				# Schattenverlauf (oben stärker: Rand wirft Schatten nach unten)
				var depth_px := 7.0 if dd.y < 0 else 4.0
				for k in 4:
					var a: float = (0.22 if dd.y < 0 else 0.14) * (1.0 - float(k) / 4.0)
					var w := depth_px / 4.0
					var r := Rect2()
					if dd.y < 0:
						r = Rect2(pos.x, pos.y + float(k) * w, T, w)
					elif dd.y > 0:
						r = Rect2(pos.x, pos.y + T - float(k + 1) * w, T, w)
					elif dd.x < 0:
						r = Rect2(pos.x + float(k) * w, pos.y, w, T)
					else:
						r = Rect2(pos.x + T - float(k + 1) * w, pos.y, w, T)
					g.draw_rect(r, Color(0, 0, 0, a))
				# überstehende Randstücke (2-3 pro Kante, zufällig)
				for b in 1 + absi(h + int(dd.x) * 3 + int(dd.y) * 5) % 3:
					var hb: int = (h >> (b * 3 + 2)) ^ (b * 7 + int(dd.x) * 11 + int(dd.y) * 13)
					var along := float(2 + absi(hb) % 12)
					var rad := 2.0 + float(absi(hb >> 4) % 3)
					var c := Vector2()
					if dd.y < 0:
						c = pos + Vector2(along, 0.0)
					elif dd.y > 0:
						c = pos + Vector2(along, T)
					elif dd.x < 0:
						c = pos + Vector2(0.0, along)
					else:
						c = pos + Vector2(T, along)
					if wtx != null:
						var sx := fposmod(c.x - ORIGIN.x, 96.0)
						var sy := fposmod(c.y - ORIGIN.y, 96.0)
						g.draw_texture_rect_region(wtx, Rect2(c - Vector2(rad, rad), Vector2(rad, rad) * 2.0),
								Rect2(clampf(sx - rad, 0.0, 96.0 - rad * 2.0), clampf(sy - rad, 0.0, 96.0 - rad * 2.0), rad * 2.0, rad * 2.0))
					else:
						g.draw_circle(c, rad + 0.5, wc_dark)
						g.draw_circle(c - Vector2(0.5, 0.5), rad - 0.5, wc_mid)


## Randtextur des Gebiets (Wildwald: Blätterdach, im Winter verschneit)
func _wall_tex() -> Texture2D:
	if biome == "wood":
		return _ground_tex("wood_w3" if g.season == 3 else "wood_w")
	return _ground_tex(biome + "_w")


func _wall_mod() -> Color:
	if biome == "wood":
		return [Color(1, 1, 1), Color(1.0, 1.02, 0.95), Color(1.15, 0.85, 0.55), Color(1, 1, 1)][int(g.season) % 4]
	return Color(1, 1, 1)


var _gtex := {}


func _ground_tex(b: String) -> Texture2D:
	if not _gtex.has(b):
		var pth := "res://assets/dungeon/ground_%s.png" % b
		_gtex[b] = load(pth) if ResourceLoader.exists(pth) else null
	return _gtex[b]


func _draw_forest_ground(view: Rect2) -> void:
	var x0 := maxi(0, floori((view.position.x - ORIGIN.x) / T))
	var x1 := mini(DW - 1, floori((view.end.x - ORIGIN.x) / T))
	var y0 := maxi(0, floori((view.position.y - ORIGIN.y) / T))
	var y1 := mini(DH - 1, floori((view.end.y - ORIGIN.y) / T))
	var gm: Color = g.GRASS_MODS[g.season]
	var cm: Color = g.TREE_MODS[g.season]
	var bcol := Color(0.13, 0.25, 0.12)
	var c1col := Color(0.18, 0.34, 0.15)
	var c2col := Color(0.24, 0.42, 0.19)
	if biome == "desert":
		gm = Color(1.65, 1.28, 0.66)
		bcol = Color(0.36, 0.22, 0.14)
		c1col = Color(0.5, 0.32, 0.2)
		c2col = Color(0.62, 0.42, 0.26)
	elif biome == "graveyard":
		gm = Color(0.7, 0.8, 0.9)
		bcol = Color(0.05, 0.06, 0.1)
		c1col = Color(0.09, 0.1, 0.16)
		c2col = Color(0.14, 0.16, 0.24)
	elif biome == "shore":
		gm = Color(1.35, 1.2, 0.85)
		bcol = Color(0.08, 0.24, 0.38)
		c1col = Color(0.12, 0.36, 0.52)
		c2col = Color(0.35, 0.65, 0.78)
		cm = Color(1, 1, 1)
	var flat := Color(0.9, 0.82, 0.58)
	if biome == "deep":
		gm = Color(0.7, 0.9, 1.0)
		bcol = Color(0.02, 0.09, 0.2)
		c1col = Color(0.04, 0.17, 0.32)
		c2col = Color(0.08, 0.3, 0.5)
		cm = Color(1, 1, 1)
		flat = Color(0.42, 0.58, 0.62)
	elif biome == "ice":
		bcol = Color(0.12, 0.2, 0.3)
		c1col = Color(0.22, 0.36, 0.5)
		c2col = Color(0.5, 0.68, 0.8)
		cm = Color(1, 1, 1)
		flat = Color(0.8, 0.9, 0.96)
	elif biome == "lava":
		bcol = Color(0.08, 0.03, 0.03)
		c1col = Color(0.26, 0.07, 0.04)
		c2col = Color(0.62, 0.2, 0.05)
		cm = Color(1, 1, 1)
		flat = Color(0.24, 0.15, 0.14)
	g.draw_rect(view.grow(64.0), bcol * cm)
	for ty in range(y0, y1 + 1):
		for tx in range(x0, x1 + 1):
			var i := ty * DW + tx
			var pos := ORIGIN + Vector2(tx * T, ty * T)
			var h := _h(tx, ty)
			if tiles[i] == 2:
				_draw_pool_tile(tx, ty, pos)
			elif tiles[i] == 1:
				var gc: Vector2i = g.GRASS_PLAIN[h % 4] if h % 10 < 7 else g.GRASS_DECO[h % 4]
				if biome == "wood":
					g.draw_texture_rect_region(g.TEX_TILESET, Rect2(pos, Vector2(T, T)), Rect2(gc.x, gc.y, 16, 16), gm.darkened(0.16) * Color(0.95, 1.0, 0.9))
				else:
					var gtx := _ground_tex(biome)
					if gtx != null:
						# nahtlose Bodentextur (tools/make_ground.py), 6x6 Felder pro Wiederholung
						g.draw_texture_rect_region(gtx, Rect2(pos, Vector2(T, T)), Rect2(float(tx % 6) * 16.0, float(ty % 6) * 16.0, 16, 16))
					else:
						g.draw_rect(Rect2(pos, Vector2(T, T)), flat)
				if g.season == 3:
					g.draw_rect(Rect2(pos, Vector2(T, T)), Color(0.94, 0.97, 1.0, 0.8))
				# Schatten der Baumkronen am Lichtungsrand
				# Randschatten zeichnet _draw_soft_edges als weichen Verlauf (früher harte Kachel-Blöcke)
				if h % 13 == 0 and g.season != 3 and biome != "desert":
					var fc: Color = [Color(1, 1, 1), Color(1.0, 0.85, 0.3), Color(0.75, 0.6, 1.0)][h % 3]
					g.draw_rect(Rect2(pos + Vector2(h % 11 + 2, (h / 11) % 11 + 2), Vector2(2, 2)), fc)
			elif _wall_tex() != null:
				# Rand: Blätterdach, Wasser, Fels, Lava ... als Textur
				g.draw_texture_rect_region(_wall_tex(), Rect2(pos, Vector2(T, T)), Rect2(float(tx % 6) * 16.0, float(ty % 6) * 16.0, 16, 16),
						_wall_mod())
				if g.season == 3 and biome != "lava" and biome != "deep" and biome != "wood":
					g.draw_rect(Rect2(pos, Vector2(T, T)), Color(0.94, 0.97, 1.0, 0.45))
			else:
				# dichtes Blätterdach
				var base := bcol * cm
				g.draw_rect(Rect2(pos, Vector2(T, T)), base)
				var c1 := c1col * cm
				var c2 := c2col * cm
				g.draw_circle(pos + Vector2(4 + h % 8, 4 + (h / 8) % 8), 7.0, c1)
				g.draw_circle(pos + Vector2(4 + (h / 3) % 8, 3 + (h / 5) % 6), 4.0, c2)
				if g.season == 3:
					g.draw_circle(pos + Vector2(4 + (h / 3) % 8, 2 + (h / 5) % 6), 3.0, Color(0.95, 0.97, 1.0, 0.85))
	_draw_soft_edges(x0, x1, y0, y1, bcol * cm, c1col * cm)
	g._draw_ground_macro(view)
	_draw_arena()
	for dc in decor:
		var dp0: Vector2 = dc["p"]
		if view.has_point(dp0):
			var dtx: Texture2D = obj[dc["k"]]
			g.draw_texture(dtx, dp0 - Vector2(dtx.get_width() * 0.5, dtx.get_height() - 2.0), gm)
	for d in digs:
		if not d["done"]:
			draw_dig_spot(g, d["p"], t, Color(1.0, 0.95, 0.6))
	# Rückweg: Lichtung mit Wegweiser
	var ep := exit_pos
	g.draw_rect(Rect2(ep.x - 1, ep.y - 16, 3, 18), Color("6b4426"))
	g.draw_rect(Rect2(ep.x - 12, ep.y - 18, 24, 8), Color("a9773f"))
	g.draw_rect(Rect2(ep.x - 12, ep.y - 18, 24, 1), Color("d6b07a"))
	var f: Font = g.hud._get_font()
	g.draw_string(f, Vector2(ep.x - 12, ep.y - 11.5), "Hof", HORIZONTAL_ALIGNMENT_CENTER, 24.0, 8, Color(0.3, 0.17, 0.1))


## Glitzernde Fundstelle (auch auf dem Hof benutzt).
static func draw_dig_spot(c: CanvasItem, p: Vector2, time: float, col: Color) -> void:
	c.draw_set_transform(p, 0.0, Vector2(1.0, 0.45))
	c.draw_circle(Vector2.ZERO, 6.5, Color(0.28, 0.18, 0.1, 0.95))
	c.draw_circle(Vector2(0.0, -1.5), 4.8, Color(0.42, 0.29, 0.17, 1.0))
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var s := 0.5 + 0.5 * sin(time * 4.0 + p.x)
	var cy := p.y - 7.0 - s * 2.0
	c.draw_circle(Vector2(p.x, cy), 7.0, Color(col.r, col.g, col.b, 0.12 + s * 0.1))
	var a := Color(1.0, 1.0, 0.95, 0.6 + s * 0.4)
	c.draw_rect(Rect2(p.x - 0.5, cy - 3.0 - s, 1, 6.0 + s * 2.0), a)
	c.draw_rect(Rect2(p.x - 3.0 - s, cy - 0.5, 6.0 + s * 2.0, 1), a)
	c.draw_rect(Rect2(p.x - 0.5, cy - 0.5, 1, 1), Color(col.r, col.g, col.b, 1.0))


## Stehende Steintore: [Fußpunkt, Farbe]
func gates() -> Array:
	var out: Array = []
	if descend_pos != Vector2.ZERO:
		out.append([descend_pos + Vector2(0.0, 6.0), Color(0.75, 0.35, 1.0)])
	if lift_pos != Vector2.ZERO:
		out.append([lift_pos + Vector2(0.0, 6.0), Color(1.0, 0.8, 0.3)])
	if mode == "cave" or mode == "space":
		var gl0: Color = THEMES[theme]["gl"]
		out.append([exit_pos + Vector2(0.0, 8.0), Color(gl0.r, gl0.g, gl0.b)])
	return out


## Steinrahmen, in dem das leuchtende Portal steht (Portal selbst malt portal_fx).
func _draw_gate(n: int) -> void:
	var gl: Array = gates()
	if n >= gl.size():
		return
	var p: Vector2 = gl[n][0]
	var col: Color = gl[n][1]
	var pulse := 0.5 + 0.5 * sin(g.anim_t * 3.0)
	var s1 := Color("575c6e")
	var s2 := Color("7d8399")
	var s3 := Color("363a4a")
	var s4 := Color("23263a")
	# Schatten und Sockel
	g.draw_rect(Rect2(p.x - 23, p.y - 2, 46, 5), Color(0, 0, 0, 0.3))
	g.draw_rect(Rect2(p.x - 21, p.y - 5, 42, 6), s3)
	g.draw_rect(Rect2(p.x - 21, p.y - 5, 42, 1), s2)
	# Leuchtender Grund im Rahmen
	g.draw_rect(Rect2(p.x - 11, p.y - 46, 22, 41), Color(col.r * 0.25, col.g * 0.2, col.b * 0.35, 0.9))
	# Pfeiler
	for sx in [-1, 1]:
		var px: float = p.x - 20.0 if sx < 0 else p.x + 11.0
		g.draw_rect(Rect2(px, p.y - 50, 9, 46), s1)
		g.draw_rect(Rect2(px, p.y - 50, 2, 46), s2)
		g.draw_rect(Rect2(px + 7, p.y - 50, 2, 46), s3)
		for k in 4:
			g.draw_rect(Rect2(px + 1, p.y - 44 + k * 10, 7, 1), s4)
		# Runen
		var ra := 0.45 + pulse * 0.55
		g.draw_rect(Rect2(px + 3, p.y - 38, 3, 3), Color(col.r, col.g, col.b, ra))
		g.draw_rect(Rect2(px + 4, p.y - 22, 1, 5), Color(col.r, col.g, col.b, ra))
		g.draw_rect(Rect2(px + 3, p.y - 12, 3, 1), Color(col.r, col.g, col.b, ra))
	# Sturz
	g.draw_rect(Rect2(p.x - 23, p.y - 58, 46, 9), s1)
	g.draw_rect(Rect2(p.x - 23, p.y - 58, 46, 2), s2)
	g.draw_rect(Rect2(p.x - 23, p.y - 51, 46, 2), s3)
	g.draw_rect(Rect2(p.x - 6, p.y - 61, 12, 5), s2)
	g.draw_rect(Rect2(p.x - 6, p.y - 56, 12, 3), s3)
	g.draw_rect(Rect2(p.x - 2, p.y - 57, 4, 3), Color(col.r, col.g, col.b, 0.6 + pulse * 0.4))
	g.draw_rect(Rect2(p.x - 23, p.y - 61, 4, 3), s1)
	g.draw_rect(Rect2(p.x + 19, p.y - 61, 4, 3), s1)


func portals(out: Array, ctr: Vector2) -> void:
	var opd := 0.75 + 0.25 * sin(g.anim_t * 2.5)
	for gt in gates():
		var gp: Vector2 = gt[0]
		var gc: Color = gt[1]
		if gp.distance_to(ctr) < 420.0:
			out.append([gp + Vector2(0.0, -26.0), 10.5 + opd * 0.8, Color(gc.r, gc.g, gc.b, 0.95), 1.75])
	if mode != "cave" and mode != "space" and exit_pos.distance_to(ctr) < 420.0 and mode != "forest":
		var gl1: Color = THEMES[theme]["gl"]
		if mode == "sea":
			gl1 = Color(0.4, 0.9, 1.0)
		out.append([exit_pos + Vector2(0.0, 5.0), 13.0 + opd * 1.5, Color(gl1.r, gl1.g, gl1.b, 0.9), 0.55])


func draw_vfx(c: CanvasItem) -> void:
	var ctr: Vector2 = g.cam.get_screen_center_position()
	for gt in gates():
		var gp: Vector2 = gt[0]
		var gc: Color = gt[1]
		if gp.distance_to(ctr) < 300.0:
			g.vfx.frame(c, "anima", gp + Vector2(0.0, -28.0), t, Color(gc.r, gc.g, gc.b, 0.28), 0.55)
			g.vfx.frame(c, "ring", gp + Vector2(0.0, -2.0), t, Color(gc.r, gc.g, gc.b, 0.3), 0.5)
			g.portal_sparks(c, gp + Vector2(0.0, -26.0), 20.0, gc)
	if mode == "sea" or (mode == "forest" and biome == "deep"):
		for bb in bubbles:
			var bp: Vector2 = bb["p"]
			c.draw_circle(bp, float(bb["r"]), Color(0.7, 0.95, 1.0, 0.35))
			c.draw_circle(bp - Vector2(0.5, 0.5), float(bb["r"]) * 0.4, Color(1, 1, 1, 0.5))
		if mode == "sea":
			return
	if mode == "forest":
		var b0 := boss_alive()
		if not b0.is_empty():
			g.vfx.frame(c, "vortex", (b0["p"] as Vector2) + Vector2(0.0, -4.0), t, Color(1.0, 0.8, 0.5, 0.35), 0.7)
		return
	var blue := theme == 0 or theme == 3
	for tp in torches:
		if mode == "space":
			break
		var p: Vector2 = tp
		if absf(p.x - ctr.x) < 340.0 and absf(p.y - ctr.y) < 200.0:
			g.vfx.frame(c, "torch_blue" if blue else "torch", p + Vector2(0.0, -16.0), t + p.x * 0.013,
					Color(1, 1, 1, 0.4), 0.3)
	var gl: Color = THEMES[theme]["gl"]
	if mode != "cave" and mode != "space":
		g.portal_sparks(c, exit_pos + Vector2(0.0, 4.0), 18.0, gl)
		g.vfx.frame(c, "ring", exit_pos + Vector2(0.0, 8.0), t, Color(gl.r, gl.g, gl.b, 0.3), 0.4)
	var b := boss_alive()
	if not b.is_empty():
		g.vfx.frame(c, "vortex", (b["p"] as Vector2) + Vector2(0.0, -4.0), t, Color(1.0, 0.7, 0.7, 0.55), 0.95)
	for ch in chests:
		if not ch["open"] and int(ch["tier"]) >= 1:
			var cp: Vector2 = ch["p"]
			g.vfx.frame(c, "spark", cp + Vector2(9.0, -16.0), fmod(t * 0.7 + cp.x * 0.1, 2.0), Color(1, 1, 0.8, 0.6), 0.16)
	for d in digs:
		if not d["done"]:
			var dp: Vector2 = d["p"]
			g.vfx.frame(c, "spark", dp + Vector2(0.0, -6.0), fmod(t * 0.6 + dp.x * 0.07, 2.4), Color(gl.r, gl.g, gl.b, 0.6), 0.18)


func collect(view: Rect2, ents: Array) -> void:
	for n in enemies.size():
		var e: Dictionary = enemies[n]
		var p: Vector2 = e["p"]
		if view.grow(40.0).has_point(p):
			ents.append([p.y - (0.5 if e["st"] == "dead" else 0.0), 8, n])
	for n in chests.size():
		var p2: Vector2 = chests[n]["p"]
		if view.grow(20.0).has_point(p2):
			ents.append([p2.y, 9, n])
	for n in props.size():
		var p3: Vector2 = props[n]["p"]
		if view.grow(20.0).has_point(p3):
			ents.append([p3.y, 10, n])
	for n in glows.size():
		var p8: Vector2 = glows[n]["p"]
		if view.grow(30.0).has_point(p8):
			ents.append([p8.y, 15, n])
	for n in trees.size():
		var p7: Vector2 = trees[n]["p"]
		if view.grow(40.0).has_point(p7):
			ents.append([p7.y, 14, n])
	for n in bigdeco.size():
		var p6: Vector2 = bigdeco[n]["p"]
		if view.grow(80.0).has_point(p6):
			ents.append([p6.y, 13, n])
	for n in braziers.size():
		var p5: Vector2 = braziers[n]
		if view.grow(30.0).has_point(p5):
			ents.append([p5.y, 12, n])
	for n in loot.size():
		var p4: Vector2 = loot[n]["p"]
		if view.grow(10.0).has_point(p4):
			ents.append([p4.y + 2.0, 11, n])
	var gtl: Array = gates()
	for n in gtl.size():
		var gp2: Vector2 = gtl[n][0]
		if view.grow(70.0).has_point(gp2):
			ents.append([gp2.y, 16, n])


func draw_ent(kind: int, n: int) -> void:
	if kind == 16:
		_draw_gate(n)
	elif kind == 8:
		_draw_enemy(enemies[n])
	elif kind == 9:
		_draw_chest(chests[n])
	elif kind == 10:
		_draw_prop(props[n])
	elif kind == 11:
		_draw_loot(loot[n])
	elif kind == 14:
		_draw_tree(trees[n])
	elif kind == 15:
		var glo: Dictionary = glows[n]
		var gp: Vector2 = glo["p"]
		var gt: Texture2D = obj[glo["k"]]
		var gc: Color = glo["col"]
		if gc.a > 0.0:
			var pulse := 0.5 + 0.5 * sin(t * 2.0 + float(glo["ph"]))
			g.draw_circle(gp + Vector2(0, -gt.get_height() * 0.45), 9.0 + pulse * 2.0, Color(gc.r, gc.g, gc.b, 0.08 + pulse * 0.05))
		g.draw_texture(gt, gp - Vector2(roundf(gt.get_width() * 0.5), gt.get_height() - 2.0))
	elif kind == 13:
		var bd: Dictionary = bigdeco[n]
		var dp: Vector2 = bd["p"]
		var dtx: Texture2D = obj[bd["k"]]
		var dw := float(dtx.get_width())
		g.draw_set_transform(dp, 0.0, Vector2(1.0, 0.35))
		g.draw_circle(Vector2.ZERO, dw * 0.38, Color(0, 0, 0, 0.3))
		g.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		var tf: Color = THEMES[theme]["tf"]
		g.draw_texture(dtx, dp - Vector2(roundf(dw * 0.5), float(dtx.get_height()) - 2.0), tf.lerp(Color(1, 1, 1), 0.55))
	elif kind == 12:
		var bp: Vector2 = braziers[n]
		g.draw_set_transform(bp, 0.0, Vector2(1.0, 0.4))
		g.draw_circle(Vector2.ZERO, 11.0, Color(0, 0, 0, 0.35))
		g.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		var bf := posmod(int(t * 10.0 + bp.x * 0.1), 6)
		g.draw_texture_rect_region(tex_braz, Rect2(bp.x - 24.0, bp.y - 40.0, 48, 48), Rect2(bf * 48, 0, 48, 48))


func _draw_turret(e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var info: Dictionary = KINDS[e["kind"]]
	var st: String = e["st"]
	var ft: float = e["ft"]
	var a := 1.0 if st != "dead" else clampf((2.2 - ft) / 0.7, 0.0, 1.0)
	# Sockel
	g.draw_set_transform(p, 0.0, Vector2(1.0, 0.6))
	g.draw_circle(Vector2.ZERO, 13.0, Color(0.08, 0.1, 0.16, a))
	g.draw_arc(Vector2.ZERO, 13.0, 0.0, TAU, 24, Color(0.4, 0.8, 1.0, 0.6 * a), 1.0)
	g.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if st == "dead":
		return
	var to: Vector2 = g.player - p
	var want := to.angle() + PI * 0.5
	var cur: float = float(e.get("rot", want))
	cur = lerp_angle(cur, want, 0.08)
	e["rot"] = cur
	var recoil := 0.0
	if st == "attack" and ft < 0.25:
		recoil = (0.25 - ft) * 10.0
	var mod := Color(1, 1, 1, a)
	if float(e["flash"]) > 0.0:
		mod = Color(2.2, 2.2, 2.2, 1.0)
	var tx: Texture2D = tex["%s_idle" % e["kind"]]
	var ds: float = float(info["ds"]) * float(e["sc"])
	g.draw_set_transform(p + Vector2(0, -6) - Vector2.from_angle(cur - PI * 0.5) * recoil, cur, Vector2(ds, ds))
	g.draw_texture_rect_region(tx, Rect2(-32, -32, 64, 64), Rect2(0, 0, 64, 64), mod)
	g.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# Zielstrahl kurz vor dem Schuss
	if st == "chase" and float(e["cd"]) < 0.4 and to.length() < float(info["reach"]):
		g.draw_line(p + Vector2(0, -6), p + Vector2(0, -6) + to.normalized() * minf(to.length(), 120.0), Color(1.0, 0.3, 0.3, 0.25), 1.0)


## Hologramm-Projektoren (Hologram-FX-Idee als 2D-Effekt)
func draw_holos() -> void:
	for hl in holos:
		var p: Vector2 = hl["p"]
		g.draw_set_transform(p, 0.0, Vector2(1.0, 0.5))
		g.draw_circle(Vector2.ZERO, 9.0, Color(0.1, 0.14, 0.22))
		g.draw_arc(Vector2.ZERO, 9.0, 0.0, TAU, 20, Color(0.4, 0.9, 1.0, 0.8), 1.0)
		g.draw_circle(Vector2.ZERO, 4.0, Color(0.5, 1.0, 1.0, 0.7))
		g.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		# Lichtkegel nach oben
		g.draw_colored_polygon(PackedVector2Array([p + Vector2(-4, 0), p + Vector2(4, 0), p + Vector2(14, -40), p + Vector2(-14, -40)]),
				Color(0.4, 0.95, 1.0, 0.07))


func holo_items(out: Array) -> void:
	var names := ["alien3", "alienqueen", "turret2", "buddy"]
	for hl in holos:
		var p: Vector2 = hl["p"]
		if p.distance_to(g.cam.get_screen_center_position()) < 380.0:
			out.append([p + Vector2(0, -26), tex["%s_idle" % names[int(hl["k"]) % names.size()]], int(hl["k"])])


func _draw_enemy(e: Dictionary) -> void:
	if KINDS[e["kind"]].has("turret"):
		_draw_turret(e)
		return
	var st: String = e["st"]
	if e.get("elite", false) and st != "dead":
		var ep: Vector2 = e["p"]
		var esc: float = e["sc"]
		var pul := 0.6 + 0.4 * sin(t * 4.0 + ep.x)
		g.draw_set_transform(ep, 0.0, Vector2(1.0, 0.45))
		g.draw_circle(Vector2.ZERO, 11.0 * esc, Color(1.0, 0.8, 0.25, 0.18 * pul))
		g.draw_arc(Vector2.ZERO, 11.0 * esc, 0.0, TAU, 20, Color(1.0, 0.85, 0.3, 0.5 * pul), 1.0)
		g.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var an := "idle"
	if st == "chase":
		an = "walk"
	elif st == "attack":
		an = "attack"
	elif st == "hurt":
		an = "hurt"
	elif st == "dead":
		an = "death"
	elif st == "rise":
		an = "rise"
	var info: Dictionary = KINDS[e["kind"]]
	var fw: int = info["fw"]
	var fh: int = info["fh"]
	var ds: float = info["ds"]
	var tx: Texture2D = tex["%s_%s" % [e["kind"], an]]
	var frames := int(tx.get_width() / fw)
	var ft: float = e["ft"]
	var fps: float = float(info["afps"]) if an == "attack" else float(ANIM_FPS[an])
	var f := int(ft * fps)
	if an == "attack" or an == "death" or an == "hurt" or an == "rise":
		f = mini(f, frames - 1)
	else:
		f = f % frames
	var p: Vector2 = e["p"]
	var sc: float = e["sc"]
	var lift: float = float(info["lift"])
	g.draw_set_transform(p, 0.0, Vector2(1.0, 0.4))
	g.draw_circle(Vector2.ZERO, (6.0 if lift == 0.0 else 4.0) * sc, Color(0, 0, 0, 0.3 if lift == 0.0 else 0.18))
	var fc := float(e["face"]) * (-1.0 if info.has("flip") else 1.0)
	var dp := p
	if lift > 0.0 and st != "dead":
		dp.y -= (lift + sin(t * 6.0 + p.x) * 2.0) * sc
	var sq := Vector2.ONE
	var rot := 0.0
	if info.has("static"):
		var ph2 := t * (9.0 if st == "chase" else 4.0) + p.x * 0.1
		sq = Vector2(1.0 + sin(ph2) * 0.05, 1.0 - sin(ph2) * 0.05)
		if st == "attack":
			var lunge := sin(minf(ft / 0.45, 1.0) * PI)
			dp.x += fc * lunge * 6.0 * sc
			sq = Vector2(1.0 + lunge * 0.15, 1.0 - lunge * 0.1)
		elif st == "hurt":
			rot = sin(ft * 40.0) * 0.12
		elif st == "dead":
			sq = Vector2(1.0 + minf(ft, 0.6) * 0.6, maxf(0.05, 1.0 - minf(ft, 0.6) * 1.6))
	g.draw_set_transform(dp, rot, Vector2(fc * sc * ds * sq.x, sc * ds * sq.y))
	var mod := Color(1, 1, 1, 1)
	if e["boss"]:
		if e["kind"] in ["goblin", "skeleton", "slime", "worm", "bear", "bigfish", "frostguard", "demon", "skgold", "boar"]:
			mod = Color(1.0, 0.72, 0.72, 1.0) if e["kind"] == "goblin" else Color(0.8, 0.85, 1.25, 1.0)
	elif e["kind"] == "slime" and theme == 3:
		mod = Color(0.7, 0.9, 1.3, 1.0)
	if int(e.get("var", 0)) > 0:
		mod = mod * (VARIANTS[int(e["var"])][2] as Color)
	if e.get("elite", false) and st != "dead":
		mod = Color(1.35, 1.15, 0.6, 1.0)
	if float(e.get("slow", 0.0)) > 0.0:
		mod = mod * Color(0.6, 0.85, 1.5, 1.0)
	if float(e["flash"]) > 0.0:
		mod = Color(2.2, 2.2, 2.2, 1.0)
	if st == "dead":
		mod.a = clampf((2.2 - ft) / 0.7, 0.0, 1.0)
	g.draw_texture_rect_region(tx, Rect2(-Vector2(float(info["ax"]), float(info["ay"])), Vector2(fw, fh)),
			Rect2(f * fw, 0, fw, fh), mod)
	g.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	_draw_status_fx(e)
	if st == "attack" and ft < 0.36:
		var reach: float = minf(float(info["reach"]), 24.0) * sc
		var ap := 0.5 + 0.5 * sin(ft * 28.0)
		g.draw_arc(p + Vector2(0, -3), reach + 4.0, 0.0, TAU, 24, Color(1.0, 0.25, 0.2, 0.25 + ap * 0.3), 1.0)
		var ey := p.y - 40.0 * sc - ap * 2.0
		g.draw_rect(Rect2(p.x - 2, ey - 1, 4, 9), Color(0, 0, 0, 0.8))
		g.draw_rect(Rect2(p.x - 1, ey, 2, 5), Color(1.0, 0.3, 0.25))
		g.draw_rect(Rect2(p.x - 1, ey + 6, 2, 2), Color(1.0, 0.3, 0.25))
	if st != "dead" and not KINDS[e["kind"]].has("peaceful") and (p.distance_to(g.player) < 110.0 or float(e["hp"]) < float(e["max"])):
		var ml := int(e.get("lvl", area_lvl))
		var dlv := ml - int(g.hero.level)
		var lc := Color(0.65, 0.65, 0.7) if dlv < -8 else (Color(1, 1, 1) if dlv <= 2 else (Color(1.0, 0.7, 0.3) if dlv <= 8 else Color(1.0, 0.35, 0.3)))
		var f3: Font = g.hud.world_font()
		var ly := p.y - (36.0 if not e["boss"] else 52.0) * sc
		var lt := "Lv %d" % ml
		if int(e.get("var", 0)) > 0 and not e["boss"]:
			lt += " " + variant_name(str(KINDS[e["kind"]]["name"]), int(e["var"]))
		g.draw_string_outline(f3, Vector2(p.x - 50, ly), lt, HORIZONTAL_ALIGNMENT_CENTER, 100, 7, 2, Color(0, 0, 0, 0.7))
		g.draw_string(f3, Vector2(p.x - 50, ly), lt, HORIZONTAL_ALIGNMENT_CENTER, 100, 7, lc)
	if st != "dead" and float(e["hp"]) < float(e["max"]) and not e["boss"]:
		var w := 16.0
		var by := p.y - 30.0 * sc
		g.draw_rect(Rect2(p.x - w * 0.5 - 1, by - 1, w + 2, 4), Color(0, 0, 0, 0.7))
		g.draw_rect(Rect2(p.x - w * 0.5, by, w * float(e["hp"]) / float(e["max"]), 2), Color(0.9, 0.25, 0.2))


func _draw_chest(c: Dictionary) -> void:
	var p: Vector2 = c["p"]
	var tier: int = c["tier"]
	var row := 0
	if tier == 1:
		row = 4
	elif tier == 2:
		row = 6 if theme == 3 else 2
	elif tier >= 3:
		row = 4
		var gp := 0.5 + 0.5 * sin(t * 3.0)
		g.draw_circle(p + Vector2(8, -12), 22.0 + gp * 3.0, Color(1.0, 0.85, 0.3, 0.12))
	g.draw_set_transform(p, 0.0, Vector2(1.0, 0.4))
	g.draw_circle(Vector2.ZERO, 12.0, Color(0, 0, 0, 0.32))
	g.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var f := 0
	if c["open"]:
		row += 1
		f = mini(int(float(c.get("ot", 1.0)) * 12.0), 4)
	else:
		f = posmod(int(t * 5.0 + p.x * 0.05), 5)
	g.draw_texture_rect_region(tex_chests, Rect2(p.x - 16.0, p.y - 30.0, 48, 32), Rect2(f * 48, row * 32, 48, 32))
	if not c["open"] and tier >= 1:
		var s2 := 0.5 + 0.5 * sin(t * 4.0 + p.x)
		g.draw_rect(Rect2(p.x - 0.5 + 9.0, p.y - 20.0 - s2 * 3.0, 1, 3), Color(1, 1, 0.9, 0.8))


func _draw_tree(tr: Dictionary) -> void:
	var p: Vector2 = tr["p"]
	if float(tr.get("shake", 0.0)) > 0.0:
		p.x += roundf(sin(t * 70.0) * 1.5)
	var v: int = tr["v"]
	var vmod: Color = g.TREE_MODS[g.season] * g.TREE_VAR[v]
	if tr["edge"]:
		vmod = vmod.darkened(0.12)
	if biome == "graveyard":
		vmod = Color(0.55, 0.6, 0.7)
	elif biome == "desert":
		vmod = Color(1.25, 0.85, 0.55)
	elif biome == "shore":
		vmod = vmod * Color(0.95, 1.12, 1.05)
	elif biome == "ice":
		vmod = Color(0.78, 0.92, 1.08)
	var k: int = tr["k"]
	if k >= 3:
		var sk := ["s_kelp", "s_coral_y", "s_coral_p"][k - 3] as String
		var stx: Texture2D = obj[sk]
		var sw := sin(t * 1.4 + p.x * 0.05) * 0.12
		g.draw_set_transform(p, sw, Vector2.ONE)
		g.draw_texture(stx, Vector2(-stx.get_width() * 0.5, -stx.get_height() + 2.0))
		g.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		return
	var f := posmod(v, 4)  # statisch: kein Frame-Wechsel, sonst flackern Bäume
	g.draw_set_transform(p, 0.0, Vector2(1.0, 0.35))
	g.draw_circle(Vector2.ZERO, 12.0, Color(0, 0, 0, 0.25))
	g.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if biome == "graveyard" or biome == "desert" or biome == "lava":
		var ukey := ("ud_%d" if biome == "desert" else "ut_%d") % (1 + v % 3)
		var utx: Texture2D = obj[ukey]
		g.draw_texture(utx, Vector2(p.x - utx.get_width() * 0.5, p.y - utx.get_height() + 3.0), Color(1.3, 0.55, 0.4) if biome == "lava" else Color(1, 1, 1))
		return
	if k == 0:
		g.draw_texture_rect_region(g.TEX_TREE1, Rect2(p.x - 16, p.y - 32, 32, 34), Rect2(f * 32, 0, 32, 34), vmod)
		if biome == "ice":
			g._snow_draw(g.TEX_TREE1, Rect2i(f * 32, 0, 32, 34), Rect2(p.x - 16, p.y - 32, 32, 34))
	elif k == 1:
		g.draw_texture_rect_region(g.TEX_TREE2, Rect2(p.x - 14, p.y - 41, 28, 43), Rect2(f * 28, 0, 28, 43), vmod)
		if biome == "ice":
			g._snow_draw(g.TEX_TREE2, Rect2i(f * 28, 0, 28, 43), Rect2(p.x - 14, p.y - 41, 28, 43))
	else:
		g.draw_texture_rect_region(g.TEX_TILESET, Rect2(p.x - 7, p.y - 33, 14, 35), g.PINE_RECT, vmod)
		if biome == "ice":
			g._snow_draw(g.TEX_TILESET, Rect2i(g.PINE_RECT), Rect2(p.x - 7, p.y - 33, 14, 35))


var _ore_cache := {}


func _ore_tex(oid: String) -> Texture2D:
	if not _ore_cache.has(oid):
		_ore_cache[oid] = load("res://assets/items/%s.png" % oid)
	return _ore_cache[oid]


func _draw_prop(pr: Dictionary) -> void:
	var p: Vector2 = pr["p"]
	var pk: String = pr["kind"]
	if pk == "stcrate":
		var shc2 := roundf(sin(t * 60.0) * 1.0) if float(pr["shake"]) > 0.0 else 0.0
		var ct: Texture2D = obj["st_crate_o" if int(pr.get("v", 0)) % 2 == 0 else "st_crate_g"]
		g.draw_set_transform(p, 0.0, Vector2(1.0, 0.4))
		g.draw_circle(Vector2.ZERO, 10.0, Color(0, 0, 0, 0.3))
		g.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		g.draw_texture_rect(ct, Rect2(Vector2(p.x - 10 + shc2, p.y - 19).round(), Vector2(20, 20)), false)
		return
	if pk == "ore":
		var sho := roundf(sin(t * 60.0) * 1.5) if float(pr["shake"]) > 0.0 else 0.0
		g.draw_set_transform(p, 0.0, Vector2(1.0, 0.4))
		g.draw_circle(Vector2.ZERO, 10.0, Color(0, 0, 0, 0.3))
		g.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		var ocol: Color = g.ItemsScript.ORES[pr["ore"]][2]
		var glint := 0.5 + 0.5 * sin(t * 3.0 + p.x * 0.1)
		# Felsbrocken als Sockel
		var bc := Vector2(p.x + sho, p.y - 6)
		g.draw_circle(bc + Vector2(-4, 0), 7.0, Color(0.22, 0.22, 0.27))
		g.draw_circle(bc + Vector2(4, 1), 6.0, Color(0.22, 0.22, 0.27))
		g.draw_circle(bc + Vector2(-4, -1), 6.0, Color(0.42, 0.42, 0.5))
		g.draw_circle(bc + Vector2(4, 0), 5.0, Color(0.38, 0.38, 0.46))
		g.draw_circle(bc + Vector2(-6, -3), 2.0, Color(0.55, 0.55, 0.63))
		# leuchtender Kristall obenauf
		g.draw_circle(Vector2(p.x + sho, p.y - 13), 10.0, Color(ocol.r, ocol.g, ocol.b, 0.10 + 0.14 * glint))
		g.draw_texture_rect(_ore_tex(str(pr["ore"])), Rect2(Vector2(p.x - 9 + sho, p.y - 23).round(), Vector2(18, 18)), false)
		if glint > 0.9:
			g.draw_rect(Rect2(p.x + 3 + sho, p.y - 21, 1, 3), Color(1, 1, 1, 0.9))
			g.draw_rect(Rect2(p.x + 2 + sho, p.y - 20, 3, 1), Color(1, 1, 1, 0.9))
		return
	if pk == "pot":
		var shp := roundf(sin(t * 60.0) * 1.0) if float(pr["shake"]) > 0.0 else 0.0
		var rc: Rect2 = POT_RECTS[int(pr["v"]) % 3]
		var src := Rect2(rc.position + Vector2(32.0 * int(pr.get("c", 0)), 0.0), rc.size)
		g.draw_set_transform(p, 0.0, Vector2(1.0, 0.4))
		g.draw_circle(Vector2.ZERO, rc.size.x * 0.45, Color(0, 0, 0, 0.3))
		g.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		g.draw_texture_rect_region(tex["pots"], Rect2(Vector2(p.x - rc.size.x * 0.5 + shp, p.y - rc.size.y + 1.0).round(), rc.size), src)
		return
	if pk == "clam":
		var shc := roundf(sin(t * 60.0) * 1.5) if float(pr["shake"]) > 0.0 else 0.0
		var open := 0.5 + 0.5 * sin(t * 1.3 + p.x)
		g.draw_set_transform(p, 0.0, Vector2(1.0, 0.4))
		g.draw_circle(Vector2.ZERO, 7.0, Color(0, 0, 0, 0.25))
		g.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		var cc := Color("b98fb3") if int(pr["v"]) % 2 == 0 else Color("c9a27e")
		g.draw_rect(Rect2(p.x - 7 + shc, p.y - 4, 14, 4), cc.darkened(0.2))
		g.draw_rect(Rect2(p.x - 6 + shc, p.y - 8 - open * 2.0, 12, 4), cc)
		g.draw_rect(Rect2(p.x - 6 + shc, p.y - 8 - open * 2.0, 12, 1), cc.lightened(0.3))
		if open > 0.6:
			g.draw_circle(Vector2(p.x + shc, p.y - 5), 1.5, Color(1, 0.95, 1))
		return
	if pk == "flower" or pk == "rockp" or pk == "stump":
		var shk2 := roundf(sin(t * 60.0) * 1.5) if float(pr["shake"]) > 0.0 else 0.0
		g.draw_set_transform(p, 0.0, Vector2(1.0, 0.4))
		g.draw_circle(Vector2.ZERO, 8.0, Color(0, 0, 0, 0.25))
		g.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		var gm2: Color = g.TREE_MODS[g.season]
		var v2: int = int(pr["v"])
		if pk == "flower":
			g.draw_texture_rect_region(g.TEX_TILESET, Rect2(p.x - 8 + shk2, p.y - 15, 16, 16), g._cell(g.FLOWER_CELLS[v2 % g.FLOWER_CELLS.size()]), gm2)
		elif pk == "rockp":
			g.draw_texture_rect_region(g.TEX_TILESET, Rect2(p.x - 10 + shk2, p.y - 18, 20, 20), g._cell(g.ROCK_CELLS[v2 % 2]), g.ROCK_TINT[v2 % 3])
		else:
			g.draw_texture_rect_region(g.TEX_TILESET, Rect2(p.x - 9 + shk2, p.y - 16, 18, 18), g._cell(g.STUMP_CELLS[v2 % 2]), gm2)
		return
	if pk == "bush" or pk == "log" or pk == "shroom":
		var shk := roundf(sin(t * 60.0) * 1.5) if float(pr["shake"]) > 0.0 else 0.0
		g.draw_set_transform(p, 0.0, Vector2(1.0, 0.4))
		g.draw_circle(Vector2.ZERO, 9.0 if pk != "shroom" else 5.0, Color(0, 0, 0, 0.28))
		g.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		var gm: Color = g.TREE_MODS[g.season]
		if pk == "bush" and biome == "desert":
			var cx := p.x + shk
			var cg := Color(0.3, 0.55, 0.28)
			var cd := Color(0.2, 0.4, 0.2)
			g.draw_rect(Rect2(cx - 3, p.y - 18, 6, 18), cg)
			g.draw_rect(Rect2(cx - 3, p.y - 18, 2, 18), cd.lightened(0.15))
			g.draw_rect(Rect2(cx - 9, p.y - 13, 6, 3), cg)
			g.draw_rect(Rect2(cx - 9, p.y - 17, 3, 7), cg)
			g.draw_rect(Rect2(cx + 3, p.y - 10, 6, 3), cg)
			g.draw_rect(Rect2(cx + 6, p.y - 15, 3, 8), cg)
			g.draw_rect(Rect2(cx - 1, p.y - 19, 2, 2), Color(1.0, 0.45, 0.6))
		elif pk == "bush":
			var br: Rect2 = g.BERRY_RECTS["berry_r" if int(pr["v"]) % 2 == 0 else "berry_o"]
			g.draw_texture_rect_region(g.TEX_TILESET, Rect2(p.x - 12 + shk, p.y - 19, 24, 21), br, gm)
		elif pk == "log":
			g.draw_rect(Rect2(p.x - 11 + shk, p.y - 8, 22, 8), Color(0.42, 0.27, 0.14))
			g.draw_rect(Rect2(p.x - 11 + shk, p.y - 8, 22, 2), Color(0.56, 0.38, 0.21))
			g.draw_circle(Vector2(p.x + 11 + shk, p.y - 4), 4.0, Color(0.72, 0.55, 0.33))
			g.draw_circle(Vector2(p.x + 11 + shk, p.y - 4), 2.0, Color(0.56, 0.38, 0.21))
			g.draw_rect(Rect2(p.x - 6 + shk, p.y - 10, 3, 2), Color(0.35, 0.6, 0.25))
		else:
			var sf := posmod(int(t * 4.0 + p.x * 0.1), 4)
			g.draw_texture_rect_region(tex_shroom, Rect2(p.x - 8 + shk, p.y - 15, 16, 16), Rect2(sf * 16, 0, 16, 16))
		return
	if pk == "crate" or pk == "barrel":
		var sh0 := roundf(sin(t * 60.0) * 1.5) if float(pr["shake"]) > 0.0 else 0.0
		g.draw_set_transform(p, 0.0, Vector2(1.0, 0.4))
		g.draw_circle(Vector2.ZERO, 9.0, Color(0, 0, 0, 0.3))
		g.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		var row := 0 if pk == "barrel" else 2
		var col := int(pr.get("v", 0)) % 3
		g.draw_texture_rect_region(tex_destruct, Rect2(p - Vector2(33 - sh0, 46), Vector2(64, 64)), Rect2(col * 64, row * 64, 64, 64),
				Color(0.85, 0.9, 1.0) if mode == "sea" else Color(1, 1, 1))
		return
	var tx: Texture2D = tex_crate if pr["kind"] == "crate" else tex_barrel
	if pr["kind"] == "vase":
		tx = obj[["vase_a", "vase_b", "vase_c", "vase_d", "vase_e"][int(pr.get("v", 0)) % 5]]
	var sz := tx.get_size()
	var sh := roundf(sin(t * 60.0) * 1.5) if float(pr["shake"]) > 0.0 else 0.0
	g.draw_set_transform(p, 0.0, Vector2(1.0, 0.4))
	g.draw_circle(Vector2.ZERO, sz.x * 0.45, Color(0, 0, 0, 0.3))
	g.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	g.draw_texture(tx, Vector2(p.x - sz.x * 0.5 + sh, p.y - sz.y + 2.0))


func _draw_loot(l: Dictionary) -> void:
	var p: Vector2 = l["p"]
	var bob := sin(t * 6.0 + p.x) * 1.5
	var kind: String = l["kind"]
	if kind == "coin":
		var sw := maxf(0.25, absf(cos(t * 7.0 + p.x)))
		g.draw_set_transform(p + Vector2(0, -4 + bob), 0.0, Vector2(sw, 1.0))
		g.draw_circle(Vector2.ZERO, 3.2, Color("c78a1d"))
		g.draw_circle(Vector2.ZERO, 2.4, Color("f2c64b"))
		g.draw_rect(Rect2(-0.5, -1.5, 1, 2), Color("fff1a8"))
		g.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	elif kind == "gem":
		var tx: Texture2D = gem_tex[int(l["idx"])]
		g.draw_texture_rect(tx, Rect2(p + Vector2(-6, -13 + bob), Vector2(12, 12)), false)
	elif kind == "wood":
		g.draw_rect(Rect2(p.x - 5, p.y - 7 + bob, 10, 4), Color("7a4a26"))
		g.draw_rect(Rect2(p.x - 5, p.y - 7 + bob, 10, 1), Color("a9773f"))
		g.draw_circle(Vector2(p.x + 5, p.y - 5 + bob), 2.0, Color("d6b07a"))
	elif kind == "berry":
		for k in 3:
			g.draw_circle(p + Vector2(-2.5 + k * 2.5, -6 + bob - (k % 2) * 2.0), 1.8, Color("c22d4a"))
		g.draw_rect(Rect2(p.x - 1, p.y - 10 + bob, 2, 2), Color("4f8a3a"))
	elif kind == "ore":
		g.draw_texture_rect(_ore_tex(str(l["ore"])), Rect2(p + Vector2(-6, -13 + bob), Vector2(12, 12)), false)
	elif kind == "trop":
		g.draw_texture_rect(_ore_tex(str(l["trop"])), Rect2(p + Vector2(-7, -15 + bob), Vector2(14, 14)), false)
	elif kind == "pearl":
		g.draw_circle(p + Vector2(0, -6 + bob), 3.0, Color(0.95, 0.9, 1.0))
		g.draw_circle(p + Vector2(-1, -7 + bob), 1.0, Color(1, 1, 1))
	elif kind == "stone":
		g.draw_rect(Rect2(p.x - 4, p.y - 7 + bob, 8, 5), Color("8d96a8"))
		g.draw_rect(Rect2(p.x - 3, p.y - 8 + bob, 6, 2), Color("b4bccc"))
	elif kind == "gear":
		var gtx: Texture2D = g.gear.icon_of(str(l["gid"]))
		var gc: Color = g.gear.col_of(str(l["gid"]))
		g.draw_circle(p + Vector2(0, -7 + bob), 7.0 + sin(t * 5.0) * 1.0, Color(gc.r, gc.g, gc.b, 0.18))
		if gtx != null:
			g.draw_texture_rect(gtx, Rect2(p + Vector2(-6, -13 + bob), Vector2(12, 12)), false)
		if int(t * 4.0 + p.x) % 5 == 0:
			g.draw_rect(Rect2(p + Vector2(4, -14 + bob), Vector2(1, 1)), Color(1, 1, 1, 0.9))
	elif kind == "pilz":
		g.draw_texture_rect_region(tex_shroom, Rect2(p.x - 8, p.y - 14 + bob, 16, 16), Rect2(0, 0, 16, 16))
	else:
		g.draw_circle(p + Vector2(-2, -7 + bob), 2.6, Color("e6485a"))
		g.draw_circle(p + Vector2(2, -7 + bob), 2.6, Color("e6485a"))
		g.draw_rect(Rect2(p.x - 4, p.y - 6 + bob, 8, 2), Color("e6485a"))
		g.draw_rect(Rect2(p.x - 2, p.y - 4 + bob, 4, 2), Color("e6485a"))
		g.draw_rect(Rect2(p.x - 1, p.y - 2 + bob, 2, 1), Color("e6485a"))


func draw_pops() -> void:
	for db in debris:
		var dfr := 3 + mini(int(float(db["t"]) * 8.0), 3)
		var dp: Vector2 = db["p"]
		g.draw_texture_rect_region(tex_destruct, Rect2(dp - Vector2(33, 47), Vector2(64, 64)),
				Rect2(dfr * 64, int(db["row"]) * 64, 64, 64), Color(1, 1, 1, clampf((0.6 - float(db["t"])) * 4.0, 0.0, 1.0)))
	# Scherben der Töpfe (bleiben kurz liegen und verblassen)
	for sd in shards:
		var sx: int = [6, 19, 38, 53, 69, 83][int(sd["i"])]
		var src2 := Rect2(sx - 2, 35 + 16 * int(sd["c"]) - 2, 13, 13)
		var a := clampf((6.0 - float(sd["t"])) / 1.5, 0.0, 1.0)
		var spp: Vector2 = (sd["p"] as Vector2) + Vector2(0.0, -float(sd["z"]))
		g.draw_set_transform(spp.round(), float(sd["r"]) if float(sd["z"]) > 0.0 else 0.0, Vector2(0.8, 0.8))
		g.draw_texture_rect_region(tex["pots"], Rect2(-6.5, -6.5, 13, 13), src2, Color(1, 1, 1, a))
		g.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	_draw_strikes()
	var fb: Texture2D = tex["fireball"]
	for sh in shots:
		var sp: Vector2 = sh["p"]
		var ang := (sh["v"] as Vector2).angle()
		var shk2: String = sh.get("k", "fire")
		if shk2 == "laser":
			var lv: Vector2 = (sh["v"] as Vector2).normalized()
			g.draw_line(sp - lv * 7.0, sp + lv * 3.0, Color(0.3, 1.0, 0.5, 0.35), 4.0)
			g.draw_line(sp - lv * 6.0, sp + lv * 2.0, Color(0.7, 1.0, 0.8, 1.0), 1.5)
			g.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			continue
		if shk2 == "dark":
			# Dark VFX 1: fliegender Totenkopf (40x32, 10 Bilder)
			var dfr2 := int(float(sh["t"]) * 16.0) % 10
			g.draw_set_transform(sp, ang, Vector2(0.6, 0.6))
			g.draw_texture_rect_region(tex["shot_dark"], Rect2(-28, -16, 40, 32), Rect2(dfr2 * 40, 0, 40, 32))
		elif shk2 == "acid":
			# Acid VFX 01: Säureblase (32x32, Bilder 0-9)
			var afr := int(float(sh["t"]) * 18.0) % 10
			g.draw_set_transform(sp, ang, Vector2(0.55, 0.55))
			g.draw_texture_rect_region(tex["shot_acid"], Rect2(-16, -16, 32, 32), Rect2(afr * 32, 0, 32, 32))
		else:
			var sfr := int(float(sh["t"]) * 14.0) % 6
			g.draw_set_transform(sp, ang, Vector2(0.5, 0.5))
			g.draw_texture_rect_region(fb, Rect2(-23, -23, 46, 46), Rect2(sfr * 46, 0, 46, 46))
		g.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var fx: Texture2D = tex["fireball_boom"]
	for bm in booms:
		var bk: String = bm.get("k", "fire")
		var bp: Vector2 = bm["p"]
		if bk == "laser":
			var lb := float(bm["t"]) / 0.5
			g.draw_circle(bp, 3.0 + lb * 6.0, Color(0.4, 1.0, 0.6, 0.6 * (1.0 - lb)))
			continue
		if bk == "dark":
			var dbf := mini(int(float(bm["t"]) * 12.0), 5)
			g.draw_texture_rect_region(tex["shot_dark"], Rect2(bp - Vector2(16, 16), Vector2(32, 26)), Rect2(dbf * 40, 32, 40, 32))
		elif bk == "acid":
			var abf := mini(int(float(bm["t"]) * 12.0), 5)
			g.draw_texture_rect_region(tex["shot_acid"], Rect2(bp - Vector2(14, 16), Vector2(28, 28)), Rect2((10 + abf) * 32, 0, 32, 32))
		else:
			var bfr := mini(int(float(bm["t"]) * 14.0), 6)
			g.draw_texture_rect_region(fx, Rect2(bp - Vector2(17, 17), Vector2(34, 34)), Rect2(bfr * 46, 0, 46, 46))
	var f: Font = g.hud._get_font()
	for pp in pops:
		var tt: float = pp["t"]
		var col: Color = pp["col"]
		var pos: Vector2 = (pp["p"] as Vector2) + Vector2(0, -tt * 22.0)
		g.draw_string(f, pos - Vector2(20, 0), str(pp["text"]), HORIZONTAL_ALIGNMENT_CENTER, 40.0, 10,
				Color(0, 0, 0, 0.7 * (1.0 - tt / 0.8)))
		g.draw_string(f, pos - Vector2(20, 1), str(pp["text"]), HORIZONTAL_ALIGNMENT_CENTER, 40.0, 10,
				Color(col.r, col.g, col.b, 1.0 - tt / 0.8))


func lights(ctr: Vector2) -> Array:
	var th: Dictionary = THEMES[theme]
	var gl: Color = th["gl"]
	var fl: Color = th["fl"]
	var out: Array = []
	var pc: Color = Color(1.0, 0.85, 0.6).lerp(g.weapon_glow_color(), 0.45)
	if mode == "forest":
		out.append([g.player + Vector2(0, -10), 72.0, 0.55, Color(1.0, 0.8, 0.55)])
	else:
		out.append([g.player + Vector2(0, -10), 96.0 * ((3.0 if g.tame.ult("licht") else 1.0 + 0.5 * g.tame.pw()) if g.tame.has("licht") else 1.0), 1.0, pc])
	for glw in glows:
		var gcl: Color = glw["col"]
		if gcl.a > 0.0 and (glw["p"] as Vector2).distance_to(ctr) < 230.0:
			var pls := 0.85 + 0.15 * sin(t * 2.0 + float(glw["ph"]))
			out.append([(glw["p"] as Vector2) + Vector2(0, -10), 58.0, 0.85 * pls, gcl])
	if mode == "sea":
		for e in enemies:
			if e["kind"] == "mine" and e["st"] != "dead" and (e["p"] as Vector2).distance_to(ctr) < 220.0:
				out.append([(e["p"] as Vector2) + Vector2(0, -8), 30.0, 0.7, Color(0.5, 1.0, 0.5)])
		for c in chests:
			if not c["open"] and (c["p"] as Vector2).distance_to(ctr) < 220.0:
				out.append([(c["p"] as Vector2) + Vector2(0, -6), 36.0, 0.8, Color(1.0, 0.9, 0.5)])
		out.append([exit_pos + Vector2(0, -10), 60.0, 0.9, Color(0.6, 1.0, 1.0)])
		while out.size() > 24:
			out.pop_back()
		return out
	if mode == "forest":
		for pr in props:
			if pr["kind"] == "shroom" and (pr["p"] as Vector2).distance_to(ctr) < 240.0:
				out.append([(pr["p"] as Vector2) + Vector2(0, -6), 34.0, 0.9, Color(0.45, 0.8, 1.0)])
		for d in digs:
			if not d["done"] and (d["p"] as Vector2).distance_to(ctr) < 200.0:
				out.append([(d["p"] as Vector2) + Vector2(0, -6), 26.0, 0.6, Color(1.0, 0.95, 0.6)])
		while out.size() > 24:
			out.pop_back()
		return out
	var cand: Array = []
	for tp in torches:
		var p: Vector2 = tp
		if p.distance_to(ctr) < 260.0:
			cand.append(p)
	cand.sort_custom(func(a, b): return (a as Vector2).distance_to(ctr) < (b as Vector2).distance_to(ctr))
	for k in mini(cand.size(), 11):
		if mode == "space":
			var on := int(t * 2.0 + (cand[k] as Vector2).x * 0.05) % 2 == 0
			out.append([(cand[k] as Vector2) + Vector2(0, -2), 60.0, 0.9 if on else 0.35, Color(1.0, 0.35, 0.3) if on else Color(0.4, 0.85, 1.0)])
		else:
			out.append([(cand[k] as Vector2) + Vector2(0, -5), 70.0, 0.95, fl.lerp(Color(1.0, 0.7, 0.35), 0.5)])
	for sh in shots:
		out.append([sh["p"], 46.0, 0.9, SHOT_COL[sh.get("k", "fire")]])
	spell_lights(out)
	for hl in holos:
		if (hl["p"] as Vector2).distance_to(ctr) < 260.0:
			out.append([(hl["p"] as Vector2) + Vector2(0, -20), 44.0, 0.8, Color(0.4, 0.95, 1.0)])
	if descend_pos != Vector2.ZERO:
		out.append([descend_pos, 80.0, 1.1, Color(0.75, 0.4, 1.0)])
	if lift_pos != Vector2.ZERO:
		out.append([lift_pos, 64.0, 1.0, Color(1.0, 0.8, 0.35)])
	if theme == 2:
		for pp in pools:
			if (pp as Vector2).distance_to(ctr) < 260.0:
				out.append([pp, 70.0, 1.0, Color(1.0, 0.45, 0.15)])
	for bp in braziers:
		if (bp as Vector2).distance_to(ctr) < 260.0:
			out.append([(bp as Vector2) + Vector2(0, -16), 92.0, 1.0, Color(1.0, 0.62, 0.3)])
	out.append([exit_pos + Vector2(0, 2), 54.0, 0.9, gl])
	for c in chests:
		if not c["open"] and int(c["tier"]) >= 1 and (c["p"] as Vector2).distance_to(ctr) < 220.0:
			out.append([(c["p"] as Vector2) + Vector2(0, -6), 40.0, 0.8, Color(1.0, 0.85, 0.4) if int(c["tier"]) == 1 else Color(0.75, 0.6, 1.0)])
	for d in digs:
		if not d["done"] and (d["p"] as Vector2).distance_to(ctr) < 200.0:
			out.append([(d["p"] as Vector2) + Vector2(0, -6), 30.0, 0.7, gl])
	var b := boss_alive()
	if not b.is_empty() and (b["p"] as Vector2).distance_to(ctr) < 240.0:
		out.append([(b["p"] as Vector2) + Vector2(0, -10), 58.0, 0.7, Color(1.0, 0.3, 0.25)])
	while out.size() > 24:
		out.pop_back()
	return out


func _seen_at(cp: Vector2) -> bool:
	if cp.x < 0.0 or cp.y < 0.0 or cp.x >= float(DW) or cp.y >= float(DH):
		return false
	return seen[int(cp.y) * DW + int(cp.x)] == 1


## Minikarte der erkundeten Räume (wird vom HUD gezeichnet).
var _map_img: Image
var _map_tex: ImageTexture
var _map_t := 0.0


func draw_map(c: CanvasItem, r: Rect2) -> void:
	var k := minf((r.size.x - 2.0) / float(DW), (r.size.y - 2.0) / float(DH))
	var o := r.position + Vector2(1, 1)
	var th: Dictionary = THEMES[theme]
	var fa: Color = th["fa"]
	# erkundete Felder als kleines Bild (alle 0,3 s neu) - schnell auch bei großen Höhlen
	_map_t -= 0.016
	if _map_img == null or _map_t <= 0.0:
		_map_t = 0.3
		if _map_img == null:
			_map_img = Image.create(DW, DH, false, Image.FORMAT_RGBA8)
		var fc := fa.lightened(0.2)
		for i in DW * DH:
			_map_img.set_pixel(i % DW, i / DW, fc if seen[i] == 1 and tiles[i] == 1 else Color(0, 0, 0, 0))
		if _map_tex == null:
			_map_tex = ImageTexture.create_from_image(_map_img)
		else:
			_map_tex.update(_map_img)
	c.draw_texture_rect(_map_tex, Rect2(o, Vector2(DW, DH) * k), false)
	var ex := (exit_pos - ORIGIN) / T
	c.draw_rect(Rect2(o + ex * k - Vector2(1, 1), Vector2(3, 3)), Color(0.5, 0.8, 1.0))
	for ch in chests:
		var cp: Vector2 = ((ch["p"] as Vector2) - ORIGIN) / T
		if _seen_at(cp) and not ch["open"]:
			c.draw_rect(Rect2(o + cp * k - Vector2(1, 1), Vector2(2, 2)), Color(1.0, 0.85, 0.3))
	var b := boss_alive()
	if not b.is_empty():
		var bp: Vector2 = ((b["p"] as Vector2) - ORIGIN) / T
		if _seen_at(bp):
			c.draw_rect(Rect2(o + bp * k - Vector2(1.5, 1.5), Vector2(3, 3)), Color(1.0, 0.25, 0.2))
	for rp in _party:
		var rpp: Vector2 = ((rp[1] as Vector2) - ORIGIN) / T
		c.draw_circle(o + rpp * k, 2.0, Color(0.55, 0.85, 1.0))
	var pp: Vector2 = (g.player - ORIGIN) / T
	c.draw_rect(Rect2(o + pp * k - Vector2(1.5, 1.5), Vector2(3, 3)), Color(1.0, 0.95, 0.3))
