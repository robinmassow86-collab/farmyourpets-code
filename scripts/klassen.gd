extends Node2D
## Klassen und Fertigkeiten wie in Rappelz: Ritter, Magier, Jäger, Heiler.
## - Wahl ab Heldenstufe 5 im Menü (Reiter "Klasse").
## - Je Klasse 12 Fertigkeiten (8 aktive, 4 passive). Fertigkeitspunkte (FP): 1 je Heldenstufe ab Stufe 5.
##   Jede Fertigkeit steigt bis Stufe 20; jede Stufe braucht eine höhere Heldenstufe. Alle zusammen
##   kosten mehr Punkte als es gibt -> man muss sich entscheiden (Vergessenstrank setzt zurück).
## - Skillkarten fallen bei Monstern. Gleiche Karte 2x mit gleichem Plus -> +1 (bis +10).
##   Eingesetzt verstärkt sie ihre Fertigkeit (+10 % ... +70 %).
## - Leiste: Taste 1 = Angriff, 2-7 = sechs Fertigkeiten (frei belegbar), 8/9 = Tränke, 0 = Heimkehr.

const UNLOCK := 5
const SWITCH_COST := 300
const MAX_SLV := 20
const BAR_N := 6
const CARD_MAX := 10

# id -> [Name, Farbe, Symbol, Beschreibung]
const CLASSES := {
	"ritter": ["Ritter", Color("e0b25a"), "rpg_shield", "Nahkampf und Schutz. Steht vorne und hält viel aus."],
	"magier": ["Magier", Color("b48cff"), "spell_fire", "Starke Zauber aus der Ferne, trifft ganze Gruppen."],
	"jaeger": ["Jäger", Color("9fd36b"), "rpg_feather", "Pfeile auf Abstand, schnell und präzise."],
	"heiler": ["Heiler", Color("ffe08a"), "rpg_healing_magic", "Heilt und stärkt die Gruppe - und macht trotzdem Schaden."],
}
const ORDER := ["ritter", "magier", "jaeger", "heiler"]

## Fertigkeiten. Felder: id, n (Name), ic (Symbol), k (Art), req (Heldenstufe), mana, cd, m (Faktor),
## fx (Effekt), d (Beschreibung) und je Art weitere Werte.
## Arten: cone, aoe, proj, zone, buff, dash, chain, heal, party, pas
const SKILLS := {
	"ritter": [
		{"id": "r_hieb", "n": "Schwerthieb", "ic": "rpg_swords", "k": "cone", "req": 5, "mana": 10.0, "cd": 2.5, "m": 1.7, "r": 46.0, "fx": "fx_swcombo", "d": "Kräftiger Hieb nach vorne"},
		{"id": "r_wirbel", "n": "Wirbelschlag", "ic": "rpg_swords", "k": "aoe", "req": 6, "mana": 22.0, "cd": 5.0, "m": 1.8, "r": 52.0, "fx": "fx_spin", "d": "Trifft alle Gegner rundherum"},
		{"id": "r_stoss", "n": "Schildstoß", "ic": "rpg_shield", "k": "cone", "req": 9, "mana": 18.0, "cd": 6.0, "m": 2.4, "r": 60.0, "kb": 24.0, "fx": "fx_shbash", "d": "Stoß nach vorne, wirft Gegner zurück"},
		{"id": "r_wall", "n": "Schildwall", "ic": "rpg_shield", "k": "buff", "req": 12, "mana": 25.0, "cd": 18.0, "buff": "shield", "dur": 6.0, "fx": "fx_barrier", "d": "Einige Sekunden nur halber Schaden"},
		{"id": "r_ansturm", "n": "Ansturm", "ic": "rpg_shoes", "k": "dash", "req": 18, "mana": 20.0, "cd": 9.0, "m": 2.2, "dist": 90.0, "fx": "fx_dashdust", "fx2": "fx_gslam", "d": "Stürmt vor und trifft alles im Weg"},
		{"id": "r_beben", "n": "Erdbeben", "ic": "spell_earth", "k": "aoe", "req": 25, "mana": 40.0, "cd": 14.0, "m": 2.6, "r": 72.0, "slow": 2.5, "fx": "fx_crater", "d": "Erschüttert den Boden, Gegner werden langsam"},
		{"id": "r_rausch", "n": "Kampfrausch", "ic": "rpg_fire_1", "k": "buff", "req": 35, "mana": 30.0, "cd": 30.0, "buff": "power", "dur": 12.0, "fx": "fx_berserk", "d": "+25 % Stärke für einige Sekunden"},
		{"id": "r_hammer", "n": "Himmelshammer", "ic": "rpg_hammer", "k": "zone", "req": 50, "mana": 55.0, "cd": 20.0, "m": 4.5, "r": 48.0, "delay": 0.5, "ticks": 1, "fx": "fx_hammer", "d": "Ein riesiger Hammer schlägt am Zielpunkt ein"},
		{"id": "r_haut", "n": "Eisenhaut", "ic": "rpg_shield", "k": "pas", "req": 10, "pas": "armor", "per": 0.5, "d": "+0,5 Rüstung je Stufe"},
		{"id": "r_schild", "n": "Schildmeister", "ic": "rpg_shield", "k": "pas", "req": 15, "pas": "block", "per": 0.015, "d": "+1,5 % Blocken je Stufe"},
		{"id": "r_waffe", "n": "Waffenkunde", "ic": "rpg_swords", "k": "pas", "req": 20, "pas": "dmg", "per": 0.03, "d": "+3 % Fertigkeiten-Schaden je Stufe"},
		{"id": "r_zaeh", "n": "Zähigkeit", "ic": "rpg_healing_magic", "k": "pas", "req": 30, "pas": "regen", "per": 0.4, "d": "Heilt dich im Kampf langsam (schneller je Stufe)"},
	],
	"magier": [
		{"id": "m_geschoss", "n": "Arkanes Geschoss", "ic": "spell_portal", "k": "proj", "req": 5, "mana": 8.0, "cd": 1.0, "m": 1.7, "pk": "arkan", "spd": 210.0, "fx": "fx_mhit", "d": "Schnelles Zaubergeschoss"},
		{"id": "m_feuerball", "n": "Feuerball", "ic": "spell_fire", "k": "proj", "req": 6, "mana": 18.0, "cd": 2.0, "m": 2.4, "pk": "feuer", "spd": 180.0, "boom": 34.0, "fx": "fx_fbimp", "d": "Explodiert beim Aufprall"},
		{"id": "m_frost", "n": "Frostnova", "ic": "rpg_winter", "k": "aoe", "req": 9, "mana": 35.0, "cd": 8.0, "m": 1.7, "r": 70.0, "slow": 3.0, "fx": "fx_frostnova", "d": "Eiswelle um dich herum, Gegner werden langsam"},
		{"id": "m_kette", "n": "Kettenblitz", "ic": "rpg_lightning", "k": "chain", "req": 12, "mana": 25.0, "cd": 5.0, "m": 1.9, "jumps": 4, "r": 140.0, "fx": "fx_chain", "d": "Springt von Gegner zu Gegner"},
		{"id": "m_meteor", "n": "Meteor", "ic": "spell_earth", "k": "zone", "req": 18, "mana": 50.0, "cd": 14.0, "m": 4.5, "r": 50.0, "delay": 0.75, "ticks": 1, "fx": "fx_meteor", "d": "Riesiger Einschlag am Zielpunkt"},
		{"id": "m_blizzard", "n": "Blizzard", "ic": "rpg_winter", "k": "zone", "req": 25, "mana": 45.0, "cd": 16.0, "m": 0.75, "r": 55.0, "delay": 0.2, "ticks": 8, "every": 0.35, "slow": 1.5, "fx": "fx_blizz", "d": "Eissturm am Zielpunkt"},
		{"id": "m_schild", "n": "Manaschild", "ic": "spell_water", "k": "buff", "req": 35, "mana": 20.0, "cd": 25.0, "buff": "shield", "dur": 8.0, "fx": "fx_manash", "d": "Magischer Schild: halber Schaden"},
		{"id": "m_explosion", "n": "Arkane Explosion", "ic": "spell_tornado", "k": "aoe", "req": 50, "mana": 60.0, "cd": 18.0, "m": 3.8, "r": 92.0, "fx": "fx_arcburst", "d": "Gewaltige Druckwelle"},
		{"id": "m_macht", "n": "Arkane Macht", "ic": "spell_fire", "k": "pas", "req": 10, "pas": "dmg", "per": 0.03, "d": "+3 % Zauberschaden je Stufe"},
		{"id": "m_medi", "n": "Meditation", "ic": "spell_water", "k": "pas", "req": 15, "pas": "mregen", "per": 0.06, "d": "+6 % Mana-Erholung je Stufe"},
		{"id": "m_quell", "n": "Manaquell", "ic": "spell_water", "k": "pas", "req": 20, "pas": "mana", "per": 8.0, "d": "+8 Mana je Stufe"},
		{"id": "m_schnell", "n": "Schnelles Zaubern", "ic": "rpg_lightning", "k": "pas", "req": 30, "pas": "cdr", "per": 0.015, "d": "-1,5 % Abklingzeit je Stufe"},
	],
	"jaeger": [
		{"id": "j_schuss", "n": "Gezielter Schuss", "ic": "rpg_feather", "k": "proj", "req": 5, "mana": 6.0, "cd": 0.9, "m": 1.8, "pk": "pfeil", "spd": 260.0, "fx": "fx_arrowimp", "d": "Schneller, genauer Pfeil"},
		{"id": "j_multi", "n": "Mehrfachschuss", "ic": "spell_wind", "k": "proj", "req": 6, "mana": 20.0, "cd": 3.0, "m": 1.3, "pk": "pfeil", "spd": 240.0, "n_proj": 5, "spread": 0.2, "fx": "fx_punch", "d": "Fünf Pfeile im Fächer"},
		{"id": "j_gift", "n": "Giftpfeil", "ic": "potion_green", "k": "proj", "req": 9, "mana": 22.0, "cd": 5.0, "m": 2.2, "pk": "gift", "spd": 260.0, "pierce": true, "dot": 0.4, "fx": "fx_acid", "d": "Durchbohrt alle in einer Linie und vergiftet"},
		{"id": "j_falle", "n": "Dornenfalle", "ic": "rpg_plough", "k": "zone", "req": 12, "mana": 25.0, "cd": 10.0, "m": 1.0, "r": 40.0, "delay": 0.1, "ticks": 5, "every": 0.5, "slow": 1.0, "fx": "fx_thorns", "d": "Dornen wachsen am Zielpunkt"},
		{"id": "j_regen", "n": "Pfeilregen", "ic": "spell_tornado", "k": "zone", "req": 18, "mana": 40.0, "cd": 12.0, "m": 0.9, "r": 46.0, "delay": 0.1, "ticks": 7, "every": 0.3, "fx": "fx_darkrain", "d": "Pfeile regnen auf den Zielpunkt"},
		{"id": "j_wind", "n": "Windklinge", "ic": "spell_wind", "k": "proj", "req": 25, "mana": 30.0, "cd": 8.0, "m": 3.0, "pk": "wind", "spd": 220.0, "pierce": true, "fx": "fx_windblade", "d": "Große Klinge aus Wind, durchschneidet alles"},
		{"id": "j_auge", "n": "Falkenauge", "ic": "rpg_torch", "k": "buff", "req": 35, "mana": 25.0, "cd": 28.0, "buff": "crit", "dur": 12.0, "fx": "fx_haste", "d": "+25 % Kritische Treffer für einige Sekunden"},
		{"id": "j_sturm", "n": "Sturmpfeil", "ic": "rpg_lightning", "k": "proj", "req": 50, "mana": 55.0, "cd": 18.0, "m": 4.2, "pk": "sturm", "spd": 230.0, "boom": 60.0, "fx": "fx_lstrike", "d": "Blitz schlägt am Ziel ein"},
		{"id": "j_scharf", "n": "Scharfschütze", "ic": "rpg_feather", "k": "pas", "req": 10, "pas": "crit", "per": 0.01, "d": "+1 % Kritische Treffer je Stufe"},
		{"id": "j_bogen", "n": "Bogenkunde", "ic": "rpg_feather", "k": "pas", "req": 15, "pas": "dmg", "per": 0.03, "d": "+3 % Fertigkeiten-Schaden je Stufe"},
		{"id": "j_leicht", "n": "Leichtfüßig", "ic": "rpg_shoes", "k": "pas", "req": 20, "pas": "speed", "per": 0.01, "d": "+1 % Lauftempo je Stufe"},
		{"id": "j_ausdauer", "n": "Ausdauer", "ic": "spell_water", "k": "pas", "req": 30, "pas": "mregen", "per": 0.06, "d": "+6 % Mana-Erholung je Stufe"},
	],
	"heiler": [
		{"id": "h_licht", "n": "Heiliges Licht", "ic": "rpg_torch", "k": "proj", "req": 5, "mana": 10.0, "cd": 1.2, "m": 1.9, "pk": "licht", "spd": 170.0, "fx": "fx_lightburst", "d": "Lichtkugel, die Gegner trifft"},
		{"id": "h_heil", "n": "Heilung", "ic": "rpg_healing_magic", "k": "heal", "req": 6, "mana": 28.0, "cd": 7.0, "heal": 3.0, "r": 140.0, "fx": "fx_healring", "d": "Heilt dich und Mitspieler in der Nähe"},
		{"id": "h_segen", "n": "Segen", "ic": "rpg_lightning", "k": "party", "req": 9, "mana": 40.0, "cd": 28.0, "buff": "segen", "dur": 20.0, "r": 160.0, "fx": "fx_blessing", "d": "Gruppe: +25 % Stärke und schneller"},
		{"id": "h_strafe", "n": "Göttliche Strafe", "ic": "rpg_swords", "k": "zone", "req": 12, "mana": 30.0, "cd": 7.0, "m": 3.0, "r": 40.0, "delay": 0.4, "ticks": 1, "fx": "fx_smite", "d": "Licht schlägt am Zielpunkt ein"},
		{"id": "h_schutz", "n": "Schutzkreis", "ic": "rpg_shield", "k": "party", "req": 18, "mana": 35.0, "cd": 22.0, "buff": "shield", "dur": 6.0, "r": 140.0, "fx": "fx_bubble", "d": "Gruppe: halber Schaden für einige Sekunden"},
		{"id": "h_erneuer", "n": "Erneuerung", "ic": "rpg_healing_magic", "k": "party", "req": 25, "mana": 35.0, "cd": 25.0, "buff": "regen", "dur": 15.0, "r": 140.0, "fx": "fx_regen", "d": "Gruppe: heilt sich nach und nach"},
		{"id": "h_nova", "n": "Lichtnova", "ic": "spell_fire", "k": "aoe", "req": 35, "mana": 45.0, "cd": 14.0, "m": 2.6, "r": 80.0, "heal": 2.0, "fx": "fx_sanct", "d": "Trifft alles rundherum und heilt die Gruppe"},
		{"id": "h_strahl", "n": "Himmelsstrahl", "ic": "rpg_lightning", "k": "zone", "req": 50, "mana": 60.0, "cd": 20.0, "m": 5.0, "r": 50.0, "delay": 0.6, "ticks": 1, "fx": "fx_dbeam", "d": "Strahl aus dem Himmel am Zielpunkt"},
		{"id": "h_kunst", "n": "Heilkunst", "ic": "rpg_healing_magic", "k": "pas", "req": 10, "pas": "heal", "per": 0.06, "d": "+6 % Heilung je Stufe"},
		{"id": "h_glaube", "n": "Glaube", "ic": "spell_water", "k": "pas", "req": 15, "pas": "mana", "per": 8.0, "d": "+8 Mana je Stufe"},
		{"id": "h_macht", "n": "Lichtmacht", "ic": "rpg_torch", "k": "pas", "req": 20, "pas": "dmg", "per": 0.03, "d": "+3 % Fertigkeiten-Schaden je Stufe"},
		{"id": "h_gnade", "n": "Gnade", "ic": "rpg_healing_magic", "k": "pas", "req": 30, "pas": "regen", "per": 0.4, "d": "Heilt dich im Kampf langsam (schneller je Stufe)"},
	],
}

var g: Node
var cls := ""
var slv := {}            # Fertigkeit -> Stufe (0 = nicht gelernt)
var bar: Array = []      # 6 Fertigkeiten-IDs auf der Leiste ("" = leer)
var cds := {}            # Fertigkeit -> Rest-Abklingzeit
var cards := {}          # "id:plus" -> Anzahl
var card_eq := {}        # Fertigkeit -> eingesetztes Plus
var sp_bonus := 0        # Extra-Punkte (Bücher, Belohnungen)
var buff_crit := 0.0     # Falkenauge
var proj: Array = []
var zones: Array = []
var dots: Array = []
var _regen_t := 0.0
var anim := 0.0
var _by_id := {}


func setup(game: Node) -> void:
	g = game
	z_index = 45
	for c in SKILLS.keys():
		for s in SKILLS[c]:
			_by_id[str(s["id"])] = s
	bar = []
	bar.resize(BAR_N)
	bar.fill("")


func save_state() -> Dictionary:
	return {"cls": cls, "slv": slv, "bar": bar, "cards": cards, "ceq": card_eq, "spb": sp_bonus}


func load_state(d: Dictionary) -> void:
	cls = str(d.get("cls", ""))
	if not CLASSES.has(cls):
		cls = ""
	slv = {}
	var sd: Dictionary = d.get("slv", {})
	for k in sd.keys():
		if _by_id.has(str(k)):
			slv[str(k)] = clampi(int(sd[k]), 0, MAX_SLV)
	var nb: Array = []
	for v in d.get("bar", []):
		nb.append(str(v) if _by_id.has(str(v)) else "")
	nb.resize(BAR_N)
	for i in BAR_N:
		if nb[i] == null:
			nb[i] = ""
	bar = nb
	cards = {}
	var cd0: Dictionary = d.get("cards", {})
	for k in cd0.keys():
		if int(cd0[k]) > 0:
			cards[str(k)] = int(cd0[k])
	card_eq = {}
	var ce: Dictionary = d.get("ceq", {})
	for k in ce.keys():
		card_eq[str(k)] = int(ce[k])
	sp_bonus = int(d.get("spb", 0))
	# alte Spielstände (Klasse ohne gelernte Fertigkeit): erste Fertigkeit gratis
	if cls != "" and lv(str(SKILLS[cls][0]["id"])) == 0:
		slv[str(SKILLS[cls][0]["id"])] = 1
		_auto_bar(str(SKILLS[cls][0]["id"]))


# ---------------------------------------------------------------- Abfragen
func sk(id: String) -> Dictionary:
	return _by_id.get(id, {})


func lv(id: String) -> int:
	return int(slv.get(id, 0))


func skills() -> Array:
	return SKILLS.get(cls, [])


func cname(id: String = "") -> String:
	var c := cls if id == "" else id
	return str(CLASSES[c][0]) if CLASSES.has(c) else "Abenteurer"


func ccol(id: String = "") -> Color:
	var c := cls if id == "" else id
	return CLASSES[c][1] if CLASSES.has(c) else Color(0.8, 0.8, 0.8)


func can_choose() -> bool:
	return int(g.hero.level) >= UNLOCK


func sp_total() -> int:
	return maxi(0, int(g.hero.level) - (UNLOCK - 1)) + sp_bonus


func sp_spent() -> int:
	var n := 0
	for s in skills():
		n += lv(str(s["id"]))
	if cls != "":
		n -= 1   # erste Stufe der ersten Fertigkeit ist geschenkt
	return maxi(0, n)


func sp_free() -> int:
	return sp_total() - sp_spent()


## Heldenstufe, die Stufe n einer Fertigkeit braucht
func req_for(id: String, n: int) -> int:
	return int(sk(id).get("req", 1)) + (n - 1) * 3


func can_learn(id: String) -> String:
	var s := sk(id)
	if s.is_empty() or cls == "" or not skills().has(s):
		return "Nicht deine Klasse"
	var n := lv(id) + 1
	if n > MAX_SLV:
		return "Höchste Stufe"
	if int(g.hero.level) < req_for(id, n):
		return "Ab Heldenstufe %d" % req_for(id, n)
	if sp_free() <= 0:
		return "Keine Fertigkeitspunkte"
	return ""


func learn(id: String) -> bool:
	var why := can_learn(id)
	if why != "":
		g._say(why)
		g._play("nope", -8.0)
		return false
	slv[id] = lv(id) + 1
	if str(sk(id)["k"]) != "pas":
		_auto_bar(id)
	g._play("powerup", -6.0, 1.3)
	g.fxe("skill_up", g.player)
	g._save_game()
	return true


func _auto_bar(id: String) -> void:
	if bar.has(id):
		return
	for i in BAR_N:
		if str(bar[i]) == "":
			bar[i] = id
			return


func set_bar(slot: int, id: String) -> void:
	if slot < 0 or slot >= BAR_N:
		return
	var old := bar.find(id)
	if old >= 0:
		bar[old] = bar[slot]
	bar[slot] = id


## Vergessenstrank: alle Punkte zurück (erste Fertigkeit bleibt auf 1)
func reset_cost() -> int:
	return 200 + int(g.hero.level) * 25


func reset_skills() -> void:
	if int(g.coins) < reset_cost():
		g._say("Der Vergessenstrank kostet %d Münzen" % reset_cost())
		g._play("nope", -6.0)
		return
	g.coins -= reset_cost()
	slv = {}
	bar.fill("")
	if cls != "":
		var first := str(SKILLS[cls][0]["id"])
		slv[first] = 1
		_auto_bar(first)
	g._say("Alle Fertigkeitspunkte sind wieder frei")
	g._play("powerup", -6.0, 0.8)
	g._save_game()


## Klasse wählen (erste Wahl kostenlos, Wechsel kostet Münzen und setzt die Punkte zurück)
func choose(id: String) -> bool:
	if not CLASSES.has(id) or id == cls:
		return false
	if not can_choose():
		g._say("Klassen gibt es ab Heldenstufe %d" % UNLOCK)
		g._play("nope", -6.0)
		return false
	if cls != "":
		if int(g.coins) < SWITCH_COST:
			g._say("Klassenwechsel kostet %d Münzen" % SWITCH_COST)
			g._play("nope", -6.0)
			return false
		g.coins -= SWITCH_COST
	cls = id
	slv = {}
	bar.fill("")
	cds = {}
	var first := str(SKILLS[cls][0]["id"])
	slv[first] = 1
	_auto_bar(first)
	g._say("Du bist jetzt %s! Fertigkeiten auf 2 bis 7" % cname())
	g.play_jingle("victory")
	g.fxe("class_pick", g.player)
	g._save_game()
	return true


# ---------------------------------------------------------------- Passive Boni
func pas(kind: String) -> float:
	var t := 0.0
	for s in skills():
		if str(s["k"]) == "pas" and str(s["pas"]) == kind:
			t += float(s["per"]) * float(lv(str(s["id"])))
	return t


func block_bonus() -> float:
	return pas("block")


func mana_bonus() -> float:
	return pas("mana")


func armor_bonus() -> int:
	return int(pas("armor"))


func crit_bonus() -> float:
	return pas("crit") + (0.25 if buff_crit > 0.0 else 0.0)


func speed_mult() -> float:
	return 1.0 + pas("speed")


# ---------------------------------------------------------------- Skillkarten
func card_bonus(id: String) -> float:
	if not card_eq.has(id):
		return 0.0
	return 0.1 + 0.06 * float(card_eq[id])


func card_n(id: String, plus: int) -> int:
	return int(cards.get("%s:%d" % [id, plus], 0))


func _card_add(id: String, plus: int, n: int) -> void:
	var k := "%s:%d" % [id, plus]
	cards[k] = int(cards.get(k, 0)) + n
	if int(cards[k]) <= 0:
		cards.erase(k)


## 2 gleiche Karten -> eine mit +1
func combine(id: String, plus: int) -> bool:
	if plus >= CARD_MAX or card_n(id, plus) < 2:
		g._play("nope", -8.0)
		return false
	_card_add(id, plus, -2)
	_card_add(id, plus + 1, 1)
	g._say("Skillkarte %s +%d!" % [str(sk(id)["n"]), plus + 1])
	g._play("powerup", -4.0, 1.0 + 0.05 * float(plus))
	g.fxe("card_up", g.player)
	g._save_game()
	return true


## Karte einsetzen (die alte kommt zurück ins Album)
func equip_card(id: String, plus: int) -> void:
	if card_n(id, plus) <= 0:
		return
	if card_eq.has(id):
		_card_add(id, int(card_eq[id]), 1)
	_card_add(id, plus, -1)
	card_eq[id] = plus
	g._play("select", -4.0, 1.2)
	g._save_game()


func unequip_card(id: String) -> void:
	if not card_eq.has(id):
		return
	_card_add(id, int(card_eq[id]), 1)
	card_eq.erase(id)
	g._play("select", -8.0)


func card_total() -> int:
	var n := 0
	for k in cards.keys():
		n += int(cards[k])
	return n


## Beute: Skillkarte (meist für die eigene Klasse)
func roll_card(pos: Vector2, elite: bool, boss: bool) -> void:
	var ch := 0.006
	if elite:
		ch = 0.04
	if boss:
		ch = 0.3
	if randf() >= ch:
		return
	var c := cls if cls != "" and randf() < 0.8 else str(ORDER[randi() % ORDER.size()])
	var list: Array = SKILLS[c]
	var s: Dictionary = list[randi() % list.size()]
	var plus := 1 if boss and randf() < 0.15 else 0
	_card_add(str(s["id"]), plus, 1)
	g.fxe("card", pos)
	g._play("powerup", -8.0, 1.6)
	g._say("Skillkarte gefunden: %s%s (%s)" % [str(s["n"]), (" +%d" % plus) if plus > 0 else "", cname(c)])
	g._stat_add("karten", 1)


# ---------------------------------------------------------------- Ablauf
func _process(delta: float) -> void:
	if g == null:
		return
	anim += delta
	for k in cds.keys():
		cds[k] = maxf(0.0, float(cds[k]) - delta)
	buff_crit = maxf(0.0, buff_crit - delta)
	if g.title_open:
		return
	var mreg := (9.0 if not g.hero.blocking else 0.0) * (1.0 + pas("mregen"))
	if not g.dun:
		g.mana = minf(g.hero.mana_max(), float(g.mana) + delta * mreg)
		g.shield_t = maxf(0.0, float(g.shield_t) - delta)
	elif pas("mregen") > 0.0:
		g.mana = minf(g.hero.mana_max(), float(g.mana) + delta * 9.0 * pas("mregen"))
	var rg := pas("regen")
	if rg > 0.0 and int(g.hp) > 0 and int(g.hp) < int(g.hp_max) and fight_area():
		_regen_t += delta
		if _regen_t > maxf(2.5, 12.0 - rg):
			_regen_t = 0.0
			g.hp = mini(int(g.hp_max), int(g.hp) + 1)
	_update_proj(delta)
	_update_zones(delta)
	_update_dots(delta)
	queue_redraw()


func fight_area() -> bool:
	return g.dun or g.area == "wild"


func cd_of(id: String) -> float:
	return float(sk(id)["cd"]) * maxf(0.4, 1.0 - 0.015 * float(lv(id) - 1) - pas("cdr"))


func mana_of(id: String) -> float:
	return float(sk(id).get("mana", 0.0)) * (1.0 + 0.04 * float(maxi(0, lv(id) - 1)))


func mult_of(id: String) -> float:
	return float(sk(id).get("m", 1.0)) * (1.0 + 0.07 * float(maxi(0, lv(id) - 1))) * (1.0 + card_bonus(id)) * (1.0 + pas("dmg"))


## Fertigkeit von Leistenplatz i (0-5) auslösen
func use_slot(i: int) -> void:
	if cls == "":
		if can_choose():
			g._say("Wähle zuerst eine Klasse (Menü -> Klasse)")
		else:
			g._say("Klassen und Fertigkeiten ab Heldenstufe %d" % UNLOCK)
		g._play("nope", -8.0)
		return
	if i < 0 or i >= BAR_N or str(bar[i]) == "":
		g._say("Platz leer - im Menü unter Klasse belegen")
		g._play("nope", -10.0)
		return
	use(str(bar[i]))


func use(id: String) -> void:
	var s := sk(id)
	if s.is_empty() or lv(id) <= 0:
		return
	var k: String = s["k"]
	var support := k == "heal" or k == "party" or k == "buff"
	if not fight_area() and not support:
		g._say("%s geht nur in der Wildnis und in Höhlen" % str(s["n"]))
		g._play("nope", -8.0)
		return
	if float(cds.get(id, 0.0)) > 0.0:
		g._play("nope", -14.0)
		return
	if float(g.mana) < mana_of(id):
		g._say("Zu wenig Mana")
		g._play("nope", -10.0)
		return
	g.mana = float(g.mana) - mana_of(id)
	cds[id] = cd_of(id)
	g._aim_attack()
	g.act_anim = "casting" if cls == "magier" or cls == "heiler" else "attack"
	g.act_t = 0.0
	g._stat_add("fertigkeiten", 1)
	var dmg: float = base_dmg() * mult_of(id)
	match k:
		"cone":
			_do_cone(s, dmg)
		"aoe":
			_do_aoe(s, dmg, id)
		"proj":
			_do_proj(s, dmg)
		"zone":
			var tp := aim_point(150.0)
			zones.append({"s": s, "p": tp, "t": 0.0, "dmg": dmg, "tick": 0, "next": float(s.get("delay", 0.3))})
			g._play("hatch", -8.0, 0.7)
		"buff":
			_do_buff(s, id)
		"dash":
			_do_dash(s, dmg)
		"chain":
			_do_chain(s, dmg)
		"heal":
			var amt := heal_amt(float(s["heal"]), id)
			receive("heal", amt, cname())
			var n: int = Coop.support_party("heal", amt, float(s["r"]))
			if n > 0:
				g._say("%s: %d Mitspieler geheilt" % [str(s["n"]), n])
		"party":
			var dur := float(s["dur"]) + 0.3 * float(lv(id) - 1)
			receive(str(s["buff"]), int(dur), cname())
			var n2: int = Coop.support_party(str(s["buff"]), int(dur), float(s["r"]))
			if n2 > 0:
				g._say("%s auf %d Mitspieler" % [str(s["n"]), n2])


func heal_amt(base: float, id: String) -> int:
	return int(roundf(base * (1.0 + 0.08 * float(lv(id) - 1)) * (1.0 + pas("heal")) * (1.0 + card_bonus(id)) + float(int(g.hero.level) / 40)))


func base_dmg() -> float:
	var d: float = g.weapon_dmg(g.weapon)
	if cls == "magier" or cls == "heiler":
		d *= 1.0 + 0.06 * float(int(g.hero.stats["mag"]))
	if float(g.buffs.get("power", 0.0)) > 0.0:
		d *= 1.25
	return d


func aim_point(maxd: float) -> Vector2:
	var from: Vector2 = g.player + Vector2(0, -8)
	var tp: Vector2 = g.get_global_mouse_position() if not g.pad_mode else from + g.face * 70.0
	if tp.distance_to(from) > maxd:
		tp = from + (tp - from).normalized() * maxd
	return tp


# ---------------------------------------------------------------- Ziele treffen
func targets() -> Array:
	var out: Array = []
	if g.dun:
		for e in g.dungeon.enemies:
			if e["st"] != "dead" and not g.dungeon.KINDS[e["kind"]].has("peaceful"):
				out.append([e, (e["p"] as Vector2) + Vector2(0, -6), "d"])
	elif g.area == "wild":
		for m in g.wildnis.mobs:
			if m["st"] != "dead" and not bool(m.get("peace", false)):
				out.append([m, (m["p"] as Vector2) + Vector2(0, -6), "w"])
	return out


func hit(t: Array, dmg: float, dir: Vector2, fx: String, fsc: float = 0.6) -> void:
	if randf() < crit_bonus() + 0.05:
		dmg *= 2.0
		g.fxe("hit_crit", t[1], 0.8)
	if str(t[2]) == "d":
		g.dungeon.skill_hit(t[0], dmg, dir)
	else:
		g.wildnis.skill_hit(t[0], dmg)
	if fx != "":
		g.vfx.add(fx, t[1], Color(1, 1, 1, 1), fsc)


func _slow(t: Array, secs: float) -> void:
	var o: Dictionary = t[0]
	if str(t[2]) == "d":
		o["slow"] = maxf(float(o.get("slow", 0.0)), secs)
	o["flash"] = 0.3


func hit_area(c: Vector2, rad: float, dmg: float, fx: String, fsc: float = 0.6, slow := 0.0) -> int:
	var n := 0
	for t in targets():
		if (t[1] as Vector2).distance_to(c) < rad:
			hit(t, dmg, ((t[1] as Vector2) - c).normalized(), fx, fsc)
			if slow > 0.0:
				_slow(t, slow)
			n += 1
	return n


func _fx_size(fx: String, diameter: float) -> float:
	var d: Dictionary = g.vfx.DEFS.get(fx, {})
	return diameter / float(d.get("cs", 64))


func _do_cone(s: Dictionary, dmg: float) -> void:
	var o: Vector2 = g.player + Vector2(0, -6)
	var r := float(s["r"])
	g.vfx.add(str(s["fx"]), o + g.face * r * 0.45, Color(1, 1, 1, 1), _fx_size(str(s["fx"]), r * 1.4))
	g._play("chop", -2.0, 0.7)
	for t in targets():
		var d: Vector2 = (t[1] as Vector2) - o
		if d.length() < r and (d.length() < 8.0 or d.normalized().dot(g.face) > 0.3):
			hit(t, dmg, g.face, "")
			if s.has("kb"):
				var obj: Dictionary = t[0]
				var np: Vector2 = (obj["p"] as Vector2) + g.face * float(s["kb"])
				var bl: bool = g.dungeon.blocked(np) if str(t[2]) == "d" else g.wildnis.blocked(np)
				if not bl:
					obj["p"] = np
	g.hitstop = maxf(float(g.hitstop), 0.05)


func _do_aoe(s: Dictionary, dmg: float, id: String) -> void:
	var r := float(s["r"])
	g.vfx.add(str(s["fx"]), g.player + Vector2(0, -8), Color(1, 1, 1, 1), _fx_size(str(s["fx"]), r * 2.0))
	g._play("boom", -10.0, 1.2)
	hit_area(g.player + Vector2(0, -6), r, dmg, "", 0.6, float(s.get("slow", 0.0)))
	if s.has("heal"):
		var amt := heal_amt(float(s["heal"]), id)
		g.hp = mini(int(g.hp_max), int(g.hp) + amt)
		Coop.support_party("heal", amt, r * 1.6)
	g.hitstop = maxf(float(g.hitstop), 0.06)


func _do_proj(s: Dictionary, dmg: float) -> void:
	var n := int(s.get("n_proj", 1))
	var spread := float(s.get("spread", 0.0))
	for i in n:
		var a := (float(i) - float(n - 1) * 0.5) * spread
		proj.append({"s": s, "p": g.player + Vector2(0, -8) + g.face * 8.0, "v": g.face.rotated(a) * float(s["spd"]), "t": 0.0,
				"dmg": dmg, "hit": []})
	g._play("chop" if cls == "jaeger" else "hatch", -6.0, 1.6)


func _do_buff(s: Dictionary, id: String) -> void:
	var dur := float(s["dur"]) + 0.3 * float(lv(id) - 1)
	match str(s["buff"]):
		"shield":
			g.shield_t = maxf(float(g.shield_t), dur)
		"power":
			g.buffs["power"] = maxf(float(g.buffs.get("power", 0.0)), dur)
		"crit":
			buff_crit = maxf(buff_crit, dur)
	g.vfx.add(str(s["fx"]), g.player + Vector2(0, -12), Color(1, 1, 1, 1), _fx_size(str(s["fx"]), 46.0))
	g._play("powerup", -6.0, 0.9)
	g._float_text("%s!" % str(s["n"]))


func _do_dash(s: Dictionary, dmg: float) -> void:
	var dir: Vector2 = g.face
	var start: Vector2 = g.player
	var dist := float(s["dist"])
	var moved := 0.0
	while moved < dist:
		var np: Vector2 = g.player + dir * 4.0
		if g._pblocked(np):
			break
		g.player = np
		moved += 4.0
	g.vfx.add(str(s["fx"]), start, Color(1, 1, 1, 1), 0.8)
	g.vfx.add(str(s["fx2"]), g.player + Vector2(0, -6), Color(1, 1, 1, 1), _fx_size(str(s["fx2"]), 70.0))
	g.inv_t = maxf(float(g.inv_t), 0.3)
	g._play("boom", -8.0, 1.0)
	for t in targets():
		var p: Vector2 = t[1]
		var q := Geometry2D.get_closest_point_to_segment(p, start, g.player)
		if q.distance_to(p) < 22.0:
			hit(t, dmg, dir, "")


func _do_chain(s: Dictionary, dmg: float) -> void:
	var tl := targets()
	var cur: Vector2 = g.player + Vector2(0, -8)
	var done: Array = []
	var jumps := int(s["jumps"]) + int(lv(str(s["id"])) / 5)
	var d := dmg
	for j in jumps + 1:
		var best: Array = []
		var bd := float(s["r"]) if j == 0 else 70.0
		for t in tl:
			if done.has(t[0]):
				continue
			var dd := (t[1] as Vector2).distance_to(cur)
			if dd < bd:
				bd = dd
				best = t
		if best.is_empty():
			break
		done.append(best[0])
		zones.append({"bolt": true, "a": cur, "b": best[1], "t": 0.0})
		hit(best, d, ((best[1] as Vector2) - cur).normalized(), str(s["fx"]), 0.25)
		cur = best[1]
		d *= 0.85
	g._play("hatch", -4.0, 2.0)


## Unterstützung von einem Heiler (auch von Mitspielern)
func receive(kind: String, val: int, from_name: String) -> void:
	match kind:
		"heal":
			g.hp = mini(int(g.hp_max), int(g.hp) + val)
			g.vfx.add("fx_healring", g.player + Vector2(0, -12), Color(1, 1, 1, 1), 1.1)
			g._float_text("+%d Leben (%s)" % [val, from_name])
		"segen":
			g.buffs["power"] = maxf(float(g.buffs.get("power", 0.0)), float(val))
			g.eat_buff = maxf(float(g.eat_buff), float(val))
			g.vfx.add("fx_blessing", g.player + Vector2(0, -16), Color(1, 1, 1, 1), 0.6)
			g._play("powerup", -6.0, 1.1)
			g._float_text("Segen! (%s)" % from_name)
		"shield":
			g.shield_t = maxf(float(g.shield_t), float(val))
			g.vfx.add("fx_bubble", g.player + Vector2(0, -12), Color(1, 1, 1, 1), 0.55)
			g._float_text("Schutzkreis! (%s)" % from_name)
		"regen":
			g.buffs["regen"] = maxf(float(g.buffs.get("regen", 0.0)), float(val))
			g.vfx.add("fx_regen", g.player + Vector2(0, -12), Color(1, 1, 1, 1), 0.9)
			g._float_text("Erneuerung! (%s)" % from_name)


func _update_proj(delta: float) -> void:
	if not fight_area():
		proj.clear()
		zones.clear()
		dots.clear()
		return
	var tl := targets()
	for i in range(proj.size() - 1, -1, -1):
		var p: Dictionary = proj[i]
		var s: Dictionary = p["s"]
		p["t"] = float(p["t"]) + delta
		var np: Vector2 = (p["p"] as Vector2) + (p["v"] as Vector2) * delta
		var dead := float(p["t"]) > 1.2
		var wall: bool = g.dungeon.blocked(np + Vector2(0, 8)) if g.dun else false
		p["p"] = np
		for t in tl:
			if (p["hit"] as Array).has(t[0]):
				continue
			if (t[1] as Vector2).distance_to(np) < 10.0:
				(p["hit"] as Array).append(t[0])
				if s.has("boom"):
					hit_area(np, float(s["boom"]), float(p["dmg"]), "")
					g.vfx.add(str(s["fx"]), np, Color(1, 1, 1, 1), _fx_size(str(s["fx"]), float(s["boom"]) * 2.2))
					g._play("boom", -12.0, 1.3)
				else:
					hit(t, float(p["dmg"]), (p["v"] as Vector2).normalized(), str(s["fx"]), _fx_size(str(s["fx"]), 30.0))
					if s.has("dot"):
						dots.append({"t": t, "left": 4, "next": 0.8, "dmg": float(p["dmg"]) * float(s["dot"])})
				if not bool(s.get("pierce", false)):
					dead = true
					break
		if wall and not dead:
			dead = true
			if s.has("boom"):
				g.vfx.add(str(s["fx"]), np, Color(1, 1, 1, 1), _fx_size(str(s["fx"]), float(s["boom"]) * 1.6))
		if dead:
			proj.remove_at(i)


func _update_zones(delta: float) -> void:
	for i in range(zones.size() - 1, -1, -1):
		var z: Dictionary = zones[i]
		z["t"] = float(z["t"]) + delta
		if z.has("bolt"):
			if float(z["t"]) > 0.25:
				zones.remove_at(i)
			continue
		var s: Dictionary = z["s"]
		if float(z["t"]) >= float(z["next"]):
			var r := float(s["r"])
			var ticks := int(s.get("ticks", 1))
			var c: Vector2 = z["p"]
			if ticks > 1:
				c += Vector2(randf_range(-r * 0.45, r * 0.45), randf_range(-r * 0.3, r * 0.3))
			g.vfx.add(str(s["fx"]), c, Color(1, 1, 1, 1), _fx_size(str(s["fx"]), r * (1.0 if ticks > 1 else 2.2)))
			hit_area(z["p"], r, float(z["dmg"]), "", 0.6, float(s.get("slow", 0.0)))
			if ticks == 1:
				g._play("boom", -6.0, 0.8)
				g.hitstop = maxf(float(g.hitstop), 0.07)
			z["tick"] = int(z["tick"]) + 1
			z["next"] = float(z["next"]) + float(s.get("every", 0.3))
			if int(z["tick"]) >= ticks:
				zones.remove_at(i)


func _update_dots(delta: float) -> void:
	for i in range(dots.size() - 1, -1, -1):
		var d: Dictionary = dots[i]
		d["next"] = float(d["next"]) - delta
		if float(d["next"]) <= 0.0:
			d["next"] = 0.8
			var t: Array = d["t"]
			var o: Dictionary = t[0]
			if o["st"] == "dead":
				dots.remove_at(i)
				continue
			t[1] = (o["p"] as Vector2) + Vector2(0, -6)
			hit(t, float(d["dmg"]), Vector2.ZERO, "fx_poison", 0.35)
			d["left"] = int(d["left"]) - 1
			if int(d["left"]) <= 0:
				dots.remove_at(i)


func _draw() -> void:
	# Klick-Ziel beim Maus-Laufen: kleiner, schrumpfender Ring
	if not g.click_mark.is_empty():
		var cm: Array = g.click_mark
		cm[1] = float(cm[1]) + get_process_delta_time()
		var ct := float(cm[1])
		if ct > 0.45:
			g.click_mark = []
		else:
			var cp: Vector2 = cm[0]
			draw_set_transform(cp, 0.0, Vector2(1.0, 0.5))
			draw_arc(Vector2.ZERO, 7.0 - ct * 10.0, 0.0, TAU, 20, Color(1.0, 0.86, 0.5, 1.0 - ct / 0.45), 1.0)
			draw_set_transform_matrix(Transform2D.IDENTITY)
	for p in proj:
		var pp: Vector2 = p["p"]
		var d: Vector2 = (p["v"] as Vector2).normalized()
		var pk: String = (p["s"] as Dictionary).get("pk", "")
		match pk:
			"feuer":
				for k in 4:
					draw_circle(pp - d * float(k) * 4.0, 5.0 - float(k), Color(1.0, 0.5 + 0.1 * k, 0.15, 0.8 - 0.18 * k))
				draw_circle(pp, 2.5, Color(1, 0.95, 0.7))
			"arkan":
				for k in 3:
					draw_circle(pp - d * float(k) * 4.0, 4.0 - float(k), Color(0.75, 0.5, 1.0, 0.75 - 0.2 * k))
				draw_circle(pp, 2.0, Color(0.95, 0.9, 1.0))
			"licht":
				draw_circle(pp, 6.0 + sin(anim * 20.0), Color(1, 0.9, 0.5, 0.35))
				draw_circle(pp, 3.0, Color(1, 1, 0.85))
			"wind":
				var o := d.orthogonal()
				draw_line(pp - o * 9.0 - d * 3.0, pp + d * 4.0, Color(0.85, 1.0, 0.95, 0.85), 2.0)
				draw_line(pp + o * 9.0 - d * 3.0, pp + d * 4.0, Color(0.85, 1.0, 0.95, 0.85), 2.0)
				draw_line(pp - o * 6.0 - d * 8.0, pp - d * 2.0, Color(0.7, 0.95, 0.9, 0.5), 1.0)
			"sturm":
				draw_line(pp - d * 12.0, pp, Color(0.55, 0.38, 0.22), 1.5)
				draw_circle(pp, 3.5 + sin(anim * 30.0), Color(0.6, 0.85, 1.0, 0.6))
				draw_circle(pp, 1.5, Color(1, 1, 1))
			_:
				var col := Color(0.55, 1.0, 0.4) if pk == "gift" else Color(0.95, 0.88, 0.7)
				draw_line(pp - d * 10.0, pp, Color(0.55, 0.38, 0.22), 1.5)
				draw_line(pp - d * 3.0 + d.orthogonal() * 2.5, pp + d * 1.5, col, 1.5)
				draw_line(pp - d * 3.0 - d.orthogonal() * 2.5, pp + d * 1.5, col, 1.5)
				if pk == "gift":
					draw_circle(pp - d * 6.0, 2.5, Color(0.5, 1.0, 0.3, 0.4))
	for z in zones:
		if z.has("bolt"):
			var a: Vector2 = z["a"]
			var b: Vector2 = z["b"]
			var al := 1.0 - float(z["t"]) / 0.25
			var prev := a
			for k in range(1, 7):
				var q := a.lerp(b, float(k) / 6.0) + (Vector2(randf_range(-4, 4), randf_range(-4, 4)) if k < 6 else Vector2.ZERO)
				draw_line(prev, q, Color(0.7, 0.85, 1.0, al), 2.0)
				draw_line(prev, q, Color(1, 1, 1, al), 1.0)
				prev = q
			continue
		var s: Dictionary = z["s"]
		var c: Vector2 = z["p"]
		var r := float(s["r"])
		var f := clampf(float(z["t"]) / maxf(0.05, float(s.get("delay", 0.3))), 0.0, 1.0)
		var cc := ccol()
		draw_set_transform(c + Vector2(0, 6), 0.0, Vector2(1.0, 0.45))
		draw_circle(Vector2.ZERO, r * f, Color(cc.r, cc.g, cc.b, 0.14))
		draw_arc(Vector2.ZERO, r, 0.0, TAU, 40, Color(cc.r, cc.g, cc.b, 0.6), 1.0)
		draw_set_transform_matrix(Transform2D.IDENTITY)
