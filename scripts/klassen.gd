extends Node2D
## Klassen und Fertigkeiten (wie in Rappelz/WoW): Ritter, Magier, Jäger, Heiler.
## Wahl ab Heldenstufe 5 im Menü (Tab "Klasse"). Drei Fertigkeiten pro Klasse auf U / O / L
## (oder Umschalt + 1/2/3). Kosten Mana, haben Abklingzeit, wirken in Wildnis und Höhlen.
## Heiler heilen und stärken auch Mitspieler in der Nähe (Koop).

const UNLOCK := 5
const SWITCH_COST := 300
const KEYS := ["U", "O", "L"]

# id -> [Name, Farbe, Symbol, Beschreibung, Passiv]
const CLASSES := {
	"ritter": ["Ritter", Color("e0b25a"), "rpg_shield", "Nahkampf und Schutz. Steht vorne und hält viel aus.", "Passiv: +15% Blocken"],
	"magier": ["Magier", Color("b48cff"), "spell_fire", "Starke Zauber aus der Ferne, trifft ganze Gruppen.", "Passiv: +40 Mana, mehr Mana-Regen"],
	"jaeger": ["Jäger", Color("9fd36b"), "rpg_feather", "Pfeile auf Abstand, schnell und präzise.", "Passiv: +12% Kritische Treffer"],
	"heiler": ["Heiler", Color("ffe08a"), "rpg_healing_magic", "Heilt und stärkt die Gruppe - und macht trotzdem Schaden.", "Passiv: heilt sich langsam selbst"],
}
const ORDER := ["ritter", "magier", "jaeger", "heiler"]

# Fertigkeiten: [Name, Symbol, Mana, Abklingzeit, Beschreibung, Schaden-Faktor]
const SKILLS := {
	"ritter": [
		["Wirbelschlag", "rpg_swords", 25.0, 4.0, "Trifft alle Gegner rundherum", 1.8],
		["Schildwall", "rpg_shield", 30.0, 16.0, "8 Sekunden nur halber Schaden", 0.0],
		["Schildstoß", "rpg_shoes", 20.0, 6.0, "Stoß nach vorne, wirft zurück", 2.6],
	],
	"magier": [
		["Feuerball", "spell_fire", 18.0, 1.2, "Explodiert beim Aufprall", 2.4],
		["Frostnova", "rpg_winter", 35.0, 8.0, "Eiswelle um dich herum", 1.7],
		["Meteor", "spell_earth", 55.0, 14.0, "Riesiger Einschlag am Zielpunkt", 4.5],
	],
	"jaeger": [
		["Mehrfachschuss", "spell_wind", 20.0, 3.0, "Fünf Pfeile im Fächer", 1.3],
		["Giftpfeil", "potion_green", 22.0, 5.0, "Durchbohrt alle Gegner in einer Linie", 2.6],
		["Pfeilregen", "spell_tornado", 45.0, 12.0, "Pfeile regnen auf den Zielpunkt", 0.9],
	],
	"heiler": [
		["Heiliges Licht", "rpg_torch", 15.0, 1.4, "Lichtkugel, die Gegner trifft", 1.9],
		["Heilung", "rpg_healing_magic", 30.0, 7.0, "Heilt dich und Mitspieler in der Nähe", 0.0],
		["Segen", "rpg_lightning", 45.0, 28.0, "Gruppe: +25% Stärke und schneller (20 s)", 0.0],
	],
}

var g: Node
var cls := ""
var cds := [0.0, 0.0, 0.0]
var proj: Array = []    # Geschosse
var zones: Array = []   # verzögerte Flächen (Meteor, Pfeilregen)
var _regen_t := 0.0
var anim := 0.0


func setup(game: Node) -> void:
	g = game
	z_index = 45


func save_state() -> Dictionary:
	return {"cls": cls}


func load_state(d: Dictionary) -> void:
	cls = str(d.get("cls", ""))
	if not CLASSES.has(cls):
		cls = ""


func cname(id: String = "") -> String:
	var c := cls if id == "" else id
	return str(CLASSES[c][0]) if CLASSES.has(c) else "Abenteurer"


func ccol(id: String = "") -> Color:
	var c := cls if id == "" else id
	return CLASSES[c][1] if CLASSES.has(c) else Color(0.8, 0.8, 0.8)


func skills() -> Array:
	return SKILLS.get(cls, [])


func can_choose() -> bool:
	return int(g.hero.level) >= UNLOCK


## Klasse wählen (erste Wahl kostenlos, Wechsel kostet Münzen)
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
	cds = [0.0, 0.0, 0.0]
	g._say("Du bist jetzt %s! Fertigkeiten auf U, O und L" % cname())
	g.play_jingle("victory")
	g.fxe("class_pick", g.player)
	g._save_game()
	return true


# ---------------------------------------------------------------- Passive Boni
func block_bonus() -> float:
	return 0.15 if cls == "ritter" else 0.0


func mana_bonus() -> float:
	return 40.0 if cls == "magier" else 0.0


func crit_bonus() -> float:
	return 0.12 if cls == "jaeger" else 0.0


# ---------------------------------------------------------------- Ablauf
func _process(delta: float) -> void:
	if g == null:
		return
	anim += delta
	for i in 3:
		cds[i] = maxf(0.0, float(cds[i]) - delta)
	if g.title_open:
		return
	# Mana und Schutz laufen auch außerhalb der Höhlen (in der Höhle macht das main)
	if not g.dun:
		g.mana = minf(g.hero.mana_max(), float(g.mana) + delta * (12.0 if cls == "magier" else 9.0))
		g.shield_t = maxf(0.0, float(g.shield_t) - delta)
	elif cls == "magier":
		g.mana = minf(g.hero.mana_max(), float(g.mana) + delta * 3.0)
	if cls == "heiler" and int(g.hp) > 0 and int(g.hp) < int(g.hp_max) and (g.dun or g.area == "wild"):
		_regen_t += delta
		if _regen_t > 9.0:
			_regen_t = 0.0
			g.hp = mini(int(g.hp_max), int(g.hp) + 1)
	_update_proj(delta)
	_update_zones(delta)
	queue_redraw()


func fight_area() -> bool:
	return g.dun or g.area == "wild"


func use(i: int) -> void:
	if cls == "":
		if can_choose():
			g._say("Wähle zuerst eine Klasse (Menü -> Klasse)")
		else:
			g._say("Klassen und Fertigkeiten ab Heldenstufe %d" % UNLOCK)
		g._play("nope", -8.0)
		return
	var sk: Array = skills()
	if i < 0 or i >= sk.size():
		return
	var s: Array = sk[i]
	var support := cls == "heiler" and i > 0
	if not fight_area() and not support:
		g._say("%s geht nur in der Wildnis und in Höhlen" % str(s[0]))
		g._play("nope", -8.0)
		return
	if float(cds[i]) > 0.0:
		g._play("nope", -12.0)
		return
	if float(g.mana) < float(s[2]):
		g._say("Zu wenig Mana")
		g._play("nope", -10.0)
		return
	g.mana = float(g.mana) - float(s[2])
	cds[i] = float(s[3])
	g._aim_attack()
	g.act_anim = "casting" if cls == "magier" or cls == "heiler" else "attack"
	g.act_t = 0.0
	g._stat_add("fertigkeiten", 1)
	var dmg: float = base_dmg() * float(s[5])
	call("_s_%s_%d" % [cls, i], dmg)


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


func hit_area(c: Vector2, rad: float, dmg: float, fx: String, fsc: float = 0.6) -> int:
	var n := 0
	for t in targets():
		if (t[1] as Vector2).distance_to(c) < rad:
			hit(t, dmg, ((t[1] as Vector2) - c).normalized(), fx, fsc)
			n += 1
	return n


# ---------------------------------------------------------------- Ritter
func _s_ritter_0(dmg: float) -> void:
	g.vfx.add("wheel", g.player + Vector2(0, -8), Color(1, 0.9, 0.7, 1), 0.7)
	g._play("chop", -2.0, 0.8)
	hit_area(g.player + Vector2(0, -6), 52.0, dmg, "")
	g.hitstop = maxf(float(g.hitstop), 0.06)


func _s_ritter_1(_dmg: float) -> void:
	g.shield_t = maxf(float(g.shield_t), 8.0)
	g.vfx.add("fx_bulwark", g.player + Vector2(0, -14), Color(1, 1, 1, 1), 0.32)
	g._play("powerup", -6.0, 0.8)
	g._float_text("Schildwall!")


func _s_ritter_2(dmg: float) -> void:
	var o: Vector2 = g.player + Vector2(0, -6)
	g.vfx.add("gp_strike", o + g.face * 26.0, Color(1, 1, 1, 1), 0.9)
	g._play("chop", -2.0, 0.6)
	for t in targets():
		var d: Vector2 = (t[1] as Vector2) - o
		if d.length() < 64.0 and d.normalized().dot(g.face) > 0.35:
			hit(t, dmg, g.face, "")
			var obj: Dictionary = t[0]
			var np: Vector2 = (obj["p"] as Vector2) + g.face * 22.0
			var bl: bool = g.dungeon.blocked(np) if str(t[2]) == "d" else g.wildnis.blocked(np)
			if not bl:
				obj["p"] = np


# ---------------------------------------------------------------- Magier
func _s_magier_0(dmg: float) -> void:
	_shoot("feuer", g.face * 190.0, dmg, false)
	g._play("hatch", -6.0, 1.5)


func _s_magier_1(dmg: float) -> void:
	g.vfx.add("fx_frostnova", g.player + Vector2(0, -10), Color(1, 1, 1, 1), 0.85)
	g._play("hatch", -4.0, 0.7)
	for t in targets():
		if (t[1] as Vector2).distance_to(g.player) < 70.0:
			hit(t, dmg, ((t[1] as Vector2) - g.player).normalized(), "")
			var obj: Dictionary = t[0]
			obj["flash"] = 0.4
			if str(t[2]) == "w":
				obj["hurt"] = 0.6


func _s_magier_2(dmg: float) -> void:
	var tp := aim_point(140.0)
	zones.append({"k": "meteor", "p": tp, "t": 0.0, "dmg": dmg, "end": 0.75})
	g._play("hatch", -6.0, 0.5)


# ---------------------------------------------------------------- Jäger
func _s_jaeger_0(dmg: float) -> void:
	for k in 5:
		var a := (float(k) - 2.0) * 0.2
		_shoot("pfeil", g.face.rotated(a) * 240.0, dmg, false)
	g._play("chop", -6.0, 1.8)


func _s_jaeger_1(dmg: float) -> void:
	_shoot("gift", g.face * 260.0, dmg, true)
	g._play("chop", -4.0, 1.6)


func _s_jaeger_2(dmg: float) -> void:
	var tp := aim_point(130.0)
	zones.append({"k": "regen", "p": tp, "t": 0.0, "dmg": dmg, "end": 2.2, "tick": 0.0})


# ---------------------------------------------------------------- Heiler
func _s_heiler_0(dmg: float) -> void:
	_shoot("licht", g.face * 170.0, dmg, false)
	g._play("powerup", -10.0, 1.8)


func _s_heiler_1(_dmg: float) -> void:
	var amt := 3 + int(g.hero.level) / 40
	g.hp = mini(int(g.hp_max), int(g.hp) + amt)
	g.vfx.add("fx_healring", g.player + Vector2(0, -12), Color(1, 1, 1, 1), 1.1)
	g._play("powerup", -6.0, 1.3)
	g._float_text("+%d Leben" % amt)
	var n: int = Coop.support_party("heal", amt, 140.0)
	if n > 0:
		g._say("Heilung: %d Mitspieler geheilt" % n)


func _s_heiler_2(_dmg: float) -> void:
	receive("segen", 20, cname())
	var n: int = Coop.support_party("segen", 20, 160.0)
	if n > 0:
		g._say("Segen auf %d Mitspieler gelegt" % n)


## Unterstützung von einem Heiler (auch von Mitspielern)
func receive(kind: String, val: int, from_name: String) -> void:
	if kind == "heal":
		g.hp = mini(int(g.hp_max), int(g.hp) + val)
		g.vfx.add("fx_healring", g.player + Vector2(0, -12), Color(1, 1, 1, 1), 1.1)
		g._float_text("+%d Leben (%s)" % [val, from_name])
	elif kind == "segen":
		g.buffs["power"] = maxf(float(g.buffs.get("power", 0.0)), float(val))
		g.eat_buff = maxf(float(g.eat_buff), float(val))
		g.vfx.add("fx_blessing", g.player + Vector2(0, -16), Color(1, 1, 1, 1), 0.6)
		g._play("powerup", -6.0, 1.1)
		g._float_text("Segen! (%s)" % from_name)


# ---------------------------------------------------------------- Geschosse und Flächen
func _shoot(k: String, v: Vector2, dmg: float, pierce: bool) -> void:
	proj.append({"k": k, "p": g.player + Vector2(0, -8) + v.normalized() * 8.0, "v": v, "t": 0.0, "dmg": dmg, "pierce": pierce, "hit": []})


func _update_proj(delta: float) -> void:
	if not fight_area():
		proj.clear()
		zones.clear()
		return
	var tl := targets()
	for i in range(proj.size() - 1, -1, -1):
		var p: Dictionary = proj[i]
		p["t"] = float(p["t"]) + delta
		var np: Vector2 = (p["p"] as Vector2) + (p["v"] as Vector2) * delta
		var dead := float(p["t"]) > 1.1
		var wall: bool = g.dungeon.blocked(np + Vector2(0, 8)) if g.dun else false
		p["p"] = np
		for t in tl:
			if (p["hit"] as Array).has(t[0]):
				continue
			if (t[1] as Vector2).distance_to(np) < 10.0:
				(p["hit"] as Array).append(t[0])
				var k: String = p["k"]
				if k == "feuer":
					hit_area(np, 34.0, float(p["dmg"]), "")
					g.vfx.add("gp_epic", np, Color(1, 1, 1, 1), 0.7)
					g._play("boom", -14.0, 1.3)
				else:
					hit(t, float(p["dmg"]), (p["v"] as Vector2).normalized(),
							{"pfeil": "gp_death", "gift": "fx_acid", "licht": "fx_lightburst"}[k], {"pfeil": 0.7, "gift": 0.9, "licht": 0.3}[k])
				if not bool(p["pierce"]):
					dead = true
					break
		if wall and not dead:
			dead = true
			if p["k"] == "feuer":
				g.vfx.add("gp_epic", np, Color(1, 1, 1, 1), 0.5)
		if dead:
			proj.remove_at(i)


func _update_zones(delta: float) -> void:
	for i in range(zones.size() - 1, -1, -1):
		var z: Dictionary = zones[i]
		z["t"] = float(z["t"]) + delta
		if z["k"] == "meteor":
			if float(z["t"]) >= float(z["end"]):
				g.vfx.add("eldenring", z["p"], Color(1, 0.85, 0.7, 1), 0.75)
				g._play("boom", -6.0, 0.7)
				g.hitstop = maxf(float(g.hitstop), 0.08)
				hit_area(z["p"], 50.0, float(z["dmg"]), "")
				zones.remove_at(i)
		else:
			z["tick"] = float(z["tick"]) - delta
			if float(z["tick"]) <= 0.0:
				z["tick"] = 0.3
				var c: Vector2 = (z["p"] as Vector2) + Vector2(randf_range(-26, 26), randf_range(-16, 16))
				g.vfx.add("fx_darkrain", c, Color(1, 1, 1, 1), 0.6)
				hit_area(z["p"], 44.0, float(z["dmg"]), "")
			if float(z["t"]) >= float(z["end"]):
				zones.remove_at(i)


func _draw() -> void:
	for p in proj:
		var pp: Vector2 = p["p"]
		var d: Vector2 = (p["v"] as Vector2).normalized()
		match str(p["k"]):
			"feuer":
				for k in 4:
					draw_circle(pp - d * float(k) * 4.0, 5.0 - float(k), Color(1.0, 0.5 + 0.1 * k, 0.15, 0.8 - 0.18 * k))
				draw_circle(pp, 2.5, Color(1, 0.95, 0.7))
			"licht":
				draw_circle(pp, 6.0 + sin(anim * 20.0), Color(1, 0.9, 0.5, 0.35))
				draw_circle(pp, 3.0, Color(1, 1, 0.85))
			_:
				var col := Color(0.55, 1.0, 0.4) if p["k"] == "gift" else Color(0.95, 0.88, 0.7)
				draw_line(pp - d * 10.0, pp, Color(0.55, 0.38, 0.22), 1.5)
				draw_line(pp - d * 3.0 + d.orthogonal() * 2.5, pp + d * 1.5, col, 1.5)
				draw_line(pp - d * 3.0 - d.orthogonal() * 2.5, pp + d * 1.5, col, 1.5)
				if p["k"] == "gift":
					draw_circle(pp - d * 6.0, 2.5, Color(0.5, 1.0, 0.3, 0.4))
	for z in zones:
		var c: Vector2 = z["p"]
		var f: float = float(z["t"]) / float(z["end"])
		if z["k"] == "meteor":
			draw_set_transform(c + Vector2(0, 6), 0.0, Vector2(1.0, 0.45))
			draw_circle(Vector2.ZERO, 50.0 * f, Color(1, 0.4, 0.15, 0.22))
			draw_arc(Vector2.ZERO, 50.0, 0.0, TAU, 40, Color(1, 0.55, 0.2, 0.7), 1.5)
			draw_set_transform_matrix(Transform2D.IDENTITY)
			var mp: Vector2 = c + Vector2(-60.0, -170.0) * (1.0 - f)
			for k in 5:
				draw_circle(mp - Vector2(-12.0, -34.0).normalized() * float(k) * 6.0, 9.0 - k * 1.5, Color(1.0, 0.45 + 0.1 * k, 0.1, 0.85 - 0.15 * k))
			draw_circle(mp, 4.0, Color(1, 0.95, 0.75))
		else:
			draw_set_transform(c + Vector2(0, 6), 0.0, Vector2(1.0, 0.45))
			draw_arc(Vector2.ZERO, 44.0, 0.0, TAU, 40, Color(0.85, 1.0, 0.6, 0.55), 1.5)
			draw_set_transform_matrix(Transform2D.IDENTITY)
			for k in 6:
				var ph := fmod(anim * 3.0 + float(k) * 0.37, 1.0)
				var ax: float = c.x + sin(float(k) * 2.3 + float(int(anim * 3.0 + float(k) * 0.37))) * 32.0
				var ay: float = c.y - 90.0 + ph * 90.0
				draw_line(Vector2(ax, ay - 8.0), Vector2(ax, ay), Color(0.95, 0.88, 0.7, 0.9), 1.2)
