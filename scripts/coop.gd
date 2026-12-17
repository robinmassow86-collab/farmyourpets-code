extends Node
## Online-Koop: Einer öffnet sein Spiel (Host), andere treten bei und spielen auf seinem Hof.
## Jeder behält seine eigene Figur, sein Inventar und Geld (wird im eigenen Spielstand gespeichert).
## Netz: ENet (UDP) auf Port 24565, Spielsuche im Heimnetz per Rundruf auf Port 24566.

const PORT := 24565
const DISC_PORT := 24566
const MAX_GUESTS := 3
## Jeder hat seinen eigenen Hof. Geteilt wird nur die Welt: Wildnis (Bauten, Lager, Feuer) und die Uhrzeit.
const SHARED := ["wild", "day", "day_time", "day_len"]
## Eigene Gebiete: dort sieht man die Mitspieler nicht (jeder steht auf seinem Hof)
const OWN_AREAS := ["farm", "stall", "glass"]
## (alt) Diese Teile des Spielstands gehören dem Spieler selbst
const PERSONAL := ["coins", "wood", "stone", "forage", "seeds", "harvest", "dishes", "tool_lv", "boots", "hair", "look", "wear",
	"hero", "gear", "hscrolls", "weapons", "weapon", "wlv", "potions", "gadgets", "hp_max", "stats", "ach", "shrooms", "fish_log", "scrolls", "tame",
	"music", "music_lv", "tilt", "blood", "admin", "deep_max", "deep_cp", "gruft_best", "gruft_deep", "gruft_cp", "gruft_portal",
	"gruft_seed", "gruft_cp_pow", "gruft_cp_t", "vault", "meteor_seen", "cnw", "quest_i", "quest_base", "story_i", "story_taken", "story_flags"]

var role := ""                 # "" | "host" | "joining" | "guest"
var status := ""
var my_name := "Spieler"
var players := {}              # Peer-ID -> {"st": Array, "t": float, "name": String}
var world := {}                # Hof des Hosts (für Gäste beim Beitreten)
var own_slot := 1
var found := {}                # IP -> {"name": String, "n": int, "t": float}
var log_lines: Array = []

var _peer: ENetMultiplayerPeer
var _udp_tx: PacketPeerUDP
var _udp_rx: PacketPeerUDP
var _beacon_t := 0.0
var _state_t := 0.0
var _farm_t := 0.0
var _grow_t := 0.0
var _clock_t := 0.0
var _wild_t := 0.0
var _mob_t := 0.0
var _dun_t := 0.0
var _snap_tiles := {}
var _snap_decor := {}
var _snap_blocks := {}
var _snap_removed := {}
var _snap_fires := {}
var _snapped := false
var _tex_c := {}
var _pending: Array = []
var _ghost_node: Node2D


class GhostLayer extends Node2D:
	var coop: Node

	func _draw() -> void:
		if coop != null:
			coop.draw_ghosts(self, get_parent())


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	multiplayer.connected_to_server.connect(_on_connected)
	multiplayer.connection_failed.connect(_on_failed)
	multiplayer.server_disconnected.connect(_on_server_gone)


func g() -> Node:
	var s := get_tree().current_scene
	if s != null and s.has_method("coop_world_dict"):
		return s
	return null


func active() -> bool:
	return role == "host" or role == "guest"


func is_guest() -> bool:
	return role == "guest"


func is_host() -> bool:
	return role == "host"


func _dbg(s: String) -> void:
	if OS.get_environment("COOP_DEBUG") != "":
		print("[coop %d %s] %s" % [Time.get_ticks_msec(), role, s])


func _note(s: String) -> void:
	_dbg(s)
	status = s
	log_lines.append(s)
	if log_lines.size() > 6:
		log_lines.pop_front()
	var m := g()
	if m != null:
		m._say(s)


# ---------------------------------------------------------------- Verbinden

func host() -> void:
	if active():
		return
	_peer = ENetMultiplayerPeer.new()
	var err := _peer.create_server(PORT, MAX_GUESTS)
	if err != OK:
		_note("Konnte das Spiel nicht öffnen (Port %d belegt?)" % PORT)
		_peer = null
		return
	multiplayer.multiplayer_peer = _peer
	role = "host"
	players.clear()
	_snapped = false
	_note("Dein Hof ist offen - Mitspieler können beitreten")


func join(ip: String) -> void:
	if active() or role == "joining":
		return
	ip = ip.strip_edges()
	if ip == "":
		_note("Bitte eine Adresse eingeben")
		return
	_peer = ENetMultiplayerPeer.new()
	var err := _peer.create_client(ip, PORT)
	if err != OK:
		_note("Verbindung zu %s klappt nicht" % ip)
		_peer = null
		return
	multiplayer.multiplayer_peer = _peer
	role = "joining"
	_note("Verbinde mit %s ..." % ip)


## Gast verlässt den Hof oder Host schließt ihn
func leave() -> void:
	var m := g()
	if role == "guest" and m != null:
		m._save_game()
	var was_guest := role == "guest" or role == "joining"
	if _peer != null:
		_peer.close()
	multiplayer.multiplayer_peer = null
	_peer = null
	role = ""
	players.clear()
	world = {}
	_snapped = false
	status = "Koop beendet"
	if was_guest and m != null:
		m.coop_back_home()


func _on_peer_connected(id: int) -> void:
	if role == "host":
		players[id] = {"st": [], "t": 0.0, "name": "Gast"}


func _on_peer_disconnected(id: int) -> void:
	if players.has(id):
		_note("%s hat den Hof verlassen" % str(players[id]["name"]))
		players.erase(id)


func _on_connected() -> void:
	var m := g()
	var nm := my_name
	if m != null:
		nm = m.coop_player_name()
	_hello.rpc_id(1, nm)


func _on_failed() -> void:
	role = ""
	multiplayer.multiplayer_peer = null
	_peer = null
	_note("Keine Verbindung - stimmt die Adresse? Ist der Hof offen?")


func _on_server_gone() -> void:
	_note("Der Gastgeber hat den Hof geschlossen")
	var m := g()
	if role == "guest" and m != null:
		m._save_game()
	multiplayer.multiplayer_peer = null
	_peer = null
	var was := role == "guest"
	role = ""
	players.clear()
	world = {}
	if was and m != null:
		m.coop_back_home()


@rpc("any_peer", "reliable")
func _hello(nm: String) -> void:
	if role != "host":
		return
	var id := multiplayer.get_remote_sender_id()
	if not players.has(id):
		players[id] = {"st": [], "t": 0.0, "name": nm}
	players[id]["name"] = nm
	var m := g()
	if m == null:
		return
	var wd: Dictionary = m.coop_world_dict()
	var raw := JSON.stringify(wd).to_utf8_buffer()
	var packed := raw.compress(FileAccess.COMPRESSION_GZIP)
	_welcome.rpc_id(id, packed, raw.size(), m.coop_player_name())
	_note("%s ist deiner Welt beigetreten!" % nm)


@rpc("authority", "reliable")
func _welcome(packed: PackedByteArray, size: int, host_name: String) -> void:
	var raw := packed.decompress(size, FileAccess.COMPRESSION_GZIP)
	var parsed: Variant = JSON.parse_string(raw.get_string_from_utf8())
	if typeof(parsed) != TYPE_DICTIONARY:
		_note("Hof-Daten kaputt angekommen")
		leave()
		return
	world = parsed
	players[1] = {"st": [], "t": 0.0, "name": host_name}
	var m := g()
	if m == null:
		return
	own_slot = m.cur_slot
	m._save_game()
	role = "guest"
	_snapped = false
	m.coop_enter_guest()


# ---------------------------------------------------------------- Spielsuche im Heimnetz

func scan(on: bool) -> void:
	if on and _udp_rx == null:
		_udp_rx = PacketPeerUDP.new()
		if _udp_rx.bind(DISC_PORT) != OK:
			_udp_rx = null
	elif not on and _udp_rx != null:
		_udp_rx.close()
		_udp_rx = null


func _beacon() -> void:
	if _udp_tx == null:
		_udp_tx = PacketPeerUDP.new()
		_udp_tx.set_broadcast_enabled(true)
		_udp_tx.set_dest_address("255.255.255.255", DISC_PORT)
	var m := g()
	var msg := {"fyp": 1, "name": m.coop_player_name() if m != null else my_name, "n": players.size() + 1}
	_udp_tx.put_packet(JSON.stringify(msg).to_utf8_buffer())


func local_ips() -> Array:
	var out: Array = []
	for a in IP.get_local_addresses():
		var s := str(a)
		if s.contains(":") or s.begins_with("127.") or s.begins_with("169.254."):
			continue
		out.append(s)
	return out


# ---------------------------------------------------------------- Laufender Abgleich

func _process(delta: float) -> void:
	if _udp_rx != null:
		while _udp_rx.get_available_packet_count() > 0:
			var pk := _udp_rx.get_packet()
			var ip := _udp_rx.get_packet_ip()
			var d: Variant = JSON.parse_string(pk.get_string_from_utf8())
			if typeof(d) == TYPE_DICTIONARY and d.has("fyp"):
				found[ip] = {"name": str(d.get("name", "?")), "n": int(d.get("n", 1)), "t": 0.0}
		for k in found.keys():
			found[k]["t"] = float(found[k]["t"]) + delta
			if float(found[k]["t"]) > 4.0:
				found.erase(k)
	if role == "host":
		_beacon_t += delta
		if _beacon_t > 1.0:
			_beacon_t = 0.0
			_beacon()
	if not active():
		return
	var m := g()
	if m == null or m.title_open:
		return
	if not _snapped:
		_take_snapshots(m)
		_snapped = true
		var pend := _pending.duplicate()
		_pending.clear()
		for c in pend:
			(c as Callable).call()
	if _ghost_node == null or not is_instance_valid(_ghost_node) or _ghost_node.get_parent() != m:
		_ghost_node = GhostLayer.new()
		_ghost_node.coop = self
		_ghost_node.z_index = 50
		m.add_child(_ghost_node)
	_ghost_node.queue_redraw()
	for id in players.keys():
		players[id]["t"] = float(players[id]["t"]) + delta
	_state_t += delta
	if _state_t > 0.08:
		_state_t = 0.0
		_state.rpc(m.coop_state())
	if role == "host":
		_clock_t += delta
		if _clock_t > 1.0:
			_clock_t = 0.0
			_clock.rpc(m.day, m.day_time)
	_mob_t += delta
	if _mob_t > 0.12 and m.area == "wild" and not m.dun:
		_mob_t = 0.0
		_mobs.rpc(m.wildnis.mob_packet())
	_dun_t += delta
	if _dun_t > 0.1 and m.dun:
		_dun_t = 0.0
		var dp := dun_players()
		if not dp.is_empty() and m.dungeon._master:
			var key: String = m.dungeon.inst_key()
			var pk: Array = m.dungeon.net_packet()
			for rp in dp:
				_dmobs.rpc_id(int(rp[0]), key, pk)
	_wild_t += delta
	if _wild_t > 0.5:
		_wild_t = 0.0
		_diff_wild(m)


@rpc("any_peer", "unreliable_ordered")
func _state(st: Array) -> void:
	var id := multiplayer.get_remote_sender_id()
	if not players.has(id):
		players[id] = {"st": [], "t": 0.0, "name": "Mitspieler"}
	players[id]["st"] = st
	players[id]["t"] = 0.0
	if st.size() > 9:
		players[id]["name"] = str(st[9])


@rpc("authority", "unreliable_ordered")
func _clock(day: int, day_time: float) -> void:
	var m := g()
	if m != null and role == "guest":
		m.coop_clock(day, day_time)


# --- Felder (bestellt, gepflanzt, gegossen, geerntet)

func _tile_key(m: Node, i: int) -> String:
	return "%d|%s|%d" % [int(m.tiles[i]), str(m.crop_type[i]), 1 if bool(m.watered[i]) else 0]


func _take_snapshots(m: Node) -> void:
	_snap_tiles.clear()
	for i in m.worked:
		_snap_tiles[int(i)] = _tile_key(m, int(i))
	_snap_decor = _decor_keys(m)
	_snap_blocks.clear()
	for k in m.wildnis.blocks.keys():
		_snap_blocks[str(k)] = JSON.stringify(m.wildnis.blocks[k])
	_snap_removed.clear()
	for k in m.wildnis.removed.keys():
		_snap_removed[str(k)] = JSON.stringify(m.wildnis.removed[k])
	_snap_fires.clear()
	for k in m.wildnis.fires.keys():
		_snap_fires[str(k)] = JSON.stringify(m.wildnis.fires[k])


func _diff_farm(m: Node) -> void:
	var out: Array = []
	for wi in m.worked:
		var i := int(wi)
		var k := _tile_key(m, i)
		if _snap_tiles.get(i, "") != k:
			_snap_tiles[i] = k
			out.append([i, int(m.tiles[i]), str(m.crop_type[i]), float(m.growth[i]), bool(m.watered[i])])
	if not out.is_empty():
		_dbg("send tiles %d" % out.size())
		_tiles.rpc(out)


@rpc("any_peer", "reliable")
func _tiles(list: Array) -> void:
	var m := g()
	if m == null or not _snapped:
		_pending.append(Callable(self, "_tiles").bindv([list]))
		return
	_dbg("recv tiles %d" % list.size())
	for e in list:
		var ea: Array = e
		var i := int(ea[0])
		m.coop_set_tile(i, int(ea[1]), str(ea[2]), float(ea[3]), bool(ea[4]))
		_snap_tiles[i] = _tile_key(m, i)


func _send_growth(m: Node) -> void:
	var out: Array = []
	for wi in m.worked:
		var i := int(wi)
		if int(m.tiles[i]) == int(m.S_PLANTED):
			out.append([i, snappedf(float(m.growth[i]), 0.01)])
	if not out.is_empty():
		_growth.rpc(out)


@rpc("authority", "unreliable_ordered")
func _growth(list: Array) -> void:
	var m := g()
	if m == null:
		return
	for e in list:
		var ea: Array = e
		var i := int(ea[0])
		if i >= 0 and i < m.growth.size() and int(m.tiles[i]) == int(m.S_PLANTED):
			m.growth[i] = float(ea[1])


# --- Bäume, Steine, Büsche auf dem Hof

func _decor_key(d: Dictionary) -> String:
	var p: Vector2 = d["p"]
	return "%s@%d,%d" % [str(d["k"]), int(p.x), int(p.y)]


func _decor_keys(m: Node) -> Dictionary:
	var out := {}
	for d in m.decor:
		var k: String = d["k"]
		if k == "box" or k == "stove" or k == "shop":
			continue
		out[_decor_key(d)] = [k, (d["p"] as Vector2).x, (d["p"] as Vector2).y, int(d["v"])]
	return out


func _diff_decor(m: Node) -> void:
	var now := _decor_keys(m)
	var gone: Array = []
	var added: Array = []
	for k in _snap_decor.keys():
		if not now.has(k):
			gone.append(k)
	for k in now.keys():
		if not _snap_decor.has(k):
			added.append(now[k])
	_snap_decor = now
	if not gone.is_empty() or not added.is_empty():
		_decor.rpc(gone, added)


@rpc("any_peer", "reliable")
func _decor(gone: Array, added: Array) -> void:
	var m := g()
	if m == null or not _snapped:
		_pending.append(Callable(self, "_decor").bindv([gone, added]))
		return
	for k in gone:
		for n in range(m.decor.size() - 1, -1, -1):
			if _decor_key(m.decor[n]) == str(k):
				m._remove_decor(n)
				break
	for a in added:
		var aa: Array = a
		m.coop_add_decor(str(aa[0]), Vector2(float(aa[1]), float(aa[2])), int(aa[3]))
	_snap_decor = _decor_keys(m)


# --- Wildnis: Bauten, gefällte Bäume, Lagerfeuer

func _diff_wild(m: Node) -> void:
	var w = m.wildnis
	var bset := {}
	var bdel: Array = []
	for k in w.blocks.keys():
		var js := JSON.stringify(w.blocks[k])
		if _snap_blocks.get(str(k), "") != js:
			bset[str(k)] = js
			_snap_blocks[str(k)] = js
	for k in _snap_blocks.keys():
		if not w.blocks.has(k):
			bdel.append(k)
	for k in bdel:
		_snap_blocks.erase(k)
	var rset := {}
	for k in w.removed.keys():
		var js2 := JSON.stringify(w.removed[k])
		if _snap_removed.get(str(k), "") != js2:
			rset[str(k)] = js2
			_snap_removed[str(k)] = js2
	var fset := {}
	for k in w.fires.keys():
		var js3 := JSON.stringify(w.fires[k])
		if _snap_fires.get(str(k), "") != js3:
			fset[str(k)] = js3
			_snap_fires[str(k)] = js3
	if not bset.is_empty() or not bdel.is_empty() or not rset.is_empty() or not fset.is_empty():
		_wild.rpc(bset, bdel, rset, fset)


@rpc("any_peer", "reliable")
func _wild(bset: Dictionary, bdel: Array, rset: Dictionary, fset: Dictionary) -> void:
	var m := g()
	if m == null or not _snapped:
		_pending.append(Callable(self, "_wild").bindv([bset, bdel, rset, fset]))
		return
	var w = m.wildnis
	for k in bset.keys():
		var v: Variant = JSON.parse_string(str(bset[k]))
		if typeof(v) == TYPE_DICTIONARY:
			w.blocks[str(k)] = v
			w.ground_ver += 1
			_snap_blocks[str(k)] = str(bset[k])
	for k in bdel:
		w.blocks.erase(str(k))
		w.ground_ver += 1
		_snap_blocks.erase(str(k))
	for k in rset.keys():
		var v2: Variant = JSON.parse_string(str(rset[k]))
		if typeof(v2) == TYPE_DICTIONARY:
			var inner := {}
			for ik in (v2 as Dictionary).keys():
				inner[int(ik)] = int(v2[ik])
			w.coop_removed(str(k), inner)
			_snap_removed[str(k)] = JSON.stringify(w.removed[str(k)])
	for k in fset.keys():
		var v3: Variant = JSON.parse_string(str(fset[k]))
		if typeof(v3) == TYPE_DICTIONARY:
			w.fires[str(k)] = v3
			_snap_fires[str(k)] = str(fset[k])


# ---------------------------------------------------------------- Mitspieler zeichnen

func _ghost_tex(m: Node, hair: String, anim: String, look: Array) -> Texture2D:
	var key := "%s|%s|%s" % [hair, anim, str(look)]
	if _tex_c.has(key):
		return _tex_c[key]
	var path := "res://assets/sunnyside/hd/player_%s_%s.png" % [hair, "attackbody" if anim == "attack" else anim]
	if not ResourceLoader.exists(path):
		path = "res://assets/sunnyside/hd/player_%s_idle.png" % hair
	if not ResourceLoader.exists(path):
		path = "res://assets/sunnyside/hd/player_bowlhair_idle.png"
	var base: Texture2D = load(path)
	var tex: Texture2D = base
	if look.size() >= 4:
		tex = m.Looks.recolor(base, look, "ghost|" + key)
	if _tex_c.size() > 80:
		_tex_c.clear()
	_tex_c[key] = tex
	return tex


func draw_ghosts(cv: Node2D, m: Node) -> void:
	if not active():
		return
	for id in players.keys():
		var st: Array = players[id]["st"]
		if st.size() < 10 or float(players[id]["t"]) > 5.0:
			continue
		if bool(m.dun):
			if st.size() < 12 or str(st[11]) != m.dungeon.inst_key():
				continue
		elif str(st[2]) != str(m.area) or bool(st[3]) != bool(m.indoor) or OWN_AREAS.has(str(st[2])):
			continue
		var p := Vector2(float(st[0]), float(st[1]))
		var anim: String = str(st[4])
		if not m.ANIM_FRAMES.has(anim):
			anim = "idle"
		var f: int = clampi(int(st[5]), 0, int(m.ANIM_FRAMES[anim]) - 1)
		var fl: bool = bool(st[6])
		var tex := _ghost_tex(m, str(st[7]), anim, st[8] if typeof(st[8]) == TYPE_ARRAY else [])
		var jz := float(st[10]) if st.size() > 10 else 0.0
		cv.draw_set_transform(p, 0.0, Vector2(1.0, 0.4))
		cv.draw_circle(Vector2.ZERO, 6.0, Color(0, 0, 0, 0.25))
		var hd: float = m.PLAYER_HD
		var src := Rect2(f * m.PLAYER_FRAME.x * hd, 0, m.PLAYER_FRAME.x * hd, m.PLAYER_FRAME.y * hd)
		if st.size() > 18 and str(st[18]) != "":
			m.gear.draw_wings(cv, p - Vector2(0, jz), fl, m.anim_t + float(id % 7), anim == "walk" or anim == "run", str(st[18]))
		cv.draw_set_transform((p - Vector2(0, jz)).round(), 0.0, Vector2((-1.0 if fl else 1.0) * m.PLAYER_SCALE, m.PLAYER_SCALE))
		cv.draw_texture_rect_region(tex, Rect2(-m.PLAYER_ANCHOR, m.PLAYER_FRAME), src)
		cv.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		# Namensschild
		var nm := str(players[id]["name"])
		var font: Font = m.hud._ui_font(8)
		var w := font.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x + 8.0
		var r := Rect2(p.x - w * 0.5, p.y - 46.0, w, 10.0)
		cv.draw_rect(r, Color(0.08, 0.05, 0.13, 0.75))
		cv.draw_rect(Rect2(r.position.x, r.end.y - 1, r.size.x, 1), Color(1.0, 0.82, 0.45, 0.8))
		cv.draw_string(font, Vector2(r.position.x + 4, r.position.y + 8), nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(1.0, 0.9, 0.65))


## Für die Anzeige: wer ist da?
func roster() -> Array:
	var out: Array = []
	var m := g()
	if m != null and active():
		out.append({"name": m.coop_player_name() + " (du)", "here": true})
	for id in players.keys():
		var st: Array = players[id]["st"]
		var where := ""
		if st.size() > 2:
			where = {"farm": "auf seinem Hof", "town": "in Sonnental", "wild": "in der Wildnis", "stall": "in seinem Stall", "glass": "in seinem Gewächshaus", "dungeon": "in einer Höhle"}.get(str(st[2]), "")
			if str(st[2]) == "dungeon" and st.size() > 15 and str(st[15]) != "":
				where = "in " + str(st[15])
				if m != null and m.dun and str(st[11]) == m.dungeon.inst_key():
					where += " (bei dir)"
		out.append({"name": str(players[id]["name"]) + (" (Gastgeber)" if id == 1 else ""), "where": where, "id": id})
	return out



# ---------------------------------------------------------------- Gemeinsame Monster in der Wildnis
## Jeder steuert die Monster in seiner Nähe; die anderen sehen sie, können sie treffen und werden von ihnen angegriffen.

func my_id() -> int:
	if multiplayer.multiplayer_peer == null or not active():
		return 0
	return multiplayer.get_unique_id()


## [Peer, Position] aller Mitspieler, die gerade in der Wildnis sind
func wild_players() -> Array:
	var out: Array = []
	if not active():
		return out
	for id in players.keys():
		var st: Array = players[id]["st"]
		if st.size() > 3 and str(st[2]) == "wild" and float(players[id]["t"]) < 3.0:
			out.append([id, Vector2(float(st[0]), float(st[1]))])
	return out


func wild_player_near(p: Vector2, rad: float) -> bool:
	for rp in wild_players():
		if (rp[1] as Vector2).distance_to(p) < rad:
			return true
	return false


@rpc("any_peer", "unreliable_ordered")
func _mobs(pk: Array) -> void:
	var m := g()
	if m == null or not _snapped:
		return
	m.wildnis.coop_mobs(multiplayer.get_remote_sender_id(), pk)


func hit_remote(owner: int, id: String, dmg: float, from: Vector2) -> void:
	if active():
		_hit.rpc_id(owner, id, dmg, from)


@rpc("any_peer", "reliable")
func _hit(id: String, dmg: float, from: Vector2) -> void:
	var m := g()
	if m != null and m.area == "wild":
		m.wildnis.coop_hit(id, dmg, multiplayer.get_remote_sender_id(), from)


func send_reward(peer: int, r: Array) -> void:
	if active():
		_reward.rpc_id(peer, r)


@rpc("any_peer", "reliable")
func _reward(r: Array) -> void:
	var m := g()
	if m != null:
		m.wildnis.coop_reward(r)


func hurt_peer(peer: int, dmg: int, from: Vector2) -> void:
	if active():
		_hurt.rpc_id(peer, dmg, from)


@rpc("any_peer", "reliable")
func _hurt(dmg: int, from: Vector2) -> void:
	var m := g()
	if m != null and m.area == "wild" and not m.dun:
		m.hurt_player(dmg, from)
		m.wildnis.calm_t = 0.0



# ---------------------------------------------------------------- Gemeinsame Höhlen
## Wer in derselben Ebene ist, sieht dieselben Gegner. Der Spieler, der zuerst da war, steuert sie.
## Jeder Sieg gibt allen in der Ebene Beute.

## [Peer, Position, Sekunden in der Ebene] aller Mitspieler in meiner Ebene
func dun_players() -> Array:
	var out: Array = []
	var m := g()
	if not active() or m == null or not m.dun:
		return out
	var key: String = m.dungeon.inst_key()
	for id in players.keys():
		var st: Array = players[id]["st"]
		if st.size() > 14 and str(st[11]) == key and float(players[id]["t"]) < 3.0:
			out.append([id, Vector2(float(st[0]), float(st[1])), float(st[14])])
	return out


## Startwert eines Mitspielers, der gerade in so einem Gebiet ist (0 = keiner)
func dun_seed_of(tag: String) -> int:
	if not active():
		return 0
	for id in players.keys():
		var st: Array = players[id]["st"]
		if st.size() > 14 and str(st[13]) == tag and int(st[12]) != 0 and float(players[id]["t"]) < 3.0:
			return int(st[12])
	return 0


@rpc("any_peer", "unreliable_ordered")
func _dmobs(key: String, pk: Array) -> void:
	var m := g()
	if m == null or not _snapped or not m.dun or m.dungeon.inst_key() != key:
		return
	m.dungeon.net_apply(pk)


func dun_hit(master: int, key: String, id: int, dmg: float, dir: Vector2) -> void:
	if active() and master > 0:
		_dhit.rpc_id(master, key, id, dmg, dir)


@rpc("any_peer", "reliable")
func _dhit(key: String, id: int, dmg: float, dir: Vector2) -> void:
	var m := g()
	if m != null and m.dun and m.dungeon.inst_key() == key:
		m.dungeon.net_hit(id, dmg, dir)


## Heiler: Heilung/Segen an Mitspieler am selben Ort in der Nähe. Gibt die Anzahl zurück.
func support_party(kind: String, val: int, rad: float) -> int:
	var m := g()
	if not active() or m == null:
		return 0
	var my_st: Array = m.coop_state()
	var n := 0
	for id in players.keys():
		var st: Array = players[id]["st"]
		if st.size() < 12 or float(players[id]["t"]) > 3.0:
			continue
		if str(st[2]) != str(my_st[2]) or str(st[11]) != str(my_st[11]) or bool(st[3]) or bool(my_st[3]):
			continue
		if str(st[2]) == "farm" and not m.dun:
			continue
		if Vector2(float(st[0]), float(st[1])).distance_to(m.player) > rad:
			continue
		_support.rpc_id(int(id), kind, val, my_name)
		n += 1
	return n


@rpc("any_peer", "reliable")
func _support(kind: String, val: int, from_name: String) -> void:
	var m := g()
	if m != null and m.klassen != null:
		m.klassen.receive(kind, val, from_name)


func dun_hurt(peer: int, dmg: int, from: Vector2) -> void:
	var m := g()
	if active() and m != null and m.dun:
		_dhurt.rpc_id(peer, m.dungeon.inst_key(), dmg, from)


@rpc("any_peer", "reliable")
func _dhurt(key: String, dmg: int, from: Vector2) -> void:
	var m := g()
	if m != null and m.dun and m.dungeon.inst_key() == key:
		m.hurt_player(dmg, from)
