extends RefCounted
## Held: Erfahrung, Stufen, Werte (Stärke, Abwehr, Leben, Magie), Rüstung (Helm, Brust, Stiefel, Schild),
## Blocken und eingelagerte Waffen (Waffenständer).

var g

const STATS := {
	"str": {"name": "Stärke", "desc": "+5 % Waffenschaden je Punkt", "col": Color(1.0, 0.5, 0.4)},
	"def": {"name": "Abwehr", "desc": "+1 Rüstung je Punkt", "col": Color(0.55, 0.8, 1.0)},
	"vit": {"name": "Leben", "desc": "+1 halbes Herz je Punkt", "col": Color(1.0, 0.4, 0.55)},
	"mag": {"name": "Magie", "desc": "+10 Energie, +6 % Zauber", "col": Color(0.75, 0.6, 1.0)},
}
const STAT_ORDER := ["str", "def", "vit", "mag"]
const SLOTS := ["helm", "brust", "stiefel", "schild"]
const SLOT_NAMES := {"helm": "Helm", "brust": "Brustpanzer", "stiefel": "Stiefel", "schild": "Schild"}
## id: [Slot, Name, Rüstung/Blockkraft, Münzen, Juwelen, Farbe]
var ARMOR := {
	"helm_leder": ["helm", "Lederkappe", 1, 60, 0, Color(0.6, 0.4, 0.25)],
	"brust_leder": ["brust", "Lederwams", 1, 90, 0, Color(0.6, 0.4, 0.25)],
	"stiefel_leder": ["stiefel", "Lederstiefel", 1, 50, 0, Color(0.6, 0.4, 0.25)],
	"helm_eisen": ["helm", "Eisenhaube", 2, 160, 0, Color(0.7, 0.74, 0.8)],
	"brust_eisen": ["brust", "Kettenhemd", 2, 230, 0, Color(0.7, 0.74, 0.8)],
	"stiefel_eisen": ["stiefel", "Eisenstiefel", 2, 130, 0, Color(0.7, 0.74, 0.8)],
	"helm_ritter": ["helm", "Ritterhelm", 3, 360, 2, Color(0.85, 0.88, 0.95)],
	"brust_ritter": ["brust", "Plattenpanzer", 4, 520, 3, Color(0.85, 0.88, 0.95)],
	"stiefel_ritter": ["stiefel", "Plattenstiefel", 3, 300, 2, Color(0.85, 0.88, 0.95)],
	"helm_gold": ["helm", "Sonnenkrone", 5, 800, 6, Color(1.0, 0.8, 0.3)],
	"brust_gold": ["brust", "Sonnenpanzer", 6, 1100, 8, Color(1.0, 0.8, 0.3)],
	"stiefel_gold": ["stiefel", "Sonnenstiefel", 5, 700, 6, Color(1.0, 0.8, 0.3)],
	# Schilde: Wert = Prozent geblockter Schaden
	"schild_holz": ["schild", "Holzschild", 65, 80, 0, Color(0.65, 0.45, 0.25)],
	"schild_eisen": ["schild", "Eisenschild", 78, 260, 1, Color(0.75, 0.8, 0.88)],
	"schild_glut": ["schild", "Glutschild", 85, 600, 4, Color(1.0, 0.5, 0.3)],
	"schild_rune": ["schild", "Runenschild", 92, 900, 7, Color(0.5, 1.0, 0.7)],
	# Imkerkleidung: kein Schutz im Kampf, aber Bienen stechen nicht und es gibt mehr Honig
	"helm_imker": ["helm", "Imkerhut", 0, 90, 0, Color(0.96, 0.94, 0.84)],
	"brust_imker": ["brust", "Imkeranzug", 0, 160, 0, Color(0.97, 0.96, 0.9)],
}
var ARMOR_ORDER := ["helm_leder", "brust_leder", "stiefel_leder", "schild_holz", "helm_eisen", "brust_eisen", "stiefel_eisen",
	"schild_eisen", "helm_ritter", "brust_ritter", "stiefel_ritter", "schild_glut", "helm_gold", "brust_gold", "stiefel_gold", "schild_rune", "helm_imker", "brust_imker"]
const MAX_ACTIVE := 9

var xp := 0
var level := 1
var points := 0
var stats := {"str": 0, "def": 0, "vit": 0, "mag": 0}
var owned: Array = []
var equip := {"helm": "", "brust": "", "stiefel": "", "schild": ""}
var stored: Array = []        # Waffen im Waffenständer
var blocking := false
var block_dir := Vector2.RIGHT   # Blockrichtung: folgt frei der Maus (oder dem Stick), nicht nur 4 Richtungen
var block_t := 0.0            # wie lange schon geblockt (Perfekter Block am Anfang)
var block_fx := 0.0
var _dmg_acc := 0.0


func setup(game) -> void:
	g = game
	var it = game.ItemsScript
	for aid in it.ARMOR_NEW_ORDER:
		if not ARMOR.has(aid):
			ARMOR[aid] = it.ARMOR_DEFS[aid]
			ARMOR_ORDER.append(aid)


const MAX_LEVEL := 200


## Erfahrung bis zur nächsten Stufe: anfangs schnell, oben sehr langsam (wie in Rappelz, Stufe 200 ist das Ende)
func xp_need() -> int:
	return 30 + 8 * level * level


func gain_xp(n: int) -> void:
	if n <= 0:
		return
	if float(g.buffs.get("xp", 0.0)) > 0.0:
		n = int(roundf(float(n) * 1.5))
	if g.gear != null and g.gear.perk("xp") > 0.0:
		n = int(roundf(float(n) * (1.0 + g.gear.perk("xp"))))
	if level >= MAX_LEVEL:
		return
	xp += n
	g.hud.floater(g.player + Vector2(0, -26), "+%d EP" % n, Color(0.6, 0.9, 1.0))
	while xp >= xp_need() and level < MAX_LEVEL:
		xp -= xp_need()
		level += 1
		points += 3
		g.hp_max += 1
		g.hp = g.hp_max
		g.play_jingle("victory")
		g._play("levelup", -6.0)
		g.fxe("level_up", g.player, 0.9)
		g._say("Stufe %d! Du hast 3 Punkte zum Verteilen (Inventar -> Held)" % level)
		g._check_achievements()


func add_stat(k: String) -> void:
	if points <= 0:
		g._play("nope", -8.0)
		return
	points -= 1
	stats[k] = int(stats[k]) + 1
	if k == "vit":
		g.hp_max += 1
		g.hp += 1
	g._play("select", -4.0, 1.3)


func dmg_mult() -> float:
	var m := (1.0 + 0.05 * float(int(stats["str"]))) * (1.0 + 0.02 * float(level - 1))
	if float(g.buffs.get("power", 0.0)) > 0.0:
		m *= 1.25
	return m


func mana_max() -> float:
	return 100.0 + 10.0 * float(int(stats["mag"])) + (g.gear.mana_bonus() if g.gear != null else 0.0) + (g.klassen.mana_bonus() if g.klassen != null else 0.0)


func armor() -> int:
	var a: int = int(stats["def"]) + (int(g.gear.armor_bonus()) if g.gear != null else 0)
	if g.klassen != null:
		a += int(g.klassen.armor_bonus())
	for s in ["helm", "brust", "stiefel"]:
		var id: String = equip[s]
		if id != "":
			a += int(ARMOR[id][2])
	return a


func block_power() -> float:
	var id: String = equip["schild"]
	return 0.5 if id == "" else minf(0.98, float(ARMOR[id][2]) / 100.0 + (g.gear.block_bonus() if g.gear != null else 0.0) + (g.klassen.block_bonus() if g.klassen != null else 0.0))


## Schaden nach Rüstung und Blocken. Gibt die tatsächlichen halben Herzen zurück.
func reduce(dmg: int, from: Vector2) -> int:
	var d := float(dmg)
	if blocking:
		var to_enemy: Vector2 = (from - (g.player as Vector2)).normalized()
		if to_enemy.dot(block_dir) > 0.25:
			if block_t < 0.25:
				g._say("Perfekter Block!")
				g._play("stone", -2.0, 1.8)
				block_fx = 0.4
				g.mana = minf(mana_max(), g.mana + 8.0)
				if g.dun:
					g.dungeon.stagger_near(g.player + block_dir * 14.0)
				return 0
			d *= 1.0 - block_power()
			g.mana = maxf(0.0, g.mana - 6.0)
			block_fx = 0.25
			g._play("stone", -4.0, 1.4)
	var red := minf(0.65, float(armor()) * 0.035)
	d *= 1.0 - red
	_dmg_acc += d
	var out := int(floorf(_dmg_acc))
	_dmg_acc -= float(out)
	return out


func update(delta: float) -> void:
	block_fx = maxf(0.0, block_fx - delta)
	var fight: bool = g.dun or (g.area == "wild" and not g.wildnis.build_on)
	var want: bool = fight and not g.menu_open and (Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) \
			or Input.is_physical_key_pressed(KEY_CTRL) or Input.get_joy_axis(0, JOY_AXIS_TRIGGER_LEFT) > 0.5) and g.mana > 1.0
	if g.demo_block != Vector2.ZERO:
		want = true
	if want and not blocking:
		block_t = 0.0
	blocking = want
	if blocking:
		block_t += delta
		var d := Vector2.ZERO
		if g.pad_mode:
			d = Vector2(Input.get_joy_axis(0, JOY_AXIS_RIGHT_X), Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y))
			if d.length() < 0.3:
				d = Vector2(Input.get_joy_axis(0, JOY_AXIS_LEFT_X), Input.get_joy_axis(0, JOY_AXIS_LEFT_Y))
			if d.length() < 0.3:
				d = g.face
		else:
			d = g.get_global_mouse_position() - (g.player + Vector2(0.0, -10.0))
		if g.demo_block != Vector2.ZERO:
			d = g.demo_block
		if d.length() > 2.0:
			block_dir = block_dir.slerp(d.normalized(), minf(1.0, delta * 25.0)).normalized()
			if absf(block_dir.x) > 0.2:
				g.face_left = block_dir.x < 0.0


func buy(id: String) -> void:
	if not owned.has(id):
		owned.append(id)
	wear(id)


## Farben der angelegten Rüstung für die Figur (Helm, Brust, Stiefel)
func armor_cols() -> Array:
	var out: Array = []
	for sl in ["helm", "brust", "stiefel"]:
		var id: String = str(equip.get(sl, ""))
		out.append(ARMOR[id][5] if id != "" and ARMOR.has(id) else null)
	return out


func wear(id: String) -> void:
	var slot: String = ARMOR[id][0]
	equip[slot] = id
	g._apply_look(true)
	g._say("%s angelegt" % ARMOR[id][1])
	g._play("stone", -6.0, 1.3)


func take_off(slot: String) -> void:
	equip[slot] = ""
	g._apply_look(true)


# ---------------------------------------------------------------- Waffen einlagern / sortieren

func store_weapon(wid: String) -> void:
	if g.weapons.size() <= 1 or not g.weapons.has(wid):
		g._say("Eine Waffe musst du behalten")
		return
	g.weapons.erase(wid)
	stored.append(wid)
	if g.weapon == wid:
		g.weapon = str(g.weapons[0])
	g._say("%s im Waffenständer verstaut" % g.WEAPONS[wid]["name"])


func take_weapon(wid: String) -> void:
	if g.weapons.size() >= MAX_ACTIVE:
		g._say("Die Waffenleiste ist voll (max. %d) - erst eine verstauen" % MAX_ACTIVE)
		return
	stored.erase(wid)
	g.weapons.append(wid)
	g._say("%s ist wieder in der Leiste" % g.WEAPONS[wid]["name"])


func move_weapon(wid: String, dir: int) -> void:
	var i: int = g.weapons.find(wid)
	var j := i + dir
	if i < 0 or j < 0 or j >= g.weapons.size():
		return
	g.weapons[i] = g.weapons[j]
	g.weapons[j] = wid
	g._play("select", -8.0)


## Waffe per Ziehen an eine bestimmte Stelle der Leiste setzen.
func move_weapon_to(wid: String, j: int) -> void:
	var i: int = g.weapons.find(wid)
	if i < 0:
		return
	j = clampi(j, 0, g.weapons.size() - 1)
	if i == j:
		return
	g.weapons.remove_at(i)
	g.weapons.insert(j, wid)
	g._play("select", -8.0)


# ---------------------------------------------------------------- Zeichnen (Rüstung am Helden, Schild beim Blocken)

func draw_on_player(p: Vector2, face_left: bool, poff: Vector2) -> void:
	var fl := -1.0 if face_left else 1.0
	var base := p + poff
	# Helm, Brustpanzer und Stiefel färben die Spielfigur selbst (Looks.armor), hier nur noch der Schild
	if str(equip["helm"]) == "helm_imker":
		# breite Krempe und Schleiernetz vor dem Gesicht
		var ip := base + Vector2(fl * 0.5, -22.0)
		g.draw_rect(Rect2(ip + Vector2(-7, 0), Vector2(14, 2)), Color(0.93, 0.9, 0.78))
		g.draw_rect(Rect2(ip + Vector2(-7, 1), Vector2(14, 1)), Color(0.7, 0.66, 0.55))
		g.draw_rect(Rect2(ip + Vector2(-5, 2), Vector2(10, 6)), Color(0.15, 0.15, 0.18, 0.35))
		for k in 4:
			g.draw_rect(Rect2(ip + Vector2(-5 + k * 3, 2), Vector2(1, 6)), Color(0.1, 0.1, 0.12, 0.35))
	if str(equip["helm"]).ends_with("gold"):
		var hp := base + Vector2(fl * 0.5, -24.0)
		for k in 3:
			g.draw_rect(Rect2(hp + Vector2(-3 + k * 2.5, -3), Vector2(1, 2)), Color(1.0, 0.9, 0.4))
	if blocking or block_fx > 0.0:
		var sh: String = equip["schild"]
		var scol := Color(0.65, 0.45, 0.25) if sh == "" else (ARMOR[sh][5] as Color)
		var bd: Vector2 = block_dir
		var ctr: Vector2 = base + Vector2(0, -10)
		var ang: float = atan2(bd.y, bd.x)
		# schwacher Ring rundum, kräftiger Schildbogen in Blickrichtung der Maus
		g.draw_arc(ctr, 12.0, 0.0, TAU, 32, Color(1, 1, 1, 0.12), 1.0, true)
		g.draw_arc(ctr, 12.0, ang - 0.95, ang + 0.95, 16, Color(scol.r, scol.g, scol.b, 0.95), 3.0, true)
		g.draw_arc(ctr, 14.0, ang - 0.85, ang + 0.85, 16, Color(1, 1, 1, 0.4 + block_fx), 1.0, true)
		var tip: Vector2 = ctr + bd * 16.5
		g.draw_colored_polygon(PackedVector2Array([tip + bd * 3.0, tip + bd.orthogonal() * 2.5, tip - bd.orthogonal() * 2.5]), Color(1, 1, 1, 0.8))
		if block_fx > 0.0:
			g.draw_circle(ctr + bd * 9.0, 6.0 + block_fx * 20.0, Color(0.7, 0.95, 1.0, block_fx))


# ---------------------------------------------------------------- Speichern

func save() -> Dictionary:
	return {"xp": xp, "level": level, "points": points, "stats": stats, "owned": owned, "equip": equip, "stored": stored}


func load_state(d: Dictionary) -> void:
	xp = int(d.get("xp", 0))
	level = int(d.get("level", 1))
	points = int(d.get("points", 0))
	var sd: Dictionary = d.get("stats", {})
	for k in STAT_ORDER:
		stats[k] = int(sd.get(k, 0))
	owned = []
	for o in d.get("owned", []):
		if ARMOR.has(str(o)):
			owned.append(str(o))
	var ed: Dictionary = d.get("equip", {})
	for s in SLOTS:
		var v := str(ed.get(s, ""))
		equip[s] = v if ARMOR.has(v) else ""
	stored = []
	for w in d.get("stored", []):
		if g.WEAPONS.has(str(w)):
			stored.append(str(w))
