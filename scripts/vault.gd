extends RefCounted
## Unendliche Lagertruhe im Haus: Reiter Waffen / Werkzeug / Essen / Rüstung / Sonstiges.
## Beim Einlagern landet jedes Ding von selbst im passenden Reiter.
## Schlüssel: "w:<Waffe>", "a:<Rüstung>", "g:<Gerät>" (Wert = Stufe), "f:<Ernte>", "o:<Sammelgut>", "d:<Gericht>",
## "p:<Trank>", "s:<Samen>", "m:<Material>" (holz, stein, juwel, perle)

var g
var items := {}        # Lager: Schlüssel -> Anzahl (bzw. Stufe bei Geräten)
var tab := 0
var sel := 0
var pack_sel := 0

const TABS := ["Waffen", "Werkzeug", "Essen", "Rüstung", "Sonstiges"]
const MAT_NAMES := {"holz": "Holz", "stein": "Stein", "juwel": "Juwel", "perle": "Perle"}
const ODD_FORAGE := ["juwel", "perle"]
const FORAGE_ICON := {"kaese": "kaese_gouda", "frischei": "ei", "brotlaib": "brot", "stiefel": "stiefel_leder"}


func setup(game) -> void:
	g = game


## Reiter eines Schlüssels
func cat_of(key: String) -> int:
	match key.substr(0, 1):
		"w":
			return 0
		"g":
			return 1
		"m":
			return 4 if key == "m:perle" or key == "m:juwel" else 1
		"f", "d", "p":
			return 2
		"o":
			if key.substr(2).begins_with("erz_"):
				return 1
			return 4 if ODD_FORAGE.has(key.substr(2)) else 2
		"a":
			return 3
	return 4


func name_of(key: String) -> String:
	var id := key.substr(2)
	match key.substr(0, 1):
		"w":
			return str(g.WEAPONS[id]["name"])
		"a":
			return str(g.hero.ARMOR[id][1])
		"g":
			return str(g.ItemsScript.GADGETS[id]["name"])
		"f", "s":
			return str(g.CROPS[id]["name"]) + ("-Samen" if key.begins_with("s:") else "")
		"d":
			for r in g.RECIPES:
				if r["id"] == id:
					return str(r["name"])
		"p":
			return str(g.POTIONS[id]["name"])
		"o":
			return g.forage_name(id)
		"m":
			return str(MAT_NAMES.get(id, id))
	return id


## Symbol als Text für hud._vicon
func icon_of(key: String) -> String:
	var id := key.substr(2)
	match key.substr(0, 1):
		"w":
			return "wp:%d" % int(g.WEAPONS[id]["icon"])
		"a":
			return "item:" + id
		"g":
			return "item:gad_" + id
		"f", "s":
			return "crop:" + id
		"d":
			for r in g.RECIPES:
				if r["id"] == id:
					return "food:" + str(r["icon"])
		"p":
			return "potion:" + id
		"o":
			return "item:" + str(FORAGE_ICON.get(id, id))
		"m":
			return {"holz": "ui2:res_wood", "stein": "ui2:res_stone"}.get(id, "item:" + id)
	return ""


## Seltenheit (0-3) für die Rahmenfarbe
func rar_of(key: String) -> int:
	var id := key.substr(2)
	match key.substr(0, 1):
		"w":
			return int(g.WEAPONS[id].get("rar", int(g.WEAPONS[id].get("tier", 0))))
		"a":
			return int(g.ItemsScript.ARMOR_RAR.get(id, 0))
		"g":
			return int(g.ItemsScript.GADGETS[id]["rar"])
		"o":
			if g.ItemsScript.ORES.has(id):
				return int(g.ItemsScript.ORES[id][1]) - 1
	return 0


## Wie viel liegt im Rucksack (einlagerbar)?
func pack_count(key: String) -> int:
	var id := key.substr(2)
	match key.substr(0, 1):
		"w":
			if g.weapons.size() + g.hero.stored.size() <= 1:
				return 0
			var have: int = g.weapons.count(id) + g.hero.stored.count(id)
			if id == g.weapon:
				have -= 1
			return maxi(0, have)
		"a":
			if g.hero.owned.has(id) and g.hero.equip[g.hero.ARMOR[id][0]] != id:
				return 1
			return 0
		"g":
			return 1 if g.gadgets.has(id) else 0
		"f":
			return int(g.harvest_inv.get(id, 0))
		"s":
			return int(g.seeds.get(id, 0))
		"d":
			return int(g.dishes.get(id, 0))
		"p":
			return int(g.potions.get(id, 0))
		"o":
			return int(g.forage.get(id, 0))
		"m":
			match id:
				"holz":
					return g.wood
				"stein":
					return g.stone
				"juwel":
					return int(g.forage["juwel"])
				"perle":
					return int(g.forage["perle"])
	return 0


func _take(key: String, n: int) -> int:
	var id := key.substr(2)
	var have := pack_count(key)
	n = mini(n, have)
	if n <= 0:
		return 0
	match key.substr(0, 1):
		"w":
			for k in n:
				if g.hero.stored.has(id):
					g.hero.stored.erase(id)
				else:
					var idx: int = g.weapons.find(id)
					if idx >= 0:
						g.weapons.remove_at(idx)
		"a":
			g.hero.owned.erase(id)
		"g":
			items[key] = int(g.gadgets[id])
			g.gadgets.erase(id)
			return 1
		"f":
			g.harvest_inv[id] = int(g.harvest_inv[id]) - n
		"s":
			g.seeds[id] = int(g.seeds[id]) - n
		"d":
			g.dishes[id] = int(g.dishes[id]) - n
		"p":
			g.potions[id] = int(g.potions[id]) - n
		"o":
			g.forage[id] = int(g.forage[id]) - n
		"m":
			match id:
				"holz":
					g.wood -= n
				"stein":
					g.stone -= n
				"juwel":
					g.forage["juwel"] = int(g.forage["juwel"]) - n
				"perle":
					g.forage["perle"] = int(g.forage["perle"]) - n
	items[key] = int(items.get(key, 0)) + n
	return n


## Einlagern: n Stück aus dem Rucksack in die Truhe
func deposit(key: String, n: int = 1) -> int:
	var got := _take(key, n)
	if got > 0:
		if g.weapon != "" and not g.weapons.has(g.weapon):
			g.weapon = str(g.weapons[0])
		g._play("select", -6.0)
	return got


## Herausnehmen: n Stück aus der Truhe in den Rucksack
func withdraw(key: String, n: int = 1) -> int:
	var have: int = int(items.get(key, 0))
	n = mini(n, have)
	if n <= 0:
		return 0
	var id := key.substr(2)
	match key.substr(0, 1):
		"w":
			for k in n:
				if g.weapons.size() < g.hero.MAX_ACTIVE:
					g.weapons.append(id)
				else:
					g.hero.stored.append(id)
		"a":
			if not g.hero.owned.has(id):
				g.hero.owned.append(id)
		"g":
			g.gadgets[id] = have
			items.erase(key)
			g._play("select", -6.0)
			return 1
		"f":
			g.harvest_inv[id] = int(g.harvest_inv[id]) + n
		"s":
			g.seeds[id] = int(g.seeds[id]) + n
		"d":
			g.dishes[id] = int(g.dishes[id]) + n
		"p":
			g.potions[id] = int(g.potions[id]) + n
		"o":
			g.forage[id] = int(g.forage[id]) + n
		"m":
			match id:
				"holz":
					g.wood += n
				"stein":
					g.stone += n
				"juwel":
					g.forage["juwel"] = int(g.forage["juwel"]) + n
				"perle":
					g.forage["perle"] = int(g.forage["perle"]) + n
	items[key] = have - n
	if int(items[key]) <= 0:
		items.erase(key)
	g._play("select", -6.0)
	return n


## Alle möglichen Schlüssel im Rucksack
func _all_keys() -> Array:
	var out: Array = []
	var seen := {}
	for w in g.weapons:
		seen["w:" + str(w)] = true
	for w in g.hero.stored:
		seen["w:" + str(w)] = true
	out.append_array(seen.keys())
	for a in g.hero.owned:
		out.append("a:" + str(a))
	for gd in g.gadgets.keys():
		out.append("g:" + str(gd))
	for k in g.CROP_KEYS:
		if not g.is_egg(k):
			out.append("f:" + k)
			out.append("s:" + k)
	for r in g.RECIPES:
		out.append("d:" + str(r["id"]))
	for p in g.POTION_ORDER:
		out.append("p:" + str(p))
	for fk in g.forage.keys():
		out.append("o:" + str(fk))
	for m in ["holz", "stein", "juwel", "perle"]:
		out.append("m:" + m)
	return out


## Zeilen für die Oberfläche: [{k, name, n, icon, rar}], sortiert nach Seltenheit und Name
func rows_pack(cat: int) -> Array:
	var out: Array = []
	for k in _all_keys():
		var key := str(k)
		var is_dup := false
		if key.begins_with("o:") and ODD_FORAGE.has(key.substr(2)):
			is_dup = true   # Juwel/Perle laufen über "m:"
		if is_dup or cat_of(key) != cat:
			continue
		var n := pack_count(key)
		if n > 0:
			out.append({"k": key, "name": name_of(key), "n": n, "icon": icon_of(key), "rar": rar_of(key)})
	out.sort_custom(_row_less)
	return out


func rows_vault(cat: int) -> Array:
	var out: Array = []
	for k in items.keys():
		var key := str(k)
		if cat_of(key) != cat:
			continue
		out.append({"k": key, "name": name_of(key), "n": int(items[key]), "icon": icon_of(key), "rar": rar_of(key)})
	out.sort_custom(_row_less)
	return out


func _row_less(a: Dictionary, b: Dictionary) -> bool:
	if int(a["rar"]) != int(b["rar"]):
		return int(a["rar"]) > int(b["rar"])
	return str(a["name"]) < str(b["name"])


func count(cat: int) -> int:
	var n := 0
	for k in items.keys():
		if cat_of(str(k)) == cat:
			n += 1
	return n


## Alles einlagern: nur Passendes, jedes landet im eigenen Reiter. Ausgerüstetes bleibt am Mann.
func deposit_all(cat: int = -1) -> int:
	var moved := 0
	for k in _all_keys():
		var key := str(k)
		if key.begins_with("o:") and ODD_FORAGE.has(key.substr(2)):
			continue
		if cat >= 0 and cat_of(key) != cat:
			continue
		var n := pack_count(key)
		if n > 0:
			if key.begins_with("p:"):
				continue   # Tränke bleiben griffbereit
			moved += deposit(key, n)
	return moved


func save() -> Dictionary:
	return items.duplicate()


func load_state(d: Dictionary) -> void:
	items = {}
	for k in d.keys():
		items[str(k)] = int(d[k])
