extends RefCounted
## Monster zähmen: Beim Besiegen gibt es eine sehr kleine Chance, dass das Monster sich dir anschließt
## (normal 1 %, Elite 0,5 %, Hüter/Bosse 0,1 %). Jede Art kann man mehrmals zähmen: zwei gleiche Monster
## derselben Stufe verschmelzen am Altar im Monsterhof zu einer höheren Stufe (+1 bis +5).
## Jede Stufe macht die Fähigkeiten stärker, ab +2 und +4 kommt je eine neue dazu, bei +5 eine Meisterfähigkeit.
## Gezähmte Monster wohnen im Monsterhof auf dem Hof. Eins davon begleitet dich und hat eine Fähigkeit.

const CH_NORMAL := 0.01
const CH_ELITE := 0.005
const CH_BOSS := 0.001
const NO_TAME := ["toaster", "mine", "mimic", "deer", "bunny", "fox"]

## Fähigkeit: [Name, Beschreibung]
const PERKS := {
	"gaertner": ["Gärtner", "Gießt jeden Morgen 6 Felder für dich"],
	"wachstum": ["Grüner Daumen", "Pflanzen wachsen 15 % schneller"],
	"glueck": ["Glückspilz", "Besiegte Gegner lassen mehr Beute fallen"],
	"heiler": ["Heiler", "Heilt dich alle 30 Sekunden um ein Herz"],
	"tempo": ["Flink", "Du läufst 10 % schneller"],
	"kaempfer": ["Kämpfer", "Greift Gegner in deiner Nähe an"],
	"licht": ["Leuchte", "Mehr Licht in Höhlen und in der Gruft"],
	"riesen": ["Riesenwuchs", "Lässt über Nacht Riesengemüse wachsen (3x3 reife Kürbisse, Kohl oder Blumenkohl)"],
}
## Feste Fähigkeiten für bekannte Arten, sonst nach Namen verteilt
const KIND_PERK := {"rat": "tempo", "bat": "licht", "wolf": "kaempfer", "boar": "kaempfer", "bear": "kaempfer",
	"slime": "wachstum", "goblin": "glueck", "skeleton": "kaempfer", "worm": "licht", "fish": "gaertner",
	"ghost": "licht", "wasp": "gaertner", "imp": "glueck", "spider": "tempo", "kobold": "glueck", "octo": "gaertner",
	"wizard": "heiler", "eye": "licht", "maw": "kaempfer", "knight": "kaempfer", "frostguard": "heiler", "demon": "kaempfer",
	"skgold": "glueck", "skshield": "heiler", "bigfish": "gaertner"}
const PERK_CYCLE := ["gaertner", "wachstum", "glueck", "heiler", "tempo", "kaempfer", "licht"]
const MAX_LV := 5
## Meisterfähigkeit ab +5 (je nach Hauptfähigkeit): [Name, Beschreibung]
const ULTS := {
	"gaertner": ["Regenmacher", "Gießt jeden Morgen alle Felder auf dem Hof"],
	"wachstum": ["Erntesegen", "Pflanzen wachsen 50 % schneller, jede 4. Ernte doppelt"],
	"glueck": ["Goldregen", "Doppelte Beute von allen Gegnern"],
	"heiler": ["Phönix", "Rettet dich einmal pro Tag vor der Ohnmacht"],
	"tempo": ["Windläufer", "Du läufst 30 % schneller"],
	"kaempfer": ["Donnerschlag", "Alle 6 Sekunden eine Schockwelle gegen alle Gegner in der Nähe"],
	"licht": ["Sonnenträger", "Riesiges Licht, Gegner in deiner Nähe brennen"],
	"riesen": ["Titanenernte", "Riesengemüse wächst jede Nacht und bringt doppelt so viel"],
}

var g
var tamed: Array = []     # {"k": Art, "boss": bool, "name": Anzeigename, "perk": Fähigkeit}
var active := -1          # Index des Begleiters oder -1
var cp := Vector2.ZERO    # Weltposition des Begleiters
var cflip := false
var cmoving := false
var cph := 0.0
var atk_t := 0.0
var heal_t := 0.0
var joy := 0.0
var ult_t := 0.0
var phoenix_day := -1


func setup(game) -> void:
	g = game


func perk_of(kind: String, boss: bool) -> String:
	if boss and kind == "slime":
		return "riesen"
	if boss:
		return "kaempfer" if not KIND_PERK.has(kind) else str(KIND_PERK[kind])
	if KIND_PERK.has(kind):
		return str(KIND_PERK[kind])
	return str(PERK_CYCLE[absi(kind.hash()) % PERK_CYCLE.size()])


func lv_of(t: Dictionary) -> int:
	return int(t.get("lv", 0))


## Alle Fähigkeiten eines Monsters (Haupt, ab +2 zweite, ab +4 dritte)
func perks_of(t: Dictionary) -> Array:
	var main: String = t["perk"]
	var out: Array = [main]
	var lv := lv_of(t)
	var pool: Array = PERK_CYCLE.duplicate()
	pool.erase(main)
	var h := absi(str(t["k"]).hash())
	if lv >= 2:
		out.append(pool[h % pool.size()])
		pool.erase(out[1])
	if lv >= 4:
		out.append(pool[(h / 7) % pool.size()])
	return out


func label(t: Dictionary) -> String:
	var lv := lv_of(t)
	return str(t["name"]) + (" +%d" % lv if lv > 0 else "")


## Hat der Begleiter diese Fähigkeit?
func has(p: String) -> bool:
	if active < 0 or active >= tamed.size():
		return false
	return perks_of(tamed[active]).has(p)


## Meisterfähigkeit aktiv (+5)?
func ult(p: String) -> bool:
	return active >= 0 and active < tamed.size() and lv_of(tamed[active]) >= MAX_LV and str(tamed[active]["perk"]) == p


## Stärke: 1.0 auf Stufe 0, +25 % je Stufe
func pw() -> float:
	if active < 0 or active >= tamed.size():
		return 0.0
	return 1.0 + 0.25 * float(lv_of(tamed[active]))


## Paar für den Verschmelzungs-Altar: [Index a, Index b] mit gleicher Art, Boss-Variante und Stufe (höchste zuerst)
func fuse_pair() -> Array:
	var best: Array = []
	var best_lv := -1
	for a in tamed.size():
		for b in range(a + 1, tamed.size()):
			var ta: Dictionary = tamed[a]
			var tb: Dictionary = tamed[b]
			if str(ta["k"]) == str(tb["k"]) and bool(ta["boss"]) == bool(tb["boss"]) and lv_of(ta) == lv_of(tb) and lv_of(ta) < MAX_LV:
				if lv_of(ta) > best_lv:
					best_lv = lv_of(ta)
					best = [a, b]
	return best


## Verschmilzt zwei Monster: a steigt eine Stufe auf, b verschwindet. Gibt das neue Monster zurück.
func fuse() -> Dictionary:
	var pr := fuse_pair()
	if pr.is_empty():
		return {}
	var a: int = pr[0]
	var b: int = pr[1]
	var was_active := active == a or active == b
	tamed[a]["lv"] = lv_of(tamed[a]) + 1
	var res: Dictionary = tamed[a]
	tamed.remove_at(b)
	if active == b:
		active = a
	elif active > b:
		active -= 1
	if was_active:
		active = tamed.find(res)
	g._stat_add("verschmolzen", 1)
	return res


func owns(kind: String, boss: bool) -> bool:
	for t in tamed:
		if str(t["k"]) == kind and bool(t["boss"]) == boss:
			return true
	return false


func perk() -> String:
	if active < 0 or active >= tamed.size():
		return ""
	return str(tamed[active]["perk"])


func strong() -> bool:
	return active >= 0 and active < tamed.size() and bool(tamed[active]["boss"])


## Wird beim Besiegen eines Gegners aufgerufen. Gibt true zurück, wenn das Monster gezähmt wurde.
func roll(e: Dictionary, boss_name: String = "") -> bool:
	var kind: String = e["kind"]
	var info: Dictionary = g.dungeon.KINDS[kind]
	if NO_TAME.has(kind) or info.has("turret") or info.has("peaceful"):
		return false
	var boss: bool = bool(e["boss"])
	var ch := CH_BOSS if boss else (CH_ELITE if e.get("elite", false) else CH_NORMAL)
	if g.admin_on and OS.get_environment("TAME_ALWAYS") != "":
		ch = 1.0
	if randf() >= ch:
		return false
	var nm: String = str(info["name"])
	if boss:
		nm = boss_name if boss_name != "" else "Hüter " + nm
	var pk := perk_of(kind, boss)
	tamed.append({"k": kind, "boss": boss, "name": nm, "perk": pk, "lv": 0})
	var pos: Vector2 = e["p"]
	if active < 0:
		active = tamed.size() - 1
		cp = pos
	var dup := 0
	for t2 in tamed:
		if str(t2["k"]) == kind and bool(t2["boss"]) == boss and lv_of(t2) == 0:
			dup += 1
	if dup >= 2:
		g._say("%s wurde gezähmt! Du hast jetzt zwei davon - am Altar im Monsterhof zu +1 verschmelzen." % nm)
	else:
		g._say("%s wurde gezähmt! Fähigkeit: %s. Es wohnt jetzt im Monsterhof auf deinem Hof." % [nm, PERKS[pk][0]])
	g._play("cz_gift_love", 0.0, 0.9)
	g._play("powerup", -6.0, 1.2)
	g.vfx.add("gp_crown", pos + Vector2(0, -24), Color(1, 1, 1, 1), 0.7)
	g._burst(pos + Vector2(0, -10), "sparkle")
	g._ring(pos + Vector2(0, -6), Color(1.0, 0.6, 0.8), 0.7, 4.0, 34.0)
	g.dungeon.pops.append({"p": pos + Vector2(0.0, -40.0), "text": "Gezähmt!", "t": 0.0, "col": Color(1.0, 0.6, 0.85)})
	g._stat_add("gezaehmt_monster", 1)
	g.ensure_ranch_gate()
	return true


func set_active(n: int) -> void:
	active = n
	cp = g.player + Vector2(-14, 4)
	joy = 1.5


# ---------------------------------------------------------------- Begleiter

func visible_here() -> bool:
	return active >= 0 and active < tamed.size() and not g.indoor and not g.riding and g.area != "ranch_none"


func update(delta: float) -> void:
	if active < 0 or active >= tamed.size():
		return
	cph += delta
	joy = maxf(0.0, joy - delta)
	var back: Vector2 = g.face if g.face != Vector2.ZERO else Vector2.DOWN
	var target: Vector2 = g.player - back.normalized() * 18.0 + Vector2(0, 2)
	var d := cp.distance_to(target)
	if d > 260.0:
		cp = target
	if d > 6.0:
		var sp := 70.0 + maxf(0.0, d - 30.0) * 2.5
		var np := cp.move_toward(target, sp * delta)
		if absf(np.x - cp.x) > 0.05:
			cflip = np.x < cp.x
		cp = np
		cmoving = true
	else:
		cmoving = false
	var pk := perk()
	if has("heiler"):
		heal_t += delta
		if heal_t >= 30.0 / pw():
			heal_t = 0.0
			if g.hp < g.hp_max:
				g.heal(1)
				g._burst(g.player + Vector2(0, -16), "sparkle")
				joy = 1.0
	if g.dun and (ult("kaempfer") or ult("licht")):
		ult_t -= delta
		if ult_t <= 0.0:
			ult_t = 6.0 if ult("kaempfer") else 1.0
			var hit_any := false
			for e in g.dungeon.enemies:
				if e["st"] == "dead" or g.dungeon.KINDS[e["kind"]].has("peaceful"):
					continue
				var ep: Vector2 = e["p"]
				if ult("kaempfer") and ep.distance_to(g.player) < 110.0:
					g.dungeon._damage_enemy(e, roundf(4.0 + float(g.dungeon.depth) * 0.4), (ep - g.player).normalized())
					hit_any = true
				elif ult("licht") and ep.distance_to(g.player) < 60.0:
					g.dungeon._damage_enemy(e, 1.0, (ep - g.player).normalized(), true)
					g._puff(ep + Vector2(0, -10), Color(1.0, 0.8, 0.3), Vector2(0, -20), 0.4, 1.5, -2.0)
			if hit_any:
				g._ring(g.player + Vector2(0, -6), Color(0.75, 0.85, 1.0), 0.5, 4.0, 110.0)
				g._ring(g.player + Vector2(0, -6), Color(1.0, 1.0, 1.0), 0.35, 2.0, 70.0)
				g._play("thunder", -6.0, 1.3)
				g.shake_t = maxf(g.shake_t, 0.2)
				joy = 1.0
	if g.dun and (has("kaempfer") or strong()):
		atk_t -= delta
		if atk_t <= 0.0:
			var best: Dictionary = {}
			var bd := 70.0
			for e in g.dungeon.enemies:
				if e["st"] == "dead" or g.dungeon.KINDS[e["kind"]].has("peaceful"):
					continue
				var ed: float = (e["p"] as Vector2).distance_to(cp)
				if ed < bd:
					bd = ed
					best = e
			if not best.is_empty():
				var dmg := (1.0 + float(g.dungeon.depth) * 0.08) * pw()
				if strong():
					dmg *= 2.0
				var dir: Vector2 = ((best["p"] as Vector2) - cp).normalized()
				cp += dir * 6.0
				cflip = dir.x < 0.0
				g.dungeon._damage_enemy(best, roundf(dmg), dir)
				g._ring(best["p"] + Vector2(0, -8), Color(1.0, 0.75, 0.45), 0.35, 2.0, 12.0)
				atk_t = (1.2 if has("kaempfer") else 2.0) / (0.8 + 0.2 * pw())
			else:
				atk_t = 0.3


## Ein Monster zeichnen (Begleiter oder im Monsterhof)
func draw_monster(c: CanvasItem, kind: String, boss: bool, p: Vector2, flip: bool, moving: bool, ph: float, glow: float = 0.0, lv: int = 0) -> void:
	var info: Dictionary = g.dungeon.KINDS[kind]
	var an := "walk" if moving else "idle"
	var key := "%s_%s" % [kind, an]
	if not g.dungeon.tex.has(key):
		key = "%s_idle" % kind
	if not g.dungeon.tex.has(key):
		return
	var tx: Texture2D = g.dungeon.tex[key]
	var fw: int = info["fw"]
	var fh: int = info["fh"]
	var frames := maxi(1, int(tx.get_width() / fw))
	var f := int(ph * float(g.dungeon.ANIM_FPS[an])) % frames
	var sc := (1.25 if boss else 1.0) * float(info["ds"]) * (1.0 + 0.04 * float(lv))
	var lift: float = float(info["lift"])
	c.draw_set_transform(p, 0.0, Vector2(1.0, 0.4))
	c.draw_circle(Vector2.ZERO, 6.0 * (1.4 if boss else 1.0), Color(0, 0, 0, 0.28))
	if glow > 0.0 or boss or lv > 0:
		var gp := 0.6 + 0.4 * sin(ph * 3.0)
		var rc := Color(1.0, 0.8, 0.35) if lv < MAX_LV else Color(1.0, 0.5, 0.95)
		c.draw_arc(Vector2.ZERO, 10.0 * (1.4 if boss else 1.0), 0.0, TAU, 20, Color(rc.r, rc.g, rc.b, (0.35 + glow * 0.4 + 0.08 * float(lv)) * gp), 1.0 + float(lv) * 0.3)
	var dp := p
	if lift > 0.0:
		dp.y -= (lift + sin(ph * 6.0) * 2.0) * (1.25 if boss else 1.0)
	var fc := (-1.0 if flip else 1.0) * (-1.0 if info.has("flip") else 1.0)
	var bob := 0.0
	if joy > 0.0 and glow > 0.0:
		bob = -absf(sin(ph * 12.0)) * 3.0
	c.draw_set_transform(dp + Vector2(0, bob), 0.0, Vector2(fc * sc, sc))
	c.draw_texture_rect_region(tx, Rect2(-Vector2(float(info["ax"]), float(info["ay"])), Vector2(fw, fh)), Rect2(f * fw, 0, fw, fh))
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## Stufen-Sterne über dem Monster (+1 bis +5)
func draw_stars(c: CanvasItem, p: Vector2, lv: int, ph: float) -> void:
	if lv <= 0:
		return
	var w := float(lv) * 5.0
	for k in lv:
		var sp := p + Vector2(-w * 0.5 + float(k) * 5.0 + 2.0, sin(ph * 3.0 + float(k)) * 0.8)
		var col := Color(1.0, 0.85, 0.3) if lv < MAX_LV else Color(1.0, 0.5, 0.95)
		c.draw_rect(Rect2(sp + Vector2(-1, 0), Vector2(3, 1)), col)
		c.draw_rect(Rect2(sp + Vector2(0, -1), Vector2(1, 3)), col)
	if lv >= MAX_LV:
		c.draw_circle(p + Vector2(0, 1), 9.0, Color(1.0, 0.5, 0.95, 0.12 + 0.06 * sin(ph * 4.0)))


func draw_comp() -> void:
	if active < 0 or active >= tamed.size():
		return
	var t: Dictionary = tamed[active]
	draw_monster(g, str(t["k"]), bool(t["boss"]), cp, cflip, cmoving, cph, 1.0, lv_of(t))
	draw_stars(g, cp + Vector2(0, -34 if not bool(t["boss"]) else -42), lv_of(t), cph)
	if joy > 0.0 and g.folk != null:
		var ef := int(cph * 6.0) % 3
		g.draw_texture_rect_region(g.folk.emote_tex, Rect2(cp + Vector2(-7, -44), Vector2(14, 14)), Rect2((24 + ef) * 32, 0, 32, 32))


func save() -> Dictionary:
	return {"list": tamed, "active": active, "phoenix": phoenix_day}


func load_from(d: Dictionary) -> void:
	tamed = []
	for t in d.get("list", []):
		if g.dungeon.KINDS.has(str(t["k"])):
			tamed.append({"k": str(t["k"]), "boss": bool(t["boss"]), "name": str(t["name"]), "perk": str(t["perk"]), "lv": int(t.get("lv", 0))})
	active = int(d.get("active", -1))
	phoenix_day = int(d.get("phoenix", -1))
	if active >= tamed.size():
		active = -1
	cp = g.player
