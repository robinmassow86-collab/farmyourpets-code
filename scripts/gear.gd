extends RefCounted
## MMO-Ausrüstung (wie in Rappelz): Waffen und Rüstung mit Aufwertsteinen bis +20 verstärken (immer geringere Chance,
## ab +5 leuchtet die Waffe, mit +20 extrem), Sockel mit Edelsteinen, Edelsteine 3 -> 1 verschmelzen,
## Flügel (Aussehen + etwas Tempo) und Beute-Drachen, die Beute einsammeln und einen Bonus geben.

var g

const MAX_PLUS := 20
## Erfolgschance in Prozent für den Schritt von +n auf +n+1 (Index n)
const CHANCE := [100, 100, 95, 90, 80, 70, 62, 54, 47, 40, 34, 28, 23, 19, 15, 12, 9, 7, 5, 3]

## Steine und Besonderes: id -> [Name, Text, Farbe]
const ITEMS := {
	"st1": ["Aufwertstein", "Für +1 bis +7. Fällt bei Monstern in Höhlen und in der Wildnis, Bruno verkauft ihn auch.", Color(0.85, 0.92, 1.0)],
	"st2": ["Großer Aufwertstein", "Für +8 bis +14. Aus tiefen Höhlen, von Rudelführern, Elite-Monstern und Bossen.", Color(0.45, 0.7, 1.0)],
	"st3": ["Himmelsstein", "Für +15 bis +20. Sehr selten: Bosse, Boss-Nester und Hüter der Gruft.", Color(1.0, 0.75, 0.35)],
	"schutz": ["Schutzrune", "Geht das Aufwerten schief, fällt nichts zurück.", Color(0.78, 0.5, 1.0)],
	"glueck": ["Glücksstein", "+10 % Erfolgschance für einen Versuch.", Color(1.0, 0.6, 0.3)],
	"ei": ["Drachenei", "Schlüpft beim Schmied: ein zufälliger Beute-Drache.", Color(0.9, 0.4, 0.55)],
}
const ITEM_ORDER := ["st1", "st2", "st3", "schutz", "glueck", "ei"]

## Edelsteine für Sockel: id -> [Name, Wirkung je Stufe I/II/III, Text, Farbe, Wo]
const GEMS := {
	"rubin": ["Rubin", [8, 16, 28], "+%d %% Schaden", Color(1.0, 0.3, 0.35), "w"],
	"topas": ["Topas", [4, 8, 14], "+%d %% Krit-Chance", Color(1.0, 0.85, 0.3), "w"],
	"smaragd": ["Smaragd", [4, 8, 14], "%d %% Lebensraub", Color(0.45, 1.0, 0.55), "w"],
	"saphir": ["Saphir", [1, 2, 4], "+%d Rüstung", Color(0.4, 0.6, 1.0), "a"],
	"seele": ["Seelenkristall", [15, 30, 50], "+%d Energie", Color(0.9, 0.5, 1.0), "a"],
}
const GEM_ORDER := ["rubin", "topas", "smaragd", "saphir", "seele"]
const ROMAN := ["", "I", "II", "III"]

## Flügel: id -> [Name, Art, Hauptfarbe, Kante, Licht, Tempo-Bonus %, Woher]
const WINGS := {
	"feder": ["Engelsflügel", "feather", Color(0.96, 0.96, 1.0), Color(0.72, 0.76, 0.9), Color(1.0, 1.0, 1.0), 4, "Bruno: 1500 Münzen, 15 Juwelen"],
	"fee": ["Feenflügel", "fairy", Color(1.0, 0.6, 0.9), Color(0.6, 0.85, 1.0), Color(1.0, 0.95, 1.0), 4, "Bruno: 1200 Münzen, 12 Juwelen"],
	"fledermaus": ["Fledermausflügel", "membrane", Color(0.28, 0.2, 0.32), Color(0.12, 0.08, 0.15), Color(0.55, 0.35, 0.6), 4, "Bruno: 1000 Münzen, 10 Juwelen"],
	"drache": ["Drachenflügel", "membrane", Color(0.75, 0.2, 0.15), Color(0.35, 0.08, 0.06), Color(1.0, 0.55, 0.25), 6, "Boss-Nester in der Wildnis"],
	"schatten": ["Schattenschwingen", "smoke", Color(0.4, 0.25, 0.75), Color(0.15, 0.08, 0.3), Color(0.75, 0.55, 1.0), 6, "Bosse in der Nacht"],
	"kristall": ["Kristallflügel", "crystal", Color(0.6, 0.9, 1.0), Color(0.3, 0.55, 0.85), Color(0.95, 1.0, 1.0), 7, "Hüter der Gruft"],
	"phoenix": ["Phönixflügel", "phoenix", Color(1.0, 0.55, 0.15), Color(0.85, 0.2, 0.08), Color(1.0, 0.9, 0.4), 8, "Gruft ab Ebene 30 oder 60 Juwelen"],
	"himmel": ["Himmelsflügel", "heaven", Color(1.0, 0.95, 0.78), Color(0.95, 0.75, 0.35), Color(1.0, 1.0, 0.9), 10, "Belohnung für die erste Waffe auf +20"],
}
const WING_ORDER := ["feder", "fee", "fledermaus", "drache", "schatten", "kristall", "phoenix", "himmel"]
const WING_SHORT := {"feder": "Engel", "fee": "Fee", "fledermaus": "Fledermaus", "drache": "Drache", "schatten": "Schatten",
		"kristall": "Kristall", "phoenix": "Phönix", "himmel": "Himmel"}

## Beute-Drachen: id -> [Name, Bonus, Wert, Text, Seltenheit]
const PETS := {
	"messing": ["Messingdrache", "coins", 10, "+10 % Münzen", 0],
	"kupfer": ["Kupferdrache", "xp", 10, "+10 % Erfahrung", 0],
	"weiss": ["Schneedrache", "magnet", 1, "sammelt Beute aus großer Entfernung", 0],
	"aqua": ["Wasserdrache", "heal", 1, "heilt dich im Kampf langsam", 1],
	"viridian": ["Smaragddrache", "xp", 18, "+18 % Erfahrung", 1],
	"rot": ["Feuerdrache", "stone", 35, "+35 % Aufwertsteine", 2],
	"wyvern": ["Zwergwyvern", "gem", 35, "+35 % Edelsteine", 2],
	"altweiss": ["Uralter Drache", "all", 12, "+12 % Münzen, Erfahrung und Funde", 3],
}
const PET_ORDER := ["messing", "kupfer", "weiss", "aqua", "viridian", "rot", "wyvern", "altweiss"]
const PET_SHORT := {"messing": "Messing", "kupfer": "Kupfer", "weiss": "Schnee", "aqua": "Wasser", "viridian": "Smaragd", "rot": "Feuer",
		"wyvern": "Wyvern", "altweiss": "Uralt"}

var items := {"st1": 0, "st2": 0, "st3": 0, "schutz": 0, "glueck": 0, "ei": 0}
var gems := {}            # "rubin:1" -> Anzahl
var alv := {}             # Rüstung -> Plus
var sockets := {}         # "w:id" / "a:id" -> [Edelstein oder ""]
var wings_owned: Array = []
var wing := ""
var pets_owned: Array = []
var pet := ""
var best_plus := 0
var login_day := ""
var login_streak := 0
## Täglicher Bonus: 7 Tage hintereinander, danach von vorn
const DAILY := [["st1", 3], ["coins", 300], ["glueck", 1], ["st2", 1], ["gem", 1], ["schutz", 1], ["ei", 1]]

# Beute-Drache unterwegs
var pet_p := Vector2.ZERO
var pet_t := 0.0
var pet_left := false
var _heal_t := 0.0
var _tex := {}


func setup(game) -> void:
	g = game


func tex(id: String) -> Texture2D:
	if not _tex.has(id):
		var path := "res://assets/gear/%s.png" % id
		_tex[id] = load(path) if ResourceLoader.exists(path) else null
	return _tex[id]


## Bild eines Steins oder Edelsteins ("rubin:2" -> rubin)
func icon_of(id: String) -> Texture2D:
	return tex(id.split(":")[0])


func name_of(id: String) -> String:
	if id.contains(":"):
		var gp := id.split(":")
		return "%s %s" % [GEMS[gp[0]][0], ROMAN[int(gp[1])]]
	return str(ITEMS[id][0]) if ITEMS.has(id) else id


func col_of(id: String) -> Color:
	if id.contains(":"):
		return GEMS[id.split(":")[0]][3]
	return ITEMS[id][2] if ITEMS.has(id) else Color.WHITE


func add(id: String, n: int = 1) -> void:
	if id.contains(":"):
		gems[id] = int(gems.get(id, 0)) + n
	else:
		items[id] = int(items.get(id, 0)) + n


func have(id: String) -> int:
	if id.contains(":"):
		return int(gems.get(id, 0))
	return int(items.get(id, 0))


# ---------------------------------------------------------------- Aufwerten

## Plus eines Gegenstands: "w:<Waffe>" oder "a:<Rüstung>"
func plus_of(key: String) -> int:
	if key.begins_with("w:"):
		return int(g.wlv.get(key.substr(2), 0))
	return int(alv.get(key.substr(2), 0))


func _set_plus(key: String, l: int) -> void:
	l = clampi(l, 0, MAX_PLUS)
	if key.begins_with("w:"):
		g.wlv[key.substr(2)] = l
	else:
		alv[key.substr(2)] = l
	best_plus = maxi(best_plus, l)


func stone_for(l: int) -> String:
	return "st1" if l < 7 else ("st2" if l < 14 else "st3")


func cost_for(l: int) -> int:
	return int(30.0 * pow(float(l + 1), 1.6))


func chance(l: int, lucky: bool) -> int:
	if l >= MAX_PLUS:
		return 0
	return mini(100, int(CHANCE[l]) + (10 if lucky else 0))


## Ab +5 fällt man bei einem Fehlschlag eine Stufe zurück (außer mit Schutzrune)
func drops_on_fail(l: int) -> bool:
	return l >= 5


## Ein Versuch. Ergebnis: {"ok", "from", "to", "why"}
func enhance(key: String, use_schutz: bool, use_glueck: bool) -> Dictionary:
	var l := plus_of(key)
	var res := {"ok": false, "from": l, "to": l, "why": ""}
	if l >= MAX_PLUS:
		res["why"] = "Schon +20 - stärker geht es nicht"
		return res
	var st := stone_for(l)
	if have(st) <= 0:
		res["why"] = "Dir fehlt ein %s" % name_of(st)
		return res
	if int(g.coins) < cost_for(l):
		res["why"] = "Dir fehlen Münzen (%d)" % cost_for(l)
		return res
	use_schutz = use_schutz and have("schutz") > 0
	use_glueck = use_glueck and have("glueck") > 0
	items[st] = have(st) - 1
	g.coins -= cost_for(l)
	if use_glueck:
		items["glueck"] = have("glueck") - 1
	var c := chance(l, use_glueck)
	if randi() % 100 < c:
		_set_plus(key, l + 1)
		res["ok"] = true
		res["to"] = l + 1
		g._stat_add("aufwerten", 1)
		if l + 1 == MAX_PLUS and key.begins_with("w:") and not wings_owned.has("himmel"):
			wings_owned.append("himmel")
			res["why"] = "Legende der Schmiede! Du bekommst die Himmelsflügel."
	else:
		if use_schutz:
			items["schutz"] = have("schutz") - 1
			res["why"] = "Die Schutzrune hat geholfen - nichts verloren"
		elif drops_on_fail(l):
			_set_plus(key, l - 1)
			res["to"] = l - 1
			res["why"] = "Fällt zurück auf +%d" % (l - 1)
		else:
			res["why"] = "Nur der Stein ist weg"
	return res


## Schadens-Faktor eines Plus: bis +10 je +40 %, darüber je +60 %
static func plus_mult(l: int) -> float:
	return 1.0 + 0.4 * float(mini(l, 10)) + 0.6 * float(maxi(0, l - 10))


## Leuchtfarbe nach Stufe: blau, violett, gold, ab +20 Regenbogen-Gold
static func plus_col(l: int, t: float = 0.0) -> Color:
	if l >= 20:
		return Color.from_hsv(fmod(t * 0.25, 1.0), 0.35, 1.0).lerp(Color(1.0, 0.9, 0.55), 0.35)
	if l >= 15:
		return Color(1.0, 0.68, 0.25)
	if l >= 10:
		return Color(0.78, 0.45, 1.0)
	if l >= 5:
		return Color(0.4, 0.7, 1.0)
	return Color(1, 1, 1, 0)


## Stärke des Leuchtens 0..1 (ab +5)
static func plus_k(l: int) -> float:
	return 0.0 if l < 5 else clampf(float(l - 4) / 16.0, 0.0, 1.0)


# ---------------------------------------------------------------- Sockel

func sockets_n(key: String) -> int:
	if key.begins_with("w:"):
		var wd: Dictionary = g.WEAPONS.get(key.substr(2), {})
		if wd.is_empty():
			return 0
		var rar := int(wd.get("rar", clampi(int(wd.get("tier", 1)), 0, 3)))
		return [1, 2, 2, 3][clampi(rar, 0, 3)]
	var aid := key.substr(2)
	return 2 if int(g.ItemsScript.ARMOR_RAR.get(aid, 0)) >= 2 else 1


func socket_list(key: String) -> Array:
	var n := sockets_n(key)
	var s: Array = (sockets.get(key, []) as Array).duplicate()
	while s.size() < n:
		s.append("")
	return s.slice(0, n)


## Edelstein einsetzen: in das erste freie Fach, sonst ersetzt er den im Fach i (der alte kommt zurück)
func insert_gem(key: String, gid: String, i: int = -1) -> bool:
	if have(gid) <= 0:
		return false
	var gtype := gid.split(":")[0]
	var want := str(GEMS[gtype][4])
	if not key.begins_with(want + ":"):
		g._say("%s passt nur in %s" % [GEMS[gtype][0], "Waffen" if want == "w" else "Rüstung"])
		return false
	var s := socket_list(key)
	if s.is_empty():
		return false
	if i < 0:
		i = s.find("")
		if i < 0:
			i = 0
	if str(s[i]) != "":
		add(str(s[i]), 1)
	s[i] = gid
	gems[gid] = have(gid) - 1
	sockets[key] = s
	return true


func remove_gem(key: String, i: int) -> bool:
	var s := socket_list(key)
	if i < 0 or i >= s.size() or str(s[i]) == "":
		return false
	if int(g.coins) < 50:
		g._say("Herausnehmen kostet 50 Münzen")
		return false
	g.coins -= 50
	add(str(s[i]), 1)
	s[i] = ""
	sockets[key] = s
	return true


## 3 gleiche Edelsteine einer Stufe -> 1 der nächsten Stufe
func combine(gtype: String, tier: int) -> bool:
	var id := "%s:%d" % [gtype, tier]
	if tier >= 3 or have(id) < 3:
		return false
	gems[id] = have(id) - 3
	add("%s:%d" % [gtype, tier + 1], 1)
	return true


func _gem_sum(key: String, gtype: String) -> int:
	var v := 0
	for gid in socket_list(key):
		var gs := str(gid)
		if gs.begins_with(gtype + ":"):
			v += int(GEMS[gtype][1][int(gs.split(":")[1]) - 1])
	return v


func dmg_bonus(wid: String) -> float:
	return float(_gem_sum("w:" + wid, "rubin")) / 100.0


func crit_bonus(wid: String) -> float:
	return float(_gem_sum("w:" + wid, "topas")) / 100.0


func leech_chance(wid: String) -> float:
	return float(_gem_sum("w:" + wid, "smaragd")) / 100.0


## Rüstung aus Plus (je 2 Stufen +1) und Saphiren der angelegten Teile
func armor_bonus() -> int:
	var a := 0
	for s in ["helm", "brust", "stiefel"]:
		var id: String = g.hero.equip[s]
		if id != "":
			a += int(alv.get(id, 0)) / 2 + _gem_sum("a:" + id, "saphir")
	var sh: String = g.hero.equip["schild"]
	if sh != "":
		a += _gem_sum("a:" + sh, "saphir")
	return a


func block_bonus() -> float:
	var sh: String = g.hero.equip["schild"]
	return 0.0 if sh == "" else 0.01 * float(int(alv.get(sh, 0)))


func mana_bonus() -> float:
	var m := 0
	for s in ["helm", "brust", "stiefel", "schild"]:
		var id: String = g.hero.equip[s]
		if id != "":
			m += _gem_sum("a:" + id, "seele")
	return float(m)


## Bonus des Beute-Drachen (0 wenn keiner oder andere Art)
func perk(kind: String) -> float:
	if pet == "" or not PETS.has(pet):
		return 0.0
	var pd: Array = PETS[pet]
	if str(pd[1]) == kind:
		return float(pd[2]) / 100.0
	if str(pd[1]) == "all" and kind in ["coins", "xp", "stone", "gem"]:
		return float(pd[2]) / 100.0
	return 0.0


func speed_mult() -> float:
	return 1.0 + (float(WINGS[wing][5]) / 100.0 if WINGS.has(wing) else 0.0)


## Kampfkraft: eine Zahl für alles zusammen (wie in Online-Rollenspielen)
func power() -> int:
	var p: float = g.weapon_dmg(g.weapon) * 10.0 * (1.0 + crit_bonus(g.weapon))
	p += float(g.hero.armor()) * 25.0 + float(g.hp_max) * 8.0 + g.hero.mana_max() * 0.5
	p += float(g.hero.level) * 15.0
	return int(p)


# ---------------------------------------------------------------- Beute

## Monster besiegt: Steine, Edelsteine, Runen, Dracheneier. lvl = Schwierigkeit 1-100.
## Gibt eine Liste der Funde zurück; in der Höhle landen sie als Beute auf dem Boden.
func roll_drop(pos: Vector2, lvl: int, elite: bool, boss: bool) -> Array:
	var found: Array = []
	var sm := 1.0 + perk("stone")
	var gm := 1.0 + perk("gem")
	var lv := float(clampi(lvl, 1, 100))
	if randf() < (0.07 + lv * 0.001) * sm * (2.5 if elite else 1.0) or boss:
		found.append("st1")
	if (lv >= 15 or elite or boss) and randf() < (0.015 + lv * 0.0006) * sm * (3.0 if elite else 1.0) * (12.0 if boss else 1.0):
		found.append("st2")
	if (boss and randf() < 0.3 * sm) or (elite and lv >= 40 and randf() < 0.02 * sm):
		found.append("st3")
	if randf() < (0.02 + lv * 0.0004) * gm * (2.0 if elite else 1.0) * (6.0 if boss else 1.0):
		var tier := 1 if randf() < 0.85 - lv * 0.004 else (2 if randf() < 0.85 else 3)
		found.append("%s:%d" % [GEM_ORDER[randi() % GEM_ORDER.size()], tier])
	if randf() < (0.006 if not boss else 0.15):
		found.append("glueck")
	if randf() < (0.003 if not boss else 0.08):
		found.append("schutz")
	if boss and randf() < 0.08:
		found.append("ei")
	for id in found:
		if g.dun:
			g.dungeon.loot.append({"p": pos, "kind": "gear", "gid": id, "v": 1, "t": 0.0,
					"vel": Vector2(randf_range(-40, 40), randf_range(-50, 10)), "idx": 0})
		else:
			add(id, 1)
	return found


## Flügel als Boss-Beute (einmalig je Art)
func roll_wings(kind: String, chance_p: float) -> void:
	if wings_owned.has(kind) or randf() > chance_p:
		return
	wings_owned.append(kind)
	g._say("Seltene Beute: %s! (Inventar -> Kostüm)" % WINGS[kind][0])
	g.play_jingle("victory")


## Ein Drachenei schlüpft: zufälliger Drache, den man noch nicht hat (seltene seltener)
func hatch() -> String:
	if have("ei") <= 0:
		return ""
	var cand: Array = []
	for pid in PET_ORDER:
		if not pets_owned.has(pid):
			for k in [6, 4, 2, 1][int(PETS[pid][4])]:
				cand.append(pid)
	items["ei"] = have("ei") - 1
	if cand.is_empty():
		g.coins += 1500
		g._say("Alle Drachen schon da - das Ei war 1500 Münzen wert")
		return ""
	var got: String = cand[randi() % cand.size()]
	pets_owned.append(got)
	if pet == "":
		pet = got
		pet_p = g.player + Vector2(-14, -18)
	return got


## Einmal am Tag beim Spielen: Belohnung nach Serien-Tag. Gibt den Text zurück ("" = heute schon abgeholt).
func daily_check() -> String:
	var today := Time.get_date_string_from_system()
	if login_day == today:
		return ""
	var yest := Time.get_date_string_from_unix_time(int(Time.get_unix_time_from_system()) - 86400)
	login_streak = (login_streak % 7) + 1 if login_day == yest else 1
	login_day = today
	var rw: Array = DAILY[login_streak - 1]
	var what := ""
	match str(rw[0]):
		"coins":
			g.coins += int(rw[1])
			what = "%d Münzen" % int(rw[1])
		"gem":
			var gid := "%s:2" % GEM_ORDER[randi() % GEM_ORDER.size()]
			add(gid, 1)
			what = name_of(gid)
		_:
			add(str(rw[0]), int(rw[1]))
			what = ("%d x " % int(rw[1]) if int(rw[1]) > 1 else "") + name_of(str(rw[0]))
	return "Täglicher Bonus - Tag %d von 7: %s" % [login_streak, what]


# ---------------------------------------------------------------- Beute-Drache

func update(delta: float) -> void:
	pet_t += delta
	if pet == "":
		return
	var home: Vector2 = g.player + Vector2(22.0 if g.face_left else -22.0, -28.0 + sin(pet_t * 2.2) * 2.0)
	var target := home
	# Beute in der Höhle einsammeln
	if g.dun:
		var best := 9999.0
		var rad := 150.0 if perk("magnet") > 0.0 or str(PETS[pet][1]) == "magnet" else 95.0
		for l in g.dungeon.loot:
			var d: float = (l["p"] as Vector2).distance_to(g.player)
			if float(l["t"]) > 0.3 and d < rad and d < best:
				best = d
				target = (l["p"] as Vector2) + Vector2(0, -6)
	if pet_p == Vector2.ZERO or pet_p.distance_to(g.player) > 300.0:
		pet_p = home
	var sp := 150.0 if target != home else 90.0
	var dv := target - pet_p
	if absf(dv.x) > 1.0:
		pet_left = dv.x < 0.0
	pet_p = pet_p.move_toward(target, sp * delta * clampf(dv.length() / 20.0, 0.3, 1.6))
	# Heilender Drache
	if str(PETS[pet][1]) == "heal" and (g.dun or g.area == "wild") and int(g.hp) < int(g.hp_max):
		_heal_t += delta
		if _heal_t > 12.0:
			_heal_t = 0.0
			g.heal(1)
			g.vfx.add("twinkle", g.player + Vector2(0, -16), Color(0.5, 0.9, 1.0, 0.9), 0.4)


func draw_pet(c: CanvasItem) -> void:
	if pet == "" or g.indoor or g.title_open:
		return
	var tx := tex("drache_" + pet)
	if tx == null:
		return
	var f := int(pet_t * 8.0) % 4
	var p := pet_p.round()
	c.draw_set_transform(p + Vector2(0, 14), 0.0, Vector2(1.0, 0.4))
	c.draw_circle(Vector2.ZERO, 4.0, Color(0, 0, 0, 0.18))
	c.draw_set_transform(p, 0.0, Vector2(-1.0 if pet_left else 1.0, 1.0))
	c.draw_texture_rect_region(tx, Rect2(-8, -8, 16, 16), Rect2(f * 16, 0, 16, 16))
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if int(PETS[pet][4]) >= 2 and int(pet_t * 3.0) % 3 == 0:
		c.draw_rect(Rect2(p + Vector2(sin(pet_t * 4.0) * 7.0, -9.0 + cos(pet_t * 3.0) * 3.0), Vector2(1, 1)), Color(1, 0.95, 0.6, 0.9))


## Fängt der Drache gerade Beute? (für die Höhle)
func pet_grabs(lp: Vector2) -> bool:
	return pet != "" and pet_p.distance_to(lp + Vector2(0, -6)) < 9.0


# ---------------------------------------------------------------- Flügel zeichnen

## Flügel hinter der Figur. pos = Füße, t = Zeit, mv = läuft. sc = Größe (Vorschau größer).
func draw_wings(c: CanvasItem, pos: Vector2, face_left: bool, t: float, mv: bool, wid: String = "", sc: float = 1.0, alpha: float = 1.0) -> void:
	if wid == "":
		wid = wing
	if wid == "" or not WINGS.has(wid):
		return
	var wd: Array = WINGS[wid]
	var kind: String = wd[1]
	var shoulder := pos + Vector2(1.5 if face_left else -1.5, -13.0) * sc
	var spd := 9.0 if mv else 2.6
	var amp := 0.32 if mv else 0.12
	if kind == "fairy":
		spd *= 2.2
	var fl := sin(t * spd) * amp
	for side in [-1.0, 1.0]:
		# hinterer Flügel (Blickrichtung) etwas kleiner und dunkler: wirkt räumlich
		var back: bool = (side < 0.0) != face_left
		var k := 0.82 if back else 1.0
		var ang: float = -side * fl - side * 0.1
		var xf := Transform2D(ang, Vector2(side * sc * k, sc * k * (1.0 - fl * 0.25)), 0.0, shoulder)
		c.draw_set_transform_matrix(xf)
		var dim := 0.75 if back else 1.0
		match kind:
			"feather", "phoenix", "heaven":
				_wing_feather(c, wd, t, dim, alpha, kind)
			"membrane":
				_wing_membrane(c, wd, dim, alpha)
			"fairy":
				_wing_fairy(c, wd, t, dim, alpha)
			"crystal":
				_wing_crystal(c, wd, t, dim, alpha)
			"smoke":
				_wing_smoke(c, wd, t, dim, alpha)
	c.draw_set_transform_matrix(Transform2D.IDENTITY)
	if kind == "heaven":
		# Heiligenschein über dem Kopf
		var hp := pos + Vector2(0, -27.0 + sin(t * 2.0)) * sc
		c.draw_set_transform(hp, 0.0, Vector2(1.0, 0.35))
		c.draw_arc(Vector2.ZERO, 6.0 * sc, 0.0, TAU, 24, Color(1.0, 0.9, 0.5, 0.9 * alpha), 1.6 * sc, true)
		c.draw_arc(Vector2.ZERO, 7.5 * sc, 0.0, TAU, 24, Color(1.0, 1.0, 0.8, 0.3 * alpha), 1.0 * sc, true)
		c.draw_set_transform_matrix(Transform2D.IDENTITY)


func _dimc(col: Color, dim: float, a: float) -> Color:
	return Color(col.r * dim, col.g * dim, col.b * dim, col.a * a)


func _wing_feather(c: CanvasItem, wd: Array, t: float, dim: float, a: float, kind: String) -> void:
	var main: Color = wd[2]
	var edge: Color = wd[3]
	var lit: Color = wd[4]
	# Grundform: oberer Bogen bis zur Spitze, unten gezackte Schwungfedern
	var top := [Vector2(0, 0), Vector2(4, -6), Vector2(10, -11), Vector2(17, -14), Vector2(23, -14), Vector2(27, -11)]
	var poly := PackedVector2Array()
	for p in top:
		poly.append(p)
	var nf := 6
	for i in nf:
		var u := float(i) / float(nf - 1)
		var tip := Vector2(lerpf(28.0, 6.0, u), lerpf(-6.0, 8.0, u) + sin(u * PI) * 3.0)
		var notch := tip + Vector2(-3.0 + u * 1.5, -2.5 - u)
		poly.append(tip)
		if i < nf - 1:
			poly.append(notch)
	poly.append(Vector2(2, 4))
	# Glanz-Aura bei besonderen Flügeln
	if kind != "feather":
		var gl := 0.55 + 0.25 * sin(t * 3.0)
		for p in [Vector2(14, -6), Vector2(20, -9), Vector2(10, 0)]:
			c.draw_circle(p, 9.0, Color(lit.r, lit.g, lit.b, 0.09 * gl * a))
	c.draw_colored_polygon(_grow(poly, 1.0), _dimc(edge, dim * 0.8, a))
	c.draw_colored_polygon(poly, _dimc(main, dim, a))
	# Deckfedern: zweite, kleinere Lage
	var cov := PackedVector2Array([Vector2(1, -1), Vector2(6, -7), Vector2(13, -11), Vector2(20, -12), Vector2(19, -7), Vector2(15, -6),
			Vector2(14, -3), Vector2(10, -2), Vector2(9, 1), Vector2(4, 2)])
	c.draw_colored_polygon(cov, _dimc(main.lerp(lit, 0.45), dim, a))
	# Federlinien
	for i in nf:
		var u := float(i) / float(nf - 1)
		var tip := Vector2(lerpf(28.0, 6.0, u), lerpf(-6.0, 8.0, u) + sin(u * PI) * 3.0)
		c.draw_line(tip, tip.lerp(Vector2(8, -6), 0.55), _dimc(edge, dim, 0.55 * a), 1.0)
	c.draw_polyline(PackedVector2Array(top), _dimc(lit, dim, 0.9 * a), 1.0)
	if kind == "phoenix":
		for i in 3:
			var ph := fmod(t * 1.4 + float(i) * 0.33, 1.0)
			var fp := Vector2(lerpf(26.0, 8.0, float(i) / 2.0), 6.0 - ph * 14.0)
			c.draw_circle(fp, 2.2 * (1.0 - ph), Color(1.0, 0.55 + ph * 0.4, 0.15, 0.8 * (1.0 - ph) * a))
	elif kind == "heaven":
		var sh := fmod(t * 0.7, 1.0)
		c.draw_line(Vector2(4, -6).lerp(Vector2(27, -11), sh), Vector2(4, -6).lerp(Vector2(27, -11), sh) + Vector2(2, 6), Color(1, 1, 1, 0.7 * a), 1.5)


func _wing_membrane(c: CanvasItem, wd: Array, dim: float, a: float) -> void:
	var main: Color = wd[2]
	var edge: Color = wd[3]
	var lit: Color = wd[4]
	var elbow := Vector2(12, -12)
	var tipp := Vector2(29, -13)
	var fingers := [Vector2(27, 1), Vector2(19, 6), Vector2(10, 7)]
	var poly := PackedVector2Array([Vector2(0, 0), Vector2(5, -8), elbow, Vector2(21, -15), tipp])
	var prev := tipp
	for fp in fingers:
		var mid: Vector2 = (prev + (fp as Vector2)) * 0.5
		poly.append(mid + (elbow - mid).normalized() * 3.5)
		poly.append(fp)
		prev = fp
	poly.append(Vector2(4, 5))
	c.draw_colored_polygon(poly, _dimc(main, dim, 0.95 * a))
	# Knochen
	c.draw_line(Vector2(0, 0), elbow, _dimc(edge, dim, a), 2.0)
	c.draw_line(elbow, tipp, _dimc(edge, dim, a), 1.5)
	for fp in fingers:
		c.draw_line(elbow, fp, _dimc(edge, dim, 0.9 * a), 1.0)
	c.draw_circle(tipp, 1.2, _dimc(lit, dim, a))
	c.draw_line(Vector2(5, -8), Vector2(21, -15), _dimc(lit, dim, 0.5 * a), 1.0)


func _wing_fairy(c: CanvasItem, wd: Array, t: float, dim: float, a: float) -> void:
	var main: Color = wd[2]
	var edge: Color = wd[3]
	var lit: Color = wd[4]
	var hue := 0.5 + 0.5 * sin(t * 2.0)
	var top := _ellipse(Vector2(13, -10), Vector2(13, 8), -0.45)
	var low := _ellipse(Vector2(9, 3), Vector2(8, 5), 0.35)
	var c1 := main.lerp(edge, hue)
	c.draw_colored_polygon(top, Color(c1.r * dim, c1.g * dim, c1.b * dim, 0.5 * a))
	c.draw_colored_polygon(low, Color(edge.r * dim, edge.g * dim, edge.b * dim, 0.5 * a))
	c.draw_polyline(top, Color(lit.r, lit.g, lit.b, 0.85 * a), 1.0)
	c.draw_polyline(low, Color(lit.r, lit.g, lit.b, 0.7 * a), 1.0)
	c.draw_line(Vector2(0, 0), Vector2(22, -15), Color(1, 1, 1, 0.35 * a), 1.0)
	c.draw_line(Vector2(0, 0), Vector2(15, 5), Color(1, 1, 1, 0.3 * a), 1.0)
	for i in 3:
		var ph := fmod(t * 0.9 + float(i) * 0.37, 1.0)
		var sp := Vector2(6.0 + float(i) * 6.0, -14.0 + ph * 20.0)
		c.draw_rect(Rect2(sp, Vector2(1, 1)), Color(1, 1, 1, sin(ph * PI) * a))


func _wing_crystal(c: CanvasItem, wd: Array, t: float, dim: float, a: float) -> void:
	var main: Color = wd[2]
	var edge: Color = wd[3]
	var lit: Color = wd[4]
	for i in 5:
		var ang := -0.95 + float(i) * 0.38
		var ln := 26.0 - absf(float(i) - 1.0) * 3.0
		var d := Vector2.from_angle(ang)
		var n := d.orthogonal()
		var base := d * 2.0
		var shard := PackedVector2Array([base, base + d * ln * 0.55 + n * 3.0, base + d * ln, base + d * ln * 0.55 - n * 3.0])
		var sh := 0.5 + 0.5 * sin(t * 3.0 + float(i))
		c.draw_colored_polygon(shard, Color(main.r * dim, main.g * dim, main.b * dim, (0.6 + 0.25 * sh) * a))
		c.draw_polyline(PackedVector2Array([shard[0], shard[1], shard[2], shard[3], shard[0]]), Color(edge.r, edge.g, edge.b, 0.9 * a), 1.0)
		c.draw_line(base + d * 3.0, base + d * (ln - 3.0), Color(lit.r, lit.g, lit.b, (0.3 + 0.6 * sh) * a), 1.0)


func _wing_smoke(c: CanvasItem, wd: Array, t: float, dim: float, a: float) -> void:
	var main: Color = wd[2]
	var edge: Color = wd[3]
	var lit: Color = wd[4]
	for i in 11:
		var u := float(i) / 10.0
		var p := Vector2(lerpf(2.0, 27.0, u), -sin(u * PI * 0.9) * 13.0 + u * 2.0 + sin(t * 3.0 + u * 6.0) * 1.5)
		var r := 5.5 - u * 2.0 + sin(t * 4.0 + float(i)) * 0.8
		c.draw_circle(p + Vector2(0, 4), r, Color(edge.r, edge.g, edge.b, 0.5 * a))
		c.draw_circle(p, r * 0.8, Color(main.r * dim, main.g * dim, main.b * dim, 0.55 * a))
	for i in 3:
		var ph := fmod(t * 0.8 + float(i) * 0.33, 1.0)
		c.draw_circle(Vector2(8.0 + float(i) * 8.0, 4.0 + ph * 8.0), 2.0 * (1.0 - ph), Color(lit.r, lit.g, lit.b, 0.6 * (1.0 - ph) * a))


func _ellipse(ctr: Vector2, rad: Vector2, rot: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for k in 19:
		var an := TAU * float(k) / 18.0
		out.append(ctr + Vector2(cos(an) * rad.x, sin(an) * rad.y).rotated(rot))
	return out


func _grow(poly: PackedVector2Array, d: float) -> PackedVector2Array:
	var ctr := Vector2.ZERO
	for p in poly:
		ctr += p
	ctr /= float(poly.size())
	var out := PackedVector2Array()
	for p in poly:
		out.append(p + (p - ctr).normalized() * d)
	return out


# ---------------------------------------------------------------- Leuchten der aufgewerteten Waffe

## Im additiven Effekt-Layer: Aura um die Klinge, Energie entlang der Klinge, ab +15 Funken, ab +20 Lichtstrahlen
func draw_plus_glow(c: CanvasItem, hand: Vector2, ang: float, sc: float, tx: Texture2D, l: int, t: float) -> void:
	var k := plus_k(l)
	if k <= 0.0:
		return
	var col := plus_col(l, t)
	var pul := 0.7 + 0.3 * sin(t * (4.0 + k * 4.0))
	var dirv := Vector2.from_angle(ang)
	var spread := 1.0 + k * 2.2
	var na := 8 if l >= 10 else 4
	for i in na:
		var o := Vector2.from_angle(TAU * float(i) / float(na)) * spread
		c.draw_set_transform(hand + o, ang + PI * 0.25, Vector2(sc, sc) * (1.0 + k * 0.15))
		c.draw_texture_rect(tx, Rect2(-4, -28, 32, 32), false, Color(col.r, col.g, col.b, (0.12 + 0.24 * k) * pul))
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# weiches Licht entlang der Klinge
	for i in 5:
		var p := hand + dirv * (11.0 + float(i) * 4.5) * sc * 1.5
		c.draw_circle(p, (2.5 + k * 3.5) * (1.0 - float(i) * 0.06), Color(col.r, col.g, col.b, (0.04 + 0.07 * k) * pul))
	# Energie fließt zur Spitze
	if l >= 10:
		for i in 3:
			var ph := fmod(t * (1.2 + k) + float(i) / 3.0, 1.0)
			var p := hand + dirv * (6.0 + ph * 26.0) * sc * 1.5
			c.draw_circle(p, 1.6 + k, Color(1, 1, 1, 0.55 * sin(ph * PI)))
	# Funken kreisen um die Klinge
	if l >= 15:
		var mid := hand + dirv * 16.0 * sc * 1.5
		for i in 4:
			var an := t * 3.0 + TAU * float(i) / 4.0
			var p := mid + Vector2(cos(an) * 10.0, sin(an) * 4.0).rotated(ang)
			c.draw_circle(p, 1.5, Color(col.r, col.g, col.b, 0.9))
			c.draw_circle(p, 3.5, Color(col.r, col.g, col.b, 0.2))
	# +20: Strahlen und großer Lichthof
	if l >= 20:
		var tip := hand + dirv * 28.0 * sc * 1.5
		c.draw_circle(tip, 7.0 + sin(t * 6.0) * 1.5, Color(col.r, col.g, col.b, 0.15))
		for i in 6:
			var an := t * 0.8 + TAU * float(i) / 6.0
			var ln := 12.0 + 5.0 * sin(t * 5.0 + float(i))
			c.draw_line(tip, tip + Vector2.from_angle(an) * ln, Color(1.0, 0.95, 0.8, 0.35), 1.5)


## Leuchtring an den Füßen bei hohem Plus (normaler Layer, unter der Figur)
func draw_plus_aura(c: CanvasItem, pos: Vector2, l: int, t: float) -> void:
	if l < 10:
		return
	var col := plus_col(l, t)
	var k := plus_k(l)
	c.draw_set_transform(pos, 0.0, Vector2(1.0, 0.4))
	c.draw_arc(Vector2.ZERO, 11.0 + sin(t * 3.0) * 1.0, 0.0, TAU, 28, Color(col.r, col.g, col.b, 0.35 + 0.35 * k), 1.5, true)
	if l >= 15:
		c.draw_arc(Vector2.ZERO, 15.0, t * 1.5, t * 1.5 + 2.2, 14, Color(col.r, col.g, col.b, 0.6), 1.2, true)
		c.draw_arc(Vector2.ZERO, 15.0, t * 1.5 + PI, t * 1.5 + PI + 2.2, 14, Color(col.r, col.g, col.b, 0.6), 1.2, true)
	c.draw_set_transform_matrix(Transform2D.IDENTITY)


## Partikel der aufgewerteten Waffe (steigen von der Klinge auf)
func plus_particles(hand: Vector2, ang: float, sc: float, l: int) -> void:
	var k := plus_k(l)
	if k <= 0.0 or g.parts.size() > 320 or randf() > 0.06 + k * 0.5:
		return
	var p := hand + Vector2.from_angle(ang) * randf_range(6.0, 30.0) * sc * 1.4
	var col := plus_col(l, g.anim_t)
	g.parts.append({"p": p, "v": Vector2(randf_range(-8, 8), randf_range(-26, -8)), "t": 0.0, "life": 0.6 + k * 0.5, "col": col,
			"g": -4.0, "s": 1.0 + (1.0 if l >= 15 and randf() < 0.4 else 0.0), "shape": 0, "grow": 0.0})


# ---------------------------------------------------------------- Speichern

func save() -> Dictionary:
	return {"items": items, "gems": gems, "alv": alv, "sockets": sockets, "wings": wings_owned, "wing": wing,
			"pets": pets_owned, "pet": pet, "best": best_plus, "login": login_day, "streak": login_streak}


func load_state(d: Dictionary) -> void:
	items = {"st1": 0, "st2": 0, "st3": 0, "schutz": 0, "glueck": 0, "ei": 0}
	var di: Dictionary = d.get("items", {})
	for k in di.keys():
		if items.has(str(k)):
			items[str(k)] = int(di[k])
	gems = {}
	var dg: Dictionary = d.get("gems", {})
	for k in dg.keys():
		var ks := str(k)
		if GEMS.has(ks.split(":")[0]) and int(dg[k]) > 0:
			gems[ks] = int(dg[k])
	alv = {}
	var da: Dictionary = d.get("alv", {})
	for k in da.keys():
		alv[str(k)] = clampi(int(da[k]), 0, MAX_PLUS)
	sockets = {}
	var ds: Dictionary = d.get("sockets", {})
	for k in ds.keys():
		var arr: Array = []
		for s in ds[k]:
			arr.append(str(s))
		sockets[str(k)] = arr
	wings_owned = []
	for w in d.get("wings", []):
		if WINGS.has(str(w)):
			wings_owned.append(str(w))
	wing = str(d.get("wing", ""))
	if not wings_owned.has(wing):
		wing = ""
	pets_owned = []
	for p in d.get("pets", []):
		if PETS.has(str(p)):
			pets_owned.append(str(p))
	pet = str(d.get("pet", ""))
	if not pets_owned.has(pet):
		pet = ""
	best_plus = int(d.get("best", 0))
	login_day = str(d.get("login", ""))
	login_streak = int(d.get("streak", 0))
