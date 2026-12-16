extends RefCounted
## Fundstücke: neue Waffen (4 Seltenheiten), Rüstungen, Arbeitsgeräte (Auto-Farm) und Beute-Würfeln.
## Symbole: tools/make_items.py (Raven Fantasy Icons).

const RAR_NAMES := ["Gewöhnlich", "Selten", "Sehr selten", "Legendär"]
const RAR_COL := [Color(0.82, 0.86, 0.9), Color(0.4, 0.72, 1.0), Color(0.78, 0.5, 1.0), Color(1.0, 0.65, 0.2)]
const WP_BASE := 12   # erste neue Waffen-Textur in dungeon.wp_tex

const C0 := Color(0.85, 0.88, 0.95)
const CF := Color(1.0, 0.5, 0.2)
const CI := Color(0.6, 0.92, 1.0)
const CG := Color(0.45, 1.0, 0.55)
const CP := Color(0.75, 0.55, 1.0)
const CY := Color(1.0, 0.85, 0.35)
const CB := Color(0.45, 0.7, 1.0)
const CR := Color(1.0, 0.35, 0.4)

## [id, Name, Schaden, Reichweite, rundherum, Seltenheit, Farbe, Leuchten, Beschreibung, Zusatz]
## Zusatz: crit = Chance auf doppelten Schaden, leech = heilt beim Besiegen, burn = +20 % Feuerschaden
## Die Reihenfolge entspricht den Bildern wp_12 ... wp_45.
const WEAPON_DEFS := [
	["dolch", "Eisendolch", 2.5, 22.0, false, 0, C0, 0.0, "Klein und flink.", {}],
	["holzaxt", "Holzfälleraxt", 3.5, 24.0, false, 0, C0, 0.0, "Fällt Bäume und Gegner.", {}],
	["schmiedehammer", "Schmiedehammer", 4.0, 23.0, true, 0, C0, 0.0, "Schlägt rundherum zu.", {}],
	["eisenspeer", "Eisenspeer", 3.0, 38.0, false, 0, C0, 0.0, "Gute Reichweite.", {}],
	["langschwert", "Langschwert", 3.5, 28.0, false, 0, C0, 0.0, "Ein ehrliches Schwert.", {}],
	["hirtenstab", "Hirtenstab", 2.5, 34.0, false, 0, C0, 0.0, "Hält Wölfe auf Abstand.", {}],
	["kriegsbeil", "Kriegsbeil", 5.0, 26.0, true, 1, CB, 0.3, "Trifft alle rundherum.", {}],
	["ritterschwert", "Ritterschwert", 5.0, 29.0, false, 1, CB, 0.3, "Gut geschmiedet.", {}],
	["feuerzahn", "Feuerzahn", 5.5, 28.0, false, 1, CF, 0.7, "Brennt sich in Feinde.", {"burn": true}],
	["morgenstern", "Morgenstern", 5.0, 24.0, true, 1, CB, 0.3, "Stachelig und gnadenlos.", {}],
	["saebel", "Krummsäbel", 5.0, 30.0, false, 1, CB, 0.3, "Trifft oft kritisch.", {"crit": 0.12}],
	["glutsplitter", "Glutsplitter", 5.5, 27.0, false, 1, CF, 0.7, "Glimmt in der Hand.", {}],
	["blitzspeer", "Blitzspeer", 5.0, 42.0, false, 1, CB, 0.6, "Knistert vor Energie.", {}],
	["blattklinge", "Blattklinge", 5.0, 28.0, false, 1, CG, 0.6, "Heilt dich, wenn ein Gegner fällt.", {"leech": true}],
	["frosthammer", "Frosthammer", 8.0, 26.0, true, 2, CI, 0.8, "Friert die Luft ein.", {}],
	["paladin", "Paladinklinge", 8.0, 30.0, false, 2, CY, 0.8, "Heilt dich, wenn ein Gegner fällt.", {"leech": true}],
	["blutdolch", "Blutdolch", 7.0, 24.0, false, 2, CR, 0.8, "Schneller Tod - oft kritisch.", {"crit": 0.2}],
	["kristallsense", "Kristallsense", 8.0, 34.0, false, 2, CP, 0.9, "Schneidet wie Glas.", {"crit": 0.15}],
	["drachenzahn", "Drachenzahn", 9.0, 30.0, false, 2, CF, 0.9, "Ein Zahn mit Feuer darin.", {"burn": true}],
	["feenklinge", "Feenklinge", 7.5, 29.0, false, 2, CG, 0.9, "Leicht wie eine Feder.", {}],
	["smaragdlanze", "Smaragdlanze", 8.0, 44.0, false, 2, CG, 0.9, "Riesige Reichweite.", {}],
	["sichelmond", "Sichelmond", 8.0, 30.0, true, 2, CR, 0.9, "Mäht alles rundherum.", {}],
	["wellenbrecher", "Wellenbrecher", 8.5, 32.0, true, 2, CB, 0.9, "Rauscht wie die Flut.", {}],
	["sonnenstab", "Sonnenstab", 7.0, 36.0, false, 2, CY, 1.0, "Strahlt hell wie der Tag.", {}],
	["streitkolben", "Goldener Streitkolben", 8.0, 26.0, true, 2, CY, 0.8, "Schwer und prächtig.", {}],
	["flammenbrand", "Flammenbrand", 8.5, 30.0, false, 2, CF, 1.0, "Lodert ohne Ende.", {"burn": true}],
	["tiefsee", "Tiefseeklinge", 11.0, 31.0, false, 3, CB, 1.0, "Aus der dunkelsten Tiefe.", {"crit": 0.15}],
	["eiszacke", "Eiszacke", 11.0, 32.0, false, 3, CI, 1.0, "Ewiges Eis, nie geschmolzen.", {}],
	["weltenbaum", "Weltenbaumklinge", 12.0, 31.0, false, 3, CG, 1.0, "Heilt dich, wenn ein Gegner fällt.", {"leech": true}],
	["ahnenstab", "Stab der Ahnen", 11.0, 36.0, true, 3, CY, 1.0, "Die Ahnen schlagen mit.", {}],
	["schlundklaue", "Schlundklaue", 12.0, 28.0, true, 3, CR, 1.0, "Reißt alles in Fetzen.", {}],
	["phoenix", "Phönixfeder", 13.0, 30.0, false, 3, CF, 1.0, "Aus Asche geboren.", {"burn": true}],
	["blitzbrecher", "Blitzbrecher", 12.0, 34.0, false, 3, CY, 1.0, "Spaltet Gewitter.", {"crit": 0.2}],
	["weltenschlange", "Weltenschlange", 13.0, 32.0, true, 3, CG, 1.0, "Heilt dich, wenn ein Gegner fällt.", {"leech": true}],
]

## Rüstung: id -> [Slot, Name, Wert, Münzen(-1 = nur Fund), Juwelen, Farbe]; Seltenheit extra
const ARMOR_DEFS := {
	"helm_jaeger": ["helm", "Jägerhaube", 3, -1, 0, Color(0.5, 0.8, 0.5)],
	"brust_jaeger": ["brust", "Jägerharnisch", 4, -1, 0, Color(0.5, 0.8, 0.5)],
	"stiefel_jaeger": ["stiefel", "Jägerstiefel", 3, -1, 0, Color(0.5, 0.8, 0.5)],
	"helm_glutstahl": ["helm", "Glutstahlhelm", 5, -1, 0, Color(1.0, 0.55, 0.3)],
	"brust_glutstahl": ["brust", "Glutstahlpanzer", 6, -1, 0, Color(1.0, 0.55, 0.3)],
	"stiefel_glutstahl": ["stiefel", "Glutstahlstiefel", 5, -1, 0, Color(1.0, 0.55, 0.3)],
	"helm_mondsilber": ["helm", "Mondsilberhelm", 6, -1, 0, Color(0.7, 0.9, 0.95)],
	"brust_mondsilber": ["brust", "Mondsilberpanzer", 7, -1, 0, Color(0.7, 0.9, 0.95)],
	"stiefel_mondsilber": ["stiefel", "Mondsilberstiefel", 6, -1, 0, Color(0.7, 0.9, 0.95)],
	"helm_drachen": ["helm", "Drachenhelm", 8, -1, 0, Color(1.0, 0.8, 0.3)],
	"brust_drachen": ["brust", "Drachenpanzer", 10, -1, 0, Color(1.0, 0.8, 0.3)],
	"stiefel_drachen": ["stiefel", "Drachenstiefel", 8, -1, 0, Color(1.0, 0.8, 0.3)],
	"schild_kristall": ["schild", "Kristallschild", 84, -1, 0, Color(0.5, 0.85, 1.0)],
	"schild_blatt": ["schild", "Blattschild", 80, -1, 0, Color(0.5, 1.0, 0.5)],
	"schild_rubin": ["schild", "Rubinschild", 88, -1, 0, Color(1.0, 0.4, 0.4)],
	"schild_sonne": ["schild", "Sonnenschild", 90, -1, 0, Color(1.0, 0.8, 0.3)],
	"schild_mond": ["schild", "Mondschild", 95, -1, 0, Color(0.8, 0.85, 1.0)],
}
const ARMOR_RAR := {
	"helm_jaeger": 1, "brust_jaeger": 1, "stiefel_jaeger": 1, "schild_kristall": 1, "schild_blatt": 1,
	"helm_glutstahl": 2, "brust_glutstahl": 2, "stiefel_glutstahl": 2, "helm_mondsilber": 2, "brust_mondsilber": 2, "stiefel_mondsilber": 2,
	"schild_rubin": 2, "schild_sonne": 2,
	"helm_drachen": 3, "brust_drachen": 3, "stiefel_drachen": 3, "schild_mond": 3,
}
## Reihenfolge, in der sie hinter den alten Rüstungen eingeordnet werden
const ARMOR_NEW_ORDER := ["helm_jaeger", "brust_jaeger", "stiefel_jaeger", "schild_kristall", "schild_blatt",
	"helm_glutstahl", "brust_glutstahl", "stiefel_glutstahl", "schild_rubin", "schild_sonne",
	"helm_mondsilber", "brust_mondsilber", "stiefel_mondsilber", "helm_drachen", "brust_drachen", "stiefel_drachen", "schild_mond"]

## Arbeitsgeräte: wirken automatisch, solange du sie hast (Stufe 1-5, Doppelte werten auf)
## Zustände, die Waffen beim Treffer auslösen (Bilder: Vivid Motion 23 Universal Status Effects)
## burn = brennt 3 s, freeze = langsam 2,5 s, shock = kurz betäubt, bleed = blutet 3 s
const STATUS_OF := {
	"rubin": "burn", "flamme": "burn", "drachenspeer": "burn", "feuerzahn": "burn", "glutsplitter": "burn", "drachenzahn": "burn",
	"flammenbrand": "burn", "phoenix": "burn",
	"frost": "freeze", "eisspeer": "freeze", "frosthammer": "freeze", "eiszacke": "freeze", "tiefsee": "freeze", "wellenbrecher": "freeze",
	"blitzspeer": "shock", "blitzbrecher": "shock", "sternen": "shock", "sonnenstab": "shock",
	"blutdolch": "bleed", "schlundklaue": "bleed", "sichelmond": "bleed", "kristallsense": "bleed",
}
## Element einer Waffe für den Treffer-Effekt
const ELEMENT_OF := {
	"smaragd": "nature", "blattklinge": "nature", "feenklinge": "nature", "smaragdlanze": "nature", "weltenbaum": "nature",
	"weltenschlange": "nature", "paladin": "holy", "sonnenstab": "holy", "ahnenstab": "holy", "streitkolben": "holy",
	"sternen": "holy", "mond": "holy", "schatten": "dark", "kriegsbeil": "phys",
}


static func element(wid: String, wd: Dictionary) -> String:
	var st: String = str(STATUS_OF.get(wid, ""))
	match st:
		"burn":
			return "fire"
		"freeze":
			return "ice"
		"shock":
			return "bolt"
		"bleed":
			return "blood"
	if ELEMENT_OF.has(wid):
		return str(ELEMENT_OF[wid])
	if bool(wd.get("leech", false)):
		return "nature"
	if bool(wd.get("burn", false)):
		return "fire"
	return "phys"

const STATUS_NAMES := {"burn": "Brennen", "freeze": "Frost", "shock": "Schock", "bleed": "Blutung"}
const STATUS_CHANCE := {"burn": 1.0, "freeze": 0.45, "shock": 0.25, "bleed": 0.35}

## Erze und Edelsteine: Schmiede-Material (Waffen ab +3, Arbeitsgeräte). id -> [Name, Stufe 1-4, Farbe, Preis, Beschreibung]
const ORES := {
	"erz_kupfer": ["Kupfererz", 1, Color(0.95, 0.55, 0.3), 8, "Weiches Erz aus jeder Höhle."],
	"erz_eisen": ["Eisenerz", 1, Color(0.7, 0.78, 0.9), 10, "Hartes Erz, auch auf dem Hof unter Felsbrocken."],
	"erz_silber": ["Silbererz", 2, Color(0.85, 0.9, 0.95), 22, "Glänzt in tieferen Ebenen."],
	"erz_bernstein": ["Bernstein", 2, Color(1.0, 0.7, 0.25), 24, "Uraltes Harz mit Einschlüssen."],
	"erz_gold": ["Goldnugget", 3, Color(1.0, 0.85, 0.3), 45, "Nur tief unten zu finden."],
	"erz_amethyst": ["Amethyst", 3, Color(0.75, 0.45, 1.0), 50, "Violetter Kristall voller Magie."],
	"erz_mondstein": ["Mondstein", 4, Color(0.4, 0.95, 1.0), 90, "Leuchtet sanft im Dunkeln."],
	"erz_drachenglas": ["Drachenglas", 4, Color(1.0, 0.3, 0.4), 100, "Glas aus Drachenfeuer - das Beste, was es gibt."],
}
const ORE_ORDER := ["erz_kupfer", "erz_eisen", "erz_silber", "erz_bernstein", "erz_gold", "erz_amethyst", "erz_mondstein", "erz_drachenglas"]


## Stufe des Erzes, das in einer Gegend mit dieser Schwierigkeit (1-100) liegt
static func ore_tier(lvl: int) -> int:
	var tr := clampi(1 + lvl / 25, 1, 4)
	if tr > 1 and randf() < 0.35:
		tr -= 1
	return tr


static func ore_of_tier(tr: int, pick: int) -> String:
	return str(ORE_ORDER[(clampi(tr, 1, 4) - 1) * 2 + absi(pick) % 2])

## Pilz-Sammelalbum (ValleyFriends Edible Mushrooms): id -> [Name, Seltenheit 0-3, Text]
const SHROOMS := {
	"champignon": ["Wiesenchampignon", 0, "Der Klassiker von der Wiese."], "pfifferling": ["Pfifferling", 0, "Goldgelb und duftet nach Aprikose."],
	"taeubling": ["Speisetäubling", 0, "Rosa Hut, nussiger Geschmack."], "stockschwamm": ["Stockschwamm", 0, "Wächst in Büscheln auf Baumstümpfen."],
	"schmierling": ["Kuhmaul", 0, "Schleimiger Hut - aber essbar."], "ritterling": ["Erdritterling", 0, "Grau wie die Erde, auf der er wächst."],
	"buchenpilz": ["Buchenpilz", 0, "Kleine Kappen dicht an dicht."], "hallimasch": ["Hallimasch", 0, "Ganze Familien an altem Holz."],
	"trichterling": ["Trichterling", 0, "Sein Hut sieht aus wie ein Trichter."], "parasol": ["Parasol", 0, "So groß wie ein Sonnenschirm."],
	"butterpilz": ["Butterpilz", 0, "Glänzt, als wäre er mit Butter bestrichen."], "schopftintling": ["Schopftintling", 0, "Zerfließt nach ein paar Tagen zu Tinte."],
	"edelreizker": ["Edelreizker", 1, "Gibt orange Milch, wenn man ihn bricht."], "rotkappe": ["Espen-Rotkappe", 1, "Leuchtend roter Hut unter Espen."],
	"goldtaeubling": ["Goldtäubling", 1, "Selten und golden wie die Sonne."], "enoki": ["Enoki", 1, "Lange, dünne Stiele, fast weiß."],
	"shiitake": ["Shiitake", 1, "Kommt eigentlich aus fernen Wäldern."], "tintling": ["Faltentintling", 1, "Grau und gefaltet wie ein Fächer."],
	"strohpilz": ["Strohpilz", 1, "Wächst gern in altem Stroh."], "schwefelporling": ["Schwefelporling", 1, "Leuchtend gelbe Fächer am Baum."],
	"steinpilz": ["Steinpilz", 1, "Der König des Waldes."], "morchel": ["Speisemorchel", 2, "Sieht aus wie ein Schwamm, sehr begehrt."],
	"indigo": ["Indigo-Milchling", 2, "Tiefblau - es gibt ihn wirklich!"], "matsutake": ["Matsutake", 2, "Teuerster Pilz der Welt."],
	"klapperschwamm": ["Klapperschwamm", 2, "Ein Pilz so groß wie ein Huhn."], "hummerpilz": ["Hummerpilz", 2, "Rot wie ein gekochter Hummer."],
	"totentrompete": ["Totentrompete", 2, "Schwarz wie die Nacht, schmeckt köstlich."], "trueffel": ["Schwarzer Trüffel", 3, "Versteckt sich unter der Erde."],
	"kaiserling": ["Kaiserling", 3, "Schon die alten Kaiser liebten ihn."], "medusa": ["Medusa-Egerling", 3, "Sehr selten, mit wilden Schuppen."],
}
const SHROOM_ORDER := ["champignon", "pfifferling", "taeubling", "stockschwamm", "schmierling", "ritterling", "buchenpilz", "hallimasch",
	"trichterling", "parasol", "butterpilz", "schopftintling", "edelreizker", "rotkappe", "goldtaeubling", "enoki", "shiitake", "tintling",
	"strohpilz", "schwefelporling", "steinpilz", "morchel", "indigo", "matsutake", "klapperschwamm", "hummerpilz", "totentrompete",
	"trueffel", "kaiserling", "medusa"]
## Belohnungen fürs Album: [Anzahl Arten, Beschreibung]
const SHROOM_REWARDS := [[5, "200 Münzen"], [10, "Wachstumselixier (Arbeitsgerät)"], [15, "5 Juwelen"], [20, "Sammelsack (Arbeitsgerät)"],
	[25, "1000 Münzen"], [30, "Legendäre Weltenbaumklinge"]]


## Zufällige Pilzart; je schwieriger die Gegend (1-100), desto eher etwas Seltenes
static func roll_shroom(lvl: int) -> String:
	var f := float(clampi(lvl, 1, 100))
	var w := [70.0, 24.0 + 0.1 * f, 5.0 + 0.15 * f, 0.6 + 0.08 * f]
	var r: float = randf() * (w[0] + w[1] + w[2] + w[3])
	var rar := 3
	for i in 4:
		r -= float(w[i])
		if r < 0.0:
			rar = i
			break
	var cand: Array = []
	for sid in SHROOM_ORDER:
		if int(SHROOMS[sid][1]) == rar:
			cand.append(sid)
	return str(cand[randi() % cand.size()])

## Tropische Früchte (Tropical Food Asset Pack): nur in Wildnis und Gruft. id -> [Name, Preis, Text]
const TROPICS := {
	"tf_ananas": ["Ananas", 40, "Süß und stachelig."], "tf_banane": ["Bananen", 28, "Ein ganzer Bund."],
	"tf_kokos": ["Kokosnuss", 35, "Hart außen, Wasser innen."], "tf_melone": ["Wassermelone", 38, "Saftig und kühl."],
	"tf_erdbeere": ["Walderdbeeren", 24, "Klein, rot und duftend."], "tf_pfirsich": ["Pfirsich", 30, "Weich und samtig."],
	"tf_avocado": ["Avocado", 34, "Cremig - perfekt für Guacamole."], "tf_kiwi": ["Kiwi", 26, "Grün und spritzig."],
}
const TROPIC_ORDER := ["tf_ananas", "tf_banane", "tf_kokos", "tf_melone", "tf_erdbeere", "tf_pfirsich", "tf_avocado", "tf_kiwi"]
## Neue Gerichte und Getränke daraus (Getränke: Wish's Drinks Pack)
const TROPIC_RECIPES := [
	{"id": "melonensaft", "name": "Melonensaft", "icon": "n_melonensaft", "need": {"f:tf_melone": 1}, "sell": 70},
	{"id": "pfirsichsaft", "name": "Pfirsichsaft", "icon": "n_pfirsichsaft", "need": {"f:tf_pfirsich": 1}, "sell": 65},
	{"id": "kiwisaft", "name": "Kiwisaft", "icon": "n_kiwisaft", "need": {"f:tf_kiwi": 1}, "sell": 70},
	{"id": "kokoswasser", "name": "Kokoswasser", "icon": "n_kokoswasser", "need": {"f:tf_kokos": 1}, "sell": 60},
	{"id": "erdbeershake", "name": "Erdbeer-Shake", "icon": "n_erdbeershake", "need": {"f:tf_erdbeere": 2, "f:milch": 1}, "sell": 110},
	{"id": "bubbletea", "name": "Bananen-Bubble-Tea", "icon": "n_bubbletea", "need": {"f:tf_banane": 1, "f:milch": 1}, "sell": 95},
	{"id": "guacamole", "name": "Guacamole", "icon": "n_guacamole", "need": {"f:tf_avocado": 2}, "sell": 100},
	{"id": "hawaii", "name": "Hawaii-Pizza", "icon": "82_pizza_dish", "need": {"f:tf_ananas": 1, "kohl": 1, "karotte": 1}, "sell": 140},
	{"id": "tropenteller", "name": "Tropen-Obstteller", "icon": "n_tropenteller", "need": {"f:tf_ananas": 1, "f:tf_banane": 1, "f:tf_erdbeere": 1}, "sell": 160},
]
const TROPIC_BUFFS := {"melonensaft": ["speed", 200], "pfirsichsaft": ["regen", 180], "kiwisaft": ["xp", 200], "kokoswasser": ["guard", 200],
	"erdbeershake": ["lucky", 240], "bubbletea": ["speed", 260], "guacamole": ["power", 220], "hawaii": ["power", 300], "tropenteller": ["xp", 320]}

## Fische (Pixel Gnome Fishing Pack): id -> [Name, Seltenheit 0-3, Preis, Wasser "fresh"/"salt", min cm, max cm, Text, nachtaktiv]
## Süßwasser: Teiche und Bäche. Tiefwasser (vom Steg aus): Meeresfische.
const FISH := {
	"barsch": ["Flussbarsch", 0, 22, "fresh", 15, 45, "Gestreift und gefräßig.", false],
	"forelle": ["Regenbogenforelle", 0, 18, "fresh", 25, 60, "Schimmert in allen Farben.", false],
	"karpfen": ["Karpfen", 0, 30, "fresh", 30, 90, "Ein kräftiger Brocken.", false],
	"skalar": ["Skalar", 1, 55, "fresh", 8, 20, "Elegant wie ein Segel.", false],
	"goldfisch": ["Goldfisch", 2, 90, "fresh", 5, 25, "Selten und glänzend - beißt nachts lieber.", true],
	"sardelle": ["Sardelle", 0, 14, "salt", 8, 18, "Klein, aber in Schwärmen.", false],
	"krebs": ["Taschenkrebs", 1, 45, "salt", 10, 30, "Zwickt, wenn man nicht aufpasst.", false],
	"clownfisch": ["Clownfisch", 1, 60, "salt", 6, 12, "Bunt und neugierig.", false],
	"doktorfisch": ["Doktorfisch", 2, 85, "salt", 15, 35, "Leuchtend blau.", false],
	"kugelfisch": ["Kugelfisch", 3, 150, "salt", 10, 40, "Bläst sich auf - nur nachts zu sehen.", true],
}
const FISH_ORDER := ["barsch", "forelle", "karpfen", "skalar", "goldfisch", "sardelle", "krebs", "clownfisch", "doktorfisch", "kugelfisch"]
## Minispiel: Breite des grünen Bereichs und Tempo des Zeigers je Seltenheit
const FISH_ZONE := [0.32, 0.24, 0.17, 0.11]
const FISH_SPEED := [2.0, 2.6, 3.2, 4.0]
const FISH_RECIPES := [
	{"id": "barschgrill", "name": "Gegrillter Barsch", "icon": "88_salmon", "need": {"f:barsch": 1}, "sell": 60},
	{"id": "seeramen", "name": "Meeresfrüchte-Ramen", "icon": "87_ramen", "need": {"f:krebs": 1, "f:sardelle": 1}, "sell": 130},
	{"id": "fugu", "name": "Fugu-Sushi", "icon": "97_sushi", "need": {"f:kugelfisch": 1}, "sell": 280},
]
const FISH_BUFFS := {"barschgrill": ["regen", 150], "seeramen": ["power", 220], "fugu": ["lucky", 360]}


## Fisch für einen Biss auswählen (Wasser, Nacht macht Seltenes häufiger)
static func roll_fish(water: String, night: bool) -> String:
	var cand: Array = []
	var ws: Array = []
	var tot := 0.0
	for fid in FISH_ORDER:
		var fd: Array = FISH[fid]
		if str(fd[3]) != water:
			continue
		var w: float = [60.0, 26.0, 9.0, 2.5][int(fd[1])]
		if bool(fd[7]):
			w *= 2.5 if night else 0.25
		cand.append(fid)
		ws.append(w)
		tot += w
	var r := randf() * tot
	for i in cand.size():
		r -= float(ws[i])
		if r < 0.0:
			return str(cand[i])
	return str(cand[0])

const GADGET_MAX := 5
const GADGETS := {
	"sprinkler": {"name": "Tau-Sprinkler", "rar": 1, "col": Color(0.4, 0.8, 1.0),
		"desc": "Gießt Beete auf dem Hof von selbst. Höhere Stufe = schneller."},
	"saeer": {"name": "Saat-Automat", "rar": 1, "col": Color(0.6, 0.9, 0.4),
		"desc": "Sät Samen in gepflügte Beete. Höhere Stufe = schneller."},
	"ernter": {"name": "Ernte-Roboter", "rar": 2, "col": Color(1.0, 0.8, 0.4),
		"desc": "Erntet reife Pflanzen von selbst. Höhere Stufe = schneller."},
	"wachstum": {"name": "Wachstumselixier", "rar": 2, "col": Color(0.5, 1.0, 0.5),
		"desc": "Pflanzen wachsen 25 % schneller je Stufe."},
	"gluecksmuenze": {"name": "Glücksmünze", "rar": 1, "col": Color(1.0, 0.85, 0.3),
		"desc": "+8 % Verkaufserlös je Stufe."},
	"sammelsack": {"name": "Sammelsack", "rar": 1, "col": Color(0.85, 0.6, 0.35),
		"desc": "12 % Chance je Stufe auf eine Extra-Ernte."},
}
const GADGET_ORDER := ["sprinkler", "saeer", "ernter", "wachstum", "gluecksmuenze", "sammelsack"]


static func weapon_dict() -> Dictionary:
	var out := {}
	for n in WEAPON_DEFS.size():
		var d: Array = WEAPON_DEFS[n]
		var rar: int = d[5]
		var e := {"name": d[1], "dmg": d[2], "reach": d[3], "wide": d[4], "icon": WP_BASE + n, "col": d[6], "glow": d[7],
				"desc": d[8], "tier": [1, 1, 2, 3][rar], "rar": rar}
		for k in (d[9] as Dictionary).keys():
			e[k] = d[9][k]
		out[d[0]] = e
	return out


static func weapon_ids() -> Array:
	var out: Array = []
	for d in WEAPON_DEFS:
		out.append(d[0])
	return out


## Zufällige Seltenheit; je tiefer die Gruft-Ebene, desto öfter etwas Seltenes
static func roll_rarity(floor_n: int) -> int:
	var f := float(clampi(floor_n, 0, 100))
	var w := [maxf(6.0, 62.0 - 0.5 * f), 30.0 + 0.05 * f, 7.0 + 0.3 * f, 1.0 + 0.2 * f]
	var tot: float = w[0] + w[1] + w[2] + w[3]
	var r := randf() * tot
	for i in 4:
		r -= float(w[i])
		if r < 0.0:
			return i
	return 0
