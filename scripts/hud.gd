extends Node2D
## Oberfläche im modernen Glas-Stil: kleine Pillen oben, eine Hotbar unten, Menü mit Tabs.
## Eine Akzentfarbe (Bernstein), ruhige Blautöne für Flächen. Wird von main.gd befüllt ("game").

const VW := 640.0
const VH := 360.0

const FONT_PATH := "res://assets/fonts/Jersey10-Regular.ttf"
## Moderne, runde UI-Schrift (Fredoka, OFL): wird in voller Bildschirmauflösung weich gezeichnet
const UI_FONT := "res://assets/fonts/Inter-Medium.otf"
const TITLE_FONT := "res://assets/fonts/Inter-SemiBold.otf"
const FS_SMALL := 9
const FS_LARGE := 15
var _font_md: Font
const S_XS := 7
const S_SM := 8
const S_MD := 10
const S_LG := 13

## Warme, gemütliche Glasflächen (Espresso) mit Honig-Akzent und Creme-Schrift.
const C_BG := Color(0.12, 0.09, 0.08, 0.84)
const C_BG2 := Color(0.115, 0.126, 0.195, 0.94)
const C_LINE := Color(0.366, 0.401, 0.577, 0.55)
const C_ACC := Color("ffc861")
const C_TXT := Color("fff6e6")
const C_MUT := Color("c3b4d2")
const C_INK := Color("2b1d10")
const C_GOOD := Color("7fd48a")
const C_BAD := Color("f07a6e")

var game
var _sp: Array = []
var _ui: Dictionary = {}
var _u2: Dictionary = {}
var _food_cache: Dictionary = {}
var _map_img: Image
var _map_tex: ImageTexture
var _map_t := 99.0
var _font: Font
var _font_ui: Font
var _font_t: Font
var _sb: Dictionary = {}
var _t := 0.0
var _dt := 0.016
var _intro := 0.0
var _cd := 0.0
var _cl := -1
var _cpop := 0.0
var _floaters: Array = []
var _rl: Dictionary = {}
var _rpop: Dictionary = {}
var _sel_l := -1
var _sel_pop := 0.0
var _menu_t := 0.0
var _hl_y := 0.0
var _hl_page := ""
var _qfill := 0.0
var _qi := -1
var _toast_msg := ""
var _toast_age := 0.0
const RES_ORDER := ["wood", "stone", "apple", "mushroom", "fish"]
## Klickbare Flächen dieses Frames (Maus): {"r": Rect2, "t": Art, "i": Index}
var hits: Array = []
var hover: Dictionary = {}
var wdrag: Dictionary = {}
var wzone_act := Rect2()
var wzone_sto := Rect2()


func _hit(r: Rect2, t: String, i: int = 0) -> void:
	hits.append({"r": r, "t": t, "i": i})


## Baumodus-Leiste: Zaun, Weg, Abreißen, Gebäude - mit Kosten und Vorrat
func _draw_build_pal() -> void:
	var items: Array = game.build_cat_items()
	var n: int = items.size()
	var cw := 62.0
	var w := maxf(cw * 6 + 12.0, cw * n + 12.0)
	var r := Rect2((VW - w) * 0.5, 360.0 - 62.0, w, 56.0)
	_fancy(r, C_ACC, 1.0)
	# Reiter
	var tx := r.position.x
	for c in game.BUILD_CATS.size():
		var nm: String = str(game.BUILD_CATS[c][0])
		var tw := _tw(nm, S_SM) + 18.0
		var trc := Rect2(tx, r.position.y - 17, tw, 15)
		var on: bool = c == int(game.build_cat)
		_box(trc, "btn_a" if on else "panel")
		_hit(trc, "bcat", c)
		_text(Vector2(trc.position.x, trc.position.y + 11), nm, S_SM, C_ACC if on else C_TXT, HORIZONTAL_ALIGNMENT_CENTER, tw)
		tx += tw + 3.0
	_text(Vector2(tx + 4, r.position.y - 6), "Q/E", S_XS, C_MUT)
	var res := "Holz %d  ·  Stein %d  ·  %d Münzen" % [int(game.wood), int(game.stone), int(game.coins)]
	var rw2 := _tw(res, S_SM) + 16.0
	var rr := Rect2(r.end.x - rw2, r.position.y - 17, rw2, 15)
	_box(rr, "panel")
	_text(Vector2(rr.position.x + 8, rr.position.y + 11), res, S_SM, C_TXT)
	var x0 := r.position.x + (r.size.x - cw * n) * 0.5
	for j in n:
		var k: int = items[j]
		var lb: Array = game.build_label(k)
		var cr := Rect2(x0 + j * cw, r.position.y + 5, cw - 4, 46)
		var sel: bool = k == int(game.build_sel)
		_box(cr, "btn_a" if sel else "slot")
		_hit(cr, "bpal", k)
		var ic: String = str(lb[1])
		if ic != "":
			var tex: Texture2D = _icon_for(ic)
			if tex != null:
				_draw_icon(tex, cr.position + Vector2((cr.size.x - 22) * 0.5, 3), 22.0)
		else:
			var cc := cr.position + Vector2(cr.size.x * 0.5, 14)
			draw_line(cc + Vector2(-6, -6), cc + Vector2(6, 6), C_BAD, 2.0)
			draw_line(cc + Vector2(6, -6), cc + Vector2(-6, 6), C_BAD, 2.0)
		_text(Vector2(cr.position.x, cr.position.y + 34), str(lb[0]), S_XS, C_ACC if sel else C_TXT, HORIZONTAL_ALIGNMENT_CENTER, cr.size.x)
		_text(Vector2(cr.position.x, cr.position.y + 43), str(lb[2]), S_XS, C_MUT, HORIZONTAL_ALIGNMENT_CENTER, cr.size.x)
		_text(Vector2(cr.position.x + 3, cr.position.y + 9), str(j + 1), S_XS, C_MUT)


func hit_at(p: Vector2) -> Dictionary:
	for n in range(hits.size() - 1, -1, -1):
		if (hits[n]["r"] as Rect2).has_point(p):
			return hits[n]
	return {}


func _is_hover(t: String, i: int) -> bool:
	return not hover.is_empty() and hover["t"] == t and int(hover["i"]) == i


# ---------------------------------------------------------------- Grundlagen

## Schrift für Texte in der Spielwelt (Schilder, Zahlen) - Pixel-Look.
func world_font() -> Font:
	return _get_font()


func _ui_font(size: int) -> Font:
	if _font_ui == null:
		_font_ui = load(UI_FONT) as Font
		_font_t = load(TITLE_FONT) as Font
		_font_md = load("res://assets/fonts/NotJamGlasgow16.ttf") as Font
		for pf in [_font_ui, _font_t]:
			var ff := pf as FontFile
			if ff != null:
				ff.antialiasing = TextServer.FONT_ANTIALIASING_GRAY
				ff.hinting = TextServer.HINTING_LIGHT
				ff.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_AUTO
				ff.oversampling = 0.0
		if _font_ui == null:
			_font_ui = _get_font()
		if _font_t == null:
			_font_t = _font_ui
	return _font_t if size >= S_LG else _font_ui


func _get_font() -> Font:
	if _font == null:
		# Weltschrift (Schilder, Zahlen, Namen): ebenfalls die runde Fredoka, weich gezeichnet
		var f := load(UI_FONT) as FontFile
		if f != null:
			_font = f
		else:
			_font = ThemeDB.fallback_font
	return _font


func _make_box(bg: Color, border: Color, radius: int, shadow: bool = true) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(1 if border.a > 0.0 else 0)
	sb.set_corner_radius_all(radius)
	sb.anti_aliasing = true
	sb.anti_aliasing_size = 0.6
	sb.corner_detail = 12
	if shadow:
		sb.shadow_color = Color(0.0, 0.01, 0.04, 0.38)
		sb.shadow_size = 10
		sb.shadow_offset = Vector2(0, 3)
	return sb


## Flächen dieses Frames, hinter denen das Bild weichgezeichnet wird (Glas-Effekt)
var blur_rects: Array = []
const BLUR_KINDS := {"panel": 6.0, "page": 10.0}


func blur_rect(r: Rect2, radius: float) -> void:
	if blur_rects.size() < 24:
		var tr := draw_transform_now
		blur_rects.append([Rect2(tr * r.position, (tr.basis_xform(r.size))), radius])


var draw_transform_now := Transform2D.IDENTITY


func _tex_box(path: String, margin: int, mod: Color) -> StyleBoxTexture:
	var st := StyleBoxTexture.new()
	st.texture = load("res://assets/ui3/%s.png" % path)
	st.texture_margin_left = margin
	st.texture_margin_right = margin
	st.texture_margin_top = margin
	st.texture_margin_bottom = margin
	st.modulate_color = mod
	return st


## Hologramm-Elemente (Wenrexa Free Hologram Interface): leuchtende Glas-Rahmen
## Flache Kästen: dunkles Glas mit goldenen Kanten (ersetzt die türkisen Pixel-UI-Rahmen)
const FLAT_KINDS := {
	"page": [Color(0.09, 0.065, 0.13, 0.93), Color(1.0, 0.82, 0.45, 0.45), 10, 6],
	"panel": [Color(0.085, 0.06, 0.12, 0.86), Color(1.0, 0.82, 0.45, 0.32), 7, 3],
	"slot": [Color(1, 1, 1, 0.05), Color(1, 1, 1, 0.13), 4, 0],
	"btn_h": [Color(1, 1, 1, 0.1), Color(1.0, 0.82, 0.45, 0.5), 5, 0],
	"btn_a": [Color(1.0, 0.76, 0.35, 0.22), Color(1.0, 0.84, 0.5, 0.95), 5, 0],
	"row": [Color(1.0, 0.76, 0.35, 0.18), Color(1.0, 0.84, 0.5, 0.8), 5, 0],
}
const TEX_KINDS := {
	"page": ["page", 14, Color(1, 1, 1, 0.9)],
	"panel": ["panel", 8, Color(1, 1, 1, 0.82)],
	"slot": ["cell", 6, Color(1, 1, 1, 0.75)],
	"btn_h": ["btn_h", 6, Color(1, 1, 1, 0.9)],
	"btn_a": ["btn_a", 6, Color(1, 1, 1, 1.0)],
	"row": ["btn_a", 6, Color(1, 1, 1, 1.0)],
}


var _in_menu := false
var _bdark := false


## Buchfarben umschalten: dunkle Abendgold-Seiten (Guide, Erfolge) oder Papier (Karte)
func _book_dark(on: bool) -> void:
	_bdark = on
	if on:
		BK_INK = Color("f3e9da")
		BK_MUT = Color("a99bc0")
		BK_TITLE = Color("ffd27a")
		BK_ORN = Color("e9962f")
	else:
		BK_INK = Color("3b2a1d")
		BK_MUT = Color("8a735c")
		BK_TITLE = Color("8c3f16")
		BK_ORN = Color("c9962b")


func _box(r: Rect2, kind: String) -> void:
	if not _light and _in_menu and _box2(r, kind):
		return
	if _light:
		match kind:
			"slot":
				_dsb(_gbox("l_slot", Color(0.42, 0.36, 0.28, 0.09), Color(0.42, 0.36, 0.28, 0.28), 4, 0), r)
				return
			"sel":
				_dsb(_gbox("l_sel", Color(0.85, 0.55, 0.2, 0.16), Color(0.72, 0.42, 0.14, 0.85), 4, 0), r)
				return
			"inset":
				_dsb(_gbox("l_inset", Color(1, 1, 1, 0.28), Color(0.42, 0.36, 0.28, 0.22), 6, 0), r)
				return
			"chip":
				_dsb(_gbox("l_chip", Color(0.42, 0.36, 0.28, 0.1), Color(0.42, 0.36, 0.28, 0.3), 7, 0), r)
				return
			"chip_on", "pill":
				_dsb(_gbox("l_chipon", Color(0.62, 0.32, 0.14, 0.92), Color(0.48, 0.22, 0.1, 1.0), 7, 0), r)
				return
			"btn_a", "row":
				_tb_frame(r, true)
				return
			"btn_h":
				_tb_frame(r, false)
				return
			"panel", "page":
				_dsb(_gbox("l_panel", Color(0.99, 0.96, 0.88, 0.97), Color(0.42, 0.36, 0.28, 0.45), 6, 3), r)
				return

	if FLAT_KINDS.has(kind):
		var fk: Array = FLAT_KINDS[kind]
		if BLUR_KINDS.has(kind):
			blur_rect(r, BLUR_KINDS[kind])
		_dsb(_gbox("f_" + kind, fk[0], fk[1], int(fk[2]), int(fk[3])), r)
		if kind == "page" or kind == "panel":
			draw_rect(Rect2(r.position.x + 6, r.position.y + 1, r.size.x - 12, 1), Color(1, 0.9, 0.7, 0.12))
		return
	if TEX_KINDS.has(kind):
		if BLUR_KINDS.has(kind):
			blur_rect(r, BLUR_KINDS[kind])
		var key := "t_" + kind
		if not _sb.has(key):
			var td: Array = TEX_KINDS[kind]
			_sb[key] = _tex_box(td[0], td[1], td[2])
			_sb["sh_" + kind] = _make_box(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 10, true)
		if kind == "page" or kind == "panel":
			_dsb(_sb["sh_" + kind], r.grow(-2.0))
		_dsb(_sb[key], r)
		if kind == "page":
			# atmendes Leuchten am Rand und ein langsamer Lichtlauf
			var gl := 0.5 + 0.5 * sin(_t * 1.6)
			for k in 3:
				draw_rect(r.grow(-2.0 + k * 1.5), Color(1.0, 0.8, 0.45, (0.07 - k * 0.02) * (0.5 + 0.5 * gl)), false, 1.0)
			_edge_runner(r.grow(-4.0), 0.55, Color(1.0, 0.9, 0.62, 0.75))
			# Funkenpartikel, die im Fenster aufsteigen
			for k in 6:
				var ph := fmod(_t * 0.12 + k * 0.17 + r.position.x * 0.001, 1.0)
				var px := r.position.x + 14.0 + fmod(k * 97.3 + r.size.x * 0.37, r.size.x - 28.0)
				var py := r.end.y - 10.0 - ph * (r.size.y - 20.0)
				draw_rect(Rect2(px, py, 1, 1), Color(1.0, 0.9, 0.62, 0.35 * sin(ph * PI)))
		return
	if not _sb.has(kind):
		var ac := C_ACC
		if kind == "panel":
			_sb[kind] = _make_box(C_BG, C_LINE, 8)
		elif kind == "page":
			_sb[kind] = _make_box(Color(0.05, 0.06, 0.1, 0.62), Color(1, 1, 1, 0.14), 12)
		elif kind == "slot":
			_sb[kind] = _make_box(Color(1, 1, 1, 0.06), Color(1, 1, 1, 0.09), 6, false)
		elif kind == "sel":
			_sb[kind] = _make_box(Color(ac.r, ac.g, ac.b, 0.16), Color(ac.r, ac.g, ac.b, 0.95), 6, false)
		elif kind == "row":
			_sb[kind] = _make_box(Color(ac.r, ac.g, ac.b, 0.14), Color(ac.r, ac.g, ac.b, 0.7), 7, false)
		elif kind == "pill":
			_sb[kind] = _make_box(Color(ac.r, ac.g, ac.b, 0.96), Color(1, 1, 1, 0.35), 9, false)
		elif kind == "dim":
			_sb[kind] = _make_box(Color(0.0, 0.0, 0.0, 0.0), Color(0, 0, 0, 0), 0, false)
		elif kind == "chip":
			_sb[kind] = _make_box(Color(1, 1, 1, 0.07), Color(1, 1, 1, 0.12), 9, false)
		elif kind == "chip_on":
			_sb[kind] = _make_box(Color(ac.r, ac.g, ac.b, 0.95), Color(1, 1, 1, 0.4), 9, false)
		elif kind == "inset":
			_sb[kind] = _make_box(Color(0.0, 0.0, 0.03, 0.28), Color(1, 1, 1, 0.07), 7, false)
		else:
			_sb[kind] = _make_box(C_BG2, C_LINE, 7)
	if BLUR_KINDS.has(kind):
		blur_rect(r, BLUR_KINDS[kind])
	var sbx: StyleBoxFlat = _sb[kind]
	_dsb(sbx, r)
	if kind == "panel" or kind == "page":
		# feiner Glanz oben und leichter Verlauf
		var rad: float = 8.0 if kind == "panel" else 12.0
		draw_rect(Rect2(r.position + Vector2(rad, 1), Vector2(r.size.x - rad * 2.0, 1)), Color(1, 1, 1, 0.16))
		draw_rect(Rect2(r.position + Vector2(2, 2), Vector2(r.size.x - 4, minf(r.size.y * 0.4, 18.0))), Color(1, 1, 1, 0.025))


var _ui3: Dictionary = {}


func _u3(name: String) -> Texture2D:
	if not _ui3.has(name):
		_ui3[name] = load("res://assets/ui3/%s.png" % name)
	return _ui3[name]


## Menü-Symbole aus dem Hologramm-Paket (weiß eingefärbt)
const MENU_ICONS := {0: 10, 1: 13, 2: 20, 3: 4, 4: 5, 5: 12, 6: 24, 7: 19, 8: 35, 9: 21, 10: 22, 11: 7, 12: 23, 13: 17, 14: 14, 16: 32}


func _u(name: String) -> Texture2D:
	if not _u2.has(name):
		_u2[name] = load("res://assets/ui2/%s.png" % name)
	return _u2[name]


func _ui_tex(icon: String) -> Texture2D:
	if not _ui.has(icon):
		_ui[icon] = load("res://assets/sunnyside/ui/%s.png" % icon)
	return _ui[icon]


func _food_tex(icon: String) -> Texture2D:
	if not _food_cache.has(icon):
		_food_cache[icon] = load("res://assets/food/%s.png" % icon)
	return _food_cache[icon]


## Bricht Text in Zeilen um (Wörter), damit nichts abgeschnitten wird
func _wrap(s: String, width: float, size: int) -> Array:
	var f := _ui_font(size)
	var fs: int = _fs(size)
	var lines: Array = []
	var cur := ""
	for w in s.split(" "):
		var t: String = w if cur == "" else cur + " " + w
		if cur != "" and f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1.0, fs).x > width:
			lines.append(cur)
			cur = w
		else:
			cur = t
	if cur != "":
		lines.append(cur)
	return lines


## Breite wie gezeichnet: _text rendert nur in 8 oder 16 px (Pixelschrift)
func _tw(s: String, size: int) -> float:
	return _ui_font(size).get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1.0, _fs(size)).x


## Pixelgröße der runden Schrift zu den alten Größenstufen
func _fs(size: int) -> int:
	if size >= S_LG:
		return FS_LARGE
	if size <= S_XS:
		return FS_SMALL - 1
	return FS_SMALL


func _text(pos: Vector2, s: String, size: int, color: Color = C_TXT,
		align: int = HORIZONTAL_ALIGNMENT_LEFT, width: float = -1.0) -> void:
	var f := _ui_font(size)
	var p := pos + Vector2(0, -0.5)
	var fs: int = _fs(size)
	if _light:
		color = _ink(color)
		draw_string(f, p + Vector2(0, 0.6), s, align, width, fs, Color(1, 1, 1, 0.4 * color.a))
		draw_string(f, p, s, align, width, fs, color)
		return
	# weicher Schatten + feine Kontur für Lesbarkeit auf jedem Hintergrund
	draw_string_outline(f, p, s, align, width, fs, 2, Color(0, 0, 0, 0.35 * color.a))
	draw_string(f, p + Vector2(0, 0.8), s, align, width, fs, Color(0, 0, 0, 0.45 * color.a))
	draw_string(f, p, s, align, width, fs, color)


## Helles Buch-Thema (Inventar, Held, Aussehen wie das Guide-Buch): Farben und Kästen auf Papier umstellen
var _light := false
const LK_ACC := Color("a8620e")
const LK_GOOD := Color("2f8a3c")
const LK_BAD := Color("b23a2e")


func _near(a: Color, b: Color) -> bool:
	return absf(a.r - b.r) + absf(a.g - b.g) + absf(a.b - b.b) < 0.06


func _ink(c: Color) -> Color:
	var o := c
	if _near(c, C_INK):
		return Color(1, 1, 1, c.a)
	if _near(c, C_TXT) or _near(c, Color(1, 1, 1)) or _near(c, INK):
		o = BK_INK
	elif _near(c, C_MUT) or _near(c, INK_MUT):
		o = BK_MUT
	elif _near(c, C_ACC) or _near(c, INK_RED):
		o = LK_ACC
	elif _near(c, C_GOOD):
		o = LK_GOOD
	elif _near(c, C_BAD):
		o = LK_BAD
	elif c.get_luminance() > 0.5:
		o = c.darkened(0.42)
	return Color(o.r, o.g, o.b, c.a)


## Buchseite(n) als Hintergrund: Einband, linke und rechte Seite (Falz bei gutter), Titel wie im Guide
func _book_page(r: Rect2, title: String, gutter: float) -> void:
	var book := r.grow(10.0)
	for k in 6:
		draw_rect(book.grow(float(k) * 2.0 + 1.0), Color(0, 0, 0, 0.07))
	_cover(book)
	var inner := r.grow(-2.0)
	if gutter > 0.0:
		var pl := Rect2(inner.position, Vector2(gutter - inner.position.x - 1.0, inner.size.y))
		var pr := Rect2(gutter + 1.0, inner.position.y, inner.end.x - gutter - 1.0, inner.size.y)
		draw_texture_rect(_bk("page_l"), pl, false)
		draw_texture_rect(_bk("page_r"), pr, false)
		for k in 14:
			var al := 0.2 * pow(1.0 - float(k) / 14.0, 1.8)
			draw_rect(Rect2(gutter - 1.0 - float(k), pl.position.y, 1, pl.size.y - 12.0), Color(0.32, 0.2, 0.1, al))
			draw_rect(Rect2(gutter + float(k), pr.position.y, 1, pr.size.y - 12.0), Color(0.32, 0.2, 0.1, al))
	else:
		draw_texture_rect(_bk("page_r"), inner, false)
	_close_btn(Vector2(r.end.x + 1, r.position.y + 1))
	if title == "":
		return
	_text(r.position + Vector2(18, 24), title, S_LG + 2, BK_TITLE)
	_ornament(Vector2(r.position.x + 18, r.position.y + 32), minf(180.0, (gutter - r.position.x - 36.0) if gutter > 0.0 else r.size.x - 36.0))


func _ease(t: float) -> float:
	return 1.0 - pow(1.0 - clampf(t, 0.0, 1.0), 3.0)


func _back(t: float) -> float:
	var x := clampf(t, 0.0, 1.0) - 1.0
	return 1.0 + 2.70158 * x * x * x + 1.70158 * x * x


func _ie(delay: float) -> float:
	return _ease(clampf(_intro * 1.5 - delay, 0.0, 1.0))


func _shift(v: Vector2) -> void:
	draw_set_transform(v, 0.0, Vector2.ONE)
	draw_transform_now = Transform2D(0.0, v)


## Edles Meldungsfeld im Stil der Kino-Einblendung: Schatten, dunkles Glas, Lichtkanten, Rauten an den Enden
func _fancy(r: Rect2, col: Color, a: float, shine: float = -1.0) -> void:
	draw_rect(Rect2(r.position + Vector2(2, 3), r.size), Color(0, 0, 0, 0.35 * a))
	var steps := 16
	for k in steps:
		var x0 := r.position.x + r.size.x * float(k) / float(steps)
		var w := r.size.x / float(steps) + 0.5
		var e := 1.0 - absf((float(k) + 0.5) / float(steps) - 0.5) * 2.0
		draw_rect(Rect2(x0, r.position.y, w, r.size.y), Color(0.035, 0.04, 0.075, 0.9 * a))
		draw_rect(Rect2(x0, r.position.y, w, 1), Color(col.r, col.g, col.b, (0.25 + 0.75 * e) * a))
		draw_rect(Rect2(x0, r.end.y - 1, w, 1), Color(col.r, col.g, col.b, (0.15 + 0.5 * e) * a))
	draw_rect(Rect2(r.position.x + 1, r.position.y + 1, r.size.x - 2, r.size.y * 0.45), Color(1, 1, 1, 0.035 * a))
	for sdv in [0.0, 1.0]:
		var dx: float = r.position.x + sdv * r.size.x
		var dp := Vector2(dx, r.position.y + r.size.y * 0.5)
		draw_colored_polygon(PackedVector2Array([dp + Vector2(0, -4), dp + Vector2(4, 0), dp + Vector2(0, 4), dp + Vector2(-4, 0)]),
				Color(0.035, 0.04, 0.075, a))
		draw_polyline(PackedVector2Array([dp + Vector2(0, -4), dp + Vector2(4, 0), dp + Vector2(0, 4), dp + Vector2(-4, 0), dp + Vector2(0, -4)]),
				Color(col.r, col.g, col.b, a), 1.0)
	if shine >= 0.0 and shine <= 1.0:
		var sx := r.position.x - 20.0 + (r.size.x + 40.0) * shine
		for k in 8:
			var xx := sx + k * 2.0
			if xx > r.position.x and xx < r.end.x:
				draw_rect(Rect2(xx, r.position.y + 1, 2, r.size.y - 2), Color(1, 1, 1, 0.03 * (4.0 - absf(float(k) - 3.5)) * a))


func _pill(r: Rect2) -> void:
	_box(r, "panel")


var _fac_tex := {}


func _icon_for(icon: String) -> Texture2D:
	if icon.begins_with("fac:"):
		var fk := icon.substr(4)
		if not _fac_tex.has(fk):
			_fac_tex[fk] = load("res://assets/factory/%s.png" % fk)
		return _fac_tex[fk]
	if icon.begins_with("item:"):
		return _item_tex(icon.substr(5))
	if icon.begins_with("wp:"):
		return game.dungeon.wp_tex[int(icon.substr(3))]
	if icon.begins_with("ui3:"):
		return _u3(icon.substr(4))
	if icon.begins_with("gear:"):
		return game.gear.icon_of(icon.substr(5))
	if icon.begins_with("horse:"):
		var at := AtlasTexture.new()
		at.atlas = game.horse_tex["%s_idle" % icon.substr(6)]
		at.region = Rect2(10, 22, 50, 42)
		return at
	if icon.begins_with("town:"):
		return game.town.tx_(icon.substr(5))
	if icon.begins_with("seed:"):
		var key := icon.substr(5)
		if game.is_egg(key):
			return game.egg_tex(key)
		return seed_icon(key)
	return _ui_tex(icon)


var _veg_cache := {}


## 32x32-Gemüse-Symbol, sonst das Wachstumsbild der Pflanze
var _seed_cache := {}


## Samentüte: Papiertüte mit der Feldfrucht auf dem Etikett und einem Farbband in der Fruchtfarbe
func seed_icon(key: String) -> Texture2D:
	if _seed_cache.has(key):
		return _seed_cache[key]
	var base: Image = (load("res://assets/ui/seed_packet.png") as Texture2D).get_image()
	base.convert(Image.FORMAT_RGBA8)
	var ci: Image = crop_icon(key).get_image()
	ci.convert(Image.FORMAT_RGBA8)
	# Durchschnittsfarbe der Frucht fürs Band
	var acc := Color(0, 0, 0, 0)
	var n := 0
	for y in ci.get_height():
		for x in ci.get_width():
			var c := ci.get_pixel(x, y)
			if c.a > 0.5:
				acc += c
				n += 1
	var band := Color(0.6, 0.4, 0.3)
	if n > 0:
		band = Color(acc.r / n, acc.g / n, acc.b / n).lightened(0.05)
	for y in base.get_height():
		for x in base.get_width():
			var c2 := base.get_pixel(x, y)
			if c2.r > 0.99 and c2.g < 0.01 and c2.b > 0.99:
				base.set_pixel(x, y, band if y != 26 else band.lightened(0.25))
	var sm := ci.duplicate() as Image
	sm.resize(15, 15, Image.INTERPOLATE_NEAREST)
	base.blend_rect(sm, Rect2i(0, 0, 15, 15), Vector2i(8, 10))
	var tex := ImageTexture.create_from_image(base)
	_seed_cache[key] = tex
	return tex


func crop_icon(key: String) -> Texture2D:
	if not _veg_cache.has(key):
		var res: Texture2D = null
		if ResourceLoader.exists("res://assets/veg32/%s.png" % key):
			var t0: Texture2D = load("res://assets/veg32/%s.png" % key)
			if t0 != null:
				res = ImageTexture.create_from_image(t0.get_image())
		if res == null:
			var list: Array = game.crop_tex[key]
			res = list[4]
		_veg_cache[key] = res
	return _veg_cache[key]


func _slot_icon(slot: int) -> Texture2D:
	var tools: Array = game.TOOLS
	if slot < tools.size():
		var icon: String = tools[slot]["icon"]
		return _ui_tex(icon)
	var key: String = game._slot_seed_key(slot)
	if game.is_egg(key):
		return game.egg_tex(key)
	if key == "":
		return _ui_tex("basket")
	return seed_icon(key)


func _slot_name(slot: int) -> String:
	var tools: Array = game.TOOLS
	if slot < tools.size():
		var id: String = tools[slot]["id"]
		return "%s  Stufe %d" % [tools[slot]["name"], game.tool_lv[id]]
	var key: String = game._slot_seed_key(slot)
	if key == "":
		return ""
	var info: Dictionary = game.CROPS[key]
	if key == "ei":
		return "Pet-Ei  (%d Münzen)" % int(info["price"])
	if key == "fei":
		return "Fantasy-Ei  (selten) - schlüpft zu einem besonderen Pet"
	if bool(info.get("rare", false)):
		return "%s-Samen  (selten)  %s" % [info["name"], game.season_text(key)]
	return "%s-Samen  (%d Münzen)  %s" % [info["name"], info["price"], game.season_text(key)]


func _draw_icon(tex: Texture2D, p: Vector2, size: float, mod: Color = Color(1, 1, 1, 1)) -> void:
	var sz := tex.get_size()
	var sc := minf(size / sz.x, size / sz.y)
	if sc >= 1.0:
		sc = floorf(sc)
	var ds := sz * sc
	draw_texture_rect(tex, Rect2(p + (Vector2(size, size) - ds) * 0.5, ds), false, mod)


func _new_particle(anywhere: bool) -> Dictionary:
	return {
		"p": Vector2(randf_range(0.0, VW), randf_range(0.0, VH) if anywhere else -4.0),
		"v": Vector2(randf_range(-6.0, 6.0), randf_range(14.0, 34.0)),
		"ph": randf_range(0.0, 6.28),
		"c": randi() % 3,
	}


# ---------------------------------------------------------------- Zustand und Animation

var _last_mouse := Vector2(-999, -999)


func _process(delta: float) -> void:
	if game == null:
		return
	_map_t += delta
	var mp := get_viewport().get_mouse_position()
	var h := hit_at(mp)
	if h.is_empty() != hover.is_empty() or (not h.is_empty() and (h["t"] != hover.get("t") or h["i"] != hover.get("i"))):
		hover = h
		# Auswahl nur folgen, wenn die Maus wirklich bewegt wurde (sonst springt die Tastatur-Auswahl beim Blättern zurück)
		if mp.distance_to(_last_mouse) > 0.5:
			game.ui_hover(h)
		Input.set_default_cursor_shape(Input.CURSOR_ARROW if h.is_empty() else Input.CURSOR_POINTING_HAND)
	_last_mouse = mp
	if _flip_t < 1.0:
		_flip_t = minf(1.0, _flip_t + delta / 0.32)
		queue_redraw()
	_animate(delta)
	var s: int = game.season
	var want := 0
	while _sp.size() < want:
		_sp.append(_new_particle(true))
	while _sp.size() > want:
		_sp.pop_back()
	for pt in _sp:
		var pp: Vector2 = pt["p"]
		var v: Vector2 = pt["v"]
		var ph: float = pt["ph"]
		ph += delta * 1.5
		pt["ph"] = ph
		pp += Vector2(v.x + sin(ph) * 10.0, v.y * (0.6 if s == 3 else 0.9)) * delta
		if pp.y > VH + 4.0 or pp.x < -6.0 or pp.x > VW + 6.0:
			var np := _new_particle(false)
			pt["p"] = np["p"]
		else:
			pt["p"] = pp


func _animate(delta: float) -> void:
	_t += delta
	_dt = delta
	_intro = minf(1.0, _intro + delta / 1.0)
	if _cl < 0:
		_cl = int(game.coins)
		_cd = float(game.coins)
	elif int(game.coins) != _cl:
		var diff: int = int(game.coins) - _cl
		_cl = int(game.coins)
		_cpop = 1.0
		_floaters.append({"text": ("+%d" % diff) if diff > 0 else str(diff), "p": Vector2(52.0, 24.0),
				"t": 0.0, "c": C_ACC if diff > 0 else C_BAD})
	_cd = lerpf(_cd, float(game.coins), minf(1.0, delta * 7.0))
	if absf(_cd - float(game.coins)) < 0.5:
		_cd = float(game.coins)
	_cpop = maxf(0.0, _cpop - delta * 3.0)
	var cur := {"wood": int(game.wood), "stone": int(game.stone), "apple": int(game.forage["obst"]),
			"mushroom": int(game.forage["pilz"]),
			"fish": game.fish_count()}
	for k in cur.keys():
		var kk: String = k
		var v: int = cur[kk]
		if _rl.has(kk) and int(_rl[kk]) != v:
			_rpop[kk] = 1.0
			if v > int(_rl[kk]):
				var idx := RES_ORDER.find(kk)
				_floaters.append({"text": "+%d" % (v - int(_rl[kk])), "p": Vector2(14.0 + idx * 20.0, 52.0),
						"t": 0.0, "c": C_GOOD})
		_rl[kk] = v
	for k in _rpop.keys():
		var kk2: String = k
		_rpop[kk2] = maxf(0.0, float(_rpop[kk2]) - delta * 3.0)
	if int(game.selected) != _sel_l:
		_sel_l = int(game.selected)
		_sel_pop = 1.0
	_sel_pop = maxf(0.0, _sel_pop - delta * 4.0)
	_menu_t = move_toward(_menu_t, 1.0 if game.menu_open else 0.0, delta * 6.0)
	for i in range(_floaters.size() - 1, -1, -1):
		var fl: Dictionary = _floaters[i]
		fl["t"] = float(fl["t"]) + delta
		if float(fl["t"]) > 1.1:
			_floaters.remove_at(i)
	if int(game.quest_i) < game.QUESTS.size():
		var q: Dictionary = game.QUESTS[game.quest_i]
		var frac := float(mini(game._quest_value(), int(q["amount"]))) / float(q["amount"])
		if int(game.quest_i) != _qi:
			_qi = int(game.quest_i)
			_qfill = frac
		_qfill = lerpf(_qfill, frac, minf(1.0, delta * 6.0))
	var msg: String = game.message
	if msg != _toast_msg:
		_toast_msg = msg
		_toast_age = 0.0
	else:
		_toast_age += delta


# ---------------------------------------------------------------- Hauptzeichnung

func _draw() -> void:
	if game == null:
		return
	hits.clear()
	blur_rects.clear()
	draw_transform_now = Transform2D.IDENTITY
	if _logo != null:
		_logo.visible = false
	if game.title_open:
		_draw_title()
		return
	var dusk: float = game.day_time / game.DAY_LENGTH

	var pcols := [
		[Color(1.0, 0.8, 0.9), Color(1.0, 0.7, 0.8), Color(0.95, 0.9, 0.95)],
		[Color.WHITE, Color.WHITE, Color.WHITE],
		[Color(0.95, 0.5, 0.15), Color(0.8, 0.35, 0.1), Color(0.95, 0.75, 0.2)],
		[Color(1, 1, 1), Color(0.9, 0.95, 1.0), Color(1, 1, 1)],
	]
	var cols: Array = pcols[game.season]
	for pt in _sp:
		var pc: Color = cols[int(pt["c"])]
		var pp: Vector2 = pt["p"]
		var size := Vector2(3, 2) if game.season == 2 else Vector2(2, 2)
		draw_rect(Rect2(pp.round(), size), pc)

	# offene Menüs schieben die Anzeige sanft aus dem Bild
	var mh := _ease(clampf(_menu_t * 1.4, 0.0, 1.0)) if game.menu_open or _menu_t > 0.02 else 0.0
	_shift(Vector2(-(1.0 - _ie(0.0) + mh) * 140.0, 0.0))
	_draw_resources()
	if not game.indoor and not game.dun and game.area != "wild":
		_draw_quest()
	if game.dun or game.area == "wild":
		_draw_hearts()
	if game.area == "wild" and not game.dun:
		_draw_chain()
	_shift(Vector2((1.0 - _ie(0.1) + mh) * 140.0, 0.0))
	_draw_daycard(dusk)
	if game.dun:
		_draw_dun_map()
	if game.area == "wild" and not game.dun:
		_draw_wild_minimap()
	_draw_buff_row(168.0 if game.dun else (116.0 if game.area == "wild" else (78.0 if game.moon_open() and game.moon_phase() == 6 else 62.0)))
	_shift(Vector2(0.0, (1.0 - _ie(0.35) + mh) * 60.0))
	if game.combat_bar and not (game.area == "wild" and game.wildnis.build_on) and not (game.build_open and game.place_mode != ""):
		_draw_combat_bar()
	elif game.dun:
		_draw_weapon_bar()
	elif game.build_open and game.place_mode != "":
		_draw_build_pal()
	elif not game.decor_edit:
		_draw_hotbar()
	_shift(Vector2.ZERO)
	if game.decor_edit:
		_draw_edit_panel()

	for fl in _floaters:
		var ft: float = fl["t"]
		var fc: Color = fl["c"]
		var fp: Vector2 = fl["p"]
		_text(fp + Vector2(0, -ft * 14.0), str(fl["text"]), S_SM, Color(fc.r, fc.g, fc.b, 1.0 - ft / 1.1))

	if not game.decor_edit:
		_draw_hints()
		if game.board_near() and not game.menu_open:
			_draw_orders()
	_draw_toast()
	_draw_gruft_time()
	if game.dun:
		_draw_boss_bar()
		_draw_portal_hud()
	_draw_fish_game()
	_draw_banner()
	_draw_ach_toast()
	_draw_area_banner()
	_draw_coop_hud()
	_draw_crop_card()

	if not game.dlg.is_empty():
		_draw_dialog()

	if game.trans_t >= 0.0:
		_draw_loading()
	if not game.cine.is_empty():
		_draw_cine()

	if game.sleep_t > 0.0:
		draw_rect(Rect2(0, 0, VW, VH), Color(0, 0, 0.02, clampf(game.sleep_t * 1.5, 0.0, 1.0)))
		if game.sleep_t > 0.6:
			_text(Vector2(0, VH * 0.5), "Zzz...", S_LG, Color(1, 1, 1, clampf(game.sleep_t, 0.0, 1.0)),
					HORIZONTAL_ALIGNMENT_CENTER, VW)

	if game.menu_open or _menu_t > 0.02:
		var me := _ease(_menu_t)
		_scrim(me)
		_in_menu = true
		var sc := 0.94 + 0.06 * me
		var mo := Vector2(VW * 0.5, VH * 0.5) * (1.0 - sc) + Vector2(0.0, (1.0 - me) * 10.0)
		draw_set_transform(mo, 0.0, Vector2(sc, sc))
		draw_transform_now = Transform2D(0.0, Vector2(sc, sc), 0.0, mo)
		var page: String = game.menu_page
		# alle Menüs im Abendgold-Stil; auch das Buch (Guide, Erfolge) hat dunkle Seiten
		_light = false
		_book_dark(page == "guide" or page == "achievements")
		if page == "main":
			_draw_menu()
		elif page == "inventory":
			_draw_inventory()
		elif page == "held":
			_draw_hero()
		elif page == "guide":
			_draw_guide()
		elif page == "cooking":
			_draw_cooking()
		elif page == "vault":
			_draw_vault()
		elif page == "travel":
			_draw_travel()
		elif page == "shop":
			_draw_shop()
		elif page == "look":
			_draw_look()
		elif page == "achievements":
			_draw_achievements()
		elif page == "petcare":
			_draw_petcare()
		elif page == "map":
			_draw_bigmap()
		elif page == "coop":
			_draw_coop()
		elif page == "forge":
			_draw_forge()
		elif page == "kostuem":
			_draw_costume()
		elif page == "klasse":
			_draw_klasse()
		else:
			_draw_credits()
		_light = false
		_in_menu = false
		_book_dark(false)
		_shift(Vector2.ZERO)


const SCENE_TIPS := {
	"farm": ["Gieße deine Felder jeden Tag, sonst wachsen sie nicht.", "Zäune halten Tiere und Wölfe fern."],
	"town": ["Sprich mit allen Bewohnern: Ein gelbes ! bedeutet Auftrag.", "Im Menü findest du Reisen, Kochen und Erfolge."],
	"graveyard": ["Skelette und Geister streifen hier. Bring Heiltränke mit.", "Hinter der Kirche ruhen die Seelen von Sonnental."],
	"forest": ["Pilze und Beeren wachsen nur im Wald. Pfifferlinge sind selten.", "Wölfe jagen nachts, nimm eine Waffe mit."],
	"shore": ["Am Seeufer wachsen Schilf und Beeren. Schleime lauern im Wasser.", "Gekochte Gerichte geben dir Stärke für jede Reise."],
	"desert": ["Die Wüste ist heiß und gefährlich: Schlangen und Skorpione!", "Gerichte mit Schutz-Effekt lohnen sich hier."],
	"sea": ["Unter Wasser findest du Perlen und seltene Fische.", "Atme nicht zu lange ein: Die Tiefe ist dunkel."],
	"space": ["Auf der Raumstation sind die Gegner schnell. Bring Heiltränke mit.", "Die Schwerkraft ist anders: Weiche aus!"],
	"gruft": ["Die Uralte Gruft verändert sich bei jedem Besuch.", "Fackeln zeigen dir den Weg, aber auch deinen Feinden."],
	"dungeon": ["Je tiefer die Höhle, desto besser die Beute.", "Ein Lift bringt dich zum letzten Kontrollpunkt zurück."],
}
const SCENE_NAMES := {"farm": "Sonnenhof", "town": "Sonnental", "forest": "Wildwald", "graveyard": "Friedhof", "shore": "Seeufer", "desert": "Wüste",
	"sea": "Versunkene Tiefe", "space": "Raumstation", "gruft": "Uralte Gruft", "dungeon": "Mondhöhle"}


## Animierte Kulisse für Ladebild und kleine Szenen (rein prozedural, 640x360)
func _draw_scene(kind: String, t: float, a: float) -> void:
	var tops := {"farm": Color(0.45, 0.7, 0.95), "town": Color(0.5, 0.65, 0.95), "forest": Color(0.12, 0.25, 0.28), "graveyard": Color(0.05, 0.07, 0.14), "shore": Color(0.45, 0.75, 0.95),
		"desert": Color(0.95, 0.65, 0.35), "sea": Color(0.03, 0.18, 0.35), "space": Color(0.02, 0.02, 0.1), "gruft": Color(0.05, 0.04, 0.08), "dungeon": Color(0.06, 0.07, 0.14)}
	var bots := {"farm": Color(0.95, 0.85, 0.6), "town": Color(0.98, 0.82, 0.62), "forest": Color(0.3, 0.5, 0.35), "graveyard": Color(0.2, 0.25, 0.35), "shore": Color(0.95, 0.9, 0.75),
		"desert": Color(1.0, 0.88, 0.55), "sea": Color(0.1, 0.5, 0.6), "space": Color(0.15, 0.08, 0.3), "gruft": Color(0.2, 0.1, 0.18), "dungeon": Color(0.14, 0.12, 0.26)}
	var c1: Color = tops.get(kind, tops["farm"])
	var c2: Color = bots.get(kind, bots["farm"])
	for y in range(0, 360, 12):
		draw_rect(Rect2(0, y, VW, 12), c1.lerp(c2, float(y) / 360.0 * 1.15) * Color(1, 1, 1, a))
	var night: bool = kind in ["space", "gruft", "dungeon", "sea", "graveyard"]
	if night:
		for n in 60:
			var sx := fposmod(float(n * 97) + t * (3.0 + float(n % 4)), VW)
			var sy := float((n * 53) % 250)
			draw_rect(Rect2(floorf(sx), sy, 1 + n % 2, 1 + n % 2), Color(1, 1, 1, (0.4 + 0.4 * sin(t * 2.0 + float(n))) * a))
	else:
		draw_circle(Vector2(480, 80 + sin(t * 0.5) * 3.0), 26.0, Color(1.0, 0.95, 0.7, 0.9 * a))
		for n in 4:
			var cx := fposmod(float(n * 190) + t * (6.0 + float(n) * 2.0), VW + 120.0) - 60.0
			draw_rect(Rect2(floorf(cx), 40 + n * 22, 60, 8), Color(1, 1, 1, 0.5 * a))
			draw_rect(Rect2(floorf(cx) + 10, 36 + n * 22, 36, 6), Color(1, 1, 1, 0.5 * a))
	if kind == "space":
		draw_circle(Vector2(150, 230), 70.0, Color(0.15, 0.35, 0.6, a))
		draw_circle(Vector2(130, 215), 48.0, Color(0.25, 0.5, 0.75, a))
	# Hügelschichten
	var layer_cols := {"farm": Color(0.3, 0.55, 0.25), "town": Color(0.35, 0.5, 0.3), "forest": Color(0.05, 0.14, 0.1), "graveyard": Color(0.03, 0.04, 0.07), "shore": Color(0.2, 0.55, 0.65),
		"desert": Color(0.78, 0.45, 0.2), "sea": Color(0.02, 0.1, 0.2), "space": Color(0.08, 0.06, 0.18), "gruft": Color(0.03, 0.02, 0.05), "dungeon": Color(0.04, 0.04, 0.1)}
	var lc: Color = layer_cols.get(kind, layer_cols["farm"])
	for L in 3:
		var base := 250.0 + float(L) * 36.0
		var pts := PackedVector2Array()
		pts.append(Vector2(0, 360))
		for x in range(0, 661, 20):
			var h := base - 22.0 * sin(float(x) * 0.012 + float(L) * 2.0 + t * 0.05 * float(L)) - 10.0 * sin(float(x) * 0.031 + float(L))
			pts.append(Vector2(x, h))
		pts.append(Vector2(660, 360))
		var shade := lc.darkened(0.12 * float(2 - L))
		draw_colored_polygon(pts, Color(shade.r, shade.g, shade.b, a))
	# Motive
	var gy := 300.0
	if kind == "forest" or kind == "farm" or kind == "town":
		for n in 9:
			var tx := float(n * 76 + 20) + (n % 2) * 12.0
			var ty := gy + 36.0 + float(n % 3) * 6.0
			var sw := roundf(sin(t * 1.3 + float(n)) * 1.0)
			var tc := Color(0.06, 0.2, 0.12, a) if kind == "forest" else Color(0.18, 0.4, 0.2, a)
			draw_colored_polygon(PackedVector2Array([Vector2(tx + sw, ty - 54), Vector2(tx - 14, ty), Vector2(tx + 14, ty)]), tc)
			draw_rect(Rect2(tx - 2, ty, 4, 6), Color(0.25, 0.15, 0.1, a))
	elif kind == "desert":
		for n in 5:
			var cx2 := float(n * 140 + 40)
			var cy2 := gy + 40.0
			var cc := Color(0.2, 0.45, 0.2, a)
			draw_rect(Rect2(cx2 - 4, cy2 - 40, 8, 40), cc)
			draw_rect(Rect2(cx2 - 14, cy2 - 28, 10, 5), cc)
			draw_rect(Rect2(cx2 - 14, cy2 - 36, 5, 13), cc)
			draw_rect(Rect2(cx2 + 4, cy2 - 22, 10, 5), cc)
			draw_rect(Rect2(cx2 + 9, cy2 - 32, 5, 15), cc)
	elif kind == "shore":
		for n in 14:
			var rx := float(n * 48 + 10)
			var rsw := roundf(sin(t * 1.5 + float(n)) * 2.0)
			draw_rect(Rect2(rx + rsw, 300, 2, 40), Color(0.25, 0.5, 0.25, a))
			draw_rect(Rect2(rx + rsw - 1, 296, 4, 8), Color(0.45, 0.3, 0.15, a))
		for n in 7:
			var wx := fposmod(float(n * 110) + t * 14.0, VW + 40.0) - 20.0
			draw_rect(Rect2(floorf(wx), 330 + (n % 3) * 8, 24, 2), Color(1, 1, 1, 0.35 * a))
	elif kind == "sea":
		for n in 24:
			var bx := float((n * 61) % 640)
			var by := 360.0 - fposmod(t * (14.0 + float(n % 5) * 5.0) + float(n * 40), 380.0)
			draw_circle(Vector2(bx + sin(t + float(n)) * 4.0, by), 1.5 + float(n % 3), Color(0.7, 0.95, 1.0, 0.5 * a))
		for n in 3:
			var fx := fposmod(float(n * 260) + t * (20.0 + float(n) * 8.0), VW + 60.0) - 30.0
			draw_rect(Rect2(floorf(fx), 150 + n * 40, 14, 5), Color(0.9, 0.7, 0.3, 0.8 * a))
			draw_rect(Rect2(floorf(fx) - 5, 151 + n * 40, 5, 3), Color(0.9, 0.7, 0.3, 0.8 * a))
	elif kind == "graveyard":
		for n in 12:
			var gx := float(n * 54 + 18)
			draw_rect(Rect2(gx, 318, 16, 22), Color(0.12, 0.14, 0.2, a))
			draw_rect(Rect2(gx + 2, 314, 12, 6), Color(0.12, 0.14, 0.2, a))
			draw_rect(Rect2(gx + 7, 322, 2, 10), Color(0.2, 0.22, 0.3, a))
		for n in 6:
			var mx := fposmod(float(n * 120) + t * 10.0, VW + 80.0) - 40.0
			draw_rect(Rect2(floorf(mx), 300 + (n % 3) * 14, 70, 6), Color(0.7, 0.8, 0.9, 0.12 * a))
	elif kind == "gruft" or kind == "dungeon":
		for n in 4:
			var ax := float(n * 170 + 40)
			draw_rect(Rect2(ax, 150, 14, 200), Color(0.1, 0.08, 0.13, a))
			draw_rect(Rect2(ax + 90, 150, 14, 200), Color(0.1, 0.08, 0.13, a))
			var fl := 0.6 + 0.4 * sin(t * 9.0 + float(n))
			draw_circle(Vector2(ax + 52, 230), 5.0 + fl * 2.0, Color(1.0, 0.6, 0.2, 0.7 * a))
	elif kind == "space":
		for n in 3:
			draw_rect(Rect2(float(n * 220 + 30), 290.0, 120, 14), Color(0.25, 0.28, 0.4, a))
			draw_rect(Rect2(float(n * 220 + 50), 276.0, 80, 14), Color(0.35, 0.38, 0.55, a))


var _load_tex := {}
const LOAD_SUB := {"farm": "Dein Hof", "town": "Das Dorf am Fluss", "forest": "Tief im Grünen", "graveyard": "Wo die Laternen flackern",
	"shore": "Am stillen Wasser", "desert": "Heiß und weit", "sea": "Unter den Wellen", "space": "Zwischen den Sternen",
	"gruft": "100 Ebenen tief", "dungeon": "Nur bei Vollmond"}


func _draw_loading() -> void:
	var tt: float = game.trans_t
	var ln: float = game.trans_len
	var al: float = clampf(tt / 0.4, 0.0, 1.0) if tt < 1.0 else clampf((ln - 0.1 - tt) / 0.5, 0.0, 1.0)
	var kind: String = game.trans_kind
	if kind == "" or not SCENE_NAMES.has(kind):
		kind = "town" if game.area == "town" else "farm"
		if game.dun:
			kind = "dungeon"
	var prog := clampf(tt / maxf(0.1, ln - 0.2), 0.0, 1.0)
	# Hintergrund: echtes Panorama (langsame Kamerafahrt), sonst die gezeichnete Kulisse
	if kind in ["farm", "town"]:
		if not _load_tex.has(kind):
			_load_tex[kind] = load("res://assets/ui/load_%s.png" % kind)
		var bt: Texture2D = _load_tex[kind]
		var zm := 1.12 - 0.08 * prog
		var sz := Vector2(VW, VH) * zm
		var off := Vector2(-(sz.x - VW) * (0.2 + 0.6 * prog), -(sz.y - VH) * 0.5)
		draw_texture_rect(bt, Rect2(off, sz), false, Color(1, 1, 1, al))
	else:
		_draw_scene(kind, tt + 5.0, al)
	# Vignette und warme Lichtstimmung
	for k in 12:
		var e := float(k) / 12.0
		draw_rect(Rect2(0, e * 40.0, VW, 40.0 / 12.0 + 0.5), Color(0.02, 0.02, 0.05, (0.55 - e * 0.5) * al))
		draw_rect(Rect2(0, VH - 90.0 + e * 90.0, VW, 90.0 / 12.0 + 0.5), Color(0.02, 0.02, 0.05, (0.05 + e * 0.75) * al))
		draw_rect(Rect2(e * 50.0, 0, 50.0 / 12.0 + 0.5, VH), Color(0, 0, 0, (0.4 - e * 0.4) * al))
		draw_rect(Rect2(VW - (e + 1.0 / 12.0) * 50.0, 0, 50.0 / 12.0 + 0.5, VH), Color(0, 0, 0, (0.4 - e * 0.4) * al))
	# Lichtpartikel steigen auf
	for k in 18:
		var ph := fmod(_t * 0.07 * (1.0 + float(k % 5) * 0.2) + float(k) * 0.137, 1.0)
		var px := fmod(float(k) * 97.0 + sin(_t * 0.6 + float(k)) * 12.0, VW)
		var py := VH - ph * (VH + 20.0)
		var pa := sin(ph * PI) * 0.6 * al
		draw_rect(Rect2(px, py, 2, 2), Color(1.0, 0.9, 0.6, pa))
		draw_rect(Rect2(px - 1, py - 1, 4, 4), Color(1.0, 0.85, 0.5, pa * 0.25))
	# Titelband in der Mitte
	var name: String = str(SCENE_NAMES.get(kind, ""))
	var ta := clampf((tt - 0.15) / 0.5, 0.0, 1.0) * al
	var nf := _ui_font(26)
	var nw := nf.get_string_size(name, HORIZONTAL_ALIGNMENT_LEFT, -1, 26).x
	var bw := maxf(220.0, nw + 90.0)
	var slide := (1.0 - ta) * 10.0
	var br := Rect2((VW - bw) * 0.5, 120.0 + slide, bw, 54.0)
	_fancy(br, C_ACC, ta, fmod(_t * 0.35, 1.6))
	draw_string(nf, Vector2(br.position.x, br.position.y + 33.0) + Vector2(1, 2), name, HORIZONTAL_ALIGNMENT_CENTER, bw, 26, Color(0, 0, 0, 0.6 * ta))
	draw_string(nf, Vector2(br.position.x, br.position.y + 33.0), name, HORIZONTAL_ALIGNMENT_CENTER, bw, 26, Color(C_ACC.r, C_ACC.g, C_ACC.b, ta))
	_text(Vector2(br.position.x, br.position.y + 47.0), str(LOAD_SUB.get(kind, "")), S_SM, Color(0.95, 0.9, 0.8, 0.85 * ta), HORIZONTAL_ALIGNMENT_CENTER, bw)
	# Zierlinien links und rechts vom Band
	for sd in [-1.0, 1.0]:
		var x0: float = VW * 0.5 + sd * (bw * 0.5 + 8.0)
		draw_line(Vector2(x0, br.position.y + 27.0), Vector2(x0 + sd * 40.0 * ta, br.position.y + 27.0), Color(C_ACC.r, C_ACC.g, C_ACC.b, 0.7 * ta), 1.0)
		draw_rect(Rect2(x0 + sd * 40.0 * ta - 1.5, br.position.y + 25.5, 3, 3), Color(C_ACC.r, C_ACC.g, C_ACC.b, ta))
	# Tipp auf dunklem Glasband
	draw_rect(Rect2(0, 0, VW, VH), Color(0.02, 0.02, 0.05, 0.12 * al))
	_fancy(Rect2(VW * 0.5 - 190.0, VH - 66.0, 380.0, 32.0), C_ACC, al * 0.95)
	var tips: Array = SCENE_TIPS.get(kind, SCENE_TIPS["farm"])
	var tip := str(tips[int(float(kind.length()) + float(game.day)) % tips.size()])
	_text(Vector2(0, VH - 55.0), "Tipp", S_XS, Color(C_ACC.r, C_ACC.g, C_ACC.b, 0.9 * al), HORIZONTAL_ALIGNMENT_CENTER, VW)
	_text(Vector2(0, VH - 43.0), tip, S_SM, Color(1, 1, 1, 0.9 * al), HORIZONTAL_ALIGNMENT_CENTER, VW)
	# Fortschritt: goldener Pfad mit laufender Figur
	var pw := 200.0
	var px0 := (VW - pw) * 0.5
	var py0 := VH - 16.0
	draw_rect(Rect2(px0 - 1, py0 - 1, pw + 2, 5), Color(0, 0, 0, 0.5 * al))
	draw_rect(Rect2(px0, py0, pw, 3), Color(1, 1, 1, 0.12 * al))
	draw_rect(Rect2(px0, py0, pw * prog, 3), Color(C_ACC.r, C_ACC.g, C_ACC.b, al))
	draw_rect(Rect2(px0, py0, pw * prog, 1), Color(1, 1, 0.9, 0.6 * al))
	var hx := px0 + pw * prog
	draw_circle(Vector2(hx, py0 + 1.5), 3.0 + sin(_t * 8.0), Color(1.0, 0.9, 0.55, 0.35 * al))
	var wt: Texture2D = game.player_tex.get("walk")
	if wt != null:
		var fr := int(_t * 10.0) % 8
		var fs: Vector2 = game.PLAYER_FRAME * game.PLAYER_HD
		draw_texture_rect_region(wt, Rect2(hx - 54.0, py0 - 44.0, 108.0, 72.0), Rect2(fr * fs.x, 0, fs.x, fs.y), Color(1, 1, 1, al))


## Kleine Szene (Mini-Video): Kulisse, Balken, Untertitel, E überspringt
func _draw_cine() -> void:
	var c: Dictionary = game.cine
	var t: float = c["t"]
	var lines: Array = c["lines"]
	var total := float(lines.size()) * 3.0
	var al := clampf(t / 0.6, 0.0, 1.0) * clampf((total + 0.6 - t) / 0.6, 0.0, 1.0)
	_draw_scene(str(c["kind"]), t, 1.0)
	draw_rect(Rect2(0, 0, VW, VH), Color(0, 0, 0, 1.0 - al))
	var bar := 38.0 * clampf(t / 0.8, 0.0, 1.0)
	draw_rect(Rect2(0, 0, VW, bar), Color.BLACK)
	draw_rect(Rect2(0, VH - bar, VW, bar), Color.BLACK)
	var li := mini(int(t / 3.0), lines.size() - 1)
	var lt := t - float(li) * 3.0
	var txt: String = lines[li]
	var shown := mini(txt.length(), int(lt * 30.0))
	var fa := clampf(lt / 0.3, 0.0, 1.0) * clampf((3.0 - lt) / 0.3, 0.0, 1.0)
	_text(Vector2(60, VH - bar - 14.0), txt.substr(0, shown), S_MD, Color(1, 1, 1, maxf(fa, 0.6)), HORIZONTAL_ALIGNMENT_LEFT, VW - 120.0)
	_text(Vector2(0, VH - 12.0), "E überspringen", S_XS, Color(1, 1, 1, 0.5), HORIZONTAL_ALIGNMENT_RIGHT, VW - 12.0)


var _npc_tex_c := {}


func _npc_tex(hair: String) -> Texture2D:
	if not _npc_tex_c.has(hair):
		var raw := load("res://assets/sunnyside/hd/player_%s_idle.png" % hair) as Texture2D
		_npc_tex_c[hair] = ImageTexture.create_from_image(raw.get_image())
	return _npc_tex_c[hair]


func _draw_dialog() -> void:
	var dg: Dictionary = game.dlg
	var id: String = dg["npc"]
	var npc: Dictionary = game.town.NPCS.get(id, {"name": str(dg.get("title", "Lagerplatz")), "title": "", "hair": "", "tint": Color.WHITE})
	var lines: Array = dg["lines"]
	var i: int = int(dg["i"])
	var text: String = lines[i]
	var shown := mini(text.length(), int(float(dg["t"]) * 48.0))
	var cs: Array = dg.get("choices", [])
	var ready: bool = game._dlg_choice_ready()
	var extra := 0.0
	if ready:
		extra = 4.0 + 17.0 * cs.size()
	var r := Rect2(70.0, VH - 100.0 - extra, 500.0, 78.0 + extra)
	_hit(Rect2(0, 0, VW, VH), "dlg")
	# Nachtglas-Karte mit Goldkante, Porträt im runden Medaillon
	var cr0 := r.grow(4.0)
	for k in 4:
		var gsh := cr0.grow(2.0 + k * 2.0)
		gsh.position.y += 4.0
		_dsb(_gbox("dlg_sh", Color(0, 0, 0, 0.08), Color(0, 0, 0, 0), 14, 0), gsh)
	blur_rect(cr0, 5.0)
	_grad_rr(cr0, 12.0, Color(UI_TOP.r, UI_TOP.g, UI_TOP.b, 0.95), Color(UI_BOT.r, UI_BOT.g, UI_BOT.b, 0.96))
	_rim_rr(cr0, 12.0, Color(0, 0, 0, 0.6))
	_rim_rr(cr0.grow(-1.0), 11.0, UI_RIM)
	draw_line(Vector2(cr0.position.x + 16, cr0.position.y + 1.5), Vector2(cr0.end.x - 16, cr0.position.y + 1.5), Color(1, 0.95, 0.8, 0.35), 1.0)
	var pr := Rect2(r.position.x + 6.0, r.position.y + 6.0, 54.0, 54.0)
	var pcn := pr.get_center()
	draw_circle(pcn + Vector2(0, 2), 27.0, Color(0, 0, 0, 0.4))
	draw_circle(pcn, 27.0, UI_GOLD2)
	draw_circle(pcn, 25.5, Color("2c3a5a"))
	draw_circle(pcn + Vector2(0, 10), 22.0, Color("3a4c70"))
	var hair: String = npc["hair"]
	if hair == "":
		# Lagerfeuer statt Porträt
		var cff := int(_t * 7.0) % 3
		draw_texture_rect_region(game.TEX_CAMPFIRE, Rect2(pr.position.x + 14.0, pr.position.y + 6.0, 24.0, 48.0), Rect2(cff * 16, 0, 16, 32))
	else:
		var t := _npc_tex(hair)
		var tint: Color = npc["tint"]
		var fr := int(_t * 6.0) % 9
		draw_texture_rect_region(t, Rect2(pcn.x - 105.0, pcn.y - 58.0, 211.0, 141.0), Rect2(fr * 192, 0, 192, 128), tint)
		draw_arc(pcn, 26.0, 0.0, TAU, 40, UI_GOLD, 1.5, true)
	_text(Vector2(r.position.x + 68.0, r.position.y + 20.0), "%s" % npc["name"], S_MD, C_ACC)
	_text(Vector2(r.position.x + 68.0 + _tw(str(npc["name"]), S_MD) + 8.0, r.position.y + 20.0), str(npc["title"]), S_SM, C_MUT)
	# Freundschaftsherzen
	var hn: int = game.hearts(id)
	for k in (10 if game.town.NPCS.has(id) else 0):
		var hp := Vector2(r.end.x - 118.0 + k * 11.0, r.position.y + 12.0)
		var hc := Color(0.86, 0.25, 0.36) if k < hn else Color(1, 1, 1, 0.15)
		draw_rect(Rect2(hp, Vector2(3, 3)), hc)
		draw_rect(Rect2(hp + Vector2(4, 0), Vector2(3, 3)), hc)
		draw_rect(Rect2(hp + Vector2(0, 2), Vector2(7, 2)), hc)
		draw_rect(Rect2(hp + Vector2(1, 4), Vector2(5, 1)), hc)
		draw_rect(Rect2(hp + Vector2(2, 5), Vector2(3, 1)), hc)
		draw_rect(Rect2(hp + Vector2(3, 6), Vector2(1, 1)), hc)
	draw_multiline_string(_ui_font(S_SM), Vector2(r.position.x + 68.0, r.position.y + 38.0), text.substr(0, shown),
			HORIZONTAL_ALIGNMENT_LEFT, 420.0, S_MD, 3, C_TXT)
	var key := "A" if game.pad_mode else "E"
	if ready:
		for n in cs.size():
			var cr := Rect2(r.position.x + 68.0, r.position.y + 76.0 + n * 17.0, 420.0, 16.0)
			_hit(cr, "dlgc", n)
			if n == int(dg["sel"]):
				_row_hl(cr)
			_text(Vector2(cr.position.x + 6.0, cr.position.y + 11.0), "%d  %s" % [n + 1, str(cs[n]["label"])], S_MD, C_ACC if n == int(dg["sel"]) else C_TXT)
	elif shown >= text.length():
		var more := "weiter" if i + 1 < lines.size() else ("annehmen" if str(dg["after"]) in ["accept", "s_accept"] else ("abgeben" if str(dg["after"]) in ["turnin", "s_turnin"] else "schließen"))
		_text(Vector2(r.end.x - 90.0, r.end.y - 8.0 + roundf(sin(_t * 5.0) * 1.0)), "%s %s" % [key, more], S_SM, C_ACC)
	_light = false


## Bestellbrett: drei Bestellungen mit Bild, Menge, Vorrat und Lohn
func _order_icon(k: String) -> Texture2D:
	if k.begins_with("c:"):
		return crop_icon(k.substr(2))
	var fid := k.substr(2)
	var m := {"frischei": "ei", "kaese": "kaese_gouda", "brotlaib": "brot", "konserve": "konserve", "obst": "obst"}
	return _item_tex(str(m.get(fid, fid)))


func _draw_orders() -> void:
	var r := Rect2(VW - 196, 100, 188, 26.0 + 30.0 * float(game.orders.size()))
	_box(r, "panel")
	_text(Vector2(r.position.x + 8, r.position.y + 14), "Bestellungen aus Sonnental", S_SM, C_ACC)
	for k in game.orders.size():
		var o: Dictionary = game.orders[k]
		var y: float = r.position.y + 22.0 + float(k) * 30.0
		var ok: bool = bool(o["done"])
		var have: int = game.order_have(str(o["k"]))
		_box(Rect2(r.position.x + 6, y, 24, 24), "slot")
		var it: Texture2D = _order_icon(str(o["k"]))
		if it != null:
			_draw_icon(it, Vector2(r.position.x + 8, y + 2), 20.0)
		_text(Vector2(r.position.x + 36, y + 10), "%dx %s" % [int(o["n"]), game.order_name(str(o["k"]))], S_SM, C_MUT if ok else C_TXT)
		var st := "geliefert" if ok else "%s · du hast %d" % [str(o.get("who", "")), have]
		_text(Vector2(r.position.x + 36, y + 21), st, S_XS, C_GOOD if ok or have >= int(o["n"]) else C_MUT)
		_text(Vector2(r.position.x + 36, y + 10), "%d M" % int(o["pay"]), S_SM, C_ACC, HORIZONTAL_ALIGNMENT_RIGHT, r.size.x - 44)


func _hint_text() -> String:
	var hint_s := ""
	if game.dun:
		hint_s = str(game.dungeon.hint)
	elif game.indoor:
		hint_s = str(game.interior.hint)
	elif game.horse_hint() != "":
		hint_s = game.horse_hint()
	elif game.pet_hint() != "":
		hint_s = game.pet_hint()
	elif game.area == "town" and not game.folk.near(game.player).is_empty():
		hint_s = "Mit %s sprechen" % str(game.folk.near(game.player)["name"])
	elif game.area == "town" and game.town.cellar_near(game.player):
		hint_s = "Kellertreppe betreten (Gruft)"
	elif game.area == "town" and game.town.grave_near(game.player):
		hint_s = "Friedhof betreten"
	elif game.moon_open() and game.area == "farm" and game.town.cave_near(game.player):
		hint_s = "Mondhöhle betreten"
	elif game.area == "farm" and game.town.forest_near(game.player):
		hint_s = "Wildwald betreten"
	elif game.area == "town" and game.town.smith_near(game.player):
		hint_s = "Schmied: Waffen aufwerten"
	elif game.whirl_near():
		hint_s = "In den Strudel tauchen"
	elif game.meteor_near():
		hint_s = "Durch das Alien-Portal"
	elif game.gruft_hint() != "":
		hint_s = game.gruft_hint()
	elif game.area == "town" and not game.indoor and game.town.market_near(game.player):
		hint_s = "Händler: kaufen und verkaufen"
	elif game.place_mode != "" and game.build_open:
		hint_s = ""
	elif game.board_near():
		hint_s = "E - Erntefest: beste Ernte zeigen" if game.fest_today() and game.fest_done != game.day else "E - Bestellungen liefern"
	elif game.hive_near() >= 0:
		var hh: int = int(game.hives[game.hive_near()]["honey"])
		hint_s = ("E - Honig ernten (%d)" % hh) if hh > 0 else "E - Bienenstock (noch kein Honig)"
	elif game.area == "stall":
		hint_s = game.stall.hint()
	elif game.area == "wild":
		hint_s = game.wildnis.hint()
	elif game.wild_gate_near():
		hint_s = "E - Wildnis betreten"
	elif game.waystone_near():
		hint_s = "E - Portalstein (%d Lagerplätze verbunden)" % game.wildnis.portal_list().size()
	elif game.gh_door_near():
		hint_s = "E - Gewächshaus betreten"
	elif game.ranch_gate_near():
		hint_s = "E - Monsterhof betreten (%d Monster)" % game.tame.tamed.size()
	elif game.stall_door_near() != "":
		hint_s = "E - Hühnerstall betreten" if game.stall_door_near() == "coop" else "E - Scheune betreten"
	elif game.gh_tap_near():
		hint_s = "E - Gießanlage: alle Beete gießen" if game.gh_tap_day != game.day else "E - Gießanlage (heute schon an)"
	elif game.area == "farm" and not game.indoor and not game.dun and game.town.pen_near(game.player) >= 0:
		var pk: int = game.town.pen_near(game.player)
		var pp: Dictionary = game.town.pens[pk]
		hint_s = ("E - %s ist satt" if bool(pp["fed"]) else "E - %s füttern (3 Feldfrüchte)") % str(game.town.PEN_INFO[pp["k"]]["name"])
	elif game.place_mode != "":
		hint_s = "Klick: setzen   Rechtsklick: %s   Esc: fertig" % ("entfernen" if game.place_mode == "fence" else "abbrechen")
	elif game.area == "farm" and not game.indoor and not game.dun and (not game.town.pending.is_empty() or game.town.fence_kit > 0) and int(game.anim_t) % 8 < 3:
		hint_s = "P: Gebäude/Zäune auf dem Hof aufstellen"
	elif not game.pc.stray_near(game.player).is_empty():
		hint_s = game.pc.stray_hint(game.pc.stray_near(game.player))
	elif game.pc.near(game.player) >= 0 and not game.decor_edit:
		hint_s = "%s versorgen" % game.pc.pets[game.pc.near(game.player)]["name"]
	elif game.werk.near(game.player) != "":
		hint_s = game.werk.hint(game.werk.near(game.player))
	elif game.fish_state == 2:
		hint_s = "Im grünen Bereich einholen!"
	elif game.fish_state == 1:
		hint_s = "Warte auf einen Biss ..."
	elif game.near_any_door():
		hint_s = "Haus betreten"
	return hint_s


## Hinweis-Text nur 10x pro Sekunde neu ermitteln (viele Abstands-Abfragen)
var _hint_s := ""
var _hint_t := 0.0


func _draw_hints() -> void:
	_hint_t -= _dt
	if _hint_t <= 0.0:
		_hint_t = 0.1
		_hint_s = _hint_text()
	var hint_s := _hint_s
	if hint_s != "" and not game.menu_open and game.dlg.is_empty():
		var key := "A" if game.pad_mode else "E"
		if hint_s.length() > 4 and hint_s.substr(1, 3) == " - ":
			if hint_s[0] != "E" or not game.pad_mode:
				key = hint_s[0]
			hint_s = hint_s.substr(4)
		var w := _tw(hint_s, S_SM) + 30.0
		var r := Rect2((VW - w) * 0.5, VH - 74.0 + roundf(sin(_t * 5.0) * 0.6), w, 15.0)
		_pill(r)
		_box(Rect2(r.position.x + 3, r.position.y + 2, 11, 11), "chip_on")
		_text(Vector2(r.position.x + 3, r.position.y + 11), key, S_XS, C_INK, HORIZONTAL_ALIGNMENT_CENTER, 11.0)
		_text(Vector2(r.position.x + 18, r.position.y + 11), hint_s, S_SM, C_TXT)
	var help := [["Esc", "Menü / Beenden"], ["Leertaste", "Springen"], ["V", "Gesten"], ["M", "Karte"], ["I", "Inventar"], ["G", "Guide"]]
	if game.area == "wild" and not game.dun:
		help = [["Esc", "Menü"], ["Leertaste", "Rolle"], ["Rechtsklick", "Blocken"], ["Tab", "Leiste"], ["M", "Karte"], ["I", "Inventar"]]
	if game.area == "farm" and not game.indoor:
		help.insert(2, ["P", "Bauen"])
		if int(game.duenger) > 0:
			help.insert(3, ["T", "Düngen (%d)" % int(game.duenger)])
	if game.build_open:
		help = [["Q/E", "Reiter"], ["1-6", "Bauteil"], ["Linksklick", "Bauen"], ["Rechtsklick", "Abreißen"], ["Esc", "Fertig"]]
	if game.pad_mode:
		help = [["Start", "Menü"], ["Y", "Inventar"], ["Select", "Guide"]]
	if game.dun:
		help = ([["Klick", "Laufen / Angriff"], ["Rechtsklick", "Blocken"], ["Leertaste", "Rolle"], ["Q/R", "Waffe"], ["Tab", "Leiste"]] if game.combat_bar else [["Maus", "Schlag (halten)"], ["Rechtsklick", "Blocken"], ["F", "Zauber"], ["1-9", "Waffe"], ["Esc", "Menü"]]) if not game.pad_mode else [["A", "Schlag"], ["LT", "Blocken"], ["LB/RB", "Waffe"], ["Start", "Menü"]]
	var hy := VH - 6.0 - float(help.size() - 1) * 13.0
	if game.build_open and game.place_mode != "":
		hy -= 66.0
	if not game.dlg.is_empty() or game.menu_open:
		help = []
	# Begleiter-Abzeichen über der Tastenhilfe
	if game.tame.active >= 0 and game.dlg.is_empty() and not game.menu_open and help.size() > 0:
		var ct: Dictionary = game.tame.tamed[game.tame.active]
		var lv: int = game.tame.lv_of(ct)
		var lab: String = game.tame.label(ct)
		var pks: Array = game.tame.perks_of(ct)
		var sub := str(game.tame.PERKS[pks[0]][0])
		if pks.size() > 1:
			sub += " +%d" % (pks.size() - 1)
		if lv >= game.tame.MAX_LV:
			sub = "★ " + str(game.tame.ULTS[ct["perk"]][0])
		var bw := maxf(_tw(lab, S_SM), _tw(sub, S_XS)) + 36.0
		var br := Rect2(5, hy - 34.0, bw, 25.0)
		_fancy(br, Color(1.0, 0.5, 0.95) if lv >= game.tame.MAX_LV else C_ACC, 0.95)
		# kleines Pfoten-Symbol
		var pc := Color(1.0, 0.85, 0.45)
		var pp := br.position + Vector2(9, 9)
		draw_circle(pp + Vector2(4, 8), 3.5, pc)
		for q in [Vector2(0, 3), Vector2(3, 1), Vector2(6, 1), Vector2(9, 3)]:
			draw_circle(pp + q - Vector2(1, 0), 1.6, pc)
		_text(br.position + Vector2(24, 11), lab, S_SM, Color(1, 0.95, 0.85))
		_text(br.position + Vector2(24, 21), sub, S_XS, Color(1, 0.85, 0.5, 0.9))
	# Tastenhilfe gleitet beim Laufen zur Seite und kommt zurück, sobald man kurz stehen bleibt
	var want := 1.0 if (game.idle_t > 2.0 or _t < 45.0 or game.dun or game.build_open or game.pad_mode) else 0.0
	_help_a = move_toward(_help_a, want, _dt * (3.0 if want > _help_a else 1.5))
	if _help_a < 0.999:
		_shift(Vector2(-130.0 * (1.0 - _ease(_help_a)), 0.0))
	for hp in help:
		var kw := _keycap(Vector2(6, hy), str(hp[0]))
		_text(Vector2(10 + kw, hy), str(hp[1]), S_XS, Color(1, 0.97, 0.9, 0.75))
		hy += 13.0
	if _help_a < 0.999:
		_shift(Vector2.ZERO)
	_text(Vector2(0, VH - 4), "v%s" % Updater.current_version, S_XS, Color(1, 1, 1, 0.4), HORIZONTAL_ALIGNMENT_RIGHT, VW - 5)
	if Updater.status != "":
		_text(Vector2(0, VH - 14), Updater.status, S_XS, C_ACC, HORIZONTAL_ALIGNMENT_RIGHT, VW - 5)


var _help_a := 1.0
var _toast_bot := 0.0     # Unterkante der Meldung oben (die Koop-Plakette weicht ihr aus)
var _coop_y := 4.0
var _toast_extra := 0.0   # zusätzliche Höhe einer zweizeiligen Meldung (schiebt Dungeon-Anzeigen nach unten)


func _draw_toast() -> void:
	var msg: String = game.message
	_toast_extra = 0.0
	_toast_bot = 0.0
	if msg == "" or game.menu_open:
		return
	var fade := clampf(float(game.message_time) / 0.5, 0.0, 1.0)
	# Platz zwischen Vorratsleiste links und Tageskarte rechts; lange Meldungen werden zweizeilig
	var maxw := VW - 2.0 * 136.0
	var lines: Array = [msg]
	if _tw(msg, S_SM) + 20.0 > maxw:
		var words := msg.split(" ")
		var best := 1
		var bestd := 99999.0
		for k in range(1, words.size()):
			var a1 := " ".join(words.slice(0, k))
			var a2 := " ".join(words.slice(k))
			var dd := absf(_tw(a1, S_SM) - _tw(a2, S_SM))
			if dd < bestd:
				bestd = dd
				best = k
		lines = [" ".join(words.slice(0, best)), " ".join(words.slice(best))]
	var fs := S_SM
	var mw := 0.0
	for ln in lines:
		mw = maxf(mw, _tw(str(ln), fs) + 20.0)
	if mw > maxw:
		fs = S_XS
		mw = 0.0
		for ln in lines:
			mw = maxf(mw, _tw(str(ln), fs) + 20.0)
	var hgt := 17.0 + 10.0 * float(lines.size() - 1)
	_toast_extra = hgt - 17.0
	var ty := lerpf(-22.0 - hgt, 8.0, _back(_toast_age / 0.35))
	if float(game.message_time) < 0.35:
		ty = lerpf(-22.0 - hgt, 8.0, _ease(float(game.message_time) / 0.35))
	var r := Rect2((VW - mw) * 0.5, ty, mw, hgt)
	_toast_bot = r.end.y if fade > 0.3 else 0.0
	_fancy(r, C_ACC, 1.0, _toast_age / 0.6)
	for li in lines.size():
		_text(Vector2(r.position.x, r.position.y + 12.0 + 10.0 * li), str(lines[li]), fs, Color(C_TXT.r, C_TXT.g, C_TXT.b, fade),
				HORIZONTAL_ALIGNMENT_CENTER, mw)


const BUFF_COL := {"speed": Color(0.5, 0.9, 1.0), "regen": Color(0.5, 1.0, 0.55), "power": Color(1.0, 0.5, 0.4),
		"guard": Color(0.7, 0.8, 1.0), "lucky": Color(1.0, 0.85, 0.35), "xp": Color(0.85, 0.6, 1.0), "shield": Color(0.55, 1.0, 0.6)}


## Aktive Stärkungen (Essen, Schutztrank) als kleine Chips rechts oben, Maus darüber zeigt die Wirkung
func _draw_buff_row(y: float) -> void:
	var list: Array = []
	for bk in ["speed", "regen", "power", "guard", "lucky", "xp"]:
		var bl: float = game.buff_left(bk)
		if bl > 0.0:
			list.append([bk, bl, str(game.BUFF_NAMES[bk])])
	if game.shield_t > 0.0:
		list.append(["shield", game.shield_t, "Schutztrank"])
	var x := VW - 6.0
	for n in list.size():
		var it: Array = list[n]
		var txt := "%d" % int(it[1])
		var w := 22.0 + _tw(txt, S_XS)
		x -= w
		var cr := Rect2(x, y, w, 16)
		_pill(cr)
		_hit(cr, "buff", n)
		var col: Color = BUFF_COL[it[0]]
		var fxk: String = "shield" if it[0] == "shield" else str(game.BUFF_FX[it[0]])
		game_status_icon(fxk, cr.position + Vector2(9, 8), col)
		_text(Vector2(cr.position.x + 17, cr.position.y + 12), txt, S_XS, col if float(it[1]) > 5.0 or int(_t * 4.0) % 2 == 0 else C_MUT)
		if _is_hover("buff", n):
			var tw := _tw(str(it[2]), S_XS) + 12.0
			var tr := Rect2(minf(cr.position.x, VW - tw - 4.0), y + 18.0, tw, 14)
			_pill(tr)
			_text(Vector2(tr.position.x, tr.position.y + 10), str(it[2]), S_XS, col, HORIZONTAL_ALIGNMENT_CENTER, tw)
		x -= 3.0


func game_status_icon(kind: String, c: Vector2, col: Color) -> void:
	draw_circle(c, 6.0, Color(col.r, col.g, col.b, 0.22))
	var tx: Texture2D = game.status_tex.get(kind)
	if tx == null:
		game.status_tex[kind] = load("res://assets/vfx/status/%s.png" % kind)
		tx = game.status_tex[kind]
	var fr := int(_t * 12.0) % 16
	draw_texture_rect_region(tx, Rect2(c - Vector2(9, 9), Vector2(18, 18)), Rect2(float(fr % 4) * 64.0, float(fr / 4) * 64.0, 64, 64))


func _draw_coins() -> void:
	var f := int(Time.get_ticks_msec() / 140) % 24
	var cf: int = f if f < 4 else 0
	var num := str(int(roundf(_cd)))
	var w := _tw(num, S_MD) + 30.0
	var r := Rect2(6, 6, maxf(w, 48.0), 18)
	_pill(r)
	var cs := 1.0 + _cpop * 0.5
	draw_texture_rect(_u("coin_%d" % cf), Rect2(r.position.x + 12.0 - 4.0 * cs, r.position.y + 9.0 - 4.0 * cs - _cpop * 2.0,
			8.0 * cs, 8.0 * cs), false)
	_text(Vector2(r.position.x + 21, r.position.y + 13), num, S_MD, C_ACC.lerp(Color.WHITE, _cpop))
	var x := r.end.x + 4.0
	if game.pets.size() > 0:
		var pt := "Tiere %d" % game.pets.size()
		var pw := _tw(pt, S_SM) + 12.0
		_pill(Rect2(x, 6, pw, 18))
		_text(Vector2(x, 18), pt, S_SM, C_TXT, HORIZONTAL_ALIGNMENT_CENTER, pw)
		x += pw + 4.0
	for bk in ["speed", "regen", "power", "guard", "lucky", "xp"]:
		var bl: float = game.buff_left(bk)
		if bl <= 0.0:
			continue
		var bt := "%s %d s" % [str(game.BUFF_NAMES[bk]).split(" ")[0], int(bl)]
		var bw := _tw(bt, S_SM) + 12.0
		_pill(Rect2(x, 6, bw, 18))
		_text(Vector2(x, 18), bt, S_SM, C_GOOD, HORIZONTAL_ALIGNMENT_CENTER, bw)
		x += bw + 4.0


func _draw_resources() -> void:
	var vals: Array = [["wood", int(game.wood)], ["stone", int(game.stone)],
			["apple", int(game.forage["obst"])], ["mushroom", int(game.forage["pilz"])],
			["fish", game.fish_count()]]
	# Breite nach den echten Zahlenbreiten (runde Schrift ist breiter als die alte Pixelschrift)
	var tot := 8.0
	for v in vals:
		tot += 13.0 + _tw(str(v[1]), S_XS) + 6.0
	var r := Rect2(6, 6, tot, 17)
	_pill(r)
	var x := r.position.x + 5.0
	for v in vals:
		var nm: String = v[0]
		var rp: float = float(_rpop.get(nm, 0.0))
		var ic := _u("res_%s" % nm)
		draw_texture(ic, Vector2(x, r.position.y + 3.0 - roundf(sin(rp * PI) * 3.0)))
		_text(Vector2(x + 13, r.position.y + 12), str(v[1]), S_XS, C_TXT.lerp(C_ACC, rp))
		x += 13.0 + _tw(str(v[1]), S_XS) + 6.0


var quest_open: bool = true
var _qanim: float = 1.0


## Aufgaben-Karte: einklappbar (Klick auf Kopfzeile), eingeklappt nur ein schmaler Streifen mit Fortschritt.
func _draw_quest() -> void:
	_qanim = move_toward(_qanim, 1.0 if quest_open else 0.0, get_process_delta_time() * 6.0)
	var done: bool = game.quest_i >= game.QUESTS.size()
	var q: Dictionary = {}
	var amount := 1
	var have := 0
	if not done:
		q = game.QUESTS[game.quest_i]
		amount = int(q["amount"])
		have = mini(game._quest_value(), amount)
	var hh: float = 15.0 + 26.0 * _qanim
	var r := Rect2(6, 27, 128, hh)
	blur_rect(r, 6.0)
	_dsb(_sbf("qcard", Color(0.09, 0.06, 0.14, 0.76), Color(1.0, 0.85, 0.6, 0.18), 7, Color(0, 0, 0, 0.25), 3), r)
	var head := Rect2(r.position.x, r.position.y, r.size.x, 15.0)
	_hit(head, "qtoggle", 0)
	var hov: bool = _is_hover("qtoggle", 0)
	if hov:
		draw_rect(Rect2(head.position + Vector2(2, 2), head.size - Vector2(4, 3)), Color(1, 1, 1, 0.07))
	# Pfeil
	var ac := C_ACC
	var cx := r.position.x + 9.0
	var cy := r.position.y + 7.5
	if _qanim > 0.5:
		draw_colored_polygon(PackedVector2Array([Vector2(cx - 3, cy - 1.5), Vector2(cx + 3, cy - 1.5), Vector2(cx, cy + 2.5)]), ac)
	else:
		draw_colored_polygon(PackedVector2Array([Vector2(cx - 1.5, cy - 3), Vector2(cx - 1.5, cy + 3), Vector2(cx + 2.5, cy)]), ac)
	if done:
		_text(Vector2(r.position.x + 18, r.position.y + 11), "Alle Aufträge erledigt", S_XS, C_GOOD)
		return
	_text(Vector2(r.position.x + 18, r.position.y + 11), "AUFTRAG", S_XS - 1, C_MUT)
	var frac: float = clampf(float(have) / float(amount), 0.0, 1.0)
	if _qanim < 0.5:
		var mb := Rect2(r.position.x + 58, r.position.y + 6, 46, 3)
		draw_rect(mb, Color(0, 0, 0, 0.45))
		draw_rect(Rect2(mb.position, Vector2(mb.size.x * _qfill, 3)), ac)
		_text(Vector2(r.end.x - 6, r.position.y + 11), "%d/%d" % [have, amount], S_XS - 1, C_TXT, HORIZONTAL_ALIGNMENT_RIGHT, 20)
		return
	var al := clampf((_qanim - 0.5) * 2.0, 0.0, 1.0)
	_text(Vector2(r.position.x + 8, r.position.y + 25), str(q["text"]), S_SM, Color(C_TXT.r, C_TXT.g, C_TXT.b, al), HORIZONTAL_ALIGNMENT_LEFT, 114)
	var br := Rect2(r.position.x + 8, r.position.y + 31, 70, 4)
	draw_rect(br, Color(0, 0, 0, 0.45 * al))
	var fw := br.size.x * _qfill
	if fw > 0.0:
		draw_rect(Rect2(br.position, Vector2(fw, br.size.y)), Color(ac.r, ac.g, ac.b, al))
	_text(Vector2(r.position.x + 84, r.position.y + 36), "%d/%d" % [have, amount], S_XS, Color(C_TXT.r, C_TXT.g, C_TXT.b, al))
	_text(Vector2(r.end.x - 34, r.position.y + 36), "+%d" % int(q["coins"]), S_XS, Color(UI_GOLD.r, UI_GOLD.g, UI_GOLD.b, al), HORIZONTAL_ALIGNMENT_RIGHT, 24)
	draw_circle(Vector2(r.end.x - 6.5, r.position.y + 33.0), 3.0, Color(UI_GOLD2.r, UI_GOLD2.g, UI_GOLD2.b, al))
	draw_circle(Vector2(r.end.x - 6.5, r.position.y + 33.0), 1.8, Color(UI_GOLD.r, UI_GOLD.g, UI_GOLD.b, al))


func _draw_clock(dusk: float) -> void:
	_draw_moon()
	_draw_dial(dusk)
	var minutes := int(6.0 * 60.0 + dusk * 18.0 * 60.0)
	var r := Rect2(VW - 120.0, 6.0, 114.0, 26.0)
	_pill(r)
	draw_texture(_u("season_%d" % game.season), r.position + Vector2(5, 4 + (1 if int(_t * 2.0) % 2 == 0 else 0)))
	_text(r.position + Vector2(20, 13), "%s %d" % [game.SEASONS[game.season], game.day_in_season], S_SM, C_ACC)
	_text(r.position + Vector2(0, 13), "%02d:%02d" % [(minutes / 60) % 24, minutes % 60], S_MD, C_TXT,
			HORIZONTAL_ALIGNMENT_RIGHT, r.size.x - 6.0)
	var tx := r.position.x + 20.0
	var tw := r.size.x - 28.0
	draw_rect(Rect2(tx, r.position.y + 19, tw, 2), Color(1, 1, 1, 0.12))
	var dp := Vector2(tx + tw * dusk, r.position.y + 20)
	if dusk < 0.72:
		draw_circle(dp, 3.0, Color(1.0, 0.85, 0.3))
	else:
		draw_circle(dp, 3.0, Color(0.85, 0.9, 1.0))
		draw_circle(dp + Vector2(1.5, -1), 2.4, C_BG2)
	_text(r.position + Vector2(5, 24), "J%d" % game.year, S_XS - 1, C_MUT)


## Animierte Tag/Nacht-Scheibe (Humble Pixel Paper UI) links neben der Uhr
var _dial_tex: Dictionary = {}


func _draw_dial(dusk: float) -> void:
	var st := "day"
	if game.is_rainy() and not game.dun and not game.indoor and dusk < 0.72:
		st = "rain"
	elif dusk < 0.07 or (dusk >= 0.64 and dusk < 0.74):
		st = "dawn"
	elif dusk < 0.42:
		st = "day"
	elif dusk < 0.64:
		st = "noon"
	else:
		st = "night"
	if not _dial_tex.has(st):
		_dial_tex[st] = load("res://assets/ui3/dial_%s.png" % st)
	var tx: Texture2D = _dial_tex[st]
	var f := int(_t * 6.0) % 10
	var r := Rect2(VW - 178.0, 6.0, 31.0, 19.0)
	draw_texture_rect_region(tx, Rect2(r.position + Vector2(0, 1), r.size), Rect2(f * 76, 0, 76, 47), Color(0, 0, 0, 0.35))
	draw_texture_rect_region(tx, r, Rect2(f * 76, 0, 76, 47))


const WEEKDAYS := ["Mo", "Di", "Mi", "Do", "Fr", "Sa", "So"]
const SEASON_SHORT := ["FRÜ", "SOM", "HER", "WIN"]


## Temperatur nach Jahreszeit, Tageszeit und Wetter (nur zur Stimmung)
func temperature(dusk: float) -> int:
	var base: float = [12.0, 24.0, 11.0, -1.0][game.season]
	var amp: float = [5.0, 6.0, 5.0, 4.0][game.season]
	var t := base + amp * cos((dusk - 0.5) * PI * 1.3) + float((int(game.day) * 37) % 5 - 2)
	if game.is_rainy():
		t -= 3.0
	return int(roundf(t))


## Tageskarte oben rechts (wie in Stardew/Bild 3): Wetter, Jahreszeit, Tag, Wochentag, Uhr, Temperatur, Münzen
func _draw_daycard(dusk: float) -> void:
	var r := Rect2(VW - 128.0, 5.0, 122.0, 52.0)
	blur_rect(r, 7.0)
	_dsb(_sbf("hbf_day", Color(0.05, 0.05, 0.08, 0.7), Color(1.0, 0.8, 0.45, 0.35), 8, Color(0, 0, 0, 0.35), 4), r)
	draw_rect(Rect2(r.position.x + 8, r.position.y + 1, r.size.x - 16, 1), Color(1.0, 0.9, 0.62, 0.25))
	# Zeile 1: lebendiges Himmelsfenster, Jahreszeit + Tag, Jahr, Wochentag
	_draw_sky_window(Rect2(r.position.x + 5, r.position.y + 4, 40, 19), dusk)
	var sname: String = game.SEASONS[game.season]
	_text(Vector2(r.position.x + 49, r.position.y + 12), "%s %d" % [sname, game.day_in_season], S_SM, C_TXT)
	_text(Vector2(r.position.x + 49, r.position.y + 21), "Jahr %d" % game.year, S_XS, C_MUT)
	var wd: String = WEEKDAYS[(int(game.day) - 1) % 7]
	_text(Vector2(r.position.x, r.position.y + 21), wd + ".", S_SM, C_ACC, HORIZONTAL_ALIGNMENT_RIGHT, r.size.x - 8.0)
	draw_rect(Rect2(r.position.x + 6, r.position.y + 25, r.size.x - 12, 1), Color(1.0, 0.8, 0.45, 0.2))
	# Tagesfortschritt als feine Linie mit Sonne/Mond
	var tx := r.position.x + 6.0
	var tw := r.size.x - 12.0
	var dp := Vector2(tx + tw * clampf(dusk, 0.0, 1.0), r.position.y + 25.5)
	draw_circle(dp, 1.8, Color(1.0, 0.85, 0.3) if dusk < 0.72 else Color(0.85, 0.9, 1.0))
	# Zeile 2: Uhr und Temperatur
	var minutes := int(6.0 * 60.0 + dusk * 18.0 * 60.0)
	var cc := Vector2(r.position.x + 11, r.position.y + 34)
	draw_arc(cc, 4.0, 0.0, TAU, 14, C_TXT, 1.0)
	var ang := float(minutes % 720) / 720.0 * TAU - PI * 0.5
	draw_line(cc, cc + Vector2.from_angle(ang) * 2.6, C_ACC, 1.0)
	draw_line(cc, cc + Vector2.from_angle(float(minutes % 60) / 60.0 * TAU - PI * 0.5) * 3.4, C_TXT, 1.0)
	_text(Vector2(r.position.x + 19, r.position.y + 38), "%02d:%02d" % [(minutes / 60) % 24, minutes % 60], S_MD, C_TXT)
	var temp := temperature(dusk)
	var tc := Color(0.55, 0.8, 1.0) if temp < 8 else (Color(1.0, 0.55, 0.35) if temp > 22 else Color(1.0, 0.85, 0.45))
	draw_rect(Rect2(r.position.x + 80, r.position.y + 29, 2, 7), Color(1, 1, 1, 0.6))
	draw_circle(Vector2(r.position.x + 81, r.position.y + 37), 2.2, tc)
	_text(Vector2(r.position.x, r.position.y + 38), "%d°C" % temp, S_SM, tc, HORIZONTAL_ALIGNMENT_RIGHT, r.size.x - 8.0)
	# Zeile 3: Mondphase und Münzen
	var ph: int = game.moon_phase()
	var mc := Vector2(r.position.x + 11, r.position.y + 46)
	draw_circle(mc, 3.5, Color(0.9, 0.93, 1.0) if ph == 6 else Color(0.55, 0.6, 0.75))
	if ph != 6:
		draw_circle(mc + Vector2(float(6 - ph) / 6.0 * 5.0, 0), 3.5, Color(0.05, 0.08, 0.13))
	var f := int(Time.get_ticks_msec() / 140) % 24
	var cf: int = f if f < 4 else 0
	var num := str(int(roundf(_cd)))
	var nw := _tw(num, S_MD)
	var cs := 1.0 + _cpop * 0.5
	var cx := r.end.x - 10.0 - nw - 11.0
	draw_texture_rect(_u("coin_%d" % cf), Rect2(cx - 4.0 * cs + 4.0, r.position.y + 42.0 - 4.0 * cs - _cpop * 2.0, 8.0 * cs, 8.0 * cs), false)
	_text(Vector2(r.position.x, r.position.y + 50), num, S_MD, C_ACC.lerp(Color.WHITE, _cpop), HORIZONTAL_ALIGNMENT_RIGHT, r.size.x - 8.0)
	if ph == 6 and game.moon_open() and not game.dun:
		var pr := Rect2(r.position.x, r.end.y + 3.0, r.size.x, 13.0)
		_pill(pr)
		_text(Vector2(pr.position.x, pr.position.y + 10.0), "Mondhöhle offen!", S_XS, Color(0.75, 0.85, 1.0, 0.7 + 0.3 * sin(_t * 4.0)),
				HORIZONTAL_ALIGNMENT_CENTER, pr.size.x)


var _wx := 0.3          # Wolkendecke im Himmelsfenster (zieht langsam auf und ab)
var _wx_rain := 0.0     # Regenstärke im Himmelsfenster


## Himmelsfenster: Farbverlauf nach Tageszeit, Sonne/Mond wandern im Bogen, Wolken ziehen,
## bei Regen schieben sich graue Wolken vor die Sonne, im Winter Schnee, bei Gewitter Blitze.
func _draw_sky_window(rr: Rect2, dusk: float) -> void:
	var dt := get_process_delta_time()
	var outdoor_rain: bool = game.is_rainy()
	_wx = move_toward(_wx, 1.0 if outdoor_rain else 0.28, dt * 0.25)
	_wx_rain = move_toward(_wx_rain, 1.0 if outdoor_rain else 0.0, dt * (0.18 if outdoor_rain else 0.4))
	var night: float = smoothstep(0.66, 0.78, dusk)
	var dawn: float = maxf(0.0, 1.0 - dusk / 0.08) + maxf(0.0, 1.0 - absf(dusk - 0.66) / 0.07)
	dawn = clampf(dawn, 0.0, 1.0)
	var top := Color(0.32, 0.6, 0.95).lerp(Color(0.95, 0.55, 0.45), dawn * 0.7).lerp(Color(0.05, 0.07, 0.2), night)
	var bot := Color(0.62, 0.84, 1.0).lerp(Color(1.0, 0.78, 0.5), dawn * 0.8).lerp(Color(0.12, 0.14, 0.32), night)
	var grey := Color(0.45, 0.5, 0.58).lerp(Color(0.12, 0.13, 0.2), night)
	top = top.lerp(grey.darkened(0.15), _wx_rain * 0.7)
	bot = bot.lerp(grey, _wx_rain * 0.7)
	# Rahmen + Himmelsverlauf (in Streifen)
	draw_rect(Rect2(rr.position - Vector2(1, 1), rr.size + Vector2(2, 2)), Color(1.0, 0.85, 0.5, 0.45))
	var rows := int(rr.size.y)
	for k in rows:
		draw_rect(Rect2(rr.position.x, rr.position.y + k, rr.size.x, 1), top.lerp(bot, float(k) / float(rows - 1)))
	# Sterne
	if night > 0.05:
		for k in 9:
			var sx := rr.position.x + fmod(float(k) * 13.7, rr.size.x - 2.0) + 1.0
			var sy := rr.position.y + fmod(float(k) * 7.3, rr.size.y * 0.6) + 1.0
			var tw := 0.5 + 0.5 * sin(_t * 3.0 + float(k) * 1.7)
			draw_rect(Rect2(sx, sy, 1, 1), Color(1, 1, 0.9, night * (0.4 + 0.6 * tw) * (1.0 - _wx_rain * 0.8)))
	# Sonne am Tag (06-19 Uhr), Mond in der Nacht - beide wandern im Bogen von links nach rechts
	var day_p := clampf(dusk / 0.72, 0.0, 1.0)
	var night_p := clampf((dusk - 0.72) / 0.28, 0.0, 1.0)
	var arc_y := func(pp: float) -> float: return rr.end.y - 3.0 - sin(pp * PI) * (rr.size.y - 8.0)
	if dusk < 0.74:
		var sp := Vector2(lerpf(rr.position.x + 4.0, rr.end.x - 4.0, day_p), arc_y.call(day_p))
		var sa := 1.0 - _wx_rain * 0.75
		draw_circle(sp, 5.5, Color(1.0, 0.85, 0.4, 0.25 * sa))
		draw_circle(sp, 3.4, Color(1.0, 0.82, 0.3, sa))
		draw_circle(sp + Vector2(-0.8, -0.8), 1.6, Color(1.0, 0.97, 0.75, sa))
		for k in 8:
			var a := float(k) / 8.0 * TAU + _t * 0.6
			draw_line(sp + Vector2.from_angle(a) * 4.6, sp + Vector2.from_angle(a) * 6.0, Color(1.0, 0.85, 0.4, 0.6 * sa), 1.0)
	if dusk > 0.68:
		var mp := Vector2(lerpf(rr.position.x + 4.0, rr.end.x - 4.0, night_p), arc_y.call(night_p))
		var ma := night * (1.0 - _wx_rain * 0.6)
		draw_circle(mp, 4.5, Color(0.8, 0.85, 1.0, 0.2 * ma))
		draw_circle(mp, 3.0, Color(0.92, 0.94, 1.0, ma))
		draw_circle(mp + Vector2(1.4, -0.8), 2.4, Color(top.r, top.g, top.b, ma))
	# Wolken: ziehen ständig von links nach rechts; bei Regen dichter, größer, grau
	var ncl := 3 + int(_wx * 4.0)
	for k in ncl:
		var speed := 2.0 + float(k % 3) * 0.9 + _wx_rain * 2.0
		var cx := rr.position.x - 8.0 + fmod(_t * speed + float(k) * 17.3, rr.size.x + 16.0)
		var cy := rr.position.y + 4.0 + fmod(float(k) * 5.7, rr.size.y * (0.45 + _wx_rain * 0.25))
		var sz := 2.4 + float(k % 3) * 0.7 + _wx_rain * 1.4
		var edge := clampf(minf(cx - rr.position.x, rr.end.x - cx) / 6.0, 0.0, 1.0)
		var cc := Color(1, 1, 1).lerp(Color(0.62, 0.66, 0.74), _wx_rain).lerp(Color(0.35, 0.38, 0.5), night * 0.7)
		cc.a = edge * (0.75 + 0.2 * _wx)
		for b in [Vector2(-sz, 0.5), Vector2(0, -sz * 0.45), Vector2(sz, 0.5), Vector2(sz * 0.4, 0.8)]:
			var bp: Vector2 = Vector2(cx, cy) + b
			# Wolkenblasen bleiben im Fenster (am Rand kleiner statt überstehen)
			var rad := minf(sz * 0.85, minf(minf(bp.x - rr.position.x, rr.end.x - bp.x), minf(bp.y - rr.position.y, rr.end.y - bp.y)) - 0.5)
			if rad > 0.7:
				draw_circle(bp, rad, cc)
	# Regen oder Schnee
	if _wx_rain > 0.05:
		var snow: bool = game.season == 3
		for k in 14:
			var rx := rr.position.x + fmod(float(k) * 11.3 + _t * (6.0 if snow else 14.0), rr.size.x - 2.0) + 1.0
			var ry := rr.position.y + 8.0 + fmod(_t * (10.0 if snow else 34.0) + float(k) * 3.1, rr.size.y - 9.0)
			if snow:
				draw_rect(Rect2(rx, ry, 1, 1), Color(1, 1, 1, _wx_rain))
			else:
				draw_line(Vector2(rx, ry), Vector2(rx - 1.0, ry + 3.0), Color(0.75, 0.85, 1.0, 0.8 * _wx_rain), 1.0)
	# Blitz im Gewitter
	if game.flash > 0.5:
		draw_rect(rr, Color(1, 1, 1, (game.flash - 0.5) * 0.9))
	# Glanzlinie oben
	draw_rect(Rect2(rr.position.x, rr.position.y, rr.size.x, 1), Color(1, 1, 1, 0.25))


func _draw_dial_at(rr: Rect2, dusk: float) -> void:
	var st := "day"
	if game.is_rainy() and not game.dun and not game.indoor and dusk < 0.72:
		st = "rain"
	elif dusk < 0.07 or (dusk >= 0.64 and dusk < 0.74):
		st = "dawn"
	elif dusk < 0.42:
		st = "day"
	elif dusk < 0.64:
		st = "noon"
	else:
		st = "night"
	if not _dial_tex.has(st):
		_dial_tex[st] = load("res://assets/ui3/dial_%s.png" % st)
	var tx: Texture2D = _dial_tex[st]
	var fr := int(_t * 6.0) % 10
	draw_texture_rect_region(tx, rr, Rect2(fr * 76, 0, 76, 47))


## Große Karte (Taste M): ganze Welt mit Orten, Infos beim Drüberfahren
func map_places() -> Array:
	var tn = game.town
	var out: Array = [
		["Dein Haus", game.HOUSE_POS + Vector2(40, 80), "Hier schläfst du, richtest dich ein (R) und pflegst deine Haustiere.", Color(1.0, 0.45, 0.4)],
		["Markt", game.town.market_pos, "Der Händler: Saatgut, Werkzeug-Upgrades, Tränke, Tierfutter und Pferde. Hier verkaufst du deine Ernte.", Color(1.0, 0.85, 0.3)],
		["Angelsteg", Vector2(74 * 16 + 8, 10 * 16), "Vom Steg aus beißen bessere Fische - auch Goldfische!", Color(0.5, 0.85, 1.0)],
		["Werkhof", Vector2(1100, 430), "Backofen, Konservenfabrik und Alchemie-Labor machen aus Ernte wertvolle Waren.", Color(0.6, 0.9, 1.0)],
		["Mondhöhle", tn.CAVE_POS, "Öffnet sich nachts bei Mondschein. 100 Ebenen voller Monster und Schätze.", Color(0.6, 0.7, 1.0)],
		["Wildwald", tn.FOREST_POS + Vector2(30, 0), "Ein wilder Wald mit Wölfen, Ebern und Riesenwespen.", Color(0.5, 1.0, 0.5)],
		["Uralte Gruft", game.GRUFT_POS, "Uralte Gruft: 5 Untergebiete mit Zeitmessung und Bestenliste. Offen, sobald das Siegel gebrochen ist.", Color(1.0, 0.8, 0.45)],
		["Sonnental", Vector2(129 * 16, 46 * 16), "Die Stadt: Bewohner, Aufträge, der Schmied und Tom, der Tischler.", Color(1.0, 0.75, 0.9)],
	]
	for i in tn.HOUSES.size():
		out.append([str(tn.HOUSES[i]["name"]), tn.door_pos(i), "Haus von %s" % tn.NPCS[str(tn.HOUSES[i]["id"])]["name"], Color(0.85, 0.85, 1.0)])
	for id in tn.BUILD_ORDER:
		if bool(tn.built[id]):
			out.append([str(tn.BUILD_INFO[id]["name"]), tn.foot(id), str(tn.BUILD_INFO[id]["desc"]), Color(1.0, 0.9, 0.6)])
	if game.meteor_open():
		out.append(["Meteorit", game.meteor_pos, "Ein Alien-Portal! Führt zur Raumstation.", Color(0.4, 1.0, 0.6)])
	return out


var _big_tex: ImageTexture
var _big_t := -99.0


## Detailreiche Karte: 4 Pixel je Kachel, Bäume als Kronen, Wasser mit Ufer, Dächer, Felder
func _render_bigmap() -> void:
	var w: int = game.W
	var h: int = game.H
	var S := 4
	var img := Image.create(w * S, h * S, false, Image.FORMAT_RGBA8)
	var winter: bool = game.season == 3
	var grass_a := Color(0.42, 0.68, 0.3) if not winter else Color(0.86, 0.92, 0.96)
	var grass_b := Color(0.38, 0.63, 0.27) if not winter else Color(0.8, 0.87, 0.93)
	for y in h:
		for x in w:
			var i := y * w + x
			var gt: int = game.ground[i]
			var c := grass_a if (int(game.gvar[i]) % 3) != 0 else grass_b
			if y >= game.FH and x < 96:
				# dichter, unerforschter Wald südlich vom Hof
				var hsh := (x * 73856093) ^ (y * 19349663)
				c = Color(0.09, 0.22, 0.13) if hsh % 3 != 0 else Color(0.07, 0.18, 0.11)
				if winter:
					c = Color(0.5, 0.58, 0.6) if hsh % 3 != 0 else Color(0.44, 0.52, 0.55)
				img.fill_rect(Rect2i(x * S, y * S, S, S), c)
				if hsh % 4 == 0:
					img.fill_rect(Rect2i(x * S + 1, y * S, 2, 3), c.lightened(0.18))
				continue
			elif gt == game.G_WATER:
				c = Color(0.24, 0.55, 0.88)
				var shore := false
				for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
					var nx: int = x + d.x
					var ny: int = y + d.y
					if nx >= 0 and ny >= 0 and nx < w and ny < h and game.ground[ny * w + nx] != game.G_WATER:
						shore = true
				if shore:
					c = Color(0.45, 0.75, 0.95)
			elif gt == game.G_PATH:
				c = Color(0.86, 0.68, 0.46) if (x + y) % 2 == 0 else Color(0.83, 0.65, 0.43)
			else:
				var st: int = game.tiles[i]
				if st == game.S_GROWN:
					c = Color(0.95, 0.78, 0.25)
				elif st == game.S_PLANTED:
					c = Color(0.48, 0.78, 0.3)
				elif st == game.S_TILLED:
					c = Color(0.5, 0.36, 0.24)
			img.fill_rect(Rect2i(x * S, y * S, S, S), c)
	# Gebäude und Zäune aus der Stadt-/Hofkulisse
	for ti in game.town.solid_tiles:
		var tx: int = int(ti) % w
		var ty: int = int(ti) / w
		var tp := Vector2i(tx, ty)
		if game.town.fence.has(tp):
			img.fill_rect(Rect2i(tx * S, ty * S + 1, S, 2), Color(0.55, 0.35, 0.2))
		elif game.ground[ti] != game.G_WATER:
			img.fill_rect(Rect2i(tx * S, ty * S, S, S), Color(0.72, 0.32, 0.26) if (tx + ty) % 2 == 0 else Color(0.66, 0.28, 0.22))
	var hr: Rect2i = game.HOUSE_TILES
	img.fill_rect(Rect2i(hr.position.x * S, hr.position.y * S, hr.size.x * S, hr.size.y * S), Color(0.85, 0.3, 0.3))
	img.fill_rect(Rect2i(hr.position.x * S, (hr.end.y - 2) * S, hr.size.x * S, 2 * S), Color(0.86, 0.68, 0.48))
	# Bäume, Steine, Blumen
	for d in game.decor:
		var k: String = d["k"]
		var dp: Vector2 = d["p"]
		var cx := int(dp.x / 16.0 * S)
		var cy := int((dp.y - 6.0) / 16.0 * S)
		if ["tree1", "tree2", "pine", "apple"].has(k):
			var tc := Color(0.16, 0.42, 0.2) if k != "pine" else Color(0.12, 0.34, 0.2)
			if game.season == 2 and k != "pine":
				tc = Color(0.75, 0.42, 0.15)
			if winter:
				tc = Color(0.55, 0.65, 0.6)
			img.fill_rect(Rect2i(cx - 2, cy - 3, 5, 5), tc)
			img.fill_rect(Rect2i(cx - 1, cy - 4, 3, 1), tc)
			img.set_pixel(clampi(cx - 1, 0, w * S - 1), clampi(cy - 2, 0, h * S - 1), tc.lightened(0.25))
			if k == "apple":
				img.set_pixel(clampi(cx + 1, 0, w * S - 1), clampi(cy - 1, 0, h * S - 1), Color(0.9, 0.2, 0.2))
		elif k == "rock" or k == "boulder":
			img.fill_rect(Rect2i(cx - 1, cy, 3 if k == "rock" else 5, 2), Color(0.6, 0.62, 0.66))
		elif k == "flower":
			img.set_pixel(clampi(cx, 0, w * S - 1), clampi(cy + 2, 0, h * S - 1), [Color(1, 0.8, 0.3), Color(1, 0.5, 0.6), Color(0.8, 0.6, 1)][int(d["v"]) % 3])
		elif k == "bush" or k == "bush2" or k == "berry_r" or k == "berry_o":
			img.fill_rect(Rect2i(cx - 1, cy, 3, 2), Color(0.25, 0.55, 0.25))
	if _big_tex == null:
		_big_tex = ImageTexture.create_from_image(img)
	else:
		_big_tex.set_image(img)
	_big_t = _t


func _draw_bigmap() -> void:
	var lo := _light
	_light = true
	if map_wild:
		_draw_wildmap()
	else:
		_draw_bigmap_body()
	_draw_map_tabs()
	_light = lo


# ---------------------------------------------------------------- Wildnis-Karte

var map_wild := false
var _wck := {}                 # "cx,cy" -> ImageTexture (16x16, 2 Kacheln je Pixel)
const WILD_COLS := [Color(0.47, 0.7, 0.33), Color(0.24, 0.46, 0.26), Color(0.66, 0.8, 0.42), Color(0.38, 0.62, 0.88),
	Color(0.9, 0.82, 0.6), Color(0.58, 0.57, 0.56), Color(0.36, 0.46, 0.36), Color(0.94, 0.96, 1.0),
	Color(0.86, 0.52, 0.22), Color(0.56, 0.42, 0.68), Color(0.7, 0.86, 0.96)]
const WILD_NAMES := ["Wiese", "Wald", "Blumenwiese", "See", "Ufer", "Felsen", "Sumpf", "Schneefeld", "Herbstwald", "Pilzwald", "Eissee"]


func _wchunk_tex(cx: int, cy: int) -> ImageTexture:
	var key := "%d,%d" % [cx, cy]
	if _wck.has(key):
		return _wck[key]
	var w = game.wildnis
	var img := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	for y in 16:
		for x in 16:
			var tx: int = cx * 32 + x * 2
			var ty: int = cy * 32 + y * 2
			var k: int = w._tile_kind(tx, ty)
			var c: Color = WILD_COLS[k]
			var hh: int = w._h(tx, ty, 3)
			if k != 3:
				c = c.darkened(float(hh % 5) * 0.025)
			if k == 1 and hh % 3 == 0:
				c = c.darkened(0.15)
			img.set_pixel(x, y, c)
	var tex := ImageTexture.create_from_image(img)
	if _wck.size() > 600:
		_wck.clear()
	_wck[key] = tex
	return tex


## Wildnis als Kartenbuch: erkundete Gebiete farbig, Unerforschtes als leeres Pergament
func _draw_wildmap() -> void:
	var w = game.wildnis
	var r := Rect2(30, 22, VW - 60, VH - 48)
	_book_page(r, "", -1.0)
	_text(r.position + Vector2(16, 22), "Karte der Wildnis", S_LG, C_ACC)
	draw_rect(Rect2(r.position.x + 16, r.position.y + 28, 150, 1), Color(0.66, 0.45, 0.2, 0.5))
	var mr := Rect2(r.position.x + 150.0, r.position.y + 14.0, 300.0, r.size.y - 30.0)
	# Maßstab passt sich dem Erkundeten an (mehr erkundet = weiter herausgezoomt)
	var bmin := Vector2(-1, -1)
	var bmax := Vector2(1, 1)
	for ek in w.explored.keys():
		var ep: PackedStringArray = str(ek).split(",")
		var ev := Vector2(float(ep[0]), float(ep[1]))
		bmin = bmin.min(ev)
		bmax = bmax.max(ev + Vector2(1, 1))
	var cpx := clampf(minf(mr.size.x / (bmax.x - bmin.x + 1.0), mr.size.y / (bmax.y - bmin.y + 1.0)), 5.0, 30.0)
	var center: Vector2 = (bmin + bmax) * 0.5
	if game.area == "wild":
		var pc: Vector2 = (game.player - w.ORIGIN) / 16.0 / 32.0
		var half := mr.size / cpx * 0.5 - Vector2(1, 1)
		center = center.clamp(pc - half, pc + half)
	var o := mr.get_center() - center * cpx
	for s2 in 4:
		draw_rect(mr.grow(4.0 + float(s2)), Color(0.3, 0.2, 0.1, 0.05))
	draw_rect(mr.grow(4.0), Color(0.93, 0.85, 0.68))
	# leeres Pergament mit feinen Schraffen
	draw_rect(mr, Color(0.88, 0.8, 0.62))
	var hx := mr.position.x - fposmod(mr.position.x - o.x, 6.0)
	while hx < mr.end.x:
		draw_line(Vector2(hx, mr.position.y), Vector2(minf(hx + mr.size.y * 0.3, mr.end.x), mr.position.y + minf(mr.size.y, (mr.end.x - hx) / 0.3)), Color(0.6, 0.45, 0.28, 0.08), 1.0)
		hx += 6.0
	var c0 := Vector2i(floori((mr.position.x - o.x) / cpx) - 1, floori((mr.position.y - o.y) / cpx) - 1)
	var c1 := Vector2i(floori((mr.end.x - o.x) / cpx) + 1, floori((mr.end.y - o.y) / cpx) + 1)
	var budget := 40
	for cy in range(c0.y, c1.y + 1):
		for cx in range(c0.x, c1.x + 1):
			var key := "%d,%d" % [cx, cy]
			if not w.explored.has(key):
				continue
			if not _wck.has(key):
				if budget <= 0:
					continue
				budget -= 1
			var cr := Rect2(o + Vector2(cx, cy) * cpx, Vector2(cpx, cpx))
			var vis := cr.intersection(mr)
			if vis.size.x <= 0.0 or vis.size.y <= 0.0:
				continue
			var src := Rect2((vis.position - cr.position) / cpx * 16.0, vis.size / cpx * 16.0)
			draw_texture_rect_region(_wchunk_tex(cx, cy), vis, src)
	# Lagerplätze, Waldtor, Spieler
	var mouse := get_local_mouse_position()
	var tip := ""
	var gp: Vector2 = o + Vector2(0.0, 0.0) / 32.0 * cpx
	if mr.has_point(gp):
		draw_rect(Rect2(gp - Vector2(3, 4), Vector2(6, 5)), Color(0.45, 0.28, 0.14))
		draw_rect(Rect2(gp - Vector2(2, 3), Vector2(4, 4)), Color(0.85, 0.65, 0.35))
		if mouse.distance_to(gp) < 7.0:
			tip = "Waldtor - zurück zum Hof"
	for fk in w.fires.keys():
		var st: Dictionary = w.fires[fk]
		var ta: Array = st.get("t", [0, 0])
		var fp: Vector2 = o + Vector2(float(ta[0]), float(ta[1])) / 32.0 * cpx
		if not mr.has_point(fp):
			continue
		if bool(st.get("portal", false)):
			draw_arc(fp, 5.0, 0.0, TAU, 16, Color(0.55, 0.35, 0.95, 0.9), 1.5)
		draw_circle(fp, 3.0, Color(0.3, 0.15, 0.05))
		draw_circle(fp, 2.2, Color(1.0, 0.55, 0.15))
		draw_circle(fp + Vector2(0, -0.8), 1.0, Color(1.0, 0.95, 0.5))
		if mouse.distance_to(fp) < 7.0:
			tip = str(st.get("name", "Lagerplatz")) + (" (Portal)" if bool(st.get("portal", false)) else "")
	# bekannte Höhlen und Nester in erkundeten Gebieten
	var rs: int = w.RS
	var r0 := Vector2i(floori(float(c0.x * 32) / rs) - 1, floori(float(c0.y * 32) / rs) - 1)
	var r1 := Vector2i(floori(float(c1.x * 32) / rs) + 1, floori(float(c1.y * 32) / rs) + 1)
	for ry in range(r0.y, r1.y + 1):
		for rx in range(r0.x, r1.x + 1):
			var cv: Array = w.cave_at(rx, ry)
			if not cv.is_empty():
				var ct: Vector2i = cv[0]
				if w.explored.has("%d,%d" % [floori(float(ct.x) / 32.0), floori(float(ct.y) / 32.0)]):
					var cp: Vector2 = o + Vector2(ct) / 32.0 * cpx
					if mr.has_point(cp):
						var lg: bool = str(cv[1]) == "legend"
						draw_circle(cp, 3.2, Color(0.95, 0.78, 0.2) if lg else Color(0.3, 0.26, 0.24))
						draw_circle(cp + Vector2(0, 0.6), 1.6, Color(0.08, 0.06, 0.05))
						if mouse.distance_to(cp) < 7.0:
							tip = str(w.CAVES[str(cv[1])][0])
			var nt: Vector2i = w.nest_tile(rx, ry)
			if nt.x > -9000 and w.explored.has("%d,%d" % [floori(float(nt.x) / 32.0), floori(float(nt.y) / 32.0)]):
				var np: Vector2 = o + Vector2(nt) / 32.0 * cpx
				if mr.has_point(np):
					var done: bool = w.nests_done.has("%d,%d" % [rx, ry])
					var nc := Color(0.4, 0.6, 0.3) if done else Color(0.8, 0.15, 0.12)
					draw_line(np + Vector2(-2.5, -2.5), np + Vector2(2.5, 2.5), nc, 1.5)
					draw_line(np + Vector2(2.5, -2.5), np + Vector2(-2.5, 2.5), nc, 1.5)
					if mouse.distance_to(np) < 7.0:
						tip = "Boss-Nest (besiegt)" if done else "Boss-Nest - Vorsicht!"
			for cmp in w.camps_in(rx, ry):
				var ctl: Vector2i = cmp["tile"]
				if w.explored.has("%d,%d" % [floori(float(ctl.x) / 32.0), floori(float(ctl.y) / 32.0)]):
					var cpp: Vector2 = o + Vector2(ctl) / 32.0 * cpx
					if mr.has_point(cpp):
						draw_circle(cpp, 2.4, Color(0.62, 0.12, 0.3))
						draw_arc(cpp, 3.6, 0.0, TAU, 12, Color(0.62, 0.12, 0.3, 0.6), 1.0)
						if mouse.distance_to(cpp) < 6.0:
							tip = "%s - Monster wachsen schnell nach" % str(cmp["name"])
	if game.area == "wild":
		var pm: Vector2 = o + (game.player - w.ORIGIN) / 16.0 / 32.0 * cpx
		var pul := 0.5 + 0.5 * sin(_t * 5.0)
		draw_circle(pm, 5.0 + pul * 2.0, Color(0.85, 0.2, 0.2, 0.25))
		var fd: Vector2 = game.face if game.face.length() > 0.1 else Vector2.DOWN
		draw_colored_polygon(PackedVector2Array([pm + fd * 5.0, pm + fd.orthogonal() * 3.0 - fd * 2.0, pm - fd.orthogonal() * 3.0 - fd * 2.0]), Color(0.85, 0.15, 0.12))
		draw_circle(pm, 1.3, Color(1, 1, 1))
	# Rand wie eine alte Karte
	for e in 6:
		draw_rect(Rect2(mr.position + Vector2(e, e), mr.size - Vector2(e, e) * 2.0), Color(0.35, 0.22, 0.1, 0.07 * (1.0 - float(e) / 6.0)), false, 1.0)
	draw_rect(mr.grow(4.0), Color(0.55, 0.38, 0.2, 0.9), false, 1.0)
	if tip != "":
		var lw := _tw(tip, S_XS) + 8.0
		var tr := Rect2(mouse.x - lw * 0.5, mouse.y - 18.0, lw, 11.0)
		_dsb(_gbox("map_tag", Color(0.99, 0.96, 0.88, 0.97), Color(0.55, 0.38, 0.2, 0.8), 4, 2), tr)
		_text(Vector2(tr.position.x, tr.position.y + 8.0), tip, S_XS, C_ACC, HORIZONTAL_ALIGNMENT_CENTER, lw)
	# Legende links
	var lx := r.position.x + 16.0
	var ly := r.position.y + 44.0
	_text(Vector2(lx, ly), "GEBIETE", S_XS, C_MUT)
	ly += 6.0
	for i in WILD_NAMES.size():
		if (i >= 7 and i <= 9 and not w.found_bio.has(str(i))) or (i == 10 and not w.found_bio.has("7")):
			draw_rect(Rect2(lx, ly + 3, 7, 6), Color(0.7, 0.62, 0.5, 0.5))
			_text(Vector2(lx + 11, ly + 9), "???", S_XS, C_MUT)
		else:
			draw_rect(Rect2(lx, ly + 3, 7, 6), WILD_COLS[i])
			draw_rect(Rect2(lx, ly + 3, 7, 6), Color(0.35, 0.22, 0.1, 0.5), false, 1.0)
			_text(Vector2(lx + 11, ly + 9), WILD_NAMES[i], S_XS, C_TXT)
		ly += 10.0
	ly += 12.0
	_text(Vector2(lx, ly), "ZEICHEN", S_XS, C_MUT)
	ly += 6.0
	for sy in [["fire", "Lagerplatz"], ["portal", "mit Portal"], ["cave", "Höhle"], ["legend", "Legendäre Höhle"], ["nest", "Boss-Nest"], ["camp", "Monsterlager"]]:
		var sp := Vector2(lx + 3.5, ly + 6.0)
		match str(sy[0]):
			"fire":
				draw_circle(sp, 2.2, Color(1.0, 0.55, 0.15))
			"portal":
				draw_arc(sp, 3.5, 0.0, TAU, 14, Color(0.55, 0.35, 0.95), 1.5)
			"cave":
				draw_circle(sp, 3.0, Color(0.3, 0.26, 0.24))
			"legend":
				draw_circle(sp, 3.0, Color(0.95, 0.78, 0.2))
			"nest":
				draw_line(sp + Vector2(-2.5, -2.5), sp + Vector2(2.5, 2.5), Color(0.8, 0.15, 0.12), 1.5)
				draw_line(sp + Vector2(2.5, -2.5), sp + Vector2(-2.5, 2.5), Color(0.8, 0.15, 0.12), 1.5)
			"camp":
				draw_circle(sp, 2.4, Color(0.62, 0.12, 0.3))
				draw_arc(sp, 3.6, 0.0, TAU, 12, Color(0.62, 0.12, 0.3, 0.6), 1.0)
		_text(Vector2(lx + 11, ly + 9), str(sy[1]), S_XS, C_TXT)
		ly += 10.0
	# Zahlen rechts
	var ix := mr.end.x + 18.0
	var iw := r.end.x - ix - 12.0
	var iy := r.position.y + 50.0
	var pt: Vector2i = w.tile_of(game.player) if game.area == "wild" else Vector2i.ZERO
	var lit := 0
	var por := 0
	for fk2 in w.fires.keys():
		if bool(w.fires[fk2].get("lit", false)):
			lit += 1
		if bool(w.fires[fk2].get("portal", false)):
			por += 1
	var rows := [["Zum Waldtor", "%d Felder" % int(Vector2(pt).length())],
		["Weitester Weg", "%d Felder" % int(w.far_tiles)],
		["Lagerplätze", "%d (%d Portale)" % [lit, por]],
		["Seltene Gebiete", "%d von 3" % w.found_bio.size()],
		["Besiegte Nester", str(w.nests_done.size())],
		["Erkundet", "%d Stücke" % w.explored.size()]]
	for ri in rows.size():
		_text(Vector2(ix, iy + ri * 22.0), str(rows[ri][0]), S_XS, C_MUT, HORIZONTAL_ALIGNMENT_LEFT, iw)
		_text(Vector2(ix, iy + ri * 22.0 + 10.0), str(rows[ri][1]), S_SM, C_TXT, HORIZONTAL_ALIGNMENT_LEFT, iw)
	if game.area == "wild" and pt.length() > 3.0:
		# Pfeil Richtung Waldtor
		var ac := Vector2(ix + 20.0, iy + rows.size() * 22.0 + 22.0)
		var dv: Vector2 = (-Vector2(pt)).normalized()
		draw_circle(ac, 13.0, Color(0.55, 0.38, 0.2, 0.12))
		draw_arc(ac, 13.0, 0.0, TAU, 24, Color(0.55, 0.38, 0.2, 0.6), 1.0)
		draw_colored_polygon(PackedVector2Array([ac + dv * 10.0, ac + dv.orthogonal() * 4.0 - dv * 4.0, ac - dv.orthogonal() * 4.0 - dv * 4.0]), Color(0.75, 0.2, 0.15))
		_text(Vector2(ac.x + 18.0, ac.y + 3.0), "nach Hause", S_XS, C_MUT)
	_hint_row(VW * 0.5, VH - 6.0, [["M", "schließen"], ["Tab", "Sonnental / Wildnis"]])


func _draw_map_tabs() -> void:
	var labs := ["Sonnental", "Wildnis"]
	var x := VW - 30.0 - 4.0 - 2.0 * 64.0
	for i in 2:
		var tr := Rect2(x + i * 64.0, 10.0, 60.0, 12.0)
		var on: bool = (i == 1) == map_wild
		_hit(tr, "maptab", i)
		var hov := _is_hover("maptab", i)
		_dsb(_gbox("maptab%d" % int(on), Color(0.96, 0.9, 0.74) if on else Color(0.82, 0.72, 0.55, 0.92), Color(0.55, 0.38, 0.2, 0.9), 4, 1), tr)
		_text(Vector2(tr.position.x, tr.position.y + 9.0), str(labs[i]), S_XS, C_ACC if on or hov else C_TXT, HORIZONTAL_ALIGNMENT_CENTER, tr.size.x)


## Kleine Wildnis-Karte unter der Tageskarte (mit Pfeil zum Waldtor)
func _draw_wild_minimap() -> void:
	var w = game.wildnis
	var r := Rect2(VW - 128.0, 61.0, 122.0, 38.0)
	blur_rect(r, 7.0)
	_dsb(_sbf("hbf_day", Color(0.05, 0.05, 0.08, 0.7), Color(1.0, 0.8, 0.45, 0.35), 8, Color(0, 0, 0, 0.35), 4), r)
	var inner := r.grow(-3.0)
	var cpx := 22.0
	var center: Vector2 = (game.player - w.ORIGIN) / 16.0 / 32.0
	var o := inner.get_center() - center * cpx
	var c0 := Vector2i(floori((inner.position.x - o.x) / cpx), floori((inner.position.y - o.y) / cpx))
	var c1 := Vector2i(floori((inner.end.x - o.x) / cpx), floori((inner.end.y - o.y) / cpx))
	var budget := 3
	for cy in range(c0.y, c1.y + 1):
		for cx in range(c0.x, c1.x + 1):
			var key := "%d,%d" % [cx, cy]
			if not _wck.has(key):
				if budget <= 0:
					continue
				budget -= 1
			var cr := Rect2(o + Vector2(cx, cy) * cpx, Vector2(cpx, cpx))
			var vis := cr.intersection(inner)
			if vis.size.x <= 0.0 or vis.size.y <= 0.0:
				continue
			draw_texture_rect_region(_wchunk_tex(cx, cy), vis, Rect2((vis.position - cr.position) / cpx * 16.0, vis.size / cpx * 16.0), Color(1, 1, 1, 0.9))
	for fk in w.fires.keys():
		var ta: Array = w.fires[fk].get("t", [0, 0])
		var fp: Vector2 = o + Vector2(float(ta[0]), float(ta[1])) / 32.0 * cpx
		if inner.has_point(fp):
			draw_circle(fp, 1.8, Color(1.0, 0.55, 0.15))
	var pm := inner.get_center()
	draw_circle(pm, 2.2, Color(1, 1, 1))
	draw_circle(pm, 1.4, Color(0.9, 0.15, 0.12))
	# Pfeil zum Tor (am Rand, wenn es außerhalb liegt)
	var gp: Vector2 = o
	if inner.has_point(gp):
		draw_rect(Rect2(gp - Vector2(2, 2), Vector2(4, 4)), Color(0.85, 0.65, 0.35))
	else:
		var dv: Vector2 = (gp - pm).normalized()
		var hw := inner.size * 0.5 - Vector2(4, 4)
		var t := minf(hw.x / maxf(absf(dv.x), 0.001), hw.y / maxf(absf(dv.y), 0.001))
		var ap := pm + dv * t
		draw_colored_polygon(PackedVector2Array([ap + dv * 4.0, ap + dv.orthogonal() * 3.0 - dv * 2.0, ap - dv.orthogonal() * 3.0 - dv * 2.0]), Color(1.0, 0.85, 0.35))
	var pt: Vector2i = w.tile_of(game.player)
	_text(Vector2(r.position.x, r.end.y + 8.0), "%d Felder zum Tor" % int(Vector2(pt).length()), S_XS, Color(1.0, 0.92, 0.7, 0.9), HORIZONTAL_ALIGNMENT_CENTER, r.size.x)


## Karte als aufgeschlagenes Kartenbuch: links Legende, Mitte die Karte auf Pergament, rechts Kompass und Ortsinfo
func _draw_bigmap_body() -> void:
	if _big_tex == null or _t - _big_t > 3.0:
		_render_bigmap()
	var r := Rect2(30, 22, VW - 60, VH - 48)
	_book_page(r, "", -1.0)
	_text(r.position + Vector2(16, 22), "Karte von Sonnental", S_LG, C_ACC)
	draw_rect(Rect2(r.position.x + 16, r.position.y + 28, 150, 1), Color(0.66, 0.45, 0.2, 0.5))
	var w: int = game.W
	var h: int = game.H
	var k := minf(250.0 / float(w), (r.size.y - 34.0) / float(h))
	var ms := Vector2(w, h) * k
	var o := Vector2(r.position.x + (r.size.x - ms.x) * 0.5, r.position.y + 14.0)
	# Pergament-Unterlage mit weichem Schatten
	for s2 in 4:
		draw_rect(Rect2(o - Vector2(4, 4) + Vector2(0, 2), ms + Vector2(8, 8)).grow(float(s2)), Color(0.3, 0.2, 0.1, 0.05))
	draw_rect(Rect2(o - Vector2(4, 4), ms + Vector2(8, 8)), Color(0.93, 0.85, 0.68))
	draw_texture_rect(_big_tex, Rect2(o, ms), false, Color(1.0, 0.97, 0.9))
	# Teiche rund nachzeichnen (die Kachelkarte zeigt sie eckig)
	for ps in game.pond_shapes():
		var pc: Vector2 = o + (ps[0] as Vector2) / 16.0 * k
		var pr: Vector2 = (ps[1] as Vector2) / 16.0 * k
		draw_set_transform(pc, 0.0, Vector2(1.0, pr.y / pr.x))
		draw_circle(Vector2.ZERO, pr.x + 1.5, Color(0.42, 0.62, 0.3))
		draw_circle(Vector2.ZERO, pr.x + 0.6, Color(0.55, 0.78, 0.92))
		draw_circle(Vector2.ZERO, pr.x * 0.7, Color(0.36, 0.62, 0.88))
		draw_circle(Vector2(-pr.x * 0.25, -pr.x * 0.2), pr.x * 0.25, Color(1, 1, 1, 0.2))
		draw_set_transform(Vector2.ZERO)
	# warmer Pergament-Schleier und abgedunkelte Ränder (alte Landkarte)
	draw_rect(Rect2(o, ms), Color(0.95, 0.8, 0.55, 0.12))
	for e in 6:
		var a := 0.07 * (1.0 - float(e) / 6.0)
		draw_rect(Rect2(o + Vector2(e, e), ms - Vector2(e, e) * 2.0), Color(0.35, 0.22, 0.1, a), false, 1.0)
	draw_rect(Rect2(o - Vector2(4, 4), ms + Vector2(8, 8)), Color(0.55, 0.38, 0.2, 0.9), false, 1.0)
	var fz := Rect2(o + Vector2(0, float(game.FH)) * k, Vector2(96, float(h - int(game.FH))) * k)
	_hit(fz, "maptab", 1)
	if _is_hover("maptab", 1):
		draw_rect(fz, Color(1.0, 0.9, 0.6, 0.12))
	_text(Vector2(fz.position.x, fz.end.y - 8.0), "Klicken: Karte der Wildnis", S_XS, Color(1.0, 0.85, 0.45, 0.85), HORIZONTAL_ALIGNMENT_CENTER, fz.size.x)
	_text(Vector2(fz.position.x, fz.get_center().y - 5.0), "Wildnis", S_SM, Color(0.95, 0.9, 0.75, 0.85), HORIZONTAL_ALIGNMENT_CENTER, fz.size.x)
	_text(Vector2(fz.position.x, fz.get_center().y + 6.0), "unendlich - Waldtor am Südrand", S_XS, Color(0.95, 0.9, 0.75, 0.6), HORIZONTAL_ALIGNMENT_CENTER, fz.size.x)
	_text(Vector2(fz.position.x, fz.get_center().y + 16.0), "%d Lagerplätze · %d Gebiete erkundet" % [game.wildnis.fires.size(), int(game.wildnis.explored.size())], S_XS, Color(0.95, 0.9, 0.75, 0.6), HORIZONTAL_ALIGNMENT_CENTER, fz.size.x)
	var mouse := get_local_mouse_position()
	var hover_i := -1
	var places := map_places()
	# Legende links
	var lx := r.position.x + 16.0
	var ly := r.position.y + 44.0
	_text(Vector2(lx, ly), "ORTE", S_XS, C_MUT)
	ly += 8.0
	for i in places.size():
		var pl: Array = places[i]
		var mp: Vector2 = o + (pl[1] as Vector2) / 16.0 * k
		var lr := Rect2(lx - 3, ly + 1, o.x - lx - 14.0, 10)
		if mouse.distance_to(mp) < 7.0 or lr.has_point(mouse):
			hover_i = i
		if ly < r.end.y - 14.0:
			var c: Color = pl[3]
			if hover_i == i:
				draw_rect(lr, Color(0.86, 0.6, 0.18, 0.2))
			draw_circle(Vector2(lx + 3, ly + 6), 2.6, c.darkened(0.25))
			_text(Vector2(lx + 9, ly + 9), str(pl[0]), S_XS, C_ACC if hover_i == i else C_TXT, HORIZONTAL_ALIGNMENT_LEFT, lr.size.x - 12.0)
			ly += 11.0
	# Markierungen auf der Karte (Fähnchen), Namen nur beim Drüberfahren
	for i in places.size():
		var pl2: Array = places[i]
		var mp2: Vector2 = o + (pl2[1] as Vector2) / 16.0 * k
		var c2: Color = pl2[3]
		var hv := hover_i == i
		draw_line(mp2, mp2 + Vector2(0, -7), Color(0.3, 0.2, 0.12), 1.0)
		draw_colored_polygon(PackedVector2Array([mp2 + Vector2(0, -7), mp2 + Vector2(5, -5.5), mp2 + Vector2(0, -4)]), c2.darkened(0.15))
		draw_circle(mp2, 1.6, Color(0.3, 0.2, 0.12))
		if hv:
			var lw := _tw(str(pl2[0]), S_XS) + 8.0
			var tr := Rect2(mp2.x - lw * 0.5, mp2.y - 20.0, lw, 11.0)
			_dsb(_gbox("map_tag", Color(0.99, 0.96, 0.88, 0.97), Color(0.55, 0.38, 0.2, 0.8), 4, 2), tr)
			_text(Vector2(tr.position.x, tr.position.y + 8.0), str(pl2[0]), S_XS, C_ACC, HORIZONTAL_ALIGNMENT_CENTER, lw)
	# Spieler
	var pp: Vector2 = game.outdoor_pos if game.indoor else game.player
	if game.area == "farm" or game.area == "town" or game.indoor:
		var pm: Vector2 = o + pp / 16.0 * k
		var pul := 0.5 + 0.5 * sin(_t * 5.0)
		draw_circle(pm, 5.0 + pul * 2.0, Color(0.85, 0.2, 0.2, 0.25))
		draw_circle(pm, 3.0, Color(0.85, 0.2, 0.2))
		draw_circle(pm, 1.4, Color(1, 1, 1))
	# Kompassrose rechts oben
	var cc := Vector2(r.end.x - 46.0, r.position.y + 46.0)
	draw_circle(cc, 20.0, Color(0.55, 0.38, 0.2, 0.12))
	draw_arc(cc, 20.0, 0.0, TAU, 40, Color(0.55, 0.38, 0.2, 0.7), 1.0)
	draw_arc(cc, 16.0, 0.0, TAU, 40, Color(0.55, 0.38, 0.2, 0.35), 1.0)
	for q in 4:
		var a := float(q) * PI * 0.5 - PI * 0.5
		var dv := Vector2.from_angle(a)
		var sv := dv.orthogonal()
		var col := Color(0.75, 0.2, 0.15) if q == 0 else Color(0.35, 0.24, 0.14)
		draw_colored_polygon(PackedVector2Array([cc + dv * 17.0, cc + sv * 3.5, cc - sv * 3.5]), col)
	for q in 4:
		var a2 := float(q) * PI * 0.5 - PI * 0.25
		draw_line(cc, cc + Vector2.from_angle(a2) * 10.0, Color(0.35, 0.24, 0.14, 0.6), 1.0)
	draw_circle(cc, 2.0, Color(0.95, 0.85, 0.6))
	_text(Vector2(cc.x - 10, cc.y - 22.0), "N", S_XS, Color(0.75, 0.2, 0.15), HORIZONTAL_ALIGNMENT_CENTER, 20.0)
	# Ortsinfo rechts
	var ix := o.x + ms.x + 14.0
	var iw := r.end.x - ix - 14.0
	var iy := r.position.y + 84.0
	if hover_i >= 0:
		_text(Vector2(ix, iy), str(places[hover_i][0]), S_MD, C_ACC, HORIZONTAL_ALIGNMENT_LEFT, iw)
		var lines := _wrap(str(places[hover_i][2]), iw, S_XS)
		for ln in lines.size():
			_text(Vector2(ix, iy + 14.0 + ln * 10.0), str(lines[ln]), S_XS, C_TXT)
	else:
		for ln2 in [["Fahre mit der Maus über", 0], ["einen Ort für Infos.", 1]]:
			_text(Vector2(ix, iy + float(ln2[1]) * 10.0), str(ln2[0]), S_XS, C_MUT)
	_hint_row(VW * 0.5, VH - 6.0, [["M", "schließen"], ["Esc", "schließen"]])


func _refresh_map() -> void:
	var w: int = game.W
	var h: int = game.H
	if _map_img == null:
		_map_img = Image.create(w, h, false, Image.FORMAT_RGBA8)
	var winter: bool = game.season == 3
	for y in h:
		for x in w:
			var i := y * w + x
			var g: int = game.ground[i]
			var col := Color(0.36, 0.62, 0.28)
			if g == game.G_WATER:
				col = Color(0.2, 0.55, 0.9)
			elif g == game.G_PATH:
				col = Color(0.82, 0.62, 0.42)
			else:
				var st: int = game.tiles[i]
				if st == game.S_GROWN:
					col = Color(0.98, 0.78, 0.2)
				elif st == game.S_PLANTED:
					col = Color(0.45, 0.78, 0.25)
				elif st == game.S_TILLED:
					col = Color(0.299, 0.328, 0.476)
				elif game.solid[i]:
					col = Color(0.17, 0.38, 0.2)
				elif winter:
					col = Color(0.85, 0.92, 0.95)
			_map_img.set_pixel(x, y, col)
	if _map_tex == null:
		_map_tex = ImageTexture.create_from_image(_map_img)
	else:
		_map_tex.update(_map_img)


func _draw_minimap() -> void:
	if _map_t > 1.5:
		_map_t = 0.0
		_refresh_map()
	var r := Rect2(VW - 80.0, 36.0, 74.0, 33.0)
	_pill(r)
	var o := r.position + Vector2(1, 1)
	var k := 72.0 / float(game.W)
	if _map_tex != null:
		draw_texture_rect(_map_tex, Rect2(o, Vector2(72, 31)), false)
	var hp: Vector2 = game.HOUSE_POS
	draw_rect(Rect2(o + Vector2(hp.x / 16.0 + 1.0, hp.y / 16.0 + 4.0) * k, Vector2(5, 2)), Color(0.9, 0.25, 0.2))
	draw_rect(Rect2(o + Vector2(game.SHOP_TILE.x, game.SHOP_TILE.y) * k, Vector2(2, 2)), Color(1.0, 0.9, 0.2))
	for hi in game.town.HOUSES.size():
		var hx: float = float(game.town.house_x(hi)) + 2.0
		draw_rect(Rect2(o + Vector2(hx, 26.0) * k, Vector2(2, 2)), Color(0.55, 0.75, 1.0))
	var pp: Vector2 = game.outdoor_pos if game.indoor else game.player
	if int(Time.get_ticks_msec() / 350) % 2 == 0:
		draw_rect(Rect2(o + Vector2(pp.x / 16.0, pp.y / 16.0) * k - Vector2(1, 1), Vector2(3, 3)), Color.WHITE)
	draw_rect(Rect2(o + Vector2(pp.x / 16.0, pp.y / 16.0) * k, Vector2(1, 1)), Color(0.9, 0.1, 0.1))


func _hover_slot() -> int:
	var m: Vector2 = get_local_mouse_position()
	return game._slot_at(m)


## Bau-Leiste der Wildnis (statt der Werkzeugleiste, solange der Baumodus an ist)
func _draw_wild_build() -> void:
	var w = game.wildnis
	var n: int = w.BLOCKS.size()
	var sw := 26.0
	var tot := sw * n + 8.0
	var r := Rect2((VW - tot) * 0.5, VH - 40.0, tot, 34.0)
	_hb_bar(r)
	for k in n:
		var b: Array = w.BLOCKS[k]
		var sr := Rect2(r.position.x + 4.0 + k * sw, r.position.y + 4.0 - (2.0 if k == w.build_sel else 0.0), sw - 3.0, sw - 3.0)
		_hit(sr, "wbpal", k)
		_hb_slot(sr, k == w.build_sel, _is_hover("wbpal", k), Color(0, 0, 0, 0), k)
		draw_set_transform(sr.position + Vector2(3.5, 3.5 + 8.0), 0.0, Vector2(1.0, 1.0))
		w.draw_block_at(self, str(b[0]), Vector2(0, 0) if str(b[0]) not in ["wall_w", "wall_s", "window", "door", "bed"] else Vector2(0, 2), 1.0)
		draw_set_transform(Vector2.ZERO)
		var bp := sr.position + Vector2(1.5, 1.5)
		draw_circle(bp, 3.4, Color(0.03, 0.03, 0.05, 0.85))
		draw_string(_ui_font(S_XS), bp + Vector2(-2.0, 2.2), str((k + 1) % 10) if k < 10 else "-", HORIZONTAL_ALIGNMENT_CENTER, 4.0, 6, Color(1, 1, 1, 0.8))
	var sel: Array = w.BLOCKS[w.build_sel]
	var cost := ""
	if int(sel[2]) > 0:
		cost += "%d Holz" % int(sel[2])
	if int(sel[3]) > 0:
		cost += ("  " if cost != "" else "") + "%d Stein" % int(sel[3])
	var lab := "%s  ·  %s  ·  du hast %d Holz, %d Stein" % [sel[1], cost, game.wood, game.stone]
	var lw := _tw(lab, S_XS + 1) + 14.0
	_hb_label(Rect2((VW - lw) * 0.5, r.position.y - 17.0, lw, 13.0), lab)
	_text(Vector2(0, r.position.y - 22.0), "", S_XS, C_MUT)


func _draw_hotbar() -> void:
	if game.area == "wild" and game.wildnis.build_on:
		_draw_wild_build()
		return
	var n_tools: int = game.TOOLS.size()
	var hov := _hover_slot()
	# zwei Glas-Leisten: Werkzeuge und Saatgut
	var t0: Rect2 = game._slot_rect(0)
	if game.area == "wild":
		_draw_wild_weapon(t0)
	var t1: Rect2 = game._slot_rect(n_tools - 1)
	var s0: Rect2 = game._slot_rect(n_tools)
	_hb_bar(Rect2(t0.position - Vector2(3, 3), Vector2(t1.end.x - t0.position.x + 6, t0.size.y + 6)))
	var nvis: int = game.seed_vis()
	var soff: int = game.seed_off
	var nview: int = game.seed_view().size()
	if nvis > 0:
		s0 = game._slot_rect(n_tools + soff)
		var s1: Rect2 = game._slot_rect(n_tools + soff + nvis - 1)
		_hb_bar(Rect2(s0.position - Vector2(3, 3), Vector2(s1.end.x - s0.position.x + 6, s0.size.y + 6)))
		# Pfeile, wenn links/rechts weitere Saat liegt
		if soff > 0:
			_text(Vector2(s0.position.x - 9, s0.position.y + 13), "‹", S_MD, C_ACC)
		if soff + nvis < nview:
			_text(Vector2(s1.end.x + 4, s1.position.y + 13), "›", S_MD, C_ACC)
	else:
		_text(Vector2(t1.end.x + 14, t1.position.y + 12), "Kein Saatgut - beim Händler kaufen", S_XS, C_MUT)
	for n in game.num_slots():
		if n >= n_tools and (n - n_tools < soff or n - n_tools >= soff + nvis):
			continue
		var r: Rect2 = game._slot_rect(n)
		var sel: bool = n == int(game.selected)
		var lift := 0.0
		if sel:
			lift = 2.0 + (roundf(sin((1.0 - _sel_pop) * PI) * 2.0) if _sel_pop > 0.0 else 0.0)
		elif hov == n:
			lift = 1.0
		var rr := Rect2(r.position - Vector2(0, lift), r.size)
		var glow := Color(0, 0, 0, 0)
		if n < n_tools:
			glow = game.tool_glow(str(game.TOOLS[n]["id"]))
		_hb_slot(rr, sel, hov == n, glow, n)
		var tex := _slot_icon(n)
		var isz := 14.0 if n < n_tools else 13.0
		_hb_icon(tex, rr, isz)
		var label := str((n + 1) % 10)
		if n == 10:
			label = "ß"
		elif n == 11:
			label = "´"
		elif n >= 12:
			label = ""
		if label != "":
			# Tastennummer als kleines Abzeichen an der Ecke (überdeckt das Symbol nicht)
			var bp := rr.position + Vector2(1.5, 1.5)
			draw_circle(bp, 3.4, Color(0.03, 0.03, 0.05, 0.85))
			draw_arc(bp, 3.4, 0.0, TAU, 12, Color(1.0, 0.8, 0.45, 0.8 if sel else 0.35), 0.6)
			draw_string(_ui_font(S_XS), bp + Vector2(-2.0, 2.2), label, HORIZONTAL_ALIGNMENT_CENTER, 4.0, 6, Color(1.0, 0.85, 0.5) if sel else Color(1, 1, 1, 0.75))
		if n < n_tools:
			var lv: int = game.tool_lv[str(game.TOOLS[n]["id"])]
			for k in lv:
				draw_rect(Rect2(rr.position.x + 3.0 + k * 3.0, rr.end.y - 3.0, 2, 1), C_ACC)
		else:
			var key: String = game._slot_seed_key(n)
			var cnt: int = game.seeds[key]
			if cnt <= 0:
				draw_rect(rr.grow(-2.0), Color(0.02, 0.04, 0.07, 0.45))
			_text(rr.position + Vector2(0, rr.size.y - 1), str(cnt), S_XS - 2, C_TXT if cnt > 0 else Color(0.55, 0.6, 0.7),
					HORIZONTAL_ALIGNMENT_RIGHT, rr.size.x - 2)
	if not game.dlg.is_empty():
		return
	var shown := hov if hov >= 0 else int(game.selected)
	var sn := _slot_name(shown)
	var w := _tw(sn, S_XS + 1) + 14.0
	var sr: Rect2 = game._slot_rect(shown)
	var nr := Rect2(clampf(sr.get_center().x - w * 0.5, 4.0, VW - w - 4.0), sr.position.y - 19.0, w, 13.0)
	_hb_label(nr, sn)


## Glas-Leiste hinter einer Slot-Reihe (Wenrexa Hologram + weiche Glow-Kanten)
## Feine Rahmen: StyleBoxen in dreifacher Auflösung zeichnen -> Rahmen nur 1 Bildschirmpixel dick
const FINE := 3.0
var _sb3 := {}


func _dsb(sb: StyleBox, r: Rect2) -> void:
	var f := sb as StyleBoxFlat
	if f == null:
		draw_style_box(sb, r)
		return
	var k := f.get_instance_id()
	var s3: StyleBoxFlat = _sb3.get(k)
	if s3 == null:
		s3 = StyleBoxFlat.new()
		s3.anti_aliasing = true
		s3.corner_detail = 8
		_sb3[k] = s3
	s3.bg_color = f.bg_color
	s3.border_color = f.border_color
	s3.border_width_left = 1 if f.border_width_left > 0 else 0
	s3.border_width_right = 1 if f.border_width_right > 0 else 0
	s3.border_width_top = 1 if f.border_width_top > 0 else 0
	s3.border_width_bottom = 1 if f.border_width_bottom > 0 else 0
	# Ecken deutlich weniger rund (eleganter), Schatten mitskaliert
	s3.corner_radius_top_left = int(float(f.corner_radius_top_left) * FINE * 0.45)
	s3.corner_radius_top_right = int(float(f.corner_radius_top_right) * FINE * 0.45)
	s3.corner_radius_bottom_left = int(float(f.corner_radius_bottom_left) * FINE * 0.45)
	s3.corner_radius_bottom_right = int(float(f.corner_radius_bottom_right) * FINE * 0.45)
	s3.shadow_color = f.shadow_color
	s3.shadow_size = int(float(f.shadow_size) * FINE)
	s3.shadow_offset = f.shadow_offset * FINE
	s3.draw_center = f.draw_center
	var tf := draw_transform_now * Transform2D(0.0, Vector2(1.0 / FINE, 1.0 / FINE), 0.0, r.position)
	draw_set_transform_matrix(tf)
	draw_style_box(s3, Rect2(Vector2.ZERO, r.size * FINE))
	draw_set_transform_matrix(draw_transform_now)


func _sbf(key: String, bg: Color, border: Color, rad: int, sh: Color = Color(0, 0, 0, 0), shs: int = 0, bw: int = 1) -> StyleBoxFlat:
	if _light and bg.get_luminance() < 0.35:
		# auf Papier: helle Karte, Rahmenfarbe kräftiger
		key = "lt_" + key
		var hl := bg.get_luminance() > 0.12
		bg = Color(0.85, 0.55, 0.2, 0.16) if hl else Color(0.42, 0.36, 0.28, 0.1)
		border = Color(border.r * 0.55, border.g * 0.55, border.b * 0.6, maxf(0.45, border.a))
		sh = Color(0, 0, 0, 0)
		shs = 0
	if not _sb.has(key):
		var b := StyleBoxFlat.new()
		b.bg_color = bg
		b.border_color = border
		b.set_border_width_all(bw)
		b.set_corner_radius_all(rad)
		b.anti_aliasing = true
		b.anti_aliasing_size = 0.6
		b.corner_detail = 6
		if shs > 0:
			b.shadow_color = sh
			b.shadow_size = shs
		_sb[key] = b
	return _sb[key]


func _hb_bar(r: Rect2) -> void:
	if not _sb.has("hb_bar"):
		_sb["hb_bar"] = _tex_box("hb_bar", 7, Color(1, 1, 1, 0.5))
	blur_rect(r, 3.0)
	_dsb(_sbf("hbf_bar", Color(0.05, 0.05, 0.08, 0.66), Color(1.0, 0.8, 0.45, 0.32), 7, Color(0, 0, 0, 0.35), 3), r)
	# Glanzlinie oben, langsam wandernder Lichtpunkt
	draw_rect(Rect2(r.position.x + 7, r.position.y + 1, r.size.x - 14, 1), Color(1.0, 0.9, 0.62, 0.22))
	var gx := r.position.x + 7.0 + fmod(_t * 22.0 + r.position.x, maxf(1.0, r.size.x - 14.0))
	draw_rect(Rect2(gx - 4.0, r.position.y + 1, 8, 1), Color(1.0, 0.92, 0.7, 0.55))


func _hb_slot(r: Rect2, sel: bool, hv: bool, glow: Color, seed: int) -> void:
	if sel:
		var pulse := 0.5 + 0.5 * sin(_t * 4.0)
		var gsb := _sbf("hbf_sel", Color(0.62, 0.45, 0.18, 0.42), Color(1.0, 0.8, 0.45, 0.95), 5, Color(1.0, 0.8, 0.45, 0.55), 5)
		gsb.shadow_color = Color(1.0, 0.8, 0.45, 0.3 + 0.3 * pulse)
		_dsb(gsb, r)
		draw_rect(Rect2(r.position.x + 3, r.position.y + 1, r.size.x - 6, 1), Color(1, 1, 1, 0.45))
		# Lichtpunkt läuft um den gewählten Slot
		var per := (r.size.x + r.size.y) * 2.0
		var d := fmod(_t * 26.0, per)
		var pt := r.position
		if d < r.size.x:
			pt += Vector2(d, 0)
		elif d < r.size.x + r.size.y:
			pt += Vector2(r.size.x, d - r.size.x)
		elif d < r.size.x * 2.0 + r.size.y:
			pt += Vector2(r.size.x - (d - r.size.x - r.size.y), r.size.y)
		else:
			pt += Vector2(0, r.size.y - (d - r.size.x * 2.0 - r.size.y))
		draw_circle(pt, 1.8, Color(1.0, 0.9, 0.62, 0.35))
		draw_rect(Rect2(pt - Vector2(0.5, 0.5), Vector2(1, 1)), Color(1, 1, 1, 0.95))
	else:
		var bcol := Color(1.0, 0.88, 0.65, 0.2)
		if glow.a > 0.0:
			var gpl: float = 0.5 + 0.5 * sin(_t * 3.0 + seed)
			bcol = Color(glow.r, glow.g, glow.b, 0.45 + 0.35 * gpl)
		var sb := _sbf("hbf_slot", Color(0.04, 0.08, 0.11, 0.78), bcol, 5)
		sb.border_color = bcol if not hv else Color(1.0, 0.9, 0.62, 0.85)
		sb.bg_color = Color(0.06, 0.06, 0.09, 0.78) if not hv else Color(0.2, 0.16, 0.1, 0.85)
		_dsb(sb, r)
		draw_rect(Rect2(r.position.x + 3, r.position.y + 1, r.size.x - 6, 1), Color(1, 1, 1, 0.1))
		if glow.a > 0.0:
			draw_rect(r.grow(-2.0), Color(glow.r, glow.g, glow.b, 0.08))


func _hb_icon(tex: Texture2D, r: Rect2, size: float) -> void:
	if tex == null:
		return
	var sz := tex.get_size()
	var k := minf(size / sz.x, size / sz.y)
	var ds := (sz * k).round()
	var p := (r.get_center() - ds * 0.5).round()
	draw_texture_rect(tex, Rect2(p + Vector2(0, 1), ds), false, Color(0, 0, 0, 0.35))
	draw_texture_rect(tex, Rect2(p, ds), false)


func _hb_label(r: Rect2, s: String) -> void:
	blur_rect(r, 2.0)
	_dsb(_sbf("hbf_lbl", Color(0.05, 0.05, 0.08, 0.72), Color(1.0, 0.8, 0.45, 0.45), 6, Color(1.0, 0.8, 0.45, 0.15), 3), r)
	_text(Vector2(r.position.x, r.position.y + 9.5), s, S_XS + 1, C_ACC, HORIZONTAL_ALIGNMENT_CENTER, r.size.x)


# ---------------------------------------------------------------- Seiten

## Schließen-Knopf: runder Buch-Knopf (Einband-Blau, Goldring) mit dem Kreuz aus dem Travel-Book-Pack
func _close_btn(c: Vector2) -> void:
	var r := Rect2(c - Vector2(10, 10), Vector2(20, 20))
	_hit(r, "close")
	var on := _is_hover("close", 0)
	if true:
		var rad2 := 8.0 + (0.6 if on else 0.0)
		draw_circle(c + Vector2(0, 1.5), rad2, Color(0, 0, 0, 0.4))
		draw_circle(c, rad2, Color(0.55, 0.16, 0.16) if on else Color(0.1, 0.07, 0.15))
		draw_arc(c, rad2, 0.0, TAU, 28, Color(1.0, 0.8, 0.45, 0.85 if on else 0.5), 1.0, true)
		var xc := Color(1, 0.95, 0.85) if on else UI_GOLD
		draw_line(c + Vector2(-3, -3), c + Vector2(3, 3), xc, 1.5, true)
		draw_line(c + Vector2(3, -3), c + Vector2(-3, 3), xc, 1.5, true)
		return
	var rad := 9.0 + (0.8 if on else 0.0)
	draw_circle(c + Vector2(0, 1.5), rad, Color(0, 0, 0, 0.35))
	draw_circle(c, rad, Color(0.09, 0.1, 0.2))
	draw_circle(c, rad - 1.2, Color(0.62, 0.22, 0.2) if on else Color(0.25, 0.3, 0.52))
	draw_arc(c, rad - 2.2, 0.0, TAU, 28, Color(0.9, 0.74, 0.42, 0.9), 1.0, true)
	draw_arc(c, rad - 1.2, PI * 1.1, PI * 1.9, 12, Color(1, 1, 1, 0.25), 1.0, true)
	var ic := _tbtex("IconCross01a")
	draw_texture_rect(ic, Rect2(c - Vector2(5.5, 5.5), Vector2(11, 11)), false)


var _tb_c := {}


func _tbtex(n: String) -> Texture2D:
	if not _tb_c.has(n):
		_tb_c[n] = load("res://assets/ui/tb_%s.png" % n)
	return _tb_c[n]


## Knopf aus dem Travel-Book-Pack (9-Patch): Frame01a normal, FrameSelect01a ausgewählt/Maus darüber
func _tb_frame(r: Rect2, sel: bool, a: float = 1.0) -> void:
	var key := "tbsb_%d" % int(sel)
	if not _sb.has(key):
		var sb := StyleBoxTexture.new()
		sb.texture = _tbtex("FrameSelect01a" if sel else "Frame01a")
		sb.set_texture_margin_all(3)
		sb.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
		_sb[key] = sb
	draw_rect(Rect2(r.position + Vector2(1, 2), r.size), Color(0, 0, 0, 0.18 * a))
	_dsb(_sb[key], r)


func _page(r: Rect2, title: String) -> void:
	if _light:
		_book_page(r, title, -1.0)
		return
	# Rahmen etwas größer als der Inhaltsbereich: Inhalt bekommt Luft zum Rand
	var fr := r.grow(8.0)
	fr.position.x = maxf(fr.position.x, 2.0)
	fr.position.y = maxf(fr.position.y, 2.0)
	fr.end.x = minf(fr.end.x, VW - 2.0)
	fr.end.y = minf(fr.end.y, VH - 2.0)
	if _in_menu:
		var pic := {"shop": "rpg_money_gold_1", "cooking": "rpg_fire_1", "vault": "rpg_chest", "travel": "rpg_shoes",
			"petcare": "rpg_feather", "credits": "rpg_feather"}
		_shell(fr, title, "", str(pic.get(game.menu_page, "")), true, true)
		return
	_box(fr, "page")
	_close_btn(Vector2(r.end.x + 1, r.position.y + 1))
	# Titel mit Schatten und leichtem Glühen
	_text(r.position + Vector2(19, 25), title, S_LG, Color(0, 0, 0, 0.6))
	_text(r.position + Vector2(18, 23), title, S_LG, C_ACC)
	# goldene Trennlinie, zur Mitte hin kräftiger, mit Raute
	var lx := r.position.x + 16.0
	var lw := r.size.x - 32.0
	var steps := 24
	for k in steps:
		var e := 1.0 - absf((float(k) + 0.5) / float(steps) - 0.3) * 1.4
		draw_rect(Rect2(lx + lw * float(k) / float(steps), r.position.y + 30, lw / float(steps) + 0.5, 1), Color(C_ACC.r, C_ACC.g, C_ACC.b, clampf(e, 0.08, 0.85)))
	var dp := Vector2(lx + lw * 0.3, r.position.y + 30.5)
	draw_colored_polygon(PackedVector2Array([dp + Vector2(0, -3), dp + Vector2(3, 0), dp + Vector2(0, 3), dp + Vector2(-3, 0)]), C_ACC)
	# Rauten in den Ecken des Rahmens
	for cp in [fr.position + Vector2(5, 5), Vector2(fr.end.x - 5, fr.position.y + 5), Vector2(fr.position.x + 5, fr.end.y - 5), fr.end - Vector2(5, 5)]:
		var c: Vector2 = cp
		draw_colored_polygon(PackedVector2Array([c + Vector2(0, -2.5), c + Vector2(2.5, 0), c + Vector2(0, 2.5), c + Vector2(-2.5, 0)]), Color(C_ACC.r, C_ACC.g, C_ACC.b, 0.8))


func _tabs(r: Rect2, current: String) -> void:
	var names := {"inventory": "Inventar", "held": "Held", "guide": "Guide", "look": "Aussehen", "kostuem": "Kostüm", "klasse": "Klasse"}
	var x := r.end.x - 24.0
	for i in range(game.TABS.size() - 1, -1, -1):
		var id: String = game.TABS[i]
		var label: String = names[id]
		var w := _tw(label, S_XS) + 12.0
		x -= w
		var rr := Rect2(x, r.position.y + 6.0, w, 14.0)
		_hit(rr, "tab", i)
		_box(rr, "chip_on" if id == current or _is_hover("tab", i) else "chip")
		_text(Vector2(rr.position.x, rr.position.y + 10.5), label, S_XS, C_INK if id == current else C_MUT,
				HORIZONTAL_ALIGNMENT_CENTER, w)
		x -= 3.0
	var qk := "LB" if game.pad_mode else "Q"
	var rk := "RB" if game.pad_mode else "R"
	_text(Vector2(x - 18, r.position.y + 17), qk, S_XS, C_MUT, HORIZONTAL_ALIGNMENT_RIGHT, 14.0)
	_text(Vector2(r.end.x - 18.0, r.position.y + 17), rk, S_XS, C_MUT)


func _footer(r: Rect2, s: String) -> void:
	# "Q R Tabs   Esc schließen" -> Tastenkappen + Text
	var pairs: Array = []
	for part in s.split("   ", false):
		var words := part.strip_edges().split(" ", false)
		if words.size() < 2:
			continue
		var keys: Array = []
		var rest: Array = []
		for w in words:
			if rest.is_empty() and (w.length() <= 3 or w in ["Enter", "Leertaste", "Umschalt", "Shift", "Maus"]) and w != "zu" and w != "je":
				keys.append(w)
			else:
				rest.append(w)
		if keys.is_empty() or rest.is_empty():
			pairs.clear()
			break
		pairs.append(["/".join(keys), " ".join(rest)])
	if pairs.is_empty():
		_text(Vector2(r.position.x, r.end.y - 8.0), s, S_XS, C_MUT, HORIZONTAL_ALIGNMENT_CENTER, r.size.x)
	else:
		_hint_row(r.position.x + r.size.x * 0.5, r.end.y - 7.0, pairs)


func _row_hl(r: Rect2) -> void:
	var page: String = game.menu_page
	if page != _hl_page:
		_hl_page = page
		_hl_y = r.position.y
	else:
		_hl_y = lerpf(_hl_y, r.position.y, minf(1.0, _dt * 20.0))
	_box(Rect2(r.position.x, _hl_y, r.size.x, r.size.y), "row")
	draw_rect(Rect2(r.position.x + 2, _hl_y + 3, 2, r.size.y - 6), C_ACC)


const CAP_ICONS := {"Werkzeuge": "rpg_pickaxe", "Material": "rpg_resources", "Pflanzen": "rpg_plough", "Haustiere": "rpg_feather",
	"Hof": "rpg_cargo_bag", "Waffen": "rpg_swords", "Kosten": "rpg_money_gold_1", "Zutaten": "rpg_healing_magic"}


func _cap(p: Vector2, s: String) -> void:
	var ik: String = CAP_ICONS.get(s, "")
	if s.begins_with("Gerichte"):
		ik = "rpg_fire_1"
	if ik != "":
		draw_texture_rect(_u3(ik), Rect2(p + Vector2(0, -8), Vector2(9, 9)), false, Color(1.0, 0.8, 0.45, 0.9))
		p.x += 12.0
	_text(p, s.to_upper(), S_XS, C_MUT)


## Kleine Tastenkappe (z.B. "Esc") für Hinweise.
func _keycap(p: Vector2, k: String) -> float:
	var w := maxf(12.0, _tw(k, S_XS) + 8.0)
	if not _light:
		var kr := Rect2(p.x, p.y - 8.5, w, 11.0)
		_grad_rr(Rect2(kr.position + Vector2(0, 1.5), kr.size), 3.5, Color(0, 0, 0, 0.5), Color(0, 0, 0, 0.5))
		_grad_rr(kr, 3.5, Color(0.32, 0.27, 0.42, 0.95), Color(0.2, 0.16, 0.28, 0.95))
		_rim_rr(kr, 3.5, Color(1, 1, 1, 0.18))
		_text(Vector2(p.x, p.y), k, S_XS, C_TXT, HORIZONTAL_ALIGNMENT_CENTER, w)
		return w
	_box(Rect2(p.x, p.y - 8.0, w, 11.0), "chip")
	_text(Vector2(p.x, p.y), k, S_XS, C_TXT, HORIZONTAL_ALIGNMENT_CENTER, w)
	return w


func _hint_row(center_x: float, y: float, pairs: Array) -> void:
	var lo := _light
	_light = false
	_hint_row2(center_x, y, pairs)
	_light = lo


func _hint_row2(center_x: float, y: float, pairs: Array) -> void:
	var total := 0.0
	for pr in pairs:
		total += maxf(12.0, _tw(str(pr[0]), S_XS) + 8.0) + 4.0 + _tw(str(pr[1]), S_XS) + 12.0
	var x := center_x - total * 0.5
	for pr in pairs:
		x += _keycap(Vector2(x, y), str(pr[0])) + 4.0
		_text(Vector2(x, y), str(pr[1]), S_XS, C_MUT)
		x += _tw(str(pr[1]), S_XS) + 12.0


## Moderner Schiebeschalter: gold = an, grau = aus
func _toggle(p: Vector2, on: bool, sel: bool) -> void:
	var r := Rect2(p.x + 2, p.y + 1, 22, 11)
	_sb["tg_on2"] = _sb.get("tg_on2", _make_box(Color(0.86, 0.6, 0.18, 1.0), Color(0.62, 0.4, 0.1, 1.0), 6, false))
	_sb["tg_off2"] = _sb.get("tg_off2", _make_box(Color(0.72, 0.7, 0.66, 1.0), Color(0.55, 0.53, 0.5, 1.0), 6, false))
	_dsb(_sb["tg_on2"] if on else _sb["tg_off2"], r)
	var kx := r.position.x + (16.5 if on else 5.5)
	draw_circle(Vector2(kx, r.position.y + 6.0), 4.2, Color(0, 0, 0, 0.18))
	draw_circle(Vector2(kx, r.position.y + 5.5), 4.0, Color(1, 0.99, 0.95))
	if sel:
		draw_rect(Rect2(r.position.x - 2, r.position.y - 2, r.size.x + 4, r.size.y + 4), Color(0.86, 0.6, 0.18, 0.5), false, 1.0)


func _menu_icon(p: Vector2, idx: int, col: Color) -> void:
	if _light:
		col = _ink(col)
	if MENU_ICONS.has(idx):
		var it: Texture2D = _u3("ic_%02d" % int(MENU_ICONS[idx]))
		var sz := it.get_size()
		var k := 9.0 / maxf(sz.x, sz.y)
		draw_texture_rect(it, Rect2(p - sz * k * 0.5, sz * k), false, col)
		return
	# einfache, runde Symbole
	match idx:
		0:
			draw_colored_polygon(PackedVector2Array([p + Vector2(-2, -4), p + Vector2(4, 0), p + Vector2(-2, 4)]), col)
		1:
			draw_rect(Rect2(p.x - 4, p.y - 3, 8, 7), col, false, 1.2)
			draw_rect(Rect2(p.x - 2, p.y - 5, 4, 2), col, false, 1.0)
		2:
			draw_rect(Rect2(p.x - 4, p.y - 4, 4, 8), col, false, 1.0)
			draw_rect(Rect2(p.x, p.y - 4, 4, 8), col, false, 1.0)
		3:
			draw_circle(p + Vector2(0, -1), 2.5, col)
			draw_arc(p + Vector2(0, 5), 4.0, PI, TAU, 10, col, 1.2)
		4:
			draw_arc(p, 4.0, 0.0, TAU, 14, col, 1.2)
			draw_rect(Rect2(p.x - 0.5, p.y - 1, 1, 3), col)
			draw_rect(Rect2(p.x - 0.5, p.y - 3, 1, 1), col)
		5:
			draw_circle(p + Vector2(-2, 3), 2.0, col)
			draw_rect(Rect2(p.x - 0.5, p.y - 4, 1.2, 7), col)
			draw_rect(Rect2(p.x, p.y - 4, 4, 1.2), col)
		6:
			draw_rect(Rect2(p.x - 4, p.y - 3, 8, 6), col, false, 1.2)
		7:
			draw_circle(p + Vector2(0, 1), 3.0, col)
			draw_colored_polygon(PackedVector2Array([p + Vector2(-2.6, 0), p + Vector2(0, -5), p + Vector2(2.6, 0)]), col)
		11:
			draw_circle(p + Vector2(0, -1), 3.2, col)
			draw_colored_polygon(PackedVector2Array([p + Vector2(-3, 1), p + Vector2(-1, 5), p + Vector2(0, 3), p + Vector2(1, 5), p + Vector2(3, 1)]), col)
		10:
			draw_arc(p, 4.0, 0.0, TAU, 14, col, 1.2)
			draw_rect(Rect2(p.x - 0.5, p.y - 3, 1.2, 3.5), col)
			draw_rect(Rect2(p.x, p.y - 0.2, 2.5, 1.2), col)
		8:
			draw_colored_polygon(PackedVector2Array([p + Vector2(-4, -2), p + Vector2(-1, -2), p + Vector2(2, -4),
					p + Vector2(2, 4), p + Vector2(-1, 2), p + Vector2(-4, 2)]), col)
		_:
			draw_arc(p, 4.0, -1.0, PI + 1.0, 14, col, 1.2)
			draw_rect(Rect2(p.x - 0.6, p.y - 5, 1.2, 5), col)


# ---------------------------------------------------------------- Haus einrichten

const EDIT_TABS := ["Lager", "Bei Tom bestellen", "Boden & Wand"]
const EDIT_PER_PAGE := 15


func _thumb(tx: Texture2D, r: Rect2, mod: Color = Color.WHITE) -> void:
	var sz := tx.get_size()
	var k := minf(1.0, minf(r.size.x / sz.x, r.size.y / sz.y))
	var d := sz * k
	draw_texture_rect(tx, Rect2((r.position + (r.size - d) * 0.5).round(), d), false, mod)


func _draw_edit_panel() -> void:
	var it = game.interior
	# Unteres Feld (kompakt, damit der Raum sichtbar bleibt)
	var r := Rect2(40, VH - 74, VW - 80, 70)
	_box(r, "panel")
	_hint_row(VW * 0.5, r.end.y - 6.0, [["Klick", "nehmen / abstellen"], ["R", "drehen"], ["Rechtsklick", "zurück"], ["X", "ins Lager"], ["Esc", "fertig"]])
	var tx0 := r.position.x + 10.0
	for n in EDIT_TABS.size():
		var label: String = EDIT_TABS[n]
		var w := 18.0 + label.length() * 4.6
		var tr := Rect2(tx0, r.position.y + 6, w, 15)
		_hit(tr, "etab", n)
		_box(tr, "chip_on" if game.edit_tab == n else "chip")
		var tcol := C_INK if game.edit_tab == n else (C_ACC if _is_hover("etab", n) else C_TXT)
		_text(Vector2(tr.position.x, tr.position.y + 10.5), label, S_XS + 1, tcol, HORIZONTAL_ALIGNMENT_CENTER, w)
		tx0 += w + 5.0
	var done := Rect2(r.end.x - 62, r.position.y + 5, 54, 17)
	_hit(done, "edone", 0)
	_box(done, "sel" if _is_hover("edone", 0) else "pill")
	_text(Vector2(done.position.x, done.position.y + 12), "Fertig", S_SM, C_INK, HORIZONTAL_ALIGNMENT_CENTER, done.size.x)
	if not it.held.is_empty():
		var hn: String = it.held["n"]
		_text(Vector2(r.end.x - 330, r.position.y + 15), "In der Hand: %s" % _furn_name(hn), S_XS + 1, C_ACC, HORIZONTAL_ALIGNMENT_RIGHT, 200)
	var cy := r.position.y + 24.0
	var tip := ""
	if game.edit_tab == 2:
		_style_row(Vector2(r.position.x + 20, cy), "Boden", str(it.FLOORS[it.floor_i][0]), "efloor", it.FLOORS[it.floor_i][1])
		_style_row(Vector2(r.position.x + 290, cy), "Wand", str(it.WALLS[it.wall_i][0]), "ewall", it.WALLS[it.wall_i][1])
		_text(Vector2(r.position.x, cy + 27), "Kostenlos umgestalten - probier einfach aus!", S_XS + 1, C_MUT, HORIZONTAL_ALIGNMENT_CENTER, r.size.x)
		return
	var lst: Array = []
	if game.edit_tab == 0:
		lst = it.store_list()
	else:
		for e in it.FURN_SHOP:
			lst.append(e[0])
	var pages := maxi(1, ceili(float(lst.size()) / EDIT_PER_PAGE))
	game.edit_page = clampi(game.edit_page, 0, pages - 1)
	if lst.is_empty():
		_text(Vector2(r.position.x, cy + 18), "Dein Lager ist leer. Bestelle Möbel bei Tom oder lege Möbel mit X hier ab.",
				S_SM, C_MUT, HORIZONTAL_ALIGNMENT_CENTER, r.size.x)
		return
	var x := r.position.x + 30.0
	if lst.size() <= EDIT_PER_PAGE:
		x = r.position.x + 12.0
	for n in range(game.edit_page * EDIT_PER_PAGE, mini(lst.size(), (game.edit_page + 1) * EDIT_PER_PAGE)):
		var nm: String = lst[n]
		var sr := Rect2(x, cy, 30, 30)
		var hv := _is_hover("eslot", n)
		_hit(sr, "eslot", n)
		_box(sr, "sel" if hv else "slot")
		_thumb(it.tex[nm], sr.grow(-3.0))
		if game.edit_tab == 0:
			var cnt := int(it.furn_inv.get(nm, 0))
			_text(Vector2(sr.end.x - 9, sr.end.y - 2), "%d" % cnt, S_XS, C_TXT)
		else:
			var pe: Array = _shop_entry(nm)
			var afford: bool = game.coins >= int(pe[2]) and game.wood >= int(pe[3])
			_text(Vector2(sr.position.x, sr.end.y - 2), "%d" % int(pe[2]), S_XS - 1, C_ACC if afford else C_BAD,
					HORIZONTAL_ALIGNMENT_RIGHT, sr.size.x - 2)
		if hv:
			tip = _furn_name(nm)
			if game.edit_tab == 1:
				var pe2: Array = _shop_entry(nm)
				tip += "  -  %d Münzen%s" % [int(pe2[2]), (", %d Holz" % int(pe2[3])) if int(pe2[3]) > 0 else ""]
			else:
				tip += "  -  anklicken zum Aufstellen"
		x += 33.0
	if pages > 1:
		var lb := Rect2(r.position.x + 8, cy + 6, 16, 18)
		var rb := Rect2(r.end.x - 24, cy + 6, 16, 18)
		_hit(lb, "epage", -1)
		_hit(rb, "epage", 1)
		_box(lb, "sel" if _is_hover("epage", -1) else "chip")
		_box(rb, "sel" if _is_hover("epage", 1) else "chip")
		_text(Vector2(lb.position.x, lb.position.y + 12), "‹", S_MD, C_TXT, HORIZONTAL_ALIGNMENT_CENTER, 16)
		_text(Vector2(rb.position.x, rb.position.y + 12), "›", S_MD, C_TXT, HORIZONTAL_ALIGNMENT_CENTER, 16)
		_text(Vector2(r.end.x - 120, r.position.y + 15), "Seite %d/%d" % [game.edit_page + 1, pages], S_XS, C_MUT,
				HORIZONTAL_ALIGNMENT_RIGHT, 50)
	if tip != "":
		var tw := 30.0 + tip.length() * 4.4
		var trr := Rect2(VW * 0.5 - tw * 0.5, r.position.y - 20, tw, 16)
		_box(trr, "pill")
		_text(Vector2(trr.position.x, trr.position.y + 11), tip, S_XS + 1, C_INK, HORIZONTAL_ALIGNMENT_CENTER, tw)


func _style_row(p: Vector2, label: String, val: String, kind: String, col: Color) -> void:
	_text(Vector2(p.x, p.y + 10), label, S_SM, C_TXT)
	var lb := Rect2(p.x + 46, p.y, 18, 16)
	var rb := Rect2(p.x + 196, p.y, 18, 16)
	_hit(lb, kind, -1)
	_hit(rb, kind, 1)
	_box(lb, "sel" if _is_hover(kind, -1) else "chip")
	_box(rb, "sel" if _is_hover(kind, 1) else "chip")
	_text(Vector2(lb.position.x, lb.position.y + 11), "‹", S_MD, C_TXT, HORIZONTAL_ALIGNMENT_CENTER, 18)
	_text(Vector2(rb.position.x, rb.position.y + 11), "›", S_MD, C_TXT, HORIZONTAL_ALIGNMENT_CENTER, 18)
	draw_rect(Rect2(p.x + 70, p.y + 2, 12, 12), col)
	draw_rect(Rect2(p.x + 70, p.y + 2, 12, 12), C_LINE, false, 1.0)
	_text(Vector2(p.x + 88, p.y + 11), val, S_SM, C_ACC)


func _shop_entry(nm: String) -> Array:
	for e in game.interior.FURN_SHOP:
		if e[0] == nm:
			return e
	return [nm, nm, 0, 0]


func _furn_name(nm: String) -> String:
	var e: Array = _shop_entry(nm)
	if str(e[1]) != nm:
		return str(e[1])
	return {"bed_white": "Bett", "stove": "Herd", "fridge": "Kühlschrank", "basin": "Waschbecken", "toilet": "Toilette",
			"tub": "Badewanne"}.get(nm, nm)


func _draw_menu() -> void:
	var items: Array = game._menu_items()
	var al := _ease(_menu_t * 3.0)
	var r := Rect2((VW - 430.0) * 0.5, 12.0 + (1.0 - al) * 10.0, 430.0, 334.0)
	var sub := "%s %d  ·  Jahr %d" % [game.SEASONS[game.season], game.day_in_season, game.year]
	_shell(r, "Farm Your Pets", sub, "rpg_plough")
	var top := r.position.y + 54.0
	var colw := (r.size.x - 34.0) * 0.5
	var groups := [[0, 1, 2, 11, 13, 3, 16], [4, 12, 9], [5, 10, 6, 7, 8, 14]]
	var cards := [Rect2(r.position.x + 12, top, colw, 7 * 21.0 + 22.0), Rect2(), Rect2(r.position.x + 22 + colw, top, colw, 7 * 21.0 + 22.0)]
	cards[1] = Rect2(r.position.x + 12, (cards[0] as Rect2).end.y + 8.0, colw, 3 * 21.0 + 10.0)
	var caps := ["Spiel", "", "Einstellungen"]
	for gi in groups.size():
		var cr: Rect2 = cards[gi]
		_card(cr, str(caps[gi]))
		var y := cr.position.y + (17.0 if caps[gi] != "" else 5.0)
		for n in groups[gi]:
			if n >= items.size():
				continue
			var sel: bool = n == game.menu_sel
			var full: String = items[n]
			var label := full
			var state := ""
			if full.contains(": "):
				label = full.get_slice(": ", 0)
				state = full.get_slice(": ", 1)
			var rr := Rect2(cr.position.x + 4, y, cr.size.x - 8, 20)
			_hit(rr, "menu", n)
			var hv := _is_hover("menu", n)
			if sel:
				_box(rr, "row")
				draw_rect(Rect2(rr.position.x + 1, rr.position.y + 5, 2, rr.size.y - 10), UI_GOLD)
			elif hv:
				_box(rr, "btn_h")
			var tc := UI_GOLD if sel else C_TXT
			if n == 9:
				tc = Color("ff8f7f") if not sel else Color("ffb3a6")
			_menu_icon(Vector2(rr.position.x + 13, rr.position.y + 10), n, tc if sel else Color(tc.r, tc.g, tc.b, 0.75))
			_text(Vector2(rr.position.x + 26, rr.position.y + 14), label, S_SM + 1, tc)
			if state == "an" or state == "aus":
				_toggle(Vector2(rr.end.x - 30, rr.position.y + 4), state == "an", sel)
			elif label == "Musik":
				var lv: int = game.music_lv
				for b in 3:
					var bh := 3.0 + b * 2.5
					var bc := UI_GOLD if b < lv else Color(1, 1, 1, 0.15)
					draw_rect(Rect2(rr.end.x - 22 + b * 6, rr.position.y + 15 - bh, 4, bh), bc)
				_text(Vector2(rr.end.x - 84, rr.position.y + 14), state, S_XS + 1, UI_DIM, HORIZONTAL_ALIGNMENT_RIGHT, 56)
			elif state != "":
				_text(Vector2(rr.end.x - 70, rr.position.y + 14), state, S_XS + 1, UI_GOLD if sel else UI_DIM, HORIZONTAL_ALIGNMENT_RIGHT, 62)
			elif sel:
				_text(Vector2(rr.end.x - 14, rr.position.y + 14), "›", S_MD, UI_GOLD)
			y += 21.0
	_hint_row(r.position.x + r.size.x * 0.5, r.end.y - 11.0, [["W/S", "wählen"], ["E", "bestätigen"], ["Esc", "zurück"]])
	if game.admin_on and (str(items[game.menu_sel]).begins_with("Ton") or str(items[game.menu_sel]).begins_with("Musik")):
		_text(Vector2(r.position.x - 80, r.end.y + 14), game.audio_info(), S_XS, C_MUT, HORIZONTAL_ALIGNMENT_CENTER, r.size.x + 160)


var _item_cache: Dictionary = {}


## Schwebender Text an einer Weltposition (z. B. "+12 EP"), umgerechnet auf den Bildschirm
func floater(world: Vector2, text: String, col: Color) -> void:
	var sp: Vector2 = game.get_viewport().get_canvas_transform() * world
	var k: float = game.get_viewport().get_final_transform().get_scale().x
	_floaters.append({"text": text, "p": sp / maxf(k, 0.001) if false else sp, "t": 0.0, "c": col})


func _item_tex(n: String) -> Texture2D:
	if not _item_cache.has(n):
		_item_cache[n] = load("res://assets/items/%s.png" % n)
	return _item_cache[n]


## Held: Stufe, Werte verteilen, Rüstung anlegen, Waffen sortieren und einlagern
func _small_btn(r: Rect2, label: String, t: String, i: int, on: bool = true) -> void:
	_hit(r, t, i)
	var hv := _is_hover(t, i)
	if _light:
		_tb_frame(r, hv and on, 1.0 if on else 0.5)
		_text(Vector2(r.position.x, r.position.y + r.size.y * 0.5 + 3.5), label, S_SM, Color(0.36, 0.2, 0.1) if on else C_MUT, HORIZONTAL_ALIGNMENT_CENTER, r.size.x)
		return
	var bg := Color(0.45, 0.33, 0.15, 0.8) if hv and on else Color(0.07, 0.07, 0.1, 0.85)
	_dsb(_sbf("hbf_sb%d%d" % [int(hv), int(on)], bg, Color(1.0, 0.8, 0.45, 0.7 if on else 0.2), 4), r)
	_text(Vector2(r.position.x, r.position.y + r.size.y * 0.5 + 3.5), label, S_SM, (C_ACC if hv else C_TXT) if on else C_MUT, HORIZONTAL_ALIGNMENT_CENTER, r.size.x)


func _draw_hero() -> void:
	_draw_hero_body()


func _draw_hero_body() -> void:
	var h = game.hero
	_tabbar("held")
	var r := Rect2(18, 32, 604, 314)
	_shell(r, "Held", "Stufe %d · Rüstung %d · Block %d %% · Kampfkraft %d" % [h.level, h.armor(), int(h.block_power() * 100.0), game.gear.power()], "rpg_swords")
	var top := r.position.y + 54.0
	var ca := Rect2(r.position.x + 12, top, 176, r.end.y - top - 30.0)
	var cb := Rect2(ca.end.x + 10, top, 206, ca.size.y)
	var cc := Rect2(cb.end.x + 10, top, r.end.x - cb.end.x - 22.0, ca.size.y)
	_card(ca, "Werte")
	_card(cb, "Ausrüstung")
	_card(cc, "Waffen")
	# --- Stufe und Werte
	var x := ca.position.x + 10.0
	var y := ca.position.y + 30.0
	# Stufen-Medaille
	var mc := Vector2(x + 13, y - 2)
	draw_circle(mc + Vector2(0, 1.5), 12.0, Color(0, 0, 0, 0.4))
	draw_circle(mc, 12.0, UI_GOLD2)
	draw_circle(mc, 10.5, Color("3a2a1a"))
	draw_arc(mc, 12.0, -PI * 0.5, -PI * 0.5 + TAU * float(h.xp) / float(maxi(1, h.xp_need())), 24, Color("7fd0ff"), 2.0, true)
	_text(Vector2(mc.x - 12, mc.y + 4.5), str(h.level), S_MD, UI_GOLD, HORIZONTAL_ALIGNMENT_CENTER, 24.0)
	_text(Vector2(x + 32, y - 4), "Stufe %d" % h.level, S_MD + 1, C_TXT)
	_text(Vector2(x + 32, y + 7), "%d / %d EP" % [h.xp, h.xp_need()], S_XS, UI_DIM)
	y += 18.0
	_meter(Rect2(x, y, ca.size.x - 20.0, 5), float(h.xp) / float(maxi(1, h.xp_need())), Color("5fb8ff"))
	y += 15.0
	if h.points > 0:
		_tag(Vector2(x, y), "%d Punkte frei" % h.points, C_GOOD)
	else:
		_text(Vector2(x, y), "Keine Punkte frei", S_XS, UI_DIM)
	y -= 2.0
	for i in h.STAT_ORDER.size():
		var k: String = h.STAT_ORDER[i]
		var sd: Dictionary = h.STATS[k]
		y += 25.0
		var sr0 := Rect2(x - 4, y - 12, ca.size.x - 12, 22)
		_grad_rr(sr0, 5.0, Color(1, 1, 1, 0.04), Color(1, 1, 1, 0.01))
		draw_rect(Rect2(x - 2, y - 8, 2, 14), sd["col"])
		_text(Vector2(x + 4, y - 1), str(sd["name"]), S_SM, C_TXT)
		_text(Vector2(x + 4, y + 8), str(sd["desc"]), S_XS - 1, UI_DIM, HORIZONTAL_ALIGNMENT_LEFT, ca.size.x - 60.0)
		_text(Vector2(x, y + 1), str(int(h.stats[k])), S_MD, sd["col"], HORIZONTAL_ALIGNMENT_RIGHT, ca.size.x - 44.0)
		_small_btn(Rect2(sr0.end.x - 20, y - 8, 16, 14), "+", "hstat", i, h.points > 0)
	y += 26.0
	var lr := Rect2(x - 4, y - 8, ca.size.x - 12, 26)
	_grad_rr(lr, 5.0, Color(0, 0, 0, 0.3), Color(0, 0, 0, 0.2))
	_heart(Vector2(x + 2, y - 4), 1.0)
	_text(Vector2(x + 15, y + 4), "Leben %d" % game.hp_max, S_SM, C_TXT)
	draw_circle(Vector2(x + 84, y + 1), 3.5, Color("5fb8ff"))
	_text(Vector2(x + 92, y + 4), "Energie %d" % int(h.mana_max()), S_SM, C_TXT)
	# --- Ausrüstung
	var mx := cb.position.x + 10.0
	var my := cb.position.y + 12.0
	for i in h.SLOTS.size():
		var sl: String = h.SLOTS[i]
		var sy: float = my + 8.0 + i * 24.0
		var br := Rect2(mx, sy, cb.size.x - 20.0, 21)
		_hit(br, "hslot", i)
		var hv := _is_hover("hslot", i)
		_slot2(br, false, hv)
		var id: String = h.equip[sl]
		if id != "":
			draw_texture_rect(_item_tex(id), Rect2(br.position + Vector2(3, 2.5), Vector2(16, 16)), false)
			var apl: int = game.gear.plus_of("a:" + id)
			_text(Vector2(br.position.x + 23, br.position.y + 10), str(h.ARMOR[id][1]), S_SM, C_TXT)
			if apl > 0:
				_text(Vector2(br.position.x, br.position.y + 10), "+%d" % apl, S_SM, game.gear.plus_col(apl, game.anim_t) if apl >= 5 else UI_GOLD,
						HORIZONTAL_ALIGNMENT_RIGHT, br.size.x - 6.0)
			var val := ("Block %d %%" % int(h.ARMOR[id][2])) if sl == "schild" else ("Rüstung +%d" % int(h.ARMOR[id][2]))
			_text(Vector2(br.position.x + 23, br.position.y + 19), val, S_XS - 1, C_MUT)
		else:
			_text(Vector2(br.position.x + 8, br.position.y + 14), "%s: leer" % h.SLOT_NAMES[sl], S_SM, C_MUT)
	var oy := my + 116.0
	_text(Vector2(mx, oy), "IM BESITZ  ·  KLICKEN = ANLEGEN", S_XS - 1, UI_DIM)
	var n := 0
	for aid in h.ARMOR_ORDER:
		if not h.owned.has(aid):
			continue
		var ix: float = mx + float(n % 8) * 23.0
		var iy: float = oy + 6.0 + float(n / 8) * 23.0
		var ar := Rect2(ix, iy, 20, 20)
		var worn: bool = h.equip[h.ARMOR[aid][0]] == aid
		_slot2(ar, worn, _is_hover("hown", n))
		_hit(ar, "hown", n)
		draw_texture_rect(_item_tex(aid), Rect2(ar.position + Vector2(1.5, 1.5), Vector2(16, 16)), false)
		n += 1
	if n == 0:
		_text(Vector2(mx, oy + 20), "Noch keine Rüstung - beim Schmied", S_XS + 1, C_MUT)
		_text(Vector2(mx, oy + 31), "kaufen oder in Truhen finden.", S_XS + 1, C_MUT)
	# --- Waffen: Leiste sortieren und im Waffenständer verstauen
	var wx := cc.position.x + 10.0
	var wy := cc.position.y + 22.0
	_text(Vector2(wx, wy), "LEISTE  ·  ZIEHEN ZUM SORTIEREN", S_XS - 1, UI_DIM)
	var n_act: int = game.weapons.size()
	var sy2: float = wy + 14.0 + n_act * 15.0
	wzone_act = Rect2(wx - 5.0, wy + 4.0, 160.0, n_act * 15.0 + 6.0)
	wzone_sto = Rect2(wx - 5.0, sy2 - 6.0, 160.0, maxf(h.stored.size(), 1) * 15.0 + 28.0)
	var dragging := not wdrag.is_empty()
	if dragging:
		var dst_sto: bool = wzone_sto.has_point(get_local_mouse_position())
		var dst_act: bool = wzone_act.has_point(get_local_mouse_position())
		_dsb(_sbf("hbf_wz_a", Color(0.9, 0.7, 0.3, 0.10 if dst_act else 0.03), Color(1.0, 0.8, 0.45, 0.8 if dst_act else 0.25), 5), wzone_act)
		_dsb(_sbf("hbf_wz_s", Color(0.9, 0.7, 0.3, 0.10 if dst_sto else 0.03), Color(1.0, 0.8, 0.45, 0.8 if dst_sto else 0.25), 5), wzone_sto)
	for i in n_act:
		var wid: String = game.weapons[i]
		var ry: float = wy + 6.0 + i * 15.0
		var wd: Dictionary = game.WEAPONS[wid]
		var rr := Rect2(wx - 2.0, ry - 1.0, 154.0, 14.0)
		_hit(rr, "wrow", i)
		var src_here: bool = dragging and str(wdrag["src"]) == "w" and int(wdrag["i"]) == i
		if _is_hover("wrow", i) and not dragging:
			draw_rect(rr, Color(1.0, 0.8, 0.45, 0.12))
		var al := 0.35 if src_here else 1.0
		draw_texture_rect(game.dungeon.wp_tex[int(wd["icon"])], Rect2(wx, ry, 12, 12), false, Color(1, 1, 1, al))
		var tc: Color = C_ACC if wid == game.weapon else (C_TXT if w_rar(wid) == 0 else (game.ItemsScript.RAR_COL[w_rar(wid)] as Color))
		tc.a = al
		_text(Vector2(wx + 15, ry + 10), str(wd["name"]), S_XS + 1, tc)
		var wpl := int(game.wlv.get(wid, 0))
		if wpl > 0:
			var wpc: Color = game.gear.plus_col(wpl, game.anim_t) if wpl >= 5 else UI_GOLD
			wpc.a = al
			_text(Vector2(wx, ry + 10), "+%d" % wpl, S_XS + 1, wpc, HORIZONTAL_ALIGNMENT_RIGHT, 136.0)
		draw_rect(Rect2(wx + 140, ry + 3, 8, 1), Color(1, 1, 1, 0.25 * al))
		draw_rect(Rect2(wx + 140, ry + 6, 8, 1), Color(1, 1, 1, 0.25 * al))
		draw_rect(Rect2(wx + 140, ry + 9, 8, 1), Color(1, 1, 1, 0.25 * al))
	# Einfüge-Markierung beim Ziehen innerhalb der Leiste
	if dragging and wzone_act.has_point(get_local_mouse_position()):
		var jj: int = clampi(int((get_local_mouse_position().y - (wy + 6.0)) / 15.0), 0, n_act - 1)
		draw_rect(Rect2(wx - 2.0, wy + 6.0 + jj * 15.0 - 2.0, 154.0, 2.0), Color(1.0, 0.8, 0.45, 0.95))
	_text(Vector2(wx, sy2 + 2.0), "WAFFENSTÄNDER", S_XS - 1, UI_DIM)
	if h.stored.is_empty():
		_text(Vector2(wx, sy2 + 16), "leer - Waffe hierher ziehen", S_XS + 1, C_MUT)
	for i in h.stored.size():
		var sw: String = h.stored[i]
		var ry2: float = sy2 + 6.0 + i * 15.0
		var rr2 := Rect2(wx - 2.0, ry2 - 1.0, 154.0, 14.0)
		_hit(rr2, "srow", i)
		var src2: bool = dragging and str(wdrag["src"]) == "s" and int(wdrag["i"]) == i
		if _is_hover("srow", i) and not dragging:
			draw_rect(rr2, Color(1.0, 0.8, 0.45, 0.12))
		var al2 := 0.35 if src2 else 1.0
		draw_texture_rect(game.dungeon.wp_tex[int(game.WEAPONS[sw]["icon"])], Rect2(wx, ry2, 12, 12), false, Color(1, 1, 1, al2))
		var sc2: Color = C_TXT if w_rar(sw) == 0 else (game.ItemsScript.RAR_COL[w_rar(sw)] as Color)
		_text(Vector2(wx + 15, ry2 + 10), str(game.WEAPONS[sw]["name"]), S_XS + 1, Color(sc2.r, sc2.g, sc2.b, al2))
	# Geisterbild unter dem Mauszeiger
	if dragging:
		var gm := get_local_mouse_position()
		var gid: String = str(wdrag["id"])
		_dsb(_sbf("hbf_ghost", Color(0.07, 0.07, 0.1, 0.92), Color(1.0, 0.8, 0.45, 0.9), 5, Color(1.0, 0.8, 0.45, 0.35), 5), Rect2(gm + Vector2(8, -8), Vector2(104, 18)))
		draw_texture_rect(game.dungeon.wp_tex[int(game.WEAPONS[gid]["icon"])], Rect2(gm + Vector2(11, -5), Vector2(12, 12)), false)
		_text(Vector2(gm.x + 26, gm.y + 5), str(game.WEAPONS[gid]["name"]), S_XS + 1, C_ACC)


## Maus: Waffe in der Leiste/im Ständer anfassen (Drücken), ziehen und loslassen. Gibt true zurück, wenn verbraucht.
func drag_input(event: InputEventMouseButton) -> bool:
	if event.pressed:
		var hh: Dictionary = hit_at(event.position)
		if hh.is_empty() or (hh["t"] != "wrow" and hh["t"] != "srow"):
			return false
		var i: int = int(hh["i"])
		if hh["t"] == "wrow" and i < game.weapons.size():
			wdrag = {"src": "w", "i": i, "id": str(game.weapons[i])}
		elif hh["t"] == "srow" and i < game.hero.stored.size():
			wdrag = {"src": "s", "i": i, "id": str(game.hero.stored[i])}
		else:
			return false
		return true
	if wdrag.is_empty():
		return false
	var d: Dictionary = wdrag
	wdrag = {}
	var mp: Vector2 = event.position
	var wid: String = str(d["id"])
	var wy: float = wzone_act.position.y - 4.0
	if str(d["src"]) == "w":
		if wzone_sto.has_point(mp):
			game.hero.store_weapon(wid)
		elif wzone_act.has_point(mp):
			game.hero.move_weapon_to(wid, int((mp.y - (wy + 6.0)) / 15.0))
	else:
		if not wzone_sto.has_point(mp) and (wzone_act.has_point(mp) or wzone_act.grow(40.0).has_point(mp)):
			game.hero.take_weapon(wid)
			if game.weapons.has(wid):
				game.hero.move_weapon_to(wid, int((mp.y - (wy + 6.0)) / 15.0))
	return true


## Tamagotchi-Fenster: Bedürfnisse, Herzen und vier Pflege-Knöpfe
func _draw_petcare() -> void:
	var pc = game.pc
	if pc.sel < 0 or pc.sel >= pc.pets.size():
		return
	var p: Dictionary = pc.pets[pc.sel]
	var r := Rect2((VW - 300.0) * 0.5, 70.0, 300.0, 196.0)
	_page(r, str(p["name"]))
	var breed: String = pc.CAT_BREEDS[int(p["breed"])] if str(p["sp"]) == "cat" else str(pc.DOG_BREEDS[str(p["breed"])])
	_text(Vector2(r.position.x + 18, r.position.y + 44), breed, S_SM, C_MUT)
	# Herzen = Freundschaft
	var hx := r.end.x - 26.0
	for k in 5:
		var full: bool = k < pc.hearts(p)
		var hc := Vector2(hx - (4 - k) * 13.0, r.position.y + 40.0)
		var col := Color(1.0, 0.35, 0.5) if full else Color(0.3, 0.32, 0.45)
		draw_circle(hc + Vector2(-2, 0), 3.0, col)
		draw_circle(hc + Vector2(2, 0), 3.0, col)
		draw_colored_polygon(PackedVector2Array([hc + Vector2(-5, 1), hc + Vector2(5, 1), hc + Vector2(0, 6)]), col)
	# Stimmung als Gesicht
	var m: float = pc.mood(p)
	var mood_txt := "überglücklich" if m > 80.0 else ("zufrieden" if m > 55.0 else ("unzufrieden" if m > 30.0 else "traurig"))
	_text(Vector2(r.position.x + 18, r.position.y + 58), "Laune: " + mood_txt, S_SM, C_ACC if m > 55.0 else Color(1.0, 0.6, 0.5))
	var needs := [["Hunger", "hunger", Color(1.0, 0.7, 0.3)], ["Spaß", "fun", Color(0.5, 0.9, 1.0)],
			["Pflege", "care", Color(0.75, 0.6, 1.0)], ["Energie", "energy", Color(0.5, 1.0, 0.55)]]
	var y := r.position.y + 76.0
	for nd in needs:
		var v: float = float(p[nd[1]])
		_text(Vector2(r.position.x + 18, y + 7), str(nd[0]), S_SM, C_TXT)
		var br := Rect2(r.position.x + 80, y, 190, 8)
		_dsb(_sbf("hbf_need", Color(0.05, 0.05, 0.08, 0.8), Color(1.0, 0.8, 0.45, 0.25), 4), br)
		var c: Color = nd[2]
		if v < 25.0:
			c = c.lerp(Color(1.0, 0.3, 0.3), 0.5 + 0.5 * sin(_t * 6.0))
		draw_rect(Rect2(br.position + Vector2(1, 1), Vector2((br.size.x - 2) * v / 100.0, br.size.y - 2)), c)
		draw_rect(Rect2(br.position + Vector2(1, 1), Vector2((br.size.x - 2) * v / 100.0, 1)), Color(1, 1, 1, 0.35))
		y += 16.0
	# Knöpfe
	var labels := ["1 Füttern", "2 Streicheln", "3 Spielen", "4 Bürsten"]
	var bw := 64.0
	for i in 4:
		var b := Rect2(r.position.x + 14 + i * (bw + 4.0), r.end.y - 50.0, bw, 20.0)
		_hit(b, "pcare", i)
		var hv := _is_hover("pcare", i)
		_dsb(_sbf("hbf_pbtn", Color(0.07, 0.07, 0.1, 0.85), Color(1.0, 0.8, 0.45, 0.4), 6), b)
		if hv:
			_dsb(_sbf("hbf_pbtn_h", Color(0.45, 0.33, 0.15, 0.7), Color(1.0, 0.9, 0.62, 0.95), 6, Color(1.0, 0.8, 0.45, 0.4), 4), b)
		_text(Vector2(b.position.x, b.position.y + 13.5), labels[i], S_SM, C_ACC if hv else C_TXT, HORIZONTAL_ALIGNMENT_CENTER, b.size.x)
	var info := "Tierfutter: %d" % pc.food
	if not pc.has_toy(str(p["sp"])):
		info += "   ·   Spielzeug fehlt (bei Tom)"
	_text(Vector2(r.position.x, r.end.y - 16.0), info, S_XS + 1, C_MUT, HORIZONTAL_ALIGNMENT_CENTER, r.size.x)
	_hint_row(VW * 0.5, r.end.y + 12.0, [["1-4", "pflegen"], ["Esc", "schließen"]])


const INV_CATS := ["Alle", "Saatgut", "Ernte", "Material", "Gerichte", "Kampf"]
const INV_COLS := 8
const INV_ROWS := 4
var inv_cat := 0


## Alle Gegenstände mit Anzahl > 0 als Liste (cat: 1 Saatgut, 2 Ernte, 3 Material, 4 Gerichte).
func inv_entries() -> Array:
	var out: Array = []
	var tools_n: int = game.TOOLS.size()
	for n in game.CROP_KEYS.size():
		var key: String = game.CROP_KEYS[n]
		var info: Dictionary = game.CROPS[key]
		if int(game.seeds[key]) > 0:
			out.append({"cat": 1, "name": "%s-Samen" % str(info["name"]), "n": int(game.seeds[key]), "price": 0, "ic": ["seed", key],
					"note": "Auf gepflügtem Boden pflanzen und täglich gießen."})
	for n in game.CROP_KEYS.size():
		var key2: String = game.CROP_KEYS[n]
		if game.is_egg(key2):
			continue
		var info2: Dictionary = game.CROPS[key2]
		if int(game.harvest_inv[key2]) > 0:
			out.append({"cat": 2, "name": str(info2["name"]), "n": int(game.harvest_inv[key2]), "price": int(info2["sell"]), "ic": ["crop", key2],
					"note": "Frisch geerntet. Verkaufen oder zu Gerichten verarbeiten."})
	var mats: Array = [["c32", "ci_4_0", "Holz", int(game.wood), int(game.WOOD_PRICE), "Zum Bauen und Reparieren."],
			["c32", "ci_0_0", "Stein", int(game.stone), int(game.STONE_PRICE), "Für Zäune, Wege und Werkzeuge."],
			["c32", "ci_6_9", "Obst", int(game.forage["obst"]), int(game.FORAGE_PRICE["obst"]), "Aus den Bäumen gesammelt."],
			["i", "pilz", "Champignon", int(game.forage["pilz"]), int(game.FORAGE_PRICE["pilz"]), "Wächst im Wald."],
			["i", "pfifferling", "Pfifferling", int(game.forage["pfifferling"]), int(game.FORAGE_PRICE["pfifferling"]), "Goldgelb und aromatisch."],
			["i", "steinpilz", "Steinpilz", int(game.forage["steinpilz"]), int(game.FORAGE_PRICE["steinpilz"]), "Der König der Pilze."],
			["i", "trueffel", "Trüffel", int(game.forage["trueffel"]), int(game.FORAGE_PRICE["trueffel"]), "Sehr selten, wächst am Pilzplatz."],
			["c32", "ci_17_0", "Juwelen", int(game.forage["juwel"]), int(game.FORAGE_PRICE["juwel"]), "Selten, tief in den Höhlen."],
			["pearl", "perle", "Perlen", int(game.forage["perle"]), int(game.FORAGE_PRICE["perle"]), "Aus der Tiefsee."],
			["i", "ei", "Frische Eier", int(game.forage["frischei"]), int(game.FORAGE_PRICE["frischei"]), "Von deinen Hühnern."],
			["c32", "ci_5_6", "Milch", int(game.forage["milch"]), int(game.FORAGE_PRICE["milch"]), "Frisch von der Kuh."],
			["i", "wolle", "Wolle", int(game.forage["wolle"]), int(game.FORAGE_PRICE["wolle"]), "Von deinen Schafen auf der Weide."],
			["i", "honig", "Honig", int(game.forage["honig"]), int(game.FORAGE_PRICE["honig"]), "Aus deinen Bienenstöcken."],
			["i", "fleisch", "Fleisch", int(game.forage.get("fleisch", 0)), int(game.FORAGE_PRICE["fleisch"]), "Von der Jagd in der Wildnis (Rehe, Hasen, Füchse)."],
			["i", "stoff", "Stoffballen", int(game.forage["stoff"]), int(game.FORAGE_PRICE["stoff"]), "Vom Nähtisch im Werkhof."],
			["i", "kaese_gouda", "Käse", int(game.forage["kaese"]), int(game.FORAGE_PRICE["kaese"]), "Aus der Käserei im Werkhof."],
			["i", "duenger", "Dünger", int(game.duenger), 0, "Taste T: aufs Feld streuen - schneller und mehr Ernte."],
			["c32", "ci_6_5", "Bauernbrot", int(game.forage["brotlaib"]), int(game.FORAGE_PRICE["brotlaib"]), "Aus dem Backofen im Werkhof."],
			["can", "konserve", "Konserven", int(game.forage["konserve"]), int(game.FORAGE_PRICE["konserve"]), "Aus der Konservenfabrik."]]
	for fid in game.ItemsScript.FISH_ORDER:
		var fdd: Array = game.ItemsScript.FISH[fid]
		if int(game.forage.get(fid, 0)) > 0:
			out.append({"cat": 2, "name": str(fdd[0]), "n": int(game.forage[fid]), "price": int(fdd[2]), "ic": ["i", "fi_" + fid],
					"note": "%s Rekord: %d cm." % [str(fdd[6]), int(game.fish_log.get(fid, {"max": 0})["max"])]})
	for tid in game.ItemsScript.TROPIC_ORDER:
		var td: Array = game.ItemsScript.TROPICS[tid]
		if int(game.forage.get(tid, 0)) > 0:
			out.append({"cat": 2, "name": str(td[0]), "n": int(game.forage[tid]), "price": int(td[1]), "ic": ["i", tid],
					"note": "%s Tropenfrucht aus Wildnis und Gruft - zum Kochen." % str(td[2])})
	for oid in game.ItemsScript.ORE_ORDER:
		var od: Array = game.ItemsScript.ORES[oid]
		mats.append(["i", oid, str(od[0]), int(game.forage.get(oid, 0)), int(od[3]),
				"%s Schmiede-Material (Stufe %d). Wird bei \"Alles verkaufen\" nicht verkauft." % [str(od[4]), int(od[1])]])
	for m in mats:
		if int(m[3]) > 0:
			out.append({"cat": 3, "name": str(m[2]), "n": int(m[3]), "price": int(m[4]), "ic": [str(m[0]), str(m[1])], "note": str(m[5])})
	for rec in game.RECIPES:
		var rid: String = rec["id"]
		if int(game.dishes[rid]) > 0:
			out.append({"cat": 4, "name": str(rec["name"]), "n": int(game.dishes[rid]), "price": int(rec["sell"]), "ic": ["food", str(rec["icon"])],
					"note": "Mit F essen: gibt Energie. Beim Händler verkaufen."})
	# Kampf: Tränke, Schriftrollen, Aufwertsteine, Edelsteine - alles gestapelt
	for pk in game.POTION_ORDER:
		if int(game.potions[pk]) > 0:
			var pd: Dictionary = game.POTIONS[pk]
			out.append({"cat": 5, "name": str(pd["name"]), "n": int(game.potions[pk]), "price": 0, "ic": ["u3", str(pd["icon"])],
					"note": "%s. Taste %s (Höhle und Wildnis)." % [str(pd["desc"]), str(pd["key"])]})
	if int(game.home_scrolls) > 0:
		out.append({"cat": 5, "name": "Heimkehr-Schriftrolle", "n": int(game.home_scrolls), "price": 0, "ic": ["i", "portalrolle"],
				"note": "Taste Z: von überall sofort nach Hause."})
	if int(game.portal_scrolls) > 0:
		out.append({"cat": 5, "name": "Portal-Schriftrolle", "n": int(game.portal_scrolls), "price": 0, "ic": ["i", "portalrolle"],
				"note": "Verbindet einen Lagerplatz in der Wildnis mit dem Portalstein am Haus."})
	var gr = game.gear
	for gid in gr.ITEM_ORDER:
		if gr.have(gid) > 0:
			out.append({"cat": 5, "name": gr.name_of(gid), "n": gr.have(gid), "price": 0, "ic": ["gear", gid], "note": str(gr.ITEMS[gid][1])})
	for gt in gr.GEM_ORDER:
		for tier in [1, 2, 3]:
			var gid2 := "%s:%d" % [gt, tier]
			if gr.have(gid2) > 0:
				var gd: Array = gr.GEMS[gt]
				out.append({"cat": 5, "name": gr.name_of(gid2), "n": gr.have(gid2), "price": 0, "ic": ["gear", gid2],
						"note": "Edelstein für Sockel: %s. Bei Bruno einsetzen." % (str(gd[2]) % int(gd[1][tier - 1]))})
	return out


func inv_view() -> Array:
	if inv_cat == 0:
		return inv_entries()
	var v: Array = []
	for e in inv_entries():
		if int(e["cat"]) == inv_cat:
			v.append(e)
	return v


var _c32_cache := {}


func _c32(n: String) -> Texture2D:
	if not _c32_cache.has(n):
		var t0: Texture2D = load("res://assets/icons32/%s.png" % n)
		var res: Texture2D = null
		if t0 != null:
			res = ImageTexture.create_from_image(t0.get_image())
		_c32_cache[n] = res
	return _c32_cache[n]


func _inv_icon(ic: Array, p: Vector2, size: float) -> void:
	var kind: String = ic[0]
	if kind == "slot":
		_draw_icon(_slot_icon(int(ic[1])), p, size)
	elif kind == "crop":
		_draw_icon(game.egg_tex(str(ic[1])) if game.is_egg(str(ic[1])) else crop_icon(str(ic[1])), p, size)
	elif kind == "seed":
		_draw_icon(game.egg_tex(str(ic[1])) if game.is_egg(str(ic[1])) else seed_icon(str(ic[1])), p, size)
	elif kind == "u":
		draw_texture_rect(_u("res_%s" % str(ic[1])), Rect2(p, Vector2(size, size)), false)
	elif kind == "i":
		draw_texture_rect(_item_tex(str(ic[1])), Rect2(p, Vector2(size, size)), false)
	elif kind == "food":
		_draw_icon(_food_tex(str(ic[1])), p, size)
	elif kind == "c32":
		var ct: Texture2D = _c32(str(ic[1]))
		if ct != null:
			_draw_icon(ct, p, size)
	elif kind == "can":
		draw_texture_rect(load("res://assets/ui3/rpg_cargo_bag.png"), Rect2(p, Vector2(size, size)), false)
	elif kind == "gear":
		var gt: Texture2D = game.gear.icon_of(str(ic[1]))
		if gt != null:
			_draw_icon(gt, p, size)
	elif kind == "u3":
		draw_texture_rect(_u3(str(ic[1])), Rect2(p, Vector2(size, size)), false)
	elif kind == "pearl":
		draw_circle(p + Vector2(size * 0.5, size * 0.55), size * 0.3, Color(0.95, 0.9, 1.0))
		draw_circle(p + Vector2(size * 0.42, size * 0.45), size * 0.1, Color(1, 1, 1))


func _draw_inventory() -> void:
	_draw_inventory_body()


func _draw_inventory_body() -> void:
	_tabbar("inventory")
	var r := Rect2(18, 32, 604, 314)
	var view: Array = inv_view()
	var all_n := 0
	for e0 in inv_entries():
		all_n += int(e0["n"])
	_shell(r, "Inventar", "%d Sorten · %d Stück" % [inv_entries().size(), all_n], "rpg_cargo_bag")
	var top := r.position.y + 54.0
	# --- Kategorien als Leiste links
	var cat_icons := ["rpg_cargo_bag", "rpg_plough", "rpg_resources", "rpg_hammer", "rpg_fire_1", "rpg_swords"]
	var cat_cols := [UI_GOLD, Color("9fd36b"), Color("ff9f6b"), Color("a9b8d6"), Color("f6c35a"), Color("ff7a8a")]
	var cr0 := Rect2(r.position.x + 12, top, 96, 6 * 24.0 + 10.0)
	_card(cr0)
	var counts := [inv_entries().size(), 0, 0, 0, 0, 0]
	for e1 in inv_entries():
		counts[int(e1["cat"])] += 1
	for i in INV_CATS.size():
		var rr := Rect2(cr0.position.x + 4, cr0.position.y + 5 + i * 24.0, cr0.size.x - 8, 22)
		_hit(rr, "icat", i)
		var on: bool = inv_cat == i
		var hv := _is_hover("icat", i)
		if on:
			_box(rr, "row")
			draw_rect(Rect2(rr.position.x + 1, rr.position.y + 5, 2, rr.size.y - 10), UI_GOLD)
		elif hv:
			_box(rr, "btn_h")
		var cc: Color = cat_cols[i]
		draw_circle(Vector2(rr.position.x + 14, rr.position.y + 11), 7.5, Color(cc.r, cc.g, cc.b, 0.18 if on else 0.1))
		draw_texture_rect(_u3(str(cat_icons[i])), Rect2(rr.position.x + 9, rr.position.y + 6, 10, 10), false, cc if on or hv else Color(cc.r, cc.g, cc.b, 0.7))
		_text(Vector2(rr.position.x + 26, rr.position.y + 14.5), str(INV_CATS[i]), S_SM, UI_GOLD if on else C_TXT)
		_text(Vector2(rr.position.x, rr.position.y + 14.5), str(counts[i]), S_XS, UI_DIM, HORIZONTAL_ALIGNMENT_RIGHT, rr.size.x - 6.0)
	# Haustiere unter den Kategorien
	var pr0 := Rect2(cr0.position.x, cr0.end.y + 8.0, cr0.size.x, r.end.y - cr0.end.y - 38.0)
	_card(pr0, "Haustiere")
	if game.pets.is_empty():
		_text(Vector2(pr0.position.x + 9, pr0.position.y + 26), "noch keine", S_SM, UI_DIM)
	var pmax := int((pr0.size.y - 18.0) / 16.0)
	for pi in mini(game.pets.size(), pmax):
		var pet: Dictionary = game.pets[pi]
		var ry: float = pr0.position.y + 18.0 + float(pi) * 16.0
		_pet_icon(str(pet["name"]), Vector2(pr0.position.x + 6, ry - 2), 14.0)
		_text(Vector2(pr0.position.x + 23, ry + 9), str(pet["pname"]), S_XS, C_TXT, HORIZONTAL_ALIGNMENT_LEFT, 44.0)
		var hh: int = game.pet_hearts(pet)
		for k in 5:
			draw_circle(Vector2(pr0.end.x - 34.0 + k * 6, ry + 6), 2.0, Color(1.0, 0.42, 0.55) if k < hh else Color(1, 1, 1, 0.12))
	# --- Raster in der Mitte
	var cols := INV_COLS
	var slot := 32.0
	var gap := 4.0
	var gw := cols * (slot + gap) - gap
	var gcard := Rect2(cr0.end.x + 10.0, top, gw + 20.0, INV_ROWS * (slot + gap) - gap + 20.0)
	_card(gcard)
	var gx := gcard.position.x + 10.0
	var gy := gcard.position.y + 10.0
	var sel: int = clampi(game.menu_sel, 0, maxi(0, view.size() - 1))
	var hov_i := -1
	var first_row := 0
	var sel_row: int = sel / cols
	if sel_row >= INV_ROWS:
		first_row = sel_row - INV_ROWS + 1
	for k in cols * INV_ROWS:
		var idx: int = first_row * cols + k
		var sr := Rect2(gx + float(k % cols) * (slot + gap), gy + float(k / cols) * (slot + gap), slot, slot)
		var has: bool = idx < view.size()
		var hv2 := has and _is_hover("islot", idx)
		if has:
			_hit(sr, "islot", idx)
		if hv2:
			hov_i = idx
		var is_sel: bool = has and idx == sel
		_slot2(sr, is_sel, hv2)
		if has:
			var e: Dictionary = view[idx]
			var bob := 0.0
			if is_sel:
				bob = -roundf(sin(_t * 5.0) * 1.0)
			draw_set_transform(Vector2.ZERO)
			_inv_icon(e["ic"], sr.position + Vector2(3, 2 + bob), 26.0)
			_badge(sr.end - Vector2(2, 2), str(int(e["n"])))
	# Bildlauf-Anzeige
	var rows_total := int(ceil(float(view.size()) / float(cols)))
	if rows_total > INV_ROWS:
		var tr2 := Rect2(gcard.end.x - 5.0, gcard.position.y + 8.0, 2.0, gcard.size.y - 16.0)
		draw_rect(tr2, Color(1, 1, 1, 0.08))
		var th := tr2.size.y * float(INV_ROWS) / float(rows_total)
		draw_rect(Rect2(tr2.position.x, tr2.position.y + (tr2.size.y - th) * float(first_row) / float(maxi(1, rows_total - INV_ROWS)), 2.0, th), Color(UI_GOLD.r, UI_GOLD.g, UI_GOLD.b, 0.7))
	if view.is_empty():
		_text(Vector2(gcard.position.x, gcard.get_center().y - 4.0), "Hier ist noch nichts.", S_MD, UI_DIM, HORIZONTAL_ALIGNMENT_CENTER, gcard.size.x)
		_text(Vector2(gcard.position.x, gcard.get_center().y + 10.0), "Ernte, sammle oder koche etwas!", S_SM, UI_DIM, HORIZONTAL_ALIGNMENT_CENTER, gcard.size.x)
	if hov_i >= 0:
		sel = hov_i
	# --- Ausrüstung unter dem Raster
	var ecard := Rect2(gcard.position.x, gcard.end.y + 8.0, gcard.size.x, r.end.y - gcard.end.y - 38.0)
	_card(ecard)
	var ex := ecard.position.x + 10.0
	var ey := ecard.position.y + 8.0
	_text(Vector2(ex, ey + 6.0), "WERKZEUGE", S_XS - 1, UI_DIM)
	for n in game.TOOLS.size():
		var tr := Rect2(ex + float(n) * 26.0, ey + 10.0, 23, 23)
		_slot2(tr, false, false)
		_draw_icon(_ui_tex(game.TOOLS[n]["icon"]), tr.position + Vector2(3.5, 3.5), 16.0)
		var tid: String = game.TOOLS[n]["id"]
		_badge(tr.end - Vector2(1, 1), str(int(game.tool_lv[tid])), UI_GOLD)
	var wx := ex + float(game.TOOLS.size()) * 26.0 + 12.0
	_text(Vector2(wx, ey + 6.0), "WAFFEN", S_XS - 1, UI_DIM)
	const WCELL := {"rost": "ci_8_2", "rubin": "ci_8_7", "mond": "ci_8_8", "smaragd": "ci_8_4", "hammer": "ci_14_3", "stahl": "ci_8_1"}
	var wmax := int((ecard.end.x - wx - 6.0) / 26.0)
	for wn in mini(game.weapons.size(), wmax):
		var wid: String = game.weapons[wn]
		var wdd: Dictionary = game.WEAPONS[wid]
		var wr := Rect2(wx + float(wn) * 26.0, ey + 10.0, 23, 23)
		var iwr := w_rar(wid)
		_slot2(wr, wid == game.weapon, false, game.ItemsScript.RAR_COL[iwr] if iwr > 0 else Color(0, 0, 0, 0))
		if WCELL.has(wid):
			_inv_icon(["c32", str(WCELL[wid])], wr.position + Vector2(2.5, 2.5), 18.0)
		else:
			_draw_icon(game.dungeon.wp_tex[int(wdd["icon"])], wr.position + Vector2(2.5, 2.5), 18.0)
	# Arbeitsgeräte (wirken von selbst)
	var gy2 := ey + 46.0
	if ecard.end.y - gy2 > 20.0:
		_text(Vector2(ex, gy2), "ARBEITSGERÄTE", S_XS - 1, UI_DIM)
		var gn := 0
		for gid in game.ItemsScript.GADGET_ORDER:
			var glv: int = game.gad_lv(gid)
			if glv <= 0:
				continue
			var gr := Rect2(ex + 70.0 + float(gn) * 22.0, gy2 - 9.0, 19, 19)
			if gr.end.x > ecard.end.x - 6.0:
				break
			_hit(gr, "igad", gn)
			_slot2(gr, false, _is_hover("igad", gn))
			_draw_icon(_item_tex("gad_" + gid), gr.position + Vector2(2.5, 2.5), 14.0)
			_badge(gr.end - Vector2(0, 0), str(glv), C_GOOD)
			if _is_hover("igad", gn):
				var gdd: Dictionary = game.ItemsScript.GADGETS[gid]
				var tipr := Rect2(clampf(gr.position.x - 80.0, 4.0, VW - 214.0), gr.position.y - 34.0, 210, 30)
				_card(tipr, "", true)
				_grad_rr(tipr, 8.0, Color(0.08, 0.05, 0.12, 0.95), Color(0.05, 0.03, 0.08, 0.95))
				_text(tipr.position + Vector2(7, 12), "%s  Stufe %d" % [gdd["name"], glv], S_XS + 1, gdd["col"])
				_text(tipr.position + Vector2(7, 24), str(gdd["desc"]), S_XS - 1, C_TXT, HORIZONTAL_ALIGNMENT_LEFT, 198.0)
			gn += 1
	# --- Detailkarte rechts
	var dr := Rect2(gcard.end.x + 10.0, top, r.end.x - gcard.end.x - 22.0, r.end.y - top - 30.0)
	_card(dr, "", true)
	if view.is_empty():
		_text(Vector2(dr.position.x, dr.get_center().y), "Nichts ausgewählt", S_SM, UI_DIM, HORIZONTAL_ALIGNMENT_CENTER, dr.size.x)
	else:
		var se: Dictionary = view[sel]
		var cc2: Color = cat_cols[int(se["cat"])]
		# Bühne mit Lichtkreis
		var stage := Rect2(dr.position.x + 8, dr.position.y + 8, dr.size.x - 16, 74)
		_grad_rr(stage, 7.0, Color(cc2.r, cc2.g, cc2.b, 0.16), Color(0, 0, 0, 0.3))
		var sc := stage.get_center()
		for k in 5:
			draw_circle(sc + Vector2(0, 2), 34.0 - k * 6.0, Color(1.0, 0.9, 0.7, 0.03))
		draw_set_transform(Vector2(sc.x, sc.y + 24.0), 0.0, Vector2(1.0, 0.28))
		draw_circle(Vector2.ZERO, 18.0, Color(0, 0, 0, 0.35))
		draw_set_transform(Vector2.ZERO)
		var bob2 := sin(_t * 2.2) * 2.0
		_inv_icon(se["ic"], sc - Vector2(22, 26 - bob2), 44.0)
		# Funkeln
		for k in 4:
			var ph := fmod(_t * 0.6 + k * 0.25, 1.0)
			var sp := sc + Vector2(cos(k * 1.7) * 30.0, -10.0 + sin(k * 2.3) * 16.0)
			var s2 := sin(ph * PI)
			draw_rect(Rect2(sp - Vector2(0.5, 0.5) * s2, Vector2(1.2, 1.2) * s2), Color(1, 1, 0.85, 0.8 * s2))
		_text(Vector2(dr.position.x + 10, stage.end.y + 17.0), str(se["name"]), _fit_size(str(se["name"]), S_LG + 1, dr.size.x - 20.0), C_TXT)
		var tw2 := _tag(Vector2(dr.position.x + 10, stage.end.y + 31.0), str(INV_CATS[int(se["cat"])]), cc2)
		_text(Vector2(dr.position.x + 16 + tw2, stage.end.y + 30.0), "x %d" % int(se["n"]), S_SM, UI_DIM)
		var ny := stage.end.y + 46.0
		var nl: Array = _wrap(str(se["note"]), dr.size.x - 20.0, S_SM)
		for li in mini(nl.size(), 4):
			_text(Vector2(dr.position.x + 10, ny + float(li) * 11.0), str(nl[li]), S_SM, Color(C_TXT.r, C_TXT.g, C_TXT.b, 0.85))
		# Preis unten
		var pr: int = int(se["price"])
		var pb := Rect2(dr.position.x + 8, dr.end.y - 40.0, dr.size.x - 16, 32)
		_grad_rr(pb, 6.0, Color(0, 0, 0, 0.3), Color(0, 0, 0, 0.2))
		if pr > 0:
			_text(Vector2(pb.position.x + 8, pb.position.y + 12), "Stückpreis", S_XS, UI_DIM)
			_text(Vector2(pb.position.x + 8, pb.position.y + 25), "Alle zusammen", S_XS, UI_DIM)
			_text(Vector2(pb.position.x, pb.position.y + 12), "%s" % _fmt_num(pr), S_SM, UI_GOLD, HORIZONTAL_ALIGNMENT_RIGHT, pb.size.x - 18.0)
			_text(Vector2(pb.position.x, pb.position.y + 25), "%s" % _fmt_num(pr * int(se["n"])), S_SM, C_TXT, HORIZONTAL_ALIGNMENT_RIGHT, pb.size.x - 18.0)
			for yy in [pb.position.y + 9.0, pb.position.y + 22.0]:
				draw_circle(Vector2(pb.end.x - 9.0, yy), 3.2, UI_GOLD2)
				draw_circle(Vector2(pb.end.x - 9.0, yy - 0.4), 2.5, UI_GOLD)
		else:
			_text(Vector2(pb.position.x, pb.position.y + 19), "Nicht verkäuflich", S_SM, UI_DIM, HORIZONTAL_ALIGNMENT_CENTER, pb.size.x)
	_hint_row(r.position.x + r.size.x * 0.5, r.end.y - 11.0, [["W/A/S/D", "Auswahl"], ["Maus", "Kategorie"], ["Q/R", "Reiter"], ["Esc", "schließen"]])


func _pet_icon(pname: String, p: Vector2, size: float) -> void:
	for pt in game.PET_TYPES:
		if pt["name"] == pname:
			var tex: Texture2D = pt["tex"]
			var fr: int = int(pt["frame"])
			draw_texture_rect_region(tex, Rect2(p, Vector2(size, size)), Rect2(0, 0, fr, fr))
			return


var _flip_t := 1.0
var _flip_key := -1
var _flip_dir := 1.0
const INK := Color("f4f7ff")
const INK_MUT := Color("a9b3c9")
const INK_RED := Color("ffd166")
const PAPER := Color(0.1, 0.12, 0.18, 0.55)
const PAPER2 := Color(0.08, 0.1, 0.15, 0.5)
const BOOK_TAB_COL := [Color("6aa84f"), Color("d98a4e"), Color("7a8fb5"), Color("b5654b"), Color("a56bb0"), Color("d1ad45")]


func _gbox(key: String, bg: Color, border: Color, radius: int, shadow: int) -> StyleBoxFlat:
	if not _sb.has(key):
		var sb := StyleBoxFlat.new()
		sb.bg_color = bg
		sb.border_color = border
		sb.set_border_width_all(1 if border.a > 0.0 else 0)
		sb.set_corner_radius_all(radius)
		sb.anti_aliasing = true
		sb.corner_detail = 10
		if shadow > 0:
			sb.shadow_color = Color(0, 0, 0, 0.45)
			sb.shadow_size = shadow
			sb.shadow_offset = Vector2(0, 4)
		_sb[key] = sb
	return _sb[key]


## Buch-Grafiken (Einband, Seiten) - als ImageTexture, damit sie nie weiß erscheinen
var _bk_c := {}
## Monster-Bilder (zugeschnitten auf den sichtbaren Bereich)
var _mon_c := {}

const BK_X := 96.0
const BK_Y := 26.0
var BK_INK := Color("3b2a1d")
var BK_MUT := Color("8a735c")
var BK_TITLE := Color("8c3f16")
var BK_ORN := Color("c9962b")
const BK_TABS := [Color("5f9d58"), Color("d9894a"), Color("6f87c0"), Color("c0624e"), Color("a66bb8"), Color("d1ad45"), Color("4aa3a0"), Color("c8546a")]


func _bk(name: String) -> Texture2D:
	if not _bk_c.has(name):
		var raw := load("res://assets/book/%s.png" % name) as Texture2D
		_bk_c[name] = ImageTexture.create_from_image(raw.get_image())
	return _bk_c[name]


## Gegner-Bild aus dem Dungeon-Atlas, auf die sichtbaren Pixel zugeschnitten
func _mon_tex(kind: String) -> Texture2D:
	if _mon_c.has(kind):
		return _mon_c[kind]
	var info: Dictionary = game.dungeon.KINDS[kind]
	var src: Texture2D = game.dungeon.tex["%s_idle" % kind]
	var img := src.get_image()
	if img.is_compressed():
		img.decompress()
	var fw: int = info["fw"]
	var fh: int = info["fh"]
	var fr := img.get_region(Rect2i(0, 0, mini(fw, img.get_width()), mini(fh, img.get_height())))
	var ur := fr.get_used_rect()
	if ur.size.x > 0 and ur.size.y > 0:
		fr = fr.get_region(ur)
	_mon_c[kind] = ImageTexture.create_from_image(fr)
	return _mon_c[kind]


## Gegner in ein Rechteck zeichnen (ganzzahlig vergrößert, wenn es passt)
func _mon_draw(kind: String, box: Rect2, locked: bool) -> void:
	var tx := _mon_tex(kind)
	var sz := tx.get_size()
	var sc := minf(box.size.x / sz.x, box.size.y / sz.y)
	if sc >= 1.0:
		sc = minf(floorf(sc), 5.0)
	var ds := sz * sc
	var col := Color(0.14, 0.16, 0.3, 0.85) if locked else Color(1, 1, 1, 1)
	draw_texture_rect(tx, Rect2((box.position + (box.size - ds) * 0.5).round(), ds.round()), false, col)


func _bk_icon(ic: String, p: Vector2, size: float, locked: bool = false) -> void:
	if ic.begins_with("mon:"):
		_mon_draw(ic.substr(4), Rect2(p, Vector2(size, size)), locked)
	elif ic.begins_with("pet:"):
		_pet_icon(ic.substr(4), p, size)
	else:
		_draw_icon(_icon_for(ic), p, size)


## Zeichnet Hintergrund, Einband und Seiten; gibt [linke Seite, rechte Seite, Buch] zurück
func _draw_book_base(tab_page: String) -> Array:
	if tab_page != "":
		var lo := _light
		_light = false
		_tabbar(tab_page)
		_light = lo
	_close_btn(Vector2(VW - 18, 22))
	var book := Rect2(BK_X, BK_Y, 448, 320)
	var pl := Rect2(BK_X + 22.0, BK_Y + 20.0, 208, 294)
	var pr := Rect2(BK_X + 232.0, BK_Y + 20.0, 208, 294)
	if _bdark:
		# Abendgold-Buch: Nachtglas-Einband mit Goldkante, zwei dunkle Seiten, goldener Buchrücken
		for k in 6:
			var g := book.grow(2.0 + k * 2.5)
			g.position.y += 4.0
			_dsb(_gbox("shl_sh", Color(0, 0, 0, 0.07), Color(0, 0, 0, 0), 16, 0), g)
		blur_rect(book, 6.0)
		_grad_rr(book, 12.0, Color(UI_TOP.r, UI_TOP.g, UI_TOP.b, 0.97), Color(UI_BOT.r, UI_BOT.g, UI_BOT.b, 0.98))
		_rim_rr(book, 12.0, Color(0, 0, 0, 0.6))
		_rim_rr(book.grow(-1.0), 11.0, UI_RIM)
		draw_line(Vector2(book.position.x + 16, book.position.y + 1.5), Vector2(book.end.x - 16, book.position.y + 1.5), Color(1, 0.95, 0.8, 0.35), 1.0)
		for cp in [book.position + Vector2(7, 7), Vector2(book.end.x - 7, book.position.y + 7), Vector2(book.position.x + 7, book.end.y - 7), book.end - Vector2(7, 7)]:
			var c0: Vector2 = cp
			draw_colored_polygon(PackedVector2Array([c0 + Vector2(0, -2.5), c0 + Vector2(2.5, 0), c0 + Vector2(0, 2.5), c0 + Vector2(-2.5, 0)]), Color(UI_GOLD.r, UI_GOLD.g, UI_GOLD.b, 0.7))
		for pg in [pl, pr]:
			var pgr: Rect2 = pg
			_grad_rr(pgr, 8.0, Color(0.03, 0.02, 0.06, 0.45), Color(0.03, 0.02, 0.06, 0.3))
			_rim_rr(pgr, 8.0, UI_LINE)
		var mid0 := pr.position.x
		for k in 10:
			var al0 := 0.18 * pow(1.0 - float(k) / 10.0, 1.6)
			draw_rect(Rect2(mid0 - 2.0 - float(k), pl.position.y + 4, 1, pl.size.y - 8.0), Color(0, 0, 0, al0))
			draw_rect(Rect2(mid0 + 1.0 + float(k), pr.position.y + 4, 1, pr.size.y - 8.0), Color(0, 0, 0, al0))
		var steps := 24
		for k in steps:
			var e := 1.0 - absf((float(k) + 0.5) / float(steps) - 0.5) * 2.0
			draw_rect(Rect2(mid0 - 1.0, pl.position.y + pl.size.y * float(k) / steps, 1.5, pl.size.y / steps + 0.5), Color(UI_GOLD.r, UI_GOLD.g, UI_GOLD.b, 0.08 + 0.5 * e))
		return [pl, pr, book]
	for k in 6:
		draw_rect(book.grow(float(k) * 2.0 + 1.0), Color(0, 0, 0, 0.07))
	_cover(book)
	draw_texture_rect(_bk("page_l"), pl, false)
	draw_texture_rect(_bk("page_r"), pr, false)
	var mid := pr.position.x
	for k in 16:
		var al := 0.2 * pow(1.0 - float(k) / 16.0, 1.8)
		draw_rect(Rect2(mid - 1.0 - float(k), pl.position.y, 1, pl.size.y - 12.0), Color(0.32, 0.2, 0.1, al))
		draw_rect(Rect2(mid + float(k), pr.position.y, 1, pr.size.y - 12.0), Color(0.32, 0.2, 0.1, al))
	return [pl, pr, book]


func _draw_guide() -> void:
	var base := _draw_book_base("guide")
	var pl: Rect2 = base[0]
	var pr: Rect2 = base[1]
	var book: Rect2 = base[2]
	var mid := pr.position.x
	# Lesezeichen (Kapitel) am rechten Buchrand
	var cats: Array = game.GUIDE_CATS
	for i in cats.size():
		var on: bool = i == int(game.guide_cat)
		var hov := _is_hover("gcat", i)
		var tw := 70.0 if on else (64.0 if hov else 58.0)
		var step := minf(33.0, (book.size.y - 30.0) / float(cats.size()))
		var rr := Rect2(book.end.x - 10.0, book.position.y + 14.0 + float(i) * step, tw, minf(27.0, step - 3.0))
		_hit(Rect2(rr.position.x + 4, rr.position.y, 74, rr.size.y), "gcat", i)
		var tc: Color = BK_TABS[i % BK_TABS.size()]
		if not on:
			tc = tc.darkened(0.18)
		if _bdark:
			tc = UI_GOLD2 if on else Color(0.16, 0.12, 0.24)
			if hov and not on:
				tc = Color(0.26, 0.2, 0.36)
		# Lesezeichen als Stoffband mit Kerbe
		var nx := rr.end.x
		var cy := rr.position.y + rr.size.y * 0.5
		var rib := PackedVector2Array([rr.position, Vector2(nx, rr.position.y), Vector2(nx - 6.0, cy), Vector2(nx, rr.end.y), Vector2(rr.position.x, rr.end.y)])
		var sh := PackedVector2Array()
		for q in rib:
			sh.append(q + Vector2(1, 2))
		draw_colored_polygon(sh, Color(0, 0, 0, 0.3))
		var rc := PackedColorArray()
		for q in rib:
			rc.append(tc.lightened(0.12) if q.y < cy else tc.darkened(0.12))
		draw_polygon(rib, rc)
		draw_line(Vector2(rr.position.x + 2, rr.position.y + 2), Vector2(nx - 3, rr.position.y + 2), Color(1, 1, 1, 0.3), 1.0)
		for yy in [rr.position.y + 3.5, rr.end.y - 3.5]:
			for xx in range(int(rr.position.x) + 12, int(nx) - 8, 4):
				draw_rect(Rect2(xx, yy, 2, 0.8), Color(1, 1, 1, 0.25))
		var ctxt := str(cats[i])
		var csz := S_SM if _tw(ctxt, S_SM) <= rr.size.x - 22.0 else S_XS
		var lo2 := _light
		_light = false
		var tx0 := 8.0
		if _bdark and not on:
			var dc: Color = BK_TABS[i % BK_TABS.size()]
			draw_circle(Vector2(rr.position.x + 8, rr.position.y + rr.size.y * 0.5), 2.5, dc)
			tx0 = 13.0
			draw_polyline(PackedVector2Array([rr.position, Vector2(rr.end.x, rr.position.y), Vector2(rr.end.x - 6.0, rr.position.y + rr.size.y * 0.5), Vector2(rr.end.x, rr.end.y), Vector2(rr.position.x, rr.end.y)]), Color(1.0, 0.8, 0.45, 0.35), 1.0)
		_text(Vector2(rr.position.x + tx0, rr.position.y + rr.size.y * 0.5 + 4.0), ctxt, csz, (Color("3a2208") if on and _bdark else Color(1, 1, 1, 1.0 if on or hov else 0.85)), HORIZONTAL_ALIGNMENT_CENTER, rr.size.x - 16.0)
		_light = lo2
	# Inhalt
	var list: Array = game.guide_list(game.guide_cat)
	var sel: int = clampi(game.menu_sel, 0, list.size() - 1)
	var key: int = int(game.guide_cat) * 1000 + sel
	if key != _flip_key:
		if _flip_key >= 0:
			_flip_t = 0.0
			_flip_dir = 1.0 if key >= _flip_key else -1.0
		_flip_key = key
	if int(game.guide_cat) == 7:
		_draw_mon_book(pl, pr, list, sel)
		_hint_row(VW * 0.5, VH - 6.0, [["Maus", "Monster anklicken"], ["W/S", "weiter"], ["A/D", "Kapitel"], ["Esc", "schließen"]])
		return
	var lx := pl.position.x + 20.0
	var head := str(cats[game.guide_cat])
	if int(game.guide_cat) == 7:
		var mp: Array = game.monster_progress()
		head = "Monster  %d/%d" % [int(mp[0]), int(mp[1])]
	elif int(game.guide_cat) == 8:
		head = "Pilze  %d/%d" % [game.shrooms.size(), game.ItemsScript.SHROOM_ORDER.size()]
	elif int(game.guide_cat) == 9:
		head = "Fische  %d/10" % game.fish_log.size()
	_text(Vector2(lx, pl.position.y + 28), head, S_LG + 2, BK_TITLE)
	_ornament(Vector2(lx, pl.position.y + 37), pl.size.x - 40.0)
	var rows_max := 10
	var first := clampi(sel - rows_max / 2, 0, maxi(0, list.size() - rows_max))
	for k in rows_max:
		var i := first + k
		if i >= list.size():
			break
		var ry := pl.position.y + 46.0 + float(k) * 20.0
		var rr2 := Rect2(lx - 6, ry, pl.size.x - 28.0, 19)
		_hit(rr2, "gitem", i)
		var locked: bool = bool(list[i].get("locked", false))
		if i == sel:
			_dsb(_gbox("g_sel", Color(0.85, 0.55, 0.2, 0.16), Color(0.72, 0.42, 0.14, 0.75), 4, 0), rr2)
		elif _is_hover("gitem", i):
			_dsb(_gbox("g_hov", Color(0.5, 0.32, 0.15, 0.08), Color(0, 0, 0, 0), 4, 0), rr2)
		var ic: String = str(list[i]["icon"])
		var off := 8.0
		if ic != "":
			_bk_icon(ic, rr2.position + Vector2(3, 1.5), 16.0, locked)
			off = 25.0
		var tcol := BK_INK if i == sel else BK_MUT
		if locked and i != sel:
			tcol = Color(BK_MUT.r, BK_MUT.g, BK_MUT.b, 0.6)
		_text(rr2.position + Vector2(off, 13.5), str(list[i]["t"]), S_SM, tcol)
	if first > 0:
		draw_colored_polygon(PackedVector2Array([Vector2(pl.end.x - 22.0, pl.position.y + 44.0), Vector2(pl.end.x - 16.0, pl.position.y + 44.0), Vector2(pl.end.x - 19.0, pl.position.y + 40.0)]), BK_MUT)
	if first + rows_max < list.size():
		draw_colored_polygon(PackedVector2Array([Vector2(pl.end.x - 22.0, pl.position.y + 250.0), Vector2(pl.end.x - 16.0, pl.position.y + 250.0), Vector2(pl.end.x - 19.0, pl.position.y + 254.0)]), BK_MUT)
	# Rechte Seite: Eintrag
	var d: Dictionary = list[sel]
	var dx := pr.position.x + 20.0
	var di: String = str(d["icon"])
	var dlocked: bool = bool(d.get("locked", false))
	var maxw := pr.size.x - 40.0
	var ty0 := pr.position.y
	if di.begins_with("mon:"):
		# Bildrahmen mit Szene
		var pb := Rect2(dx, ty0 + 16.0, maxw, 82.0)
		var bgc := Color(0.15, 0.17, 0.3, 1.0)
		if bool(d.get("boss", false)):
			bgc = Color(0.28, 0.14, 0.2, 1.0)
		_dsb(_gbox("g_pbox%d" % (1 if bool(d.get("boss", false)) else 0), bgc, Color(0.78, 0.6, 0.25, 0.9), 4, 0), pb)
		for k2 in 5:
			draw_circle(pb.get_center() + Vector2(0, 8), 44.0 - float(k2) * 8.0, Color(1, 1, 1, 0.03))
		draw_rect(Rect2(pb.position.x + 6, pb.end.y - 14, pb.size.x - 12, 2), Color(0, 0, 0, 0.25))
		_mon_draw(di.substr(4), Rect2(pb.position + Vector2(6, 4), pb.size - Vector2(12, 14)), dlocked)
		if bool(d.get("boss", false)) and not dlocked:
			_text(Vector2(pb.position.x + 6, pb.position.y + 11), "BOSS", S_XS, Color("ffd166"))
		_text(Vector2(dx, ty0 + 118.0), str(d["t"]), _fit_size(str(d["t"]), S_LG, maxw), BK_TITLE if not dlocked else BK_MUT)
		_ornament(Vector2(dx, ty0 + 126.0), maxw)
		var ly0 := ty0 + 144.0
		_draw_lines(d["lines"], dx, ly0, maxw, ty0 + 262.0)
	else:
		var tx := dx
		if di != "":
			var ib := Rect2(dx - 2, ty0 + 16.0, 42, 42)
			_dsb(_gbox("g_icon", Color(0.5, 0.32, 0.15, 0.1), Color(0.72, 0.5, 0.25, 0.7), 6, 0), ib)
			_bk_icon(di, Vector2(dx + 1, ty0 + 19.0), 36.0)
			tx = dx + 50.0
		_text(Vector2(tx, ty0 + 42.0), str(d["t"]), _fit_size(str(d["t"]), S_LG + 2, maxw - (tx - dx)), BK_TITLE)
		_ornament(Vector2(dx, ty0 + 68.0), maxw)
		_draw_lines(d["lines"], dx, ty0 + 90.0, maxw, ty0 + 262.0)
	# Seitenzahlen und Blätter-Pfeile
	for side in 2:
		var pg := pl if side == 0 else pr
		_text(Vector2(pg.position.x, pg.end.y - 22.0), "- %d -" % (sel * 2 + 2 + side), S_XS, BK_MUT, HORIZONTAL_ALIGNMENT_CENTER, pg.size.x)
		var ac := Vector2(pg.position.x + 22.0, pg.end.y - 25.0) if side == 0 else Vector2(pg.end.x - 22.0, pg.end.y - 25.0)
		var hk := "gprev" if side == 0 else "gnext"
		_hit(Rect2(ac - Vector2(11, 11), Vector2(22, 22)), hk)
		var hv := _is_hover(hk, 0)
		draw_circle(ac, 8.0, BK_TITLE if hv else (Color(1, 1, 1, 0.1) if _bdark else Color(0.55, 0.35, 0.18, 0.25)))
		var dr := -1.0 if side == 0 else 1.0
		draw_colored_polygon(PackedVector2Array([ac + Vector2(3 * dr, 0), ac + Vector2(-2 * dr, -3.5), ac + Vector2(-2 * dr, 3.5)]),
				Color(1, 1, 1) if hv else BK_INK)
	# Umblättern: Blatt klappt um die Mittelfalz
	if _flip_t < 1.0:
		var a: float = _flip_t * PI
		var u: float = _flip_t if _flip_dir > 0.0 else 1.0 - _flip_t
		var ang: float = u * PI
		var cw: float = cos(ang) * pr.size.x
		var leaf_a := clampf((1.0 - _flip_t) / 0.2, 0.0, 1.0)
		var lr: Rect2
		var ltex: Texture2D
		if cw >= 0.0:
			lr = Rect2(mid, pr.position.y, cw, pr.size.y)
			ltex = _bk("page_r")
		else:
			lr = Rect2(mid + cw, pl.position.y, -cw, pl.size.y)
			ltex = _bk("page_l")
		if lr.size.x > 1.0 and _bdark:
			_grad_rr(lr, 6.0, Color(0.2, 0.15, 0.3, 0.9 * leaf_a), Color(0.1, 0.07, 0.16, 0.9 * leaf_a))
			var ex0: float = lr.end.x if cw >= 0.0 else lr.position.x
			draw_rect(Rect2(ex0 - 1.0, lr.position.y + 4, 1.5, lr.size.y - 8), Color(UI_GOLD.r, UI_GOLD.g, UI_GOLD.b, 0.5 * leaf_a))
		elif lr.size.x > 1.0:
			draw_texture_rect(ltex, lr, false, Color(1, 1, 1, leaf_a))
			var shade: float = absf(sin(a))
			draw_rect(lr, Color(0.35, 0.22, 0.1, 0.16 * shade * leaf_a))
			var ex: float = lr.end.x if cw >= 0.0 else lr.position.x
			draw_rect(Rect2(ex - 2.0, lr.position.y, 3, lr.size.y), Color(0.4, 0.26, 0.12, 0.25 * leaf_a))
			draw_rect(Rect2(ex + (1.0 if cw >= 0.0 else -9.0), lr.position.y + 4.0, 8, lr.size.y - 8.0), Color(0, 0, 0, 0.06 * shade * leaf_a))
	_hint_row(VW * 0.5, VH - 6.0, [["Maus", "klicken"], ["W/S", "blättern"], ["A/D", "Kapitel"], ["Esc", "schließen"]])


## Zeilen mit Aufzählungspunkt, bricht lange Sätze um
func _draw_lines(lines: Array, x: float, y0: float, maxw: float, ymax: float) -> void:
	var ly := y0
	var font := _ui_font(S_SM)
	for ln in lines:
		var txt := str(ln)
		if txt == "":
			continue
		var sz := font.get_multiline_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, maxw - 9.0, S_SM + 1)
		if ly + sz.y > ymax:
			break
		draw_circle(Vector2(x + 2, ly - 3), 1.6, BK_ORN)
		draw_multiline_string(font, Vector2(x + 9, ly), txt, HORIZONTAL_ALIGNMENT_LEFT, maxw - 9.0, S_SM + 1, -1, BK_INK)
		ly += maxf(sz.y, 10.0) + 6.0


## Größte Schrift (bis max_s), in der der Text in die Breite passt
func _fit_size(t: String, max_s: int, w: float) -> int:
	for sz in [max_s, S_LG, S_MD, S_SM, S_XS]:
		if int(sz) <= max_s and _tw(t, int(sz)) <= w:
			return int(sz)
	return S_XS


func _ornament(p: Vector2, w: float) -> void:
	var lc := Color(1.0, 0.8, 0.45, 0.35) if _bdark else Color(0.6, 0.42, 0.2, 0.45)
	draw_line(p, p + Vector2(w * 0.5 - 6, 0), lc, 1.0, true)
	draw_line(p + Vector2(w * 0.5 + 6, 0), p + Vector2(w, 0), lc, 1.0, true)
	var c := p + Vector2(w * 0.5, 0)
	draw_colored_polygon(PackedVector2Array([c + Vector2(0, -3), c + Vector2(3, 0), c + Vector2(0, 3), c + Vector2(-3, 0)]), BK_ORN)


func _heart(p: Vector2, fill: float) -> void:
	var bg := Color(0.22, 0.1, 0.14, 0.9)
	var fg := Color(0.93, 0.28, 0.35)
	draw_circle(p + Vector2(2.6, 2.8), 2.7, bg)
	draw_circle(p + Vector2(6.4, 2.8), 2.7, bg)
	draw_colored_polygon(PackedVector2Array([p + Vector2(0, 3.6), p + Vector2(9, 3.6), p + Vector2(4.5, 9.2)]), bg)
	if fill > 0.0:
		draw_circle(p + Vector2(2.6, 2.8), 2.7, fg)
		draw_colored_polygon(PackedVector2Array([p + Vector2(0, 3.6), p + Vector2(4.5, 3.6), p + Vector2(4.5, 9.2)]), fg)
		draw_rect(Rect2(p.x + 1.2, p.y + 1.0, 1.6, 1.2), Color(1, 1, 1, 0.55))
	if fill >= 1.0:
		draw_circle(p + Vector2(6.4, 2.8), 2.7, fg)
		draw_colored_polygon(PackedVector2Array([p + Vector2(4.5, 3.6), p + Vector2(9, 3.6), p + Vector2(4.5, 9.2)]), fg)


## noch nicht genug Energie: gedämpfter Balken
func modulate_bar(er: Rect2, mf: float) -> void:
	if not _pui.has("blue"):
		_pui["blue"] = load("res://assets/ui/pui_blue.png")
	var keep := modulate
	_pui_bar("blue", er.position, er.size.x * clampf(mf, 0.0, 1.0))
	draw_rect(Rect2(er.position.x + 2, er.position.y + 2, er.size.x * clampf(mf, 0.0, 1.0) - 4.0, er.size.y - 4.0), Color(0.15, 0.15, 0.25, 0.55))
	modulate = keep


## Spieler-Rahmen wie in Online-Rollenspielen: Stufe, Leben, Energie, Erfahrung
func _draw_hearts() -> void:
	var h = game.hero
	if game.combat_bar:
		# Leben/Mana stehen an der Kampfleiste - hier nur Stufe, Klasse, Erfahrung (fein)
		var cr := Rect2(8.0, 50.0, 118.0, 26.0)
		_fpanel(cr)
		var cc := Vector2(cr.position.x + 13.0, cr.position.y + 13.0)
		draw_circle(cc, 10.0, Color(0.12, 0.08, 0.05))
		draw_arc(cc, 10.0, 0.0, TAU, 28, Color(1.0, 0.82, 0.5, 0.5), 1.0, true)
		draw_arc(cc, 10.0, -PI * 0.5, -PI * 0.5 + TAU * float(h.xp) / float(maxi(1, h.xp_need())), 28, Color("7fd0ff"), 1.5, true)
		_text(Vector2(cc.x - 12, cc.y + 4.0), str(h.level), S_XS if h.level >= 100 else S_SM, UI_GOLD, HORIZONTAL_ALIGNMENT_CENTER, 24.0)
		var kl = game.klassen
		_text(Vector2(cr.position.x + 28, cr.position.y + 11), game.coop_player_name() if Coop.active() else "Stufe %d" % h.level, S_XS, C_TXT)
		_text(Vector2(cr.position.x + 28, cr.position.y + 20), kl.cname() + ("  ·  %d FP" % kl.sp_free() if kl.cls != "" and kl.sp_free() > 0 else ""), S_XS - 1, kl.ccol())
		return
	var r := Rect2(8.0, 50.0, 158.0, 32.0)
	_grad_rr(r, 8.0, Color(0.1, 0.06, 0.16, 0.88), Color(0.05, 0.03, 0.09, 0.88))
	_rim_rr(r, 8.0, Color(1.0, 0.8, 0.45, 0.35))
	# Stufe im goldenen Kreis (mit Klassen-Symbol, falls gewählt)
	var mc := Vector2(r.position.x + 15.0, r.position.y + 16.0)
	draw_circle(mc, 12.0, UI_GOLD2)
	draw_circle(mc, 10.5, Color("2a1c12"))
	draw_arc(mc, 12.0, -PI * 0.5, -PI * 0.5 + TAU * float(h.xp) / float(maxi(1, h.xp_need())), 24, Color("7fd0ff"), 2.0, true)
	_text(Vector2(mc.x - 12, mc.y + 4.5), str(h.level), S_SM if h.level < 100 else S_XS, UI_GOLD, HORIZONTAL_ALIGNMENT_CENTER, 24.0)
	var bx := r.position.x + 32.0
	var bw := r.size.x - 38.0
	# Leben
	var hf := clampf(float(game.hp) / maxf(1.0, float(game.hp_max)), 0.0, 1.0)
	var hr := Rect2(bx, r.position.y + 5.0, bw, 10.0)
	_grad_rr(hr, 4.0, Color(0.2, 0.05, 0.07), Color(0.12, 0.03, 0.05))
	if hf > 0.0:
		_grad_rr(Rect2(hr.position, Vector2(maxf(8.0, hr.size.x * hf), hr.size.y)), 4.0,
				Color(1.0, 0.45, 0.42) if hf > 0.3 else Color(1.0, 0.3, 0.3).lerp(Color(1, 1, 1), 0.3 * sin(_t * 8.0)), Color(0.75, 0.12, 0.16))
	_text(Vector2(hr.position.x, hr.position.y + 8.5), "%d / %d" % [game.hp, game.hp_max], S_XS - 1, Color(1, 1, 1, 0.95), HORIZONTAL_ALIGNMENT_CENTER, hr.size.x)
	# Energie für Zauber und Fertigkeiten
	var er := Rect2(bx, r.position.y + 18.0, bw, 6.0)
	var mf: float = clampf(game.mana / game.hero.mana_max(), 0.0, 1.0)
	_grad_rr(er, 3.0, Color(0.05, 0.08, 0.2), Color(0.03, 0.05, 0.12))
	if mf > 0.0:
		_grad_rr(Rect2(er.position, Vector2(maxf(6.0, er.size.x * mf), er.size.y)), 3.0, Color(0.45, 0.75, 1.0), Color(0.2, 0.4, 0.9))
	draw_rect(Rect2(er.position.x + er.size.x * game.SPELL_COST / game.hero.mana_max(), er.position.y + 1, 1, er.size.y - 2), Color(1, 1, 1, 0.5))
	# Erfahrung
	var xr := Rect2(bx, r.position.y + 27.0, bw, 2.0)
	draw_rect(xr, Color(0, 0, 0, 0.5))
	draw_rect(Rect2(xr.position, Vector2(xr.size.x * clampf(float(h.xp) / float(maxi(1, h.xp_need())), 0.0, 1.0), 2.0)), Color("ffd27a"))


## ---------------------------------------------------------------- Feine Rahmen (schmal, elegant)
func _fpanel(r: Rect2, accent: Color = Color(1.0, 0.82, 0.5, 0.32), fill: Color = Color(0.055, 0.045, 0.085, 0.88)) -> void:
	draw_rect(r, fill)
	draw_rect(r, accent, false, 0.4)
	draw_line(Vector2(r.position.x + 0.5, r.position.y + 0.6), Vector2(r.end.x - 0.5, r.position.y + 0.6), Color(1, 1, 1, 0.07), 0.35)


func _fbtn(r: Rect2, label: String, t: String, i: int = 0, on: bool = true, hot: bool = false) -> void:
	_hit(r, t, i)
	var hv := _is_hover(t, i) and on
	draw_rect(r, Color(0.9, 0.7, 0.35, 0.22 if hv else (0.14 if hot and on else 0.05)))
	draw_rect(r, Color(1.0, 0.82, 0.5, 0.75 if hv else (0.5 if hot and on else 0.25)), false, 0.4)
	_text(Vector2(r.position.x, r.position.y + r.size.y * 0.5 + 3.0), label, S_XS, (UI_GOLD if hv or hot else C_TXT) if on else UI_DIM, HORIZONTAL_ALIGNMENT_CENTER, r.size.x)


## Ein Skill-Symbol mit dünnem Rahmen in Klassenfarbe
func _skill_icon(r: Rect2, s: Dictionary, col: Color, dim: bool) -> void:
	draw_rect(r, Color(0.03, 0.025, 0.05, 0.9))
	draw_rect(r, Color(col.r, col.g, col.b, 0.35 if dim else 0.85), false, 0.4)
	var ic := r.grow(-maxf(2.0, r.size.x * 0.14))
	draw_texture_rect(_u3(str(s.get("ic", "rpg_swords"))), ic, false, Color(1, 1, 1, 0.3) if dim else Color(1, 1, 1, 1))
	if str(s.get("k", "")) == "pas":
		draw_rect(Rect2(r.position.x, r.end.y - 2, r.size.x, 2), Color(col.r, col.g, col.b, 0.6))


## ---------------------------------------------------------------- Kampfleiste (unten, wie im MMO)
## 1 Angriff · 2-7 Fertigkeiten · 8 Heiltrank · 9 Manatrank · 0 Heimkehr. Leben und Mana darüber.
const CB_SLOT := 22.0


func combat_slot_rect(i: int) -> Rect2:
	var w := CB_SLOT * 10.0 + 2.0 * 9.0
	var x0 := (VW - w) * 0.5
	return Rect2(x0 + float(i) * (CB_SLOT + 2.0), VH - CB_SLOT - 6.0, CB_SLOT, CB_SLOT)


func _draw_combat_bar() -> void:
	var kl = game.klassen
	var r0 := combat_slot_rect(0)
	var r9 := combat_slot_rect(9)
	var panel := Rect2(r0.position.x - 4.0, r0.position.y - 16.0, r9.end.x - r0.position.x + 8.0, CB_SLOT + 20.0)
	_fpanel(panel)
	# Leben und Mana
	var bw := (panel.size.x - 12.0) * 0.5
	var hr := Rect2(panel.position.x + 4.0, panel.position.y + 4.0, bw, 7.0)
	var mr := Rect2(hr.end.x + 4.0, hr.position.y, bw, 7.0)
	var hf := clampf(float(game.hp) / maxf(1.0, float(game.hp_max)), 0.0, 1.0)
	var mf: float = clampf(game.mana / game.hero.mana_max(), 0.0, 1.0)
	draw_rect(hr, Color(0.16, 0.03, 0.05, 0.95))
	draw_rect(Rect2(hr.position, Vector2(hr.size.x * hf, hr.size.y)), Color(0.82, 0.16, 0.2) if hf > 0.3 else Color(1.0, 0.25, 0.25).lerp(Color(1, 1, 1), 0.25 * sin(_t * 8.0)))
	draw_rect(Rect2(hr.position, Vector2(hr.size.x * hf, 2.0)), Color(1, 0.6, 0.6, 0.35))
	draw_rect(hr, Color(1, 0.8, 0.7, 0.25), false, 1.0)
	draw_rect(mr, Color(0.03, 0.05, 0.16, 0.95))
	draw_rect(Rect2(mr.position, Vector2(mr.size.x * mf, mr.size.y)), Color(0.2, 0.42, 0.95))
	draw_rect(Rect2(mr.position, Vector2(mr.size.x * mf, 2.0)), Color(0.6, 0.8, 1, 0.35))
	draw_rect(mr, Color(0.7, 0.8, 1, 0.25), false, 1.0)
	_text(Vector2(hr.position.x, hr.end.y - 0.5), "%d / %d" % [game.hp, game.hp_max], S_XS - 2, Color(1, 1, 1, 0.95), HORIZONTAL_ALIGNMENT_CENTER, hr.size.x)
	_text(Vector2(mr.position.x, mr.end.y - 0.5), "%d / %d" % [int(game.mana), int(game.hero.mana_max())], S_XS - 2, Color(1, 1, 1, 0.95), HORIZONTAL_ALIGNMENT_CENTER, mr.size.x)
	var col: Color = kl.ccol()
	var tip := ""
	for i in 10:
		var r := combat_slot_rect(i)
		_hit(r, "cbar", i)
		var hv := _is_hover("cbar", i)
		draw_rect(r, Color(0.025, 0.02, 0.04, 0.92))
		var key := str((i + 1) % 10)
		if i == 0:
			var wd: Dictionary = game.WEAPONS[game.weapon]
			draw_texture_rect(game.dungeon.wp_tex[int(wd["icon"])], r.grow(-3.0), false)
			var wl: int = int(game.wlv.get(game.weapon, 0))
			if wl > 0:
				_text(Vector2(r.position.x, r.end.y - 1.0), "+%d" % wl, S_XS - 3, C_ACC, HORIZONTAL_ALIGNMENT_RIGHT, r.size.x - 1.0)
			if hv:
				tip = "%s - Angriff (Klick auf Gegner oder 1)  ·  Q/R Waffe wechseln" % str(wd["name"])
		elif i <= 6:
			var id: String = str(kl.bar[i - 1]) if kl.cls != "" else ""
			if id != "":
				var s: Dictionary = kl.sk(id)
				var ok: bool = float(game.mana) >= kl.mana_of(id)
				var ic := r.grow(-2.0)
				draw_texture_rect(_u3(str(s["ic"])), ic, false, Color(1, 1, 1, 1) if ok else Color(0.45, 0.55, 1.0, 0.55))
				var cd := float(kl.cds.get(id, 0.0))
				if cd > 0.0:
					var f: float = cd / maxf(0.1, kl.cd_of(id))
					draw_rect(Rect2(r.position.x, r.position.y + r.size.y * (1.0 - f), r.size.x, r.size.y * f), Color(0, 0, 0, 0.62))
					_text(Vector2(r.position.x, r.position.y + 14.0), str(int(ceilf(cd))), S_XS, Color(1, 1, 1, 0.95), HORIZONTAL_ALIGNMENT_CENTER, r.size.x)
				if kl.card_eq.has(id):
					draw_rect(Rect2(r.end.x - 4, r.position.y + 1, 3, 3), Color(1, 0.85, 0.4))
				if hv:
					tip = "%s  Stufe %d  ·  %d Mana  ·  %s" % [str(s["n"]), kl.lv(id), int(kl.mana_of(id)), str(s["d"])]
			elif hv:
				tip = "Leerer Platz - Menü -> Klasse: Fertigkeit auf die Leiste legen"
		elif i <= 8:
			var pk := "heil" if i == 7 else "energie"
			var pd: Dictionary = game.POTIONS[pk]
			var n: int = int(game.potions[pk])
			draw_texture_rect(_u3(str(pd["icon"])), r.grow(-3.0), false, Color(1, 1, 1, 1.0 if n > 0 else 0.3))
			_text(Vector2(r.position.x, r.end.y - 1.0), str(n), S_XS - 3, C_TXT if n > 0 else C_MUT, HORIZONTAL_ALIGNMENT_RIGHT, r.size.x - 1.0)
			if hv:
				tip = "%s - %s" % [pd["name"], pd["desc"]]
		else:
			var hs: int = int(game.home_scrolls)
			draw_texture_rect(_item_tex("portalrolle"), r.grow(-3.0), false, Color(1, 1, 1, 1.0 if hs > 0 else 0.3))
			_text(Vector2(r.position.x, r.end.y - 1.0), str(hs), S_XS - 3, C_TXT if hs > 0 else C_MUT, HORIZONTAL_ALIGNMENT_RIGHT, r.size.x - 1.0)
			if hv:
				tip = "Heimkehr-Schriftrolle - sofort nach Hause (auch Taste Z)"
		draw_rect(r, Color(col.r, col.g, col.b, 0.8) if hv else Color(1.0, 0.82, 0.5, 0.28), false, 0.4)
		_text(Vector2(r.position.x + 2.0, r.position.y + 6.5), key, S_XS - 3, Color(1, 1, 1, 0.7))
	if game.shield_t > 0.0:
		_text(Vector2(panel.position.x, panel.position.y - 3.0), "Schutz %ds" % ceili(game.shield_t), S_XS - 1, C_GOOD)
	_text(Vector2(panel.end.x - 120.0, panel.position.y - 3.0), "Tab: Werkzeuge", S_XS - 2, Color(1, 1, 1, 0.45), HORIZONTAL_ALIGNMENT_RIGHT, 120.0)
	if tip != "":
		var tw := _tw(tip, S_XS) + 12.0
		var tr := Rect2(clampf(VW * 0.5 - tw * 0.5, 4.0, VW - tw - 4.0), panel.position.y - 18.0, tw, 13.0)
		_fpanel(tr)
		_text(Vector2(tr.position.x, tr.position.y + 9.5), tip, S_XS, C_TXT, HORIZONTAL_ALIGNMENT_CENTER, tw)


## ---------------------------------------------------------------- Menü-Seite "Klasse": Fertigkeiten, Punkte, Skillkarten
var klasse_sel := 0
var klasse_switch := false


func _draw_klasse() -> void:
	var kl = game.klassen
	_tabbar("klasse")
	var r := Rect2(18, 32, 604, 314)
	if kl.cls == "" or klasse_switch:
		_shell(r, "Klasse wählen", "Ab Heldenstufe %d · erste Wahl kostenlos, Wechsel %d Münzen (setzt Punkte zurück)" % [kl.UNLOCK, kl.SWITCH_COST], "rpg_swords")
		_draw_class_choice(r, kl)
		return
	var col: Color = kl.ccol()
	_shell(r, kl.cname(), "Fertigkeitspunkte frei: %d von %d  ·  Skillkarten: %d" % [kl.sp_free(), kl.sp_total(), kl.card_total()], str(kl.CLASSES[kl.cls][2]))
	var top := r.position.y + 50.0
	var list: Array = kl.skills()
	klasse_sel = clampi(klasse_sel, 0, list.size() - 1)
	# Raster 4 x 3
	var gx := r.position.x + 12.0
	var tw := 70.0
	var th := 60.0
	for i in list.size():
		var s: Dictionary = list[i]
		var id := str(s["id"])
		var tr := Rect2(gx + float(i % 4) * (tw + 5.0), top + float(i / 4) * (th + 5.0), tw, th)
		_hit(tr, "kskill", i)
		var hv := _is_hover("kskill", i)
		var sel := i == klasse_sel
		var lvl: int = kl.lv(id)
		var locked: bool = int(game.hero.level) < int(s["req"])
		_fpanel(tr, Color(col.r, col.g, col.b, 0.9) if sel else Color(1.0, 0.82, 0.5, 0.42 if hv else 0.18), Color(0.07, 0.055, 0.1, 0.9) if not sel else Color(0.12, 0.09, 0.16, 0.95))
		_skill_icon(Rect2(tr.position.x + tw * 0.5 - 11.0, tr.position.y + 5.0, 22, 22), s, col, lvl == 0)
		_text(Vector2(tr.position.x, tr.position.y + 37.0), str(s["n"]), S_XS - 1, C_TXT if lvl > 0 else UI_DIM, HORIZONTAL_ALIGNMENT_CENTER, tw)
		var ls := ("ab Stufe %d" % int(s["req"])) if locked else ("Stufe %d/%d" % [lvl, kl.MAX_SLV])
		_text(Vector2(tr.position.x, tr.position.y + 48.0), ls, S_XS - 2, C_BAD.lerp(C_TXT, 0.4) if locked else (UI_GOLD if lvl > 0 else C_MUT), HORIZONTAL_ALIGNMENT_CENTER, tw)
		# Stufen-Balken
		draw_rect(Rect2(tr.position.x + 6, tr.end.y - 5, tw - 12, 2), Color(0, 0, 0, 0.5))
		draw_rect(Rect2(tr.position.x + 6, tr.end.y - 5, (tw - 12) * float(lvl) / float(kl.MAX_SLV), 2), col)
		if kl.can_learn(id) == "":
			draw_circle(tr.position + Vector2(tw - 7, 7), 3.0, C_GOOD)
		if kl.card_eq.has(id):
			_text(Vector2(tr.position.x + 3, tr.position.y + 10), "+%d" % int(kl.card_eq[id]), S_XS - 2, Color(1, 0.85, 0.4))
	# rechte Seite: gewählte Fertigkeit
	var dx := gx + 4.0 * (tw + 5.0) + 6.0
	var dr := Rect2(dx, top, r.end.x - dx - 12.0, 3.0 * (th + 5.0) - 5.0)
	_fpanel(dr, Color(col.r, col.g, col.b, 0.45))
	var s2: Dictionary = list[klasse_sel]
	var id2 := str(s2["id"])
	var lv2: int = kl.lv(id2)
	_skill_icon(Rect2(dr.position.x + 8, dr.position.y + 8, 26, 26), s2, col, lv2 == 0)
	_text(Vector2(dr.position.x + 40, dr.position.y + 18), str(s2["n"]), S_SM + 1, col.lerp(Color(1, 1, 1), 0.3))
	var kname: String = {"cone": "Nahkampf", "aoe": "Flächenangriff", "proj": "Geschoss", "zone": "Zielgebiet", "buff": "Verstärkung",
		"dash": "Sturmangriff", "chain": "Kette", "heal": "Heilung", "party": "Gruppe", "pas": "Passiv"}.get(str(s2["k"]), "")
	_text(Vector2(dr.position.x + 40, dr.position.y + 30), "%s  ·  Stufe %d/%d" % [kname, lv2, kl.MAX_SLV], S_XS, C_MUT)
	var y := dr.position.y + 46.0
	for ln in _wrap(str(s2["d"]), dr.size.x - 16.0, S_XS):
		_text(Vector2(dr.position.x + 8, y), str(ln), S_XS, C_TXT)
		y += 10.0
	y += 2.0
	if str(s2["k"]) != "pas":
		var cur := lv2 if lv2 > 0 else 1
		var parts: Array = []
		if s2.has("m"):
			var mnow: float = float(s2["m"]) * (1.0 + 0.07 * float(cur - 1)) * (1.0 + kl.card_bonus(id2)) * (1.0 + kl.pas("dmg"))
			parts.append("Schaden %d %%" % int(mnow * 100.0))
		if s2.has("heal"):
			parts.append("Heilung %d" % int(float(s2["heal"]) * (1.0 + 0.08 * float(cur - 1))))
		parts.append("%d Mana" % int(float(s2["mana"]) * (1.0 + 0.04 * float(cur - 1))))
		parts.append("%.1f s" % (float(s2["cd"]) * maxf(0.4, 1.0 - 0.015 * float(cur - 1) - kl.pas("cdr"))))
		_text(Vector2(dr.position.x + 8, y + 8), "  ·  ".join(parts), S_XS - 1, Color("9fc4ff"))
		y += 14.0
	else:
		_text(Vector2(dr.position.x + 8, y + 8), "Jetzt: %s" % _pas_text(s2, lv2), S_XS - 1, Color("9fc4ff"))
		y += 14.0
	# Lernen
	var why: String = kl.can_learn(id2)
	var nreq: int = kl.req_for(id2, lv2 + 1)
	var lab := "Lernen (1 Punkt)" if lv2 == 0 else "Stufe %d (1 Punkt)" % (lv2 + 1)
	if lv2 >= kl.MAX_SLV:
		lab = "Höchste Stufe"
	_fbtn(Rect2(dr.position.x + 8, y + 2, 112, 16), lab, "klearn", klasse_sel, why == "", why == "")
	if why != "" and lv2 < kl.MAX_SLV:
		_text(Vector2(dr.position.x + 126, y + 13), why if why != "Keine Fertigkeitspunkte" else "keine Punkte frei (ab Stufe %d)" % nreq, S_XS - 1, C_MUT)
	y += 24.0
	# Leiste belegen
	if str(s2["k"]) != "pas" and lv2 > 0:
		_text(Vector2(dr.position.x + 8, y + 9), "Auf Leiste:", S_XS - 1, C_MUT)
		for b in kl.BAR_N:
			var br := Rect2(dr.position.x + 62 + b * 21.0, y, 18, 18)
			_hit(br, "kbar", b)
			var bid := str(kl.bar[b])
			draw_rect(br, Color(0.03, 0.025, 0.05, 0.9))
			if bid != "":
				draw_texture_rect(_u3(str(kl.sk(bid)["ic"])), br.grow(-2.0), false, Color(1, 1, 1, 1.0 if bid == id2 else 0.5))
			draw_rect(br, Color(col.r, col.g, col.b, 0.9) if bid == id2 or _is_hover("kbar", b) else Color(1, 0.82, 0.5, 0.25), false, 1.0)
			_text(Vector2(br.position.x + 1, br.position.y + 6), str(b + 2), S_XS - 3, Color(1, 1, 1, 0.65))
		y += 24.0
	# Skillkarten
	draw_line(Vector2(dr.position.x + 8, y), Vector2(dr.end.x - 8, y), Color(1, 0.82, 0.5, 0.18), 1.0)
	y += 4.0
	var eq := int(kl.card_eq.get(id2, -1))
	_text(Vector2(dr.position.x + 8, y + 9), "Skillkarte: " + ("+%d eingesetzt (+%d %% Wirkung)" % [eq, int(kl.card_bonus(id2) * 100.0)] if eq >= 0 else "keine eingesetzt"), S_XS - 1, Color(1, 0.85, 0.4) if eq >= 0 else C_MUT)
	if eq >= 0:
		_fbtn(Rect2(dr.end.x - 56, y, 48, 13), "Abnehmen", "kcoff", klasse_sel)
	y += 16.0
	var shown := 0
	for plus in range(kl.CARD_MAX, -1, -1):
		var n: int = kl.card_n(id2, plus)
		if n <= 0:
			continue
		if shown >= 4:
			break
		var cy := y + float(shown) * 17.0
		_draw_card_mini(Rect2(dr.position.x + 8, cy, 12, 15), plus, col)
		_text(Vector2(dr.position.x + 24, cy + 11), "+%d  x%d" % [plus, n], S_XS - 1, C_TXT)
		_fbtn(Rect2(dr.position.x + 74, cy + 1, 54, 13), "Einsetzen", "kceq", plus, true)
		_fbtn(Rect2(dr.position.x + 132, cy + 1, 68, 13), "2 -> +%d" % (plus + 1), "kcmb", plus, n >= 2 and plus < kl.CARD_MAX)
		shown += 1
	if shown == 0:
		_text(Vector2(dr.position.x + 8, y + 9), "Karten fallen bei Monstern (Elite und Bosse öfter).", S_XS - 2, UI_DIM)
	# unten: Vergessenstrank, Klasse wechseln
	var by := r.end.y - 22.0
	_fbtn(Rect2(r.position.x + 12, by, 150, 15), "Vergessenstrank (%d Münzen)" % kl.reset_cost(), "kreset", 0)
	_fbtn(Rect2(r.position.x + 168, by, 100, 15), "Klasse wechseln", "kswitch", 0)
	_text(Vector2(r.position.x + 276, by + 11), "1 Angriff · 2-7 Fertigkeiten · 8/9 Tränke · 0 Heimkehr · Tab Leiste · Leertaste Rolle", S_XS - 2, UI_DIM)


func _pas_text(s: Dictionary, lvl: int) -> String:
	var v := float(s["per"]) * float(lvl)
	match str(s["pas"]):
		"armor":
			return "+%d Rüstung" % int(v)
		"mana":
			return "+%d Mana" % int(v)
		"regen":
			return "alle %.1f s +1 Leben" % maxf(2.5, 12.0 - v) if lvl > 0 else "-"
	return "+%.1f %%" % (v * 100.0)


func _draw_card_mini(r: Rect2, plus: int, col: Color) -> void:
	var gold := Color(1.0, 0.82, 0.4).lerp(Color(1, 1, 1), float(plus) / 20.0)
	draw_rect(r, Color(0.1, 0.07, 0.14))
	draw_rect(r, gold if plus > 0 else Color(col.r, col.g, col.b, 0.8), false, 1.0)
	draw_rect(Rect2(r.position + Vector2(2, 3), r.size - Vector2(4, 6)), Color(col.r, col.g, col.b, 0.3 + 0.05 * float(plus)))


func _draw_class_choice(r: Rect2, kl) -> void:
	var top := r.position.y + 50.0
	var cw := (r.size.x - 24.0 - 3.0 * 8.0) / 4.0
	for i in kl.ORDER.size():
		var id: String = kl.ORDER[i]
		var c: Array = kl.CLASSES[id]
		var col: Color = c[1]
		var cr := Rect2(r.position.x + 12.0 + float(i) * (cw + 8.0), top, cw, r.end.y - top - 14.0)
		var on: bool = kl.cls == id
		_hit(cr, "klasse", i)
		var hv := _is_hover("klasse", i)
		_fpanel(cr, Color(col.r, col.g, col.b, 0.9 if on or hv else 0.35))
		draw_arc(Vector2(cr.get_center().x, cr.position.y + 22.0), 15.0, 0.0, TAU, 32, col, 1.0, true)
		draw_texture_rect(_u3(str(c[2])), Rect2(cr.get_center().x - 10.0, cr.position.y + 12.0, 20, 20), false)
		_text(Vector2(cr.position.x, cr.position.y + 50.0), str(c[0]), S_MD, col, HORIZONTAL_ALIGNMENT_CENTER, cr.size.x)
		var y := cr.position.y + 62.0
		for ln in _wrap(str(c[3]), cr.size.x - 12.0, S_XS):
			_text(Vector2(cr.position.x + 6, y), str(ln), S_XS, C_TXT, HORIZONTAL_ALIGNMENT_CENTER, cr.size.x - 12.0)
			y += 9.0
		y += 5.0
		var sk: Array = kl.SKILLS[id]
		for j in sk.size():
			var s: Dictionary = sk[j]
			if str(s["k"]) == "pas":
				continue
			draw_texture_rect(_u3(str(s["ic"])), Rect2(cr.position.x + 8, y - 1, 9, 9), false)
			_text(Vector2(cr.position.x + 20, y + 6.5), str(s["n"]), S_XS - 1, C_TXT)
			_text(Vector2(cr.end.x - 30, y + 6.5), "Lv%d" % int(s["req"]), S_XS - 2, C_MUT, HORIZONTAL_ALIGNMENT_RIGHT, 24.0)
			y += 11.0
		var bl := "Gewählt" if on else ("Wählen" if kl.can_choose() else "ab Stufe %d" % kl.UNLOCK)
		_fbtn(Rect2(cr.position.x + 10.0, cr.end.y - 22.0, cr.size.x - 20.0, 15.0), bl, "klasse", i, kl.can_choose() and not on, not on and kl.can_choose())
	if kl.cls != "":
		_fbtn(Rect2(r.end.x - 80, r.position.y + 34, 66, 13), "Zurück", "kswitch", 0)


## Kette in der Wildnis: Siege kurz hintereinander, mit ablaufendem Balken
func _draw_chain() -> void:
	var w = game.wildnis
	if int(w.chain_n) < 2:
		return
	var lab := "Kette x%d" % int(w.chain_n)
	var bonus := "+%d %% EP" % int(minf(float(w.chain_n), 25.0) * 2.0)
	var wd := _tw(lab, S_SM) + _tw(bonus, S_XS) + 22.0
	var r := Rect2(8.0, 88.0, wd, 16.0)
	var pul := clampf(1.0 - (7.0 - float(w.chain_t)) * 3.0, 0.0, 1.0)
	_grad_rr(r, 8.0, Color(0.32, 0.12, 0.1, 0.85).lerp(Color(0.6, 0.3, 0.1, 0.9), pul), Color(0.12, 0.05, 0.06, 0.85))
	_rim_rr(r, 8.0, Color(1.0, 0.6, 0.35, 0.7))
	_text(Vector2(r.position.x + 8, r.position.y + 11.5), lab, S_SM, UI_GOLD)
	_text(Vector2(r.position.x + 12 + _tw(lab, S_SM), r.position.y + 11.5), bonus, S_XS, C_TXT)
	var f := clampf(float(w.chain_t) / 7.0, 0.0, 1.0)
	draw_rect(Rect2(r.position.x + 6, r.end.y - 3, (r.size.x - 12) * f, 1.5), Color(1.0, 0.7, 0.35, 0.9))


func _draw_dun_map() -> void:
	var r := Rect2(VW - 120.0, 62.0, 114.0, 80.0)
	_pill(r)
	game.dungeon.draw_map(self, r)
	var dname: String = game.dungeon.area_name()
	_text(Vector2(r.position.x, r.end.y + 10.0), dname, S_XS, Color(1, 1, 1, 0.75), HORIZONTAL_ALIGNMENT_RIGHT, r.size.x)
	var sub := "Besiegt: %d" % game.dungeon.kills
	if game.dungeon.mode == "cave":
		sub = "Ebene %d  ·  Besiegt: %d" % [game.dungeon.depth, game.dungeon.kills]
	_text(Vector2(r.position.x, r.end.y + 20.0), sub, S_XS - 1, Color(C_ACC.r, C_ACC.g, C_ACC.b, 0.8), HORIZONTAL_ALIGNMENT_RIGHT, r.size.x)


## Position eines Waffen-Slots (auch für Mausklicks)
func weapon_slot_rect(i: int) -> Rect2:
	var n: int = game.weapons.size()
	var w := n * 20.0 - 2.0
	return Rect2((VW - w) * 0.5 - 50.0 + i * 20.0, VH - 23.0, 18.0, 18.0)


func _draw_weapon_bar() -> void:
	var n: int = game.weapons.size()
	var r0 := weapon_slot_rect(0)
	var r1 := weapon_slot_rect(n - 1)
	var bar := Rect2(r0.position - Vector2(3, 3), Vector2(r1.end.x - r0.position.x + 6, r0.size.y + 6))
	_hb_bar(bar)
	for i in n:
		var wid: String = game.weapons[i]
		var wd: Dictionary = game.WEAPONS[wid]
		var r := weapon_slot_rect(i)
		_hit(r, "wslot", i)
		var sel: bool = wid == game.weapon
		var hv := _is_hover("wslot", i)
		var rr := Rect2(r.position - Vector2(0, 2.0 if sel else (1.0 if hv else 0.0)), r.size)
		var col: Color = wd["col"]
		var gl: float = wd["glow"]
		_hb_slot(rr, sel, hv, Color(col.r, col.g, col.b, gl) if gl > 0.0 else Color(0, 0, 0, 0), i)
		_hb_icon(game.dungeon.wp_tex[int(wd["icon"])], rr, 14.0)
		var wrr := w_rar(wid)
		if wrr > 0:
			var rcl: Color = game.ItemsScript.RAR_COL[wrr]
			draw_rect(Rect2(rr.position.x + 3, rr.end.y - 2, rr.size.x - 6, 1), Color(rcl.r, rcl.g, rcl.b, 0.85))
		var wl: int = int(game.wlv.get(wid, 0))
		if wl > 0:
			_text(rr.position + Vector2(0, rr.size.y - 1), "+%d" % wl, S_XS - 3, C_ACC, HORIZONTAL_ALIGNMENT_RIGHT, rr.size.x - 1)
		if i < 9:
			_text(rr.position + Vector2(2, 6), str(i + 1), S_XS - 3, Color(0.75, 0.95, 0.95, 0.55 if not sel else 0.9))
	_draw_action_bar(bar)
	if not hover.is_empty() and hover["t"] == "wslot" and int(hover["i"]) < n:
		_weapon_tip(str(game.weapons[int(hover["i"])]), bar)
		return
	var wn: String = game.WEAPONS[game.weapon]["name"]
	var nw := _tw(wn, S_XS + 1) + 14.0
	var cr := weapon_slot_rect(maxi(0, game.weapons.find(game.weapon)))
	var nr := Rect2(clampf(cr.get_center().x - nw * 0.5, 4.0, VW - nw - 4.0), cr.position.y - 19.0, nw, 13.0)
	_hb_label(nr, wn)


const WEAPON_FX := {
	"rost": "Kein Zauber", "stahl": "Leicht und schnell", "rubin": "Glüht rot, sprüht Funken",
	"eisspeer": "Eissplitter", "hammer": "Wirbelt Staub auf", "mond": "Mondlicht-Funkeln",
	"frost": "Eiskristalle, kaltes Leuchten", "smaragd": "Heilt dich, wenn ein Gegner fällt",
	"schatten": "Lila Schattennebel", "drachenspeer": "Glutfunken", "flamme": "Flammenfunken, leuchtet hell",
	"sternen": "Sternenglitzern",
}


## Seltenheit einer Waffe (0 gewöhnlich .. 3 legendär)
func w_rar(wid: String) -> int:
	var wd: Dictionary = game.WEAPONS[wid]
	if wd.has("rar"):
		return int(wd["rar"])
	return 0 if wid == "rost" else clampi(int(wd.get("tier", 1)), 0, 3)


## Infokarte zur Waffe unter der Maus (mit Vergleich zur aktuellen Waffe)
func _weapon_tip(wid: String, bar: Rect2) -> void:
	var wd: Dictionary = game.WEAPONS[wid]
	var cur: Dictionary = game.WEAPONS[game.weapon]
	var col: Color = wd["col"]
	# kompakte Karte direkt über der Leiste
	var hx: float = weapon_slot_rect(game.weapons.find(wid)).get_center().x
	var w := 128.0
	var r := Rect2(clampf(hx - w * 0.5, 4.0, VW - w - 4.0), bar.position.y - 64.0, w, 58.0)
	_box(r, "panel")
	var tier: int = w_rar(wid)
	var tnames: Array = game.ItemsScript.RAR_NAMES
	var tcols: Array = game.ItemsScript.RAR_COL
	draw_rect(Rect2(r.position.x, r.position.y, r.size.x, 2), tcols[clampi(tier, 0, 3)])
	var wl: int = int(game.wlv.get(wid, 0))
	_text(Vector2(r.position.x + 6, r.position.y + 11), str(wd["name"]) + ("  +%d" % wl if wl > 0 else ""), S_XS + 1, col.lerp(C_TXT, 0.35))
	_text(Vector2(r.end.x - 66, r.position.y + 11), tnames[clampi(tier, 0, 3)], S_XS - 1, tcols[clampi(tier, 0, 3)], HORIZONTAL_ALIGNMENT_RIGHT, 60)
	_stat_bar(Vector2(r.position.x + 6, r.position.y + 15), "Schaden", game.weapon_dmg(wid), game.weapon_dmg(game.weapon), 56.0, wid == game.weapon)
	_stat_bar(Vector2(r.position.x + 6, r.position.y + 24), "Reichw.", float(wd["reach"]), float(cur["reach"]), 44.0, wid == game.weapon)
	var fx := ("Rundum · " if bool(wd["wide"]) else "") + str(WEAPON_FX.get(wid, wd.get("desc", "")))
	_text(Vector2(r.position.x + 6, r.position.y + 35), "Zauber: " + str(game.SPELL_NAMES[game.WEAPON_SPELL.get(wid, "wind")]), S_XS - 1, Color(0.75, 0.7, 1.0))
	_text(Vector2(r.position.x + 6, r.position.y + 45), fx, S_XS - 1, col.lerp(C_TXT, 0.4))
	if wid != game.weapon:
		_text(Vector2(r.position.x + 6, r.position.y + 54), "Klick: ausrüsten", S_XS - 1, C_ACC)


func _stat_bar(p: Vector2, label: String, v: float, cur: float, mx: float, same: bool) -> void:
	_text(Vector2(p.x, p.y + 7), label, S_XS - 1, C_MUT)
	var bx := p.x + 38.0
	var bw := 48.0
	draw_rect(Rect2(bx, p.y + 3, bw, 3), Color(0.098, 0.108, 0.170))
	draw_rect(Rect2(bx, p.y + 3, bw * clampf(v / mx, 0.0, 1.0), 3), C_ACC)
	var vs := "%d" % int(v)
	if not same and v != cur:
		var dc := C_GOOD if v > cur else C_BAD
		vs += " %s%d" % ["+" if v > cur else "", int(v - cur)]
		_text(Vector2(bx + bw + 3, p.y + 7), vs, S_XS - 1, dc)
	else:
		_text(Vector2(bx + bw + 3, p.y + 7), vs, S_XS - 1, C_TXT)


## Zauber-Knopf und Tränke rechts neben der Waffenleiste
func _draw_action_bar(bar: Rect2) -> void:
	var x := bar.end.x + 8.0
	var y := bar.position.y
	# Zauber
	var kind: String = game.WEAPON_SPELL.get(game.weapon, "wind")
	var sr := Rect2(x, y, 24, 24)
	_hit(sr, "skill", 0)
	_hb_bar(sr)
	var ready: bool = game.mana >= game.SPELL_COST
	draw_texture_rect(_u3("spell_" + kind), sr.grow(-3.0), false, Color(1, 1, 1, 1.0 if ready else 0.35))
	if not ready:
		var frac: float = game.mana / game.SPELL_COST
		var cc := sr.get_center()
		var pts := PackedVector2Array([cc])
		for k in 25:
			var ang := -PI * 0.5 + TAU * frac + (TAU * (1.0 - frac)) * float(k) / 24.0
			pts.append(cc + Vector2.from_angle(ang) * 14.0)
		draw_colored_polygon(pts, Color(0.02, 0.03, 0.08, 0.55))
	else:
		var gl := 0.5 + 0.5 * sin(_t * 4.0)
		var ssb := _sbf("hbf_spell", Color(0, 0, 0, 0), Color(0.75, 0.6, 1.0, 0.8), 7, Color(0.6, 0.4, 1.0, 0.5), 4)
		ssb.shadow_color = Color(0.6, 0.4, 1.0, 0.2 + 0.35 * gl)
		_dsb(ssb, sr)
	if _is_hover("skill", 0):
		var tip := "Zauber: %s (Rechtsklick oder F)" % str(game.SPELL_NAMES[kind])
		var tw := _tw(tip, S_XS + 1) + 14.0
		var tr := Rect2(clampf(sr.get_center().x - tw * 0.5, 4, VW - tw - 4), y - 20, tw, 15)
		_box(tr, "panel")
		_text(Vector2(tr.position.x, tr.position.y + 10.5), tip, S_XS + 1, C_TXT, HORIZONTAL_ALIGNMENT_CENTER, tw)
	x += 30.0
	var pbar := Rect2(x, y, game.POTION_ORDER.size() * 20.0 + 4.0, 24.0)
	_hb_bar(pbar)
	for i in game.POTION_ORDER.size():
		var pk: String = game.POTION_ORDER[i]
		var pd: Dictionary = game.POTIONS[pk]
		var n: int = int(game.potions[pk])
		var pr := Rect2(x + 3 + i * 20.0, y + 3, 18, 18)
		_hit(pr, "potion", i)
		var hv := _is_hover("potion", i)
		_hb_slot(pr, false, hv, Color(0, 0, 0, 0), i)
		var bob := sin(_t * 3.0 + i) * 0.8 if n > 0 else 0.0
		_hb_icon(_u3(str(pd["icon"])), Rect2(pr.position + Vector2(0, bob), pr.size), 14.0)
		if n <= 0:
			draw_rect(pr.grow(-1.0), Color(0.02, 0.03, 0.08, 0.55))
		_text(Vector2(pr.end.x - 10, pr.end.y - 1), str(n), S_XS - 2, C_TXT if n > 0 else C_MUT, HORIZONTAL_ALIGNMENT_RIGHT, 9)
		_text(Vector2(pr.position.x + 2, pr.position.y + 6), str(pd["key"]), S_XS - 3, Color(1, 1, 1, 0.55))
		if hv:
			var tip2 := "%s - %s" % [pd["name"], pd["desc"]]
			var tw2 := _tw(tip2, S_XS + 1) + 14.0
			var tr2 := Rect2(clampf(pr.get_center().x - tw2 * 0.5, 4, VW - tw2 - 4), y - 20, tw2, 15)
			_box(tr2, "panel")
			_text(Vector2(tr2.position.x, tr2.position.y + 10.5), tip2, S_XS + 1, C_TXT, HORIZONTAL_ALIGNMENT_CENTER, tw2)
	if game.shield_t > 0.0:
		_text(Vector2(x, y - 4), "Schutz %ds" % ceili(game.shield_t), S_XS, C_GOOD)


## Fortschritt bis sich das Portal öffnet, dazu Kino-Balken bei der Kamerafahrt
func _draw_gruft_time() -> void:
	if game.gruft2d:
		var r := Rect2(VW * 0.5 - 62.0, 40.0 + _toast_extra, 124.0, 13.0)
		_pill(r)
		_text(Vector2(r.position.x, r.position.y + 8.0), "Ebene %d/100   %s" % [game.dungeon.sub, game.fmt_time(game.gruft_t)], S_XS, Color(1.0, 0.9, 0.62), HORIZONTAL_ALIGNMENT_CENTER, r.size.x)
	if not game.gruft_result.is_empty():
		var rt: float = game.gruft_result["t"]
		var a := clampf((12.0 - float(game.gruft_result["show"])) / 1.0, 0.0, 1.0)
		var pr := Rect2(VW * 0.5 - 70.0, 70.0, 140.0, 22.0 + 11.0 * mini(game.gruft_best.size(), 5))
		_pill(pr)
		_text(Vector2(pr.position.x, pr.position.y + 11.0), "Gruft bezwungen: %s" % game.fmt_time(rt), S_SM, Color(1.0, 0.85, 0.4, a), HORIZONTAL_ALIGNMENT_CENTER, pr.size.x)
		for bi in mini(game.gruft_best.size(), 5):
			var bv: float = game.gruft_best[bi]
			var neu := absf(bv - rt) < 0.001
			_text(Vector2(pr.position.x, pr.position.y + 24.0 + bi * 11.0), "%d.  %s%s" % [bi + 1, game.fmt_time(bv), "  neu" if neu else ""], S_XS,
					Color(1.0, 0.9, 0.62, a) if neu else Color(1, 1, 1, 0.85 * a), HORIZONTAL_ALIGNMENT_CENTER, pr.size.x)


func _draw_portal_hud() -> void:
	var dn = game.dungeon
	if dn.portal_sealed() and game.pcam.is_empty():
		var need: int = dn.mob_need()
		var have: int = mini(dn.mob_dead, need)
		var r := Rect2(VW * 0.5 - 84.0, 24.0 + _toast_extra, 168.0, 14.0)
		_pill(r)
		draw_rect(Rect2(r.position.x + 3, r.position.y + 10, 162.0, 2), Color(0.12, 0.08, 0.2))
		draw_rect(Rect2(r.position.x + 3, r.position.y + 10, 162.0 * float(have) / float(maxi(1, need)), 2), Color(0.75, 0.45, 1.0))
		_text(Vector2(r.position.x, r.position.y + 8.0), "Portal versiegelt: %d/%d Gegner" % [have, need], S_XS, C_TXT, HORIZONTAL_ALIGNMENT_CENTER, r.size.x)
	if not game.pcam.is_empty():
		var pt: float = game.pcam["t"]
		var k := clampf(minf(pt / 0.5, (4.6 - pt) / 0.5), 0.0, 1.0)
		draw_rect(Rect2(0, 0, VW, 30.0 * k), Color(0, 0, 0, 0.95))
		draw_rect(Rect2(0, VH - 30.0 * k, VW, 30.0 * k), Color(0, 0, 0, 0.95))
		if pt > 1.4 and pt < 3.4:
			_text(Vector2(0, VH - 11.0), "Das Portal öffnet sich ...", S_SM, Color(0.85, 0.7, 1.0), HORIZONTAL_ALIGNMENT_CENTER, VW)


var _boss_ghost := 1.0
var _pui := {}


## Balken aus Pixel UI Pack 3 (34x5, abgerundete Enden) waagrecht gestreckt, 2-fach hoch
func _pui_bar(kind: String, pos: Vector2, w: float) -> void:
	if not _pui.has(kind):
		_pui[kind] = load("res://assets/ui/pui_%s.png" % kind)
	var tx: Texture2D = _pui[kind]
	if w <= 0.5:
		return
	var sc := 2.0
	var cap := 3.0
	if w < cap * sc * 2.0:
		draw_texture_rect_region(tx, Rect2(pos, Vector2(w, 5.0 * sc)), Rect2(0, 0, maxf(1.0, w / sc), 5))
		return
	draw_texture_rect_region(tx, Rect2(pos, Vector2(cap * sc, 5.0 * sc)), Rect2(0, 0, cap, 5))
	draw_texture_rect_region(tx, Rect2(pos + Vector2(cap * sc, 0), Vector2(w - cap * sc * 2.0, 5.0 * sc)), Rect2(cap, 0, 34.0 - cap * 2.0, 5))
	draw_texture_rect_region(tx, Rect2(pos + Vector2(w - cap * sc, 0), Vector2(cap * sc, 5.0 * sc)), Rect2(34.0 - cap, 0, cap, 5))


## Angel-Minispiel: Zeiger pendelt, im grünen Bereich E drücken
func _draw_fish_game() -> void:
	if game.fish_state != 2 or game.menu_open:
		return
	var it = game.ItemsScript
	var rr: int = game.fish_rar()
	var w := 180.0
	var r := Rect2((VW - w) * 0.5 - 14.0, VH - 112.0, w + 28.0, 30.0)
	_pill(r)
	var bx := r.position.x + 14.0
	var by := r.position.y + 14.0
	_pui_bar("empty", Vector2(bx, by), w)
	var zw: float = float(it.FISH_ZONE[rr]) * w
	var zx: float = bx + float(game.fish_zone) * w - zw * 0.5
	draw_rect(Rect2(zx, by + 2, zw, 6), Color(0.3, 0.95, 0.45, 0.85))
	var cx: float = bx + float(game.fish_cursor()) * w
	var inz: bool = game.fish_in_zone()
	draw_rect(Rect2(cx - 1, by - 3, 3, 16), Color(1, 1, 1) if inz else Color(1.0, 0.6, 0.4))
	var rc: Color = it.RAR_COL[rr]
	var nm: String = "???" if not game.fish_log.has(game.fish_pick) else str(it.FISH[game.fish_pick][0])
	_text(Vector2(r.position.x, r.position.y + 10), "%s  ·  %s  ·  Versuche: %d" % [nm, it.RAR_NAMES[rr], int(game.fish_tries)], S_XS, rc,
			HORIZONTAL_ALIGNMENT_CENTER, r.size.x)
	# Zeitbalken
	draw_rect(Rect2(bx, r.end.y - 3, w * clampf(float(game.fish_t) / 4.0, 0.0, 1.0), 1), Color(1, 1, 1, 0.4))


func _draw_boss_bar() -> void:
	var b: Dictionary = game.dungeon.boss_alive()
	if b.is_empty():
		_boss_ghost = 1.0
		return
	if (b["p"] as Vector2).distance_to(game.player) > 220.0:
		return
	var f: float = clampf(float(b["hp"]) / float(b["max"]), 0.0, 1.0)
	_boss_ghost = maxf(f, move_toward(_boss_ghost, f, get_process_delta_time() * 0.35))
	var r := Rect2(VW * 0.5 - 120.0, 22.0 + _toast_extra, 240.0, 28.0)
	_pill(r)
	var angry := f < 0.5
	var nc := Color(1.0, 0.45, 0.4) if angry and int(_t * 3.0) % 2 == 0 else Color(1.0, 0.85, 0.5)
	_text(Vector2(r.position.x, r.position.y + 11.0), game.dungeon.boss_name() + ("  - wütend!" if angry else ""), S_XS, nc,
			HORIZONTAL_ALIGNMENT_CENTER, r.size.x)
	var bx := r.position.x + 10.0
	var bw := r.size.x - 20.0
	var by := r.position.y + 14.0
	_pui_bar("empty", Vector2(bx, by), bw)
	_pui_bar("yellow", Vector2(bx, by), bw * _boss_ghost)
	_pui_bar("red", Vector2(bx, by), bw * f)
	# Marke bei halber Kraft (danach greift der Hüter öfter an)
	draw_rect(Rect2(bx + bw * 0.5, by - 1.0, 1, 12), Color(1, 1, 1, 0.55))


## Kino-Einblendung (Bosse, neue Ebene, neue Waffe): Kinobalken, breites Band mit Glanzlinien,
## gesperrte Überschrift, großer Name mit Glüh-Schatten, Zierlinien mit Rauten. Gleitet herein und wieder hinaus.
func _draw_banner() -> void:
	if game.banner.is_empty():
		return
	var bt: float = game.banner["t"]
	var a_in := clampf(bt / 0.35, 0.0, 1.0)
	var a_out := clampf((3.6 - bt) / 0.5, 0.0, 1.0)
	var a := a_in * a_out
	var ease_in := 1.0 - pow(1.0 - a_in, 3.0)
	var col: Color = game.banner["col"]
	var boss: bool = game.banner.has("boss")
	var cx := VW * 0.5
	var cy := 128.0
	# Kinobalken bei Bossen
	if boss:
		var bh := 26.0 * ease_in * a_out
		draw_rect(Rect2(0, 0, VW, bh), Color(0, 0, 0, 0.92))
		draw_rect(Rect2(0, VH - bh, VW, bh), Color(0, 0, 0, 0.92))
		# rote Vignette
		for k in 6:
			var e := float(k) * 6.0
			draw_rect(Rect2(0, bh + e, VW, 6), Color(col.r * 0.4, 0, 0, 0.08 * a * (1.0 - float(k) / 6.0)))
			draw_rect(Rect2(0, VH - bh - e - 6, VW, 6), Color(col.r * 0.4, 0, 0, 0.08 * a * (1.0 - float(k) / 6.0)))
	# Band: dunkler Verlauf über die ganze Breite, an den Rändern ausgeblendet
	var band_h := 58.0
	var top := cy - band_h * 0.5
	var steps := 32
	for k in steps:
		var x0 := VW * float(k) / float(steps)
		var w := VW / float(steps) + 1.0
		var e := 1.0 - absf((float(k) + 0.5) / float(steps) - 0.5) * 2.0
		var ea := clampf(e * 1.6, 0.0, 1.0)
		draw_rect(Rect2(x0, top, w, band_h), Color(0.03, 0.03, 0.06, 0.78 * a * ea))
		draw_rect(Rect2(x0, top, w, 1), Color(col.r, col.g, col.b, 0.9 * a * ea))
		draw_rect(Rect2(x0, top + band_h - 1, w, 1), Color(col.r, col.g, col.b, 0.9 * a * ea))
		draw_rect(Rect2(x0, top + 2, w, 1), Color(col.r, col.g, col.b, 0.25 * a * ea))
		draw_rect(Rect2(x0, top + band_h - 3, w, 1), Color(col.r, col.g, col.b, 0.25 * a * ea))
	# Glanz, der einmal über das Band fährt
	var sx := -60.0 + fmod(bt * 260.0, VW + 160.0)
	for k in 10:
		draw_rect(Rect2(sx + k * 3, top + 1, 3, band_h - 2), Color(1, 1, 1, 0.018 * a * (5.0 - absf(float(k) - 4.5))))
	# Überschrift, gesperrt geschrieben
	var head := str(game.banner["text"]).to_upper()
	var spaced := " ".join(head.split(""))
	_text(Vector2(0, top + 14.0), spaced, S_XS, Color(col.r, col.g, col.b, a), HORIZONTAL_ALIGNMENT_CENTER, VW)
	# Name: groß, mit Glühen und Schatten, rutscht von unten herein
	var nm := str(game.banner["name"])
	var ny := top + 35.0 + (1.0 - ease_in) * 8.0
	var fs := S_LG + 5
	for ov in [Vector2(-1, 0), Vector2(1, 0), Vector2(0, -1), Vector2(0, 1)]:
		var o: Vector2 = ov
		_text(Vector2(0, ny) + o, nm, fs, Color(col.r, col.g, col.b, 0.35 * a), HORIZONTAL_ALIGNMENT_CENTER, VW)
	_text(Vector2(1, ny + 2), nm, fs, Color(0, 0, 0, 0.8 * a), HORIZONTAL_ALIGNMENT_CENTER, VW)
	_text(Vector2(0, ny), nm, fs, Color(1.0, 0.98, 0.93, a), HORIZONTAL_ALIGNMENT_CENTER, VW)
	# Unterzeile mit Zierlinien und Rauten
	var desc := str(game.banner["desc"])
	var dw := _tw(desc, S_SM)
	var dy := top + band_h - 9.0
	_text(Vector2(0, dy + 3.0), desc, S_SM, Color(C_MUT.r, C_MUT.g, C_MUT.b, a), HORIZONTAL_ALIGNMENT_CENTER, VW)
	var lw := 70.0 * ease_in
	for sdv in [-1.0, 1.0]:
		var sd: float = sdv
		var lx0: float = cx + sd * (dw * 0.5 + 8.0)
		draw_line(Vector2(lx0, dy), Vector2(lx0 + sd * lw, dy), Color(col.r, col.g, col.b, 0.7 * a), 1.0)
		var dp := Vector2(lx0 + sd * (lw + 4.0), dy)
		draw_colored_polygon(PackedVector2Array([dp + Vector2(0, -3), dp + Vector2(3, 0), dp + Vector2(0, 3), dp + Vector2(-3, 0)]), Color(col.r, col.g, col.b, a))
	# Emblem über dem Band: Ebenen-Zahl oder Waffe
	var ec := Vector2(cx, top - 12.0)
	if game.banner.has("depth") or game.banner.has("icon") and not boss:
		draw_circle(ec, 15.0, Color(0.03, 0.03, 0.06, 0.9 * a))
		draw_arc(ec, 15.0, 0.0, TAU, 40, Color(col.r, col.g, col.b, a), 1.5, true)
		draw_arc(ec, 18.0 + sin(bt * 4.0), 0.0, TAU, 40, Color(col.r, col.g, col.b, 0.3 * a), 1.0, true)
		if game.banner.has("depth"):
			_text(Vector2(ec.x - 20.0, ec.y + 5.0), str(game.banner["depth"]), S_LG, Color(1, 1, 1, a), HORIZONTAL_ALIGNMENT_CENTER, 40.0)
		else:
			draw_texture_rect(game.dungeon.wp_tex[int(game.banner["icon"])], Rect2(ec - Vector2(11, 11), Vector2(22, 22)), false, Color(1, 1, 1, a))
	elif boss:
		# Totenkopf-Raute als Boss-Emblem
		var pts := PackedVector2Array([ec + Vector2(0, -14), ec + Vector2(14, 0), ec + Vector2(0, 14), ec + Vector2(-14, 0)])
		draw_colored_polygon(pts, Color(0.08, 0.02, 0.03, 0.95 * a))
		draw_polyline(pts + PackedVector2Array([pts[0]]), Color(col.r, col.g, col.b, a), 1.5, true)
		draw_circle(ec + Vector2(0, -2), 5.0, Color(0.95, 0.9, 0.85, a))
		draw_rect(Rect2(ec + Vector2(-3, 2), Vector2(6, 3)), Color(0.95, 0.9, 0.85, a))
		draw_circle(ec + Vector2(-2, -2), 1.3, Color(0.08, 0.02, 0.03, a))
		draw_circle(ec + Vector2(2, -2), 1.3, Color(0.08, 0.02, 0.03, a))
		draw_arc(ec, 18.0 + sin(bt * 6.0) * 1.5, 0.0, TAU, 40, Color(col.r, col.g, col.b, 0.35 * a), 1.0, true)


func _draw_moon() -> void:
	var ph: int = game.moon_phase()
	var c := Vector2(VW - 134.0, 19.0)
	var full: bool = ph == 6
	if full:
		draw_circle(c, 10.0 + sin(_t * 3.0), Color(0.75, 0.85, 1.0, 0.22))
	draw_circle(c, 6.0, Color(0.9, 0.93, 1.0) if full else Color(0.55, 0.6, 0.75))
	if not full:
		var off := float(6 - ph) / 6.0 * 9.0
		draw_circle(c + Vector2(off, 0), 6.0, Color(0.1, 0.12, 0.2, 0.95))
	if full and game.moon_open() and not game.dun:
		var pr := Rect2(VW - 120.0, 76.0 if not game.indoor else 36.0, 114.0, 13.0)
		_pill(pr)
		_text(Vector2(pr.position.x, pr.position.y + 10.0), "Mondhöhle offen!", S_XS, Color(0.75, 0.85, 1.0, 0.7 + 0.3 * sin(_t * 4.0)),
				HORIZONTAL_ALIGNMENT_CENTER, pr.size.x)


func _draw_shop() -> void:
	var r := Rect2(100, 44, 440, 272)
	_page(r, "Tom - Bauen" if game.shop_mode == "build" else ("Schmied - Waffen aufwerten" if game.shop_mode == "smith" else "Händler"))
	var items: Array = game._shop_items()
	var n_items := items.size()
	var rows := 11
	var first := clampi(game.menu_sel - 5, 0, maxi(0, n_items - rows))
	for k in rows:
		var n := first + k
		if n >= n_items:
			break
		var it: Dictionary = items[n]
		var y := r.position.y + 34.0 + k * 20.0
		var affordable: bool = game.shop_affordable(it)
		var maxed: bool = it.has("maxed") and it["maxed"]
		var sel: bool = n == game.menu_sel
		_hit(Rect2(r.position.x + 8, y, 232, 19), "row", n)
		if sel:
			_row_hl(Rect2(r.position.x + 8, y, 232, 19))
		var tex := _icon_for(it["icon"])
		_draw_icon(tex, Vector2(r.position.x + 12, y + 2), 15.0)
		var ok: bool = (affordable and not maxed) or it["kind"] == "sell"
		_text(Vector2(r.position.x + 32, y + 13), str(it["label"]), S_SM, C_TXT if ok else C_MUT)
		var price := ""
		if it["kind"] != "sell":
			price = "max" if maxed else "%d" % int(it["coins"])
		if price != "":
			var pc: Color = C_GOOD if affordable else C_BAD
			_text(Vector2(r.position.x + 8, y + 13), price, S_SM, pc, HORIZONTAL_ALIGNMENT_RIGHT, 218)
			if price != "max":
				draw_texture_rect(_u("coin_0"), Rect2(r.position.x + 230, y + 5, 8, 8), false)
	if first > 0:
		_text(Vector2(r.position.x + 8, r.position.y + 32), "...", S_XS, C_MUT, HORIZONTAL_ALIGNMENT_CENTER, 232)
	var sel2: Dictionary = items[game.menu_sel]
	var dx := r.position.x + 252.0
	_box(Rect2(dx, r.position.y + 34, 180, r.size.y - 58), "inset")
	_box(Rect2(dx + 8, r.position.y + 42, 40, 40), "slot")
	_draw_icon(_icon_for(sel2["icon"]), Vector2(dx + 12, r.position.y + 46), 32.0)
	_text(Vector2(dx + 56, r.position.y + 58), str(sel2["label"]), S_MD, C_ACC, HORIZONTAL_ALIGNMENT_LEFT, 120.0)
	draw_multiline_string(_ui_font(S_SM), Vector2(dx + 8, r.position.y + 100), str(sel2["desc"]), HORIZONTAL_ALIGNMENT_LEFT,
			164.0, S_SM, 5, C_TXT)
	if sel2["kind"] != "sell" and not (sel2.has("maxed") and sel2["maxed"]):
		var cy := r.position.y + 156.0
		_cap(Vector2(dx + 8, cy), "Kosten")
		var needs := [["Münzen", int(sel2["coins"]), game.coins], ["Holz", int(sel2["wood"]), game.wood],
				["Stein", int(sel2["stone"]), game.stone], ["Juwelen", int(sel2.get("gems", 0)), int(game.forage["juwel"])]]
		var odd: Dictionary = sel2.get("ore", {})
		for oid in odd.keys():
			needs.append([str(game.ItemsScript.ORES[oid][0]), int(odd[oid]), int(game.forage.get(oid, 0))])
		for nd in needs:
			var amount: int = nd[1]
			if amount <= 0:
				continue
			cy += 15.0
			var have: int = nd[2]
			_text(Vector2(dx + 8, cy), "%s %d" % [nd[0], amount], S_SM, C_GOOD if have >= amount else C_BAD)
			_text(Vector2(dx, cy), "hast %d" % have, S_XS, C_MUT, HORIZONTAL_ALIGNMENT_RIGHT, 172.0)
	_text(Vector2(dx + 8, r.end.y - 30), "Münzen %d  Holz %d  Stein %d  Juwelen %d" % [game.coins, game.wood, game.stone, int(game.forage["juwel"])], S_XS, C_MUT)
	_footer(r, "W S wählen   E kaufen   Esc schließen")


const FORAGE_NAMES := {"honig": "Honig", "wolle": "Wolle", "stoff": "Stoffballen", "kaese": "Käse", "obst": "Obst", "milch": "Milch", "pilz": "Champignon", "pfifferling": "Pfifferling", "steinpilz": "Steinpilz", "trueffel": "Trüffel", "forelle": "Forelle", "goldfisch": "Goldfisch"}


func _draw_travel() -> void:
	var r := Rect2(110, 36, 420, 288)
	_page(r, "Reisen")
	_text(Vector2(r.position.x + 16, r.position.y + 40), "Erfülle Aufgaben, um neue Gebiete freizuschalten.", S_SM, C_MUT)
	for n in game.TRAVEL.size():
		var t: Dictionary = game.TRAVEL[n]
		var y := r.position.y + 50.0 + float(n) * 28.0
		var ok: bool = game.travel_ok(t)
		var rr := Rect2(r.position.x + 10, y, r.size.x - 20, 26)
		_hit(rr, "row", n)
		if n == game.menu_sel:
			_row_hl(rr)
		var pr: Array = game.travel_progress(t)
		var have: int = int(pr[0])
		var need: int = int(pr[1])
		_text(Vector2(rr.position.x + 10, y + 11), str(t["name"]), S_MD, C_TXT if ok else C_MUT)
		if ok:
			_text(Vector2(rr.position.x + 10, y + 22), "Bereit - E drücken zum Reisen", S_XS, C_GOOD)
		else:
			_text(Vector2(rr.position.x + 10, y + 22), str(pr[2]), S_XS, C_BAD)
			var bw := 90.0
			draw_rect(Rect2(rr.end.x - bw - 10, y + 9, bw, 5), Color(1, 1, 1, 0.12))
			draw_rect(Rect2(rr.end.x - bw - 10, y + 9, bw * float(have) / float(maxi(1, need)), 5), C_ACC)
	_footer(r, "W S wählen   E reisen   Esc zurück")


var _ui2_cache := {}


## Symbole der Lagertruhe ("wp:3", "item:helm_leder", "crop:karotte", "food:...", "ui2:res_wood", "potion:heil")
func _vicon(icon: String) -> Texture2D:
	var sp := icon.split(":")
	var v: String = sp[1] if sp.size() > 1 else ""
	match sp[0]:
		"wp":
			return game.dungeon.wp_tex[int(v)]
		"item":
			return _item_tex(v)
		"crop":
			return crop_icon(v)
		"food":
			return _food_tex(v)
		"potion":
			return _u3(str(game.POTIONS[v]["icon"]))
		"ui2":
			if not _ui2_cache.has(v):
				_ui2_cache[v] = load("res://assets/ui2/%s.png" % v)
			return _ui2_cache[v]
	return _item_tex("juwel")


func _vault_row(r: Rect2, row: Dictionary, hit_t: String, idx: int, sel: bool) -> void:
	var key: String = str(row["k"])
	_hit(r, hit_t, idx)
	if sel or _is_hover(hit_t, idx):
		_row_hl(r) if sel else draw_rect(r, Color(1.0, 0.8, 0.45, 0.10))
	var rc: Color = game.ItemsScript.RAR_COL[clampi(int(row["rar"]), 0, 3)]
	var sl := Rect2(r.position.x + 2, r.position.y + 1, 18, 18)
	draw_rect(sl, Color(0.05, 0.05, 0.08, 0.7))
	draw_rect(sl, Color(rc.r, rc.g, rc.b, 0.9 if int(row["rar"]) > 0 else 0.35), false, 1.0)
	_draw_icon(_vicon(str(row["icon"])), sl.position + Vector2(1, 1), 16.0)
	var nm: String = str(row["name"])
	if key.begins_with("w:") and int(game.wlv.get(key.substr(2), 0)) > 0:
		nm += " +%d" % int(game.wlv[key.substr(2)])
	_text(Vector2(r.position.x + 25, r.position.y + 13), nm, S_SM, rc if int(row["rar"]) > 0 else C_TXT, HORIZONTAL_ALIGNMENT_LEFT, r.size.x - 60.0)
	var cnt := ("Stufe %d" % int(row["n"])) if key.begins_with("g:") else ("x%d" % int(row["n"]) if int(row["n"]) > 1 else "")
	if cnt != "":
		_text(Vector2(r.position.x, r.position.y + 13), cnt, S_SM, C_GOOD, HORIZONTAL_ALIGNMENT_RIGHT, r.size.x - 4.0)


const VAULT_COLS := 7
const VAULT_ROWS := 5


func _vault_cell(box: Rect2, i: int) -> Rect2:
	var cw := 36.0
	var ox := box.position.x + (box.size.x - cw * VAULT_COLS) * 0.5 + 1.0
	return Rect2(ox + float(i % VAULT_COLS) * cw, box.position.y + 6.0 + float(i / VAULT_COLS) * cw, cw - 3.0, cw - 3.0)


func _vault_slot(r: Rect2, row: Dictionary, hit_t: String, idx: int, sel: bool) -> void:
	var key: String = str(row["k"])
	_hit(r, hit_t, idx)
	var rar := clampi(int(row["rar"]), 0, 3)
	var rc: Color = game.ItemsScript.RAR_COL[rar]
	_slot2(r, sel, _is_hover(hit_t, idx), rc if rar > 0 else Color(0, 0, 0, 0))
	_draw_icon(_vicon(str(row["icon"])), r.position + Vector2(6.5, 6.5), 20.0)
	var cnt := ("St.%d" % int(row["n"])) if key.begins_with("g:") else (str(int(row["n"])) if int(row["n"]) > 1 else "")
	if cnt != "":
		_badge(r.end + Vector2(0, 1), cnt, C_GOOD)


## Name des gewählten Dings unter dem Raster
func _vault_info(p: Vector2, row: Dictionary) -> void:
	if row.is_empty():
		return
	var key: String = str(row["k"])
	var nm: String = str(row["name"])
	if key.begins_with("w:") and int(game.wlv.get(key.substr(2), 0)) > 0:
		nm += " +%d" % int(game.wlv[key.substr(2)])
	var rar := clampi(int(row["rar"]), 0, 3)
	_text(p, nm + ("  x%d" % int(row["n"]) if int(row["n"]) > 1 and not key.begins_with("g:") else ""), S_SM,
			game.ItemsScript.RAR_COL[rar] if rar > 0 else UI_GOLD, HORIZONTAL_ALIGNMENT_LEFT, 180.0)


## Lagertruhe im Haus: unendlich, 5 Reiter, alles sortiert sich selbst ein
func _draw_vault() -> void:
	var v = game.vlt
	var r := Rect2(36, 14, 568, 326)
	_page(r, "Lagertruhe  -  unendlich groß")
	var names: Array = v.TABS
	var tw := 104.0
	for i in 5:
		var rr := Rect2(r.position.x + 14.0 + float(i) * (tw + 4.0), r.position.y + 38.0, tw, 17.0)
		_hit(rr, "vtab", i)
		var on: bool = i == v.tab
		_box(rr, "chip_on" if on or _is_hover("vtab", i) else "chip")
		var n: int = v.count(i)
		_text(Vector2(rr.position.x, rr.position.y + 12), "%s%s" % [names[i], (" (%d)" % n) if n > 0 else ""], S_SM, C_INK if on else C_MUT,
				HORIZONTAL_ALIGNMENT_CENTER, tw)
	var lx := r.position.x + 14.0
	var rx := r.position.x + 300.0
	var colw := 262.0
	var ty := r.position.y + 66.0
	_cap(Vector2(lx, ty), "In der Truhe  (klicken = herausnehmen)")
	_cap(Vector2(rx, ty), "Rucksack  (klicken = einlagern)")
	var vbox := Rect2(lx - 4, ty + 4, colw + 8, 214)
	var pbox := Rect2(rx - 4, ty + 4, colw + 8, 214)
	_card(vbox)
	_card(pbox)
	var vr: Array = v.rows_vault(v.tab)
	var pr: Array = v.rows_pack(v.tab)
	v.sel = clampi(v.sel, 0, maxi(0, vr.size() - 1))
	# Raster: 7 Fächer je Reihe, 5 Reihen sichtbar; unten steht der Name des gewählten Dings
	var vis := VAULT_COLS * VAULT_ROWS
	var first: int = clampi((v.sel / VAULT_COLS - (VAULT_ROWS - 1)) * VAULT_COLS, 0, maxi(0, ceili(float(vr.size()) / VAULT_COLS) * VAULT_COLS - vis))
	var info_v: Dictionary = vr[v.sel] if v.sel < vr.size() else {}
	for n in range(first, mini(vr.size(), first + vis)):
		var cr := _vault_cell(vbox, n - first)
		_vault_slot(cr, vr[n], "vst", n, n == v.sel)
		if _is_hover("vst", n):
			info_v = vr[n]
	if vr.is_empty():
		_text(Vector2(lx, ty + 40), "Noch leer - lege Dinge aus dem", S_SM, C_MUT)
		_text(Vector2(lx, ty + 52), "Rucksack hinein. Sie sortieren sich", S_SM, C_MUT)
		_text(Vector2(lx, ty + 64), "selbst in den richtigen Reiter.", S_SM, C_MUT)
	elif vr.size() > vis:
		_text(Vector2(lx, vbox.end.y - 7), "%d / %d" % [v.sel + 1, vr.size()], S_XS, C_MUT, HORIZONTAL_ALIGNMENT_RIGHT, colw)
	var info_p: Dictionary = {}
	for n in mini(pr.size(), vis):
		_vault_slot(_vault_cell(pbox, n), pr[n], "vpk", n, false)
		if _is_hover("vpk", n):
			info_p = pr[n]
	if pr.is_empty():
		_text(Vector2(rx, ty + 40), "Hier ist nichts, was in diesen", S_SM, C_MUT)
		_text(Vector2(rx, ty + 52), "Reiter gehört.", S_SM, C_MUT)
	elif pr.size() > vis:
		_text(Vector2(rx, pbox.end.y - 7), "+ %d weitere (erst einlagern)" % (pr.size() - vis), S_XS, C_MUT, HORIZONTAL_ALIGNMENT_RIGHT, colw)
	_vault_info(Vector2(lx, vbox.end.y - 7), info_v)
	_vault_info(Vector2(rx, pbox.end.y - 7), info_p)
	var br := Rect2(r.end.x - 170.0, r.end.y - 38.0, 150.0, 18.0)
	_btn2(br, "Alles einlagern (T)", true, "vall", 0)
	_footer(r, "A D Reiter   W S wählen   E nehmen   Umschalt alle   Esc schließen")


const COOK_COLS := 10
const COOK_CELL := 23.0


func _draw_cooking() -> void:
	var r := Rect2(100, 44, 440, 272)
	_page(r, "Lagerfeuer - Kochen" if game.area == "wild" else "Herd - Kochen")
	var recipes: Array = game.RECIPES
	var names := {}
	for key in game.CROP_KEYS:
		names[key] = game.CROPS[key]["name"]
	# Raster aller Gerichte: kochbare leuchten golden, fehlende Zutaten sind abgedunkelt
	var gx := r.position.x + 8.0
	var gy := r.position.y + 36.0
	var n_can := 0
	for n in recipes.size():
		var rec: Dictionary = recipes[n]
		var cr := Rect2(gx + float(n % COOK_COLS) * COOK_CELL, gy + float(n / COOK_COLS) * COOK_CELL, COOK_CELL - 2.0, COOK_CELL - 2.0)
		var can: bool = game._can_cook(rec)
		if can:
			n_can += 1
		var sel: bool = n == game.menu_sel
		_hit(cr, "cgrid", n)
		_slot2(cr, sel, _is_hover("cgrid", n))
		var ic := _food_tex(str(rec["icon"]))
		if can or sel:
			_draw_icon(ic, cr.position + Vector2(2.5, 2.5), 16.0)
		else:
			_draw_icon(ic, cr.position + Vector2(2.5, 2.5), 16.0, Color(0.55, 0.5, 0.62, 0.55))
		var dc: int = game.dishes[rec["id"]]
		if dc > 0:
			_badge(cr.end + Vector2(1, 1), str(dc), C_GOOD)
	var ly := gy + ceilf(float(recipes.size()) / float(COOK_COLS)) * COOK_CELL + 4.0
	_text(Vector2(gx, ly + 7.5), "Hell = kochbar (%d)" % n_can, S_XS, C_MUT)
	_badge(Vector2(gx + 112, ly + 8.5), "2", C_GOOD)
	_text(Vector2(gx + 116, ly + 7.5), "im Vorrat", S_XS, C_MUT)
	# Rechts: das gewählte Gericht
	var sel2: Dictionary = recipes[game.menu_sel]
	var dx := r.position.x + 248.0
	var dr := Rect2(dx, r.position.y + 34, 184, r.size.y - 58)
	_card(dr)
	_slot2(Rect2(dx + 8, r.position.y + 42, 40, 40), true, false)
	_draw_icon(_food_tex(str(sel2["icon"])), Vector2(dx + 12, r.position.y + 46), 32.0)
	_text(Vector2(dx + 56, r.position.y + 57), str(sel2["name"]), S_MD, UI_GOLD, HORIZONTAL_ALIGNMENT_LEFT, 124.0)
	var have_d: int = game.dishes[sel2["id"]]
	_text(Vector2(dx + 56, r.position.y + 72), "im Vorrat: %d" % have_d if have_d > 0 else "noch keins gekocht", S_XS, C_GOOD if have_d > 0 else C_MUT)
	var bfx: Array = game.buff_of(str(sel2["id"]))
	_text(Vector2(dx + 8, r.position.y + 96), "%s" % str(game.BUFF_NAMES[bfx[0]]), S_SM, C_GOOD)
	_text(Vector2(dx + 8, r.position.y + 108), "%d s  |  Verkauf %d" % [int(bfx[1]), int(sel2["sell"])], S_XS, C_TXT)
	_cap(Vector2(dx + 8, r.position.y + 126), "Zutaten")
	var need: Dictionary = sel2["need"]
	var ny := r.position.y + 126.0
	for k in need.keys():
		ny += 15.0
		var have: int = game._have(k)
		var want: int = need[k]
		var iname: String = str(names[k]) if names.has(k) else game.forage_name(k.substr(2))
		_text(Vector2(dx + 8, ny), iname, S_SM, C_GOOD if have >= want else C_BAD)
		_text(Vector2(dx, ny), "%d / %d" % [have, want], S_SM, C_MUT, HORIZONTAL_ALIGNMENT_RIGHT, 176.0)
	var can2: bool = game._can_cook(sel2)
	_btn2(Rect2(dx + 8, dr.end.y - 26, dr.size.x - 16, 18), "Kochen" if can2 else "Zutaten fehlen", true, "cookbtn", 0, can2)
	var cm: String = game.cook_msg
	if cm != "":
		_text(Vector2(dx, dr.end.y - 32), cm, S_XS, C_ACC, HORIZONTAL_ALIGNMENT_CENTER, dr.size.x)
	_footer(r, "W A S D wählen   E kochen   Esc schließen")


func _draw_look() -> void:
	_draw_look_body()


func _draw_look_body() -> void:
	_tabbar("look")
	var r := Rect2(18, 32, 604, 314)
	_shell(r, "Aussehen", "Frisur, Farben, Kleidung und Zubehör", "rpg_healing_magic", false)
	var top := r.position.y + 54.0
	var tex: Texture2D = game.player_tex["idle"]
	var fr := int(Time.get_ticks_msec() / 160) % 9
	# Bühne links: Himmel, Wiese, Figur groß
	var pv := Rect2(r.position.x + 12, top, 220, r.end.y - top - 30.0)
	_grad_rr(pv, 8.0, Color("6fa9d8"), Color("cfe7f2"))
	for k in 3:
		var cx0 := pv.position.x + 30.0 + k * 70.0 + fmod(_t * 4.0, 40.0)
		draw_circle(Vector2(cx0, pv.position.y + 30 + k * 9), 9.0, Color(1, 1, 1, 0.55))
		draw_circle(Vector2(cx0 + 10, pv.position.y + 27 + k * 9), 11.0, Color(1, 1, 1, 0.55))
	var gr := Rect2(pv.position.x, pv.end.y - 70.0, pv.size.x, 70.0)
	draw_rect(gr, Color("5fa64a"))
	draw_rect(Rect2(gr.position.x, gr.position.y, gr.size.x, 3), Color("7cc45c"))
	for k in 20:
		var gx0 := gr.position.x + fmod(k * 37.0, gr.size.x)
		draw_rect(Rect2(gx0, gr.position.y + 10 + fmod(k * 13.0, 50.0), 2, 2), Color("4c8f3c"))
	_rim_rr(pv, 8.0, Color(1.0, 0.8, 0.45, 0.5))
	var pc := Vector2(pv.get_center().x, gr.position.y + 6.0)
	draw_set_transform(pc + Vector2(0, 2), 0.0, Vector2(1.0, 0.3))
	draw_circle(Vector2.ZERO, 26.0, Color(0, 0, 0, 0.25))
	draw_set_transform(Vector2.ZERO)
	var k := 2.4
	var fo := Vector2(pc.x - 96.0 * k, pc.y - 70.0 * k)
	draw_texture_rect_region(tex, Rect2(fo, Vector2(192, 128) * k), Rect2(fr * 192, 0, 192, 128))
	game.draw_wear_hud(self, fo, 2.0 * k, fr)
	# Liste rechts
	var lc := Rect2(pv.end.x + 10.0, top, r.end.x - pv.end.x - 22.0, pv.size.y)
	_card(lc)
	var labels := ["Frisur", "Haarfarbe", "Hautton", "Kleidung", "Akzent", "Kopfbedeckung", "Brille"]
	var cols: Array = [Color(0, 0, 0, 0), game.Looks.HAIR_MID, game.Looks.SKIN_MID, game.Looks.CLOTH_MID, game.Looks.ACC_MID]
	var cidx: Array = [0, 1, 0, 2, 3]
	for row in 7:
		var ry: float = lc.position.y + 8.0 + float(row) * 27.0
		var rr := Rect2(lc.position.x + 6, ry, lc.size.x - 12, 24)
		var sel: bool = game.look_row == row
		_hit(rr, "look_row", row)
		if sel:
			_box(rr, "row")
			draw_rect(Rect2(rr.position.x + 1, rr.position.y + 6, 2, rr.size.y - 12), UI_GOLD)
		elif _is_hover("look_row", row):
			_box(rr, "btn_h")
		_text(Vector2(rr.position.x + 12, ry + 15.5), str(labels[row]), S_SM, UI_GOLD if sel else C_MUT)
		var cx := rr.position.x + 200.0
		var name: String = game.look_name(row)
		_text(Vector2(cx - 60, ry + 15.5), name, S_SM + 1, C_TXT, HORIZONTAL_ALIGNMENT_CENTER, 120)
		if row > 0 and row < 5:
			var pal: Array = cols[row]
			var swc: Color = pal[int(game.look[int(cidx[row])])]
			draw_circle(Vector2(rr.end.x - 46, ry + 12), 6.5, Color(0, 0, 0, 0.5))
			draw_circle(Vector2(rr.end.x - 46, ry + 12), 5.5, swc)
			draw_arc(Vector2(rr.end.x - 46, ry + 12), 6.5, 0.0, TAU, 20, Color(1, 1, 1, 0.35), 1.0, true)
		for side in 2:
			var bc := Vector2((cx - 74.0) if side == 0 else (cx + 74.0), ry + 12.0)
			_hit(Rect2(bc - Vector2(9, 9), Vector2(18, 18)), "look_prev" if side == 0 else "look_next", row)
			var on := _is_hover("look_prev" if side == 0 else "look_next", row)
			if on:
				_grad_rr(Rect2(bc - Vector2(8, 8), Vector2(16, 16)), 8.0, UI_GOLD, UI_GOLD2)
			else:
				_grad_rr(Rect2(bc - Vector2(8, 8), Vector2(16, 16)), 8.0, Color(1, 1, 1, 0.12), Color(1, 1, 1, 0.05))
				_rim_rr(Rect2(bc - Vector2(8, 8), Vector2(16, 16)), 8.0, Color(1, 1, 1, 0.15))
			var dir := -1.0 if side == 0 else 1.0
			draw_colored_polygon(PackedVector2Array([bc + Vector2(3 * dir, 0), bc + Vector2(-2 * dir, -3.5), bc + Vector2(-2 * dir, 3.5)]),
					Color("3a2208") if on else C_TXT)
	var okr := Rect2(lc.end.x - 96, lc.end.y - 26, 88, 19)
	_btn2(okr, "Fertig", true, "look_ok")
	_hint_row(r.position.x + r.size.x * 0.5, r.end.y - 11.0, [["W/S", "Zeile"], ["A/D", "ändern"], ["Enter", "fertig"], ["Q/R", "Reiter"]])


var _emote_tex: Texture2D
var _icon_cache: Dictionary = {}

## Animierte Sprite-Streifen: Pfad -> [Bildbreite, Bildhöhe, Anzahl, Ausschnitt]
const SPRITE_ICONS := {
	"factory/ofen": [64, 64, 7, Rect2(4, 4, 56, 58)],
	"factory/dampf": [151, 133, 7, Rect2(4, 0, 145, 133)],
	"dungeon/skeleton_idle": [96, 64, 6, Rect2(41, 24, 15, 16)],
	"dungeon/skgold_idle": [96, 64, 8, Rect2(34, 18, 34, 46)],
	"dungeon/goblin_idle": [96, 64, 8, Rect2(39, 23, 18, 16)],
	"dungeon/mimic_idle": [146, 146, 9, Rect2(56, 53, 43, 30)],
	"dungeon/kobold_idle": [148, 96, 6, Rect2(28, 30, 49, 60)],
	"dungeon/frostguard_idle": [192, 128, 6, Rect2(55, 18, 81, 92)],
	"cats/classic_idle": [32, 32, 7, Rect2(0, 8, 28, 22)],
	"horse/horse_brown_run": [64, 64, 6, Rect2(3, 29, 60, 34)],
	"dungeon/fish_idle": [32, 32, 4, Rect2(1, 6, 27, 20)],
	"sunnyside/tree_01_strip4": [32, 34, 4, Rect2(3, 0, 26, 34)],
}
## Erfolg -> Symbol. "s:" animierter Streifen, "t:" Einzelbild, sonst besondere Animation
const ACH_ICONS := {
	"mon10": "mon:skshield", "mon25": "mon:ghost", "monall": "mon:wizard", "bw1": "mon:eye", "bw2": "mon:maw", "bw3": "mon:imp",
	"bw4": "mon:wizard", "welt4": "crown", "portal10": "portal:10",
	"saat1": "grow", "ernte1": "crop:karotte", "ernte2": "crop:kuerbis", "ernte3": "crops",
	"holz": "s:sunnyside/tree_01_strip4", "stein": "swing:sunnyside/ui/pickaxe", "angel1": "t:ui2/res_fish",
	"angel2": "s:dungeon/fish_idle", "koch": "steam:food/05_apple_pie", "auftrag1": "t:ui2/pin", "auftrag2": "crown",
	"bau1": "t:town/house_red", "bau2": "t:town/house_purple", "werk1": "s:factory/ofen", "werk3": "s:factory/dampf",
	"veredler": "t:food/07_bread", "gruft1": "swing:ui3/rpg_torch", "gruft5": "t:ui3/rpg_chest", "schmied": "swing:ui3/rpg_hammer", "werkzeug": "swing:sunnyside/ui/hammer",
	"moebel": "t:interior/pl_sofa_red", "tiere": "s:cats/classic_idle", "pferd": "s:horse/horse_brown_run",
	"kills1": "s:dungeon/skeleton_idle", "kills2": "s:dungeon/skgold_idle", "boss1": "s:dungeon/goblin_idle",
	"boss2": "s:dungeon/frostguard_idle", "elite": "s:dungeon/kobold_idle", "mimic": "s:dungeon/mimic_idle",
	"tief5": "portal:5", "tief10": "portal:10", "tief25": "portal:25", "tief50": "portal:50", "tief100": "portal:100",
	"freund": "s:cats/classic_idle", "weltraum": "t:dungeon/alien3_idle", "waffen1": "weapons", "zauber": "t:magic/fire_ball_icon", "waffen2": "wp:11", "waffen3": "wp:40", "legende": "wp:43", "geraet1": "t:items/gad_sprinkler", "pilze10": "t:items/pz_steinpilz", "pilze30": "t:items/pz_kaiserling", "geraet2": "t:items/gad_ernter", "reich": "coin",
}


func _itex(path: String) -> Texture2D:
	if not _icon_cache.has(path):
		_icon_cache[path] = load("res://assets/%s.png" % path)
	return _icon_cache[path]


func _ach_tier(reward: int) -> int:
	if reward >= 500:
		return 3
	if reward >= 150:
		return 2
	if reward >= 60:
		return 1
	return 0


const TIER_COLS := [Color("c98a55"), Color("c8d2de"), Color("ffcc4d"), Color("9ff0ff")]
const TIER_NAMES := ["Bronze", "Silber", "Gold", "Platin"]


## Rundes, animiertes Abzeichen: Strahlen, Rand in Stufenfarbe, Fortschrittsring, Glanzstreifen
func _ach_badge(c: Vector2, rad: float, id: String, tier: int, done: bool, frac: float, phase: float) -> void:
	var tc: Color = TIER_COLS[tier]
	var tt := _t + phase
	if done:
		for k in 10:
			var ang := float(k) / 10.0 * TAU + tt * 0.5
			draw_line(c + Vector2.from_angle(ang) * rad * 0.9, c + Vector2.from_angle(ang) * rad * (1.35 + 0.1 * sin(tt * 3.0 + k)),
					Color(tc.r, tc.g, tc.b, 0.22), 2.0)
		draw_circle(c, rad * 1.18, Color(tc.r, tc.g, tc.b, 0.12 + 0.05 * sin(tt * 2.0)))
	# Grund: dunkler Verlauf
	draw_circle(c, rad, Color(0.07, 0.05, 0.05))
	draw_circle(c + Vector2(0, -rad * 0.15), rad * 0.82, Color(0.116, 0.127, 0.196) if done else (Color(0.24, 0.21, 0.32) if _bdark else Color(0.11, 0.09, 0.09)))
	if done:
		draw_circle(c + Vector2(0, -rad * 0.3), rad * 0.5, Color(tc.r, tc.g, tc.b, 0.13))
	# Symbol
	var ir := Rect2(c - Vector2(rad, rad) * 0.62, Vector2(rad, rad) * 1.24)
	_ach_icon(id, ir, done, tt)
	# Rand und Fortschritt
	draw_arc(c, rad, 0.0, TAU, 32, tc.darkened(0.45) if done else (Color(0.45, 0.4, 0.56) if _bdark else Color(0.181, 0.199, 0.296)), 2.0, true)
	if done:
		draw_arc(c, rad, -PI * 0.5, PI * 1.5, 32, tc, 1.4, true)
		# Glanzstreifen, der regelmäßig über das Abzeichen läuft
		var sw := fmod(tt * 0.5, 2.2)
		if sw < 1.0:
			var x0 := c.x - rad + sw * rad * 2.0
			for k in 3:
				var hx := x0 + float(k) * 1.5
				var dy := sqrt(maxf(0.0, rad * rad - (hx - c.x) * (hx - c.x))) * 0.85
				draw_line(Vector2(hx, c.y - dy), Vector2(hx - 3.0, c.y + dy), Color(1, 1, 1, 0.22 - float(k) * 0.06), 1.0)
		if int(tt * 2.0) % 5 == 0:
			var sp := c + Vector2.from_angle(tt * 1.7) * rad * 0.8
			draw_rect(Rect2(sp - Vector2(1, 1), Vector2(2, 2)), Color(1, 1, 0.9, 0.9))
	elif frac > 0.0:
		draw_arc(c, rad, -PI * 0.5, -PI * 0.5 + TAU * clampf(frac, 0.0, 1.0), 32, Color(C_ACC.r, C_ACC.g, C_ACC.b, 0.85), 1.4, true)


func _fit(tex: Texture2D, src: Rect2, r: Rect2, mod: Color, off: Vector2 = Vector2.ZERO, rot: float = 0.0) -> void:
	var k := minf(r.size.x / src.size.x, r.size.y / src.size.y)
	var d := src.size * k
	var pos := r.position + (r.size - d) * 0.5 + off
	if rot != 0.0:
		draw_set_transform(pos + d * 0.5, rot, Vector2.ONE)
		draw_texture_rect_region(tex, Rect2(-d * 0.5, d), src, mod)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	else:
		draw_texture_rect_region(tex, Rect2(pos, d), src, mod)


func _ach_icon(id: String, r: Rect2, done: bool, tt: float) -> void:
	var spec: String = ACH_ICONS.get(id, "")
	var mod := Color(1, 1, 1, 1) if done else Color(0.0, 0.0, 0.0, 0.55)
	var bob := Vector2(0, roundf(sin(tt * 2.5) * 1.0)) if done else Vector2.ZERO
	var kind := spec.get_slice(":", 0)
	var arg := spec.substr(kind.length() + 1)
	match kind:
		"s":
			var sd: Array = SPRITE_ICONS[arg]
			var fr := int(tt * 8.0) % int(sd[2]) if done else 0
			var cr: Rect2 = sd[3]
			_fit(_itex(arg), Rect2(cr.position + Vector2(fr * int(sd[0]), 0), cr.size), r, mod, bob)
		"t":
			var tx := _itex(arg)
			_fit(tx, Rect2(Vector2.ZERO, tx.get_size()), r, mod, bob)
		"swing":
			var tx2 := _itex(arg)
			_fit(tx2, Rect2(Vector2.ZERO, tx2.get_size()), r.grow(-1.0), mod, Vector2.ZERO, sin(tt * 4.0) * 0.5 if done else 0.0)
		"steam":
			var tx3 := _itex(arg)
			_fit(tx3, Rect2(Vector2.ZERO, tx3.get_size()), r, mod, bob)
			if done:
				for k in 3:
					var ph := fmod(tt * 0.8 + float(k) * 0.33, 1.0)
					draw_circle(r.get_center() + Vector2(-3.0 + k * 3.0 + sin(ph * 6.0), -r.size.y * 0.2 - ph * r.size.y * 0.35),
							1.0 + ph, Color(1, 1, 1, 0.5 * (1.0 - ph)))
		"crop":
			var ct: Texture2D = crop_icon(str(arg))
			_fit(ct, Rect2(Vector2.ZERO, ct.get_size()), r, mod, bob, sin(tt * 2.0) * 0.08 if done else 0.0)
		"grow":
			var gl: Array = game.crop_tex["karotte"]
			var st := int(tt * 1.5) % 5 if done else 0
			var gt: Texture2D = gl[st]
			_fit(gt, Rect2(Vector2.ZERO, gt.get_size()), r, mod)
		"crops":
			var keys := ["karotte", "kuerbis", "radieschen", "kartoffel"]
			var ck: String = keys[int(tt * 0.8) % keys.size()] if done else "kuerbis"
			if not game.crop_tex.has(ck):
				ck = "kuerbis"
			var ctl: Array = game.crop_tex[ck]
			var ct2: Texture2D = ctl[4]
			_fit(ct2, Rect2(Vector2.ZERO, ct2.get_size()), r, mod, bob)
		"crown":
			if _emote_tex == null:
				_emote_tex = load("res://assets/ui/emotes.png")
			var fr2 := int(tt * 4.0) % 3 if done else 0
			_fit(_emote_tex, Rect2((27 + fr2) * 32 + 6, 7 * 32 + 4, 20, 20), r, mod, bob)
		"portal":
			var c := r.get_center()
			var rr := r.size.x * 0.48
			for k in 3:
				var a0 := tt * (2.0 + k) + float(k) * 2.0
				draw_arc(c, rr * (1.0 - k * 0.25), a0, a0 + 4.2, 16,
						Color(0.75, 0.4, 1.0, 0.9 - k * 0.2) if done else Color(0.3, 0.25, 0.35, 0.8), 1.5, true)
			_text(Vector2(r.position.x - 4, c.y + 3.5), arg, S_XS if arg.length() < 3 else S_XS - 1, C_TXT if done else C_MUT,
					HORIZONTAL_ALIGNMENT_CENTER, r.size.x + 8)
		"weapons":
			var wi := int(tt * 1.5) % 12 if done else 0
			var wt: Texture2D = game.dungeon.wp_tex[wi]
			_fit(wt, Rect2(Vector2.ZERO, wt.get_size()), r, mod, bob)
		"wp":
			var wt2: Texture2D = game.dungeon.wp_tex[int(arg)]
			_fit(wt2, Rect2(Vector2.ZERO, wt2.get_size()), r, mod, bob, sin(tt * 1.5) * 0.15 if done else 0.0)
		"mon":
			var mt := _mon_tex(arg)
			_fit(mt, Rect2(Vector2.ZERO, mt.get_size()), r, mod, bob)
		"coin":
			var cf := int(tt * 8.0) % 4 if done else 0
			var cnt := _itex("ui2/coin_%d" % cf)
			_fit(cnt, Rect2(Vector2.ZERO, cnt.get_size()), r.grow(-3.0), mod, bob)


func _draw_achievements() -> void:
	var base := _draw_book_base("")
	var pl: Rect2 = base[0]
	var pr: Rect2 = base[1]
	var list: Array = game.ACHIEVEMENTS
	var done := 0
	for a in list:
		if game.ach_done.has(a[0]):
			done += 1
	var per_page := 15
	var spreads := ceili(float(list.size()) / float(per_page * 2))
	game.ach_page = clampi(game.ach_page, 0, spreads - 1)
	_text(Vector2(pl.position.x + 20, pl.position.y + 28), "Erfolge", S_LG + 2, BK_TITLE)
	_ornament(Vector2(pl.position.x + 20, pl.position.y + 37), pl.size.x - 40.0)
	# Gesamtfortschritt oben auf der rechten Seite
	var pw := pr.size.x - 40.0
	_text(Vector2(pr.position.x + 20, pr.position.y + 22), "%d von %d geschafft" % [done, list.size()], S_SM, BK_INK)
	draw_rect(Rect2(pr.position.x + 20, pr.position.y + 28, pw, 5), Color(1, 1, 1, 0.1) if _bdark else Color(0.25, 0.3, 0.55, 0.25))
	draw_rect(Rect2(pr.position.x + 20, pr.position.y + 28, pw * float(done) / float(list.size()), 5), BK_ORN)
	var cols := 3
	var cw := (pl.size.x - 30.0) / float(cols)
	var ch := 43.0
	var sel := -1
	var sel_cell := Rect2()
	for side in 2:
		var pg := pl if side == 0 else pr
		for k in per_page:
			var i: int = game.ach_page * per_page * 2 + side * per_page + k
			if i >= list.size():
				break
			var a: Array = list[i]
			var cx := pg.position.x + 15.0 + float(k % cols) * cw
			var cy := pg.position.y + 46.0 + float(k / cols) * ch
			var cell := Rect2(cx + 1, cy, cw - 2, ch - 2)
			var ok: bool = game.ach_done.has(a[0])
			var hv := _is_hover("ach", i)
			_hit(cell, "ach", i)
			if hv:
				sel = i
				sel_cell = cell
				_dsb(_gbox("g_sel", Color(0.85, 0.55, 0.2, 0.16), Color(0.72, 0.42, 0.14, 0.75), 4, 0), cell)
			var v: int = mini(game.ach_value(str(a[3])), int(a[4]))
			var tier := _ach_tier(int(a[5]))
			_ach_badge(Vector2(cx + cw * 0.5, cy + 14.0), 11.0 if not hv else 12.0, str(a[0]), tier, ok, float(v) / float(a[4]), float(i) * 0.37)
			var alines: Array = _wrap(str(a[1]), cw, S_XS)
			for ali in mini(alines.size(), 2):
				_text(Vector2(cx, cy + 32.0 + float(ali) * 8.0), str(alines[ali]), S_XS, BK_TITLE if ok else BK_MUT, HORIZONTAL_ALIGNMENT_CENTER, cw)
	# Seitenzahlen und Blätter-Pfeile
	for side in 2:
		var pg2 := pl if side == 0 else pr
		_text(Vector2(pg2.position.x, pg2.end.y - 22.0), "- %d -" % (game.ach_page * 2 + 1 + side), S_XS, BK_MUT, HORIZONTAL_ALIGNMENT_CENTER, pg2.size.x)
		var ac := Vector2(pg2.position.x + 22.0, pg2.end.y - 25.0) if side == 0 else Vector2(pg2.end.x - 22.0, pg2.end.y - 25.0)
		var hk := "aprev" if side == 0 else "anext"
		var enabled: bool = (side == 0 and game.ach_page > 0) or (side == 1 and game.ach_page < spreads - 1)
		if enabled:
			_hit(Rect2(ac - Vector2(11, 11), Vector2(22, 22)), hk)
		var hv2: bool = _is_hover(hk, 0) and enabled
		draw_circle(ac, 8.0, BK_TITLE if hv2 else (Color(1, 1, 1, 0.1 if enabled else 0.04) if _bdark else Color(0.55, 0.35, 0.18, 0.25 if enabled else 0.1)))
		var dr := -1.0 if side == 0 else 1.0
		draw_colored_polygon(PackedVector2Array([ac + Vector2(3 * dr, 0), ac + Vector2(-2 * dr, -3.5), ac + Vector2(-2 * dr, 3.5)]),
				Color(1, 1, 1) if hv2 else (BK_INK if enabled else BK_MUT))
	# Infofeld zum Abzeichen unter dem Mauszeiger
	if sel >= 0:
		var sa: Array = list[sel]
		var sv: int = mini(game.ach_value(str(sa[3])), int(sa[4]))
		var st := _ach_tier(int(sa[5]))
		var sok: bool = game.ach_done.has(sa[0])
		var tw := 190.0
		var tr := Rect2(clampf(sel_cell.get_center().x - tw * 0.5, 100.0, VW - tw - 100.0), sel_cell.end.y + 2.0, tw, 38.0)
		if tr.end.y > VH - 10.0:
			tr.position.y = sel_cell.position.y - tr.size.y - 2.0
		_dsb(_gbox("g_tip", Color(0.1, 0.12, 0.24, 0.96), Color(0.8, 0.62, 0.25, 0.9), 4, 4), tr)
		_text(Vector2(tr.position.x + 8, tr.position.y + 12), str(sa[1]), S_SM, Color("ffd166"))
		_text(Vector2(tr.position.x + 8, tr.position.y + 23), str(sa[2]), S_XS, Color("f4f7ff"))
		var right := "%s  ·  %s" % [TIER_NAMES[st], ("geschafft" if sok else "%d / %d" % [sv, int(sa[4])])]
		if int(sa[5]) > 0:
			right += "  ·  +%d Münzen" % int(sa[5])
		_text(Vector2(tr.position.x + 8, tr.position.y + 33), right, S_XS, TIER_COLS[st])
	_hint_row(VW * 0.5, VH - 6.0, [["A/D", "umblättern"], ["Maus", "Abzeichen ansehen"], ["Esc", "zurück"]])


## Kleine Meldung oben, wenn ein Erfolg freigeschaltet wird
func _draw_ach_toast() -> void:
	if game.ach_pop.is_empty():
		return
	var ap: Dictionary = game.ach_pop[0]
	var at: float = ap["t"]
	var a := clampf(at / 0.25, 0.0, 1.0) * clampf((4.0 - at) / 0.4, 0.0, 1.0)
	var slide := (1.0 - _ease(clampf(at / 0.35, 0.0, 1.0))) * -30.0
	var w := 212.0
	var r := Rect2((VW - w) * 0.5, 40.0 + slide, w, 34.0)
	var tier := _ach_tier(int(ap["reward"]))
	var tc: Color = TIER_COLS[tier]
	_fancy(r, tc, a, at / 0.8)
	# Glanzpunkte um das Abzeichen
	for k in 5:
		var ph := fmod(at * 0.9 + float(k) * 0.2, 1.0)
		var sp := r.position + Vector2(18, 17) + Vector2.from_angle(float(k) * 1.26 + at) * (14.0 + ph * 6.0)
		var s2 := sin(ph * PI)
		draw_rect(Rect2(sp, Vector2(1, 1) * (1.0 + s2)), Color(tc.r, tc.g, tc.b, 0.8 * s2 * a))
	_ach_badge(r.position + Vector2(18, 16), 11.0, str(ap.get("id", "")), tier, true, 1.0, 0.0)
	_text(Vector2(r.position.x + 36, r.position.y + 12), "Erfolg · %s" % TIER_NAMES[tier], S_XS, Color(tc.r, tc.g, tc.b, a))
	_text(Vector2(r.position.x + 36, r.position.y + 24), str(ap["name"]), S_SM, Color(C_TXT.r, C_TXT.g, C_TXT.b, a))
	if int(ap["reward"]) > 0:
		_text(Vector2(r.end.x - 52, r.position.y + 24), "+%d" % int(ap["reward"]), S_XS + 1, Color(C_GOOD.r, C_GOOD.g, C_GOOD.b, a),
				HORIZONTAL_ALIGNMENT_RIGHT, 44)


## Startbildschirm: Hof im Hintergrund, schwingendes Logo, Glas-Knöpfe
func _draw_title() -> void:
	var tt: float = game.title_t
	var a := clampf(tt / 1.2, 0.0, 1.0)
	_title_atmo(tt, a)
	if game.title_page == "slots":
		draw_rect(Rect2(0, 0, VW, VH), Color(0.02, 0.03, 0.07, 0.25))
		_light = false
		_draw_slots(tt)
		_light = false
		return
	# Logo (tools/make_logo.py): eigenes Sprite mit weicher Filterung, schwebt leicht
	_logo_node()
	var lw := 300.0
	var lh := lw * float(_logo.texture.get_height()) / float(_logo.texture.get_width())
	var bob := sin(tt * 1.6) * 2.0
	var sc := 0.9 + 0.1 * _ease(a) + sin(tt * 1.1) * 0.006
	_logo.visible = true
	_logo.modulate = Color(1, 1, 1, clampf(tt / 0.5, 0.0, 1.0))
	_logo.size = Vector2(lw, lh) * sc
	_logo.position = Vector2(VW * 0.5 - lw * sc * 0.5, 14.0 + bob + (1.0 - _ease(a)) * -30.0)
	# Glanz-Funkeln um das Logo
	for k in 8:
		var ph := fmod(tt * 0.5 + k * 0.125, 1.0)
		var sp := Vector2(VW * 0.5 - 140.0 + fmod(k * 71.0, 280.0), 20.0 + fmod(k * 37.0, 100.0))
		var s2 := sin(ph * PI)
		draw_rect(Rect2(sp - Vector2(1, 1) * s2, Vector2(2, 2) * s2 + Vector2(1, 1)), Color(1, 1, 0.85, 0.85 * s2 * a))
	_light = true
	var y0 := 14.0 + lh + 4.0
	var sub := "Hof, Tiere, Stadt und die Uralte Gruft"
	var sw := _tw(sub, S_SM) + 30.0
	var rb := Rect2(VW * 0.5 - sw * 0.5, y0 - 2.0, sw, 15.0)
	if a > 0.6:
		_light = false
		_grad_rr(Rect2(rb.position + Vector2(0, 2), rb.size), 7.5, Color(0, 0, 0, 0.35), Color(0, 0, 0, 0.35))
		_grad_rr(rb, 7.5, Color(0.17, 0.12, 0.26, 0.92), Color(0.09, 0.06, 0.14, 0.92))
		_rim_rr(rb, 7.5, Color(1.0, 0.8, 0.45, 0.6))
		_text(Vector2(0, y0 + 9.0), sub, S_SM, UI_GOLD, HORIZONTAL_ALIGNMENT_CENTER, VW)
		_light = true
	# Knöpfe als Papier-Schilder
	var items: Array = game.title_items()
	var by := 178.0
	for i in items.size():
		var it: Array = items[i]
		var d := clampf((tt - 0.4 - i * 0.12) / 0.4, 0.0, 1.0)
		var slide := (1.0 - _ease(d)) * 30.0
		var r := Rect2(VW * 0.5 - 100.0, by + i * 34.0 + slide, 200.0, 27.0)
		var sel: bool = i == game.title_sel
		_hit(r, "title", i)
		_title_btn(r, sel or _is_hover("title", i), d, str(it[1]), i)
	_light = false
	# Fußzeile
	_hint_row(VW * 0.5, VH - 12.0, [["W/S", "wählen"], ["E", "bestätigen"], ["Maus", "klicken"]])
	_text(Vector2(VW - 90, VH - 8), "v" + str(ProjectSettings.get_setting("application/config/version", "")), S_XS, Color(1, 1, 1, 0.5),
			HORIZONTAL_ALIGNMENT_RIGHT, 84)


var _logo: TextureRect = null


func _logo_node() -> void:
	if _logo == null:
		_logo = TextureRect.new()
		_logo.texture = load("res://assets/ui/logo.png")
		_logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_logo.stretch_mode = TextureRect.STRETCH_SCALE
		_logo.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		_logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_logo)


## Stimmung auf dem Titelbild: warme Vignette, Lichtstrahlen, treibende Blätter und Blüten
func _title_atmo(tt: float, a: float) -> void:
	for k in 10:
		var e := float(k) / 10.0
		var al := 0.05 * (1.0 - e)
		draw_rect(Rect2(0, 0, VW, 6.0 + k * 6.0), Color(0.05, 0.03, 0.02, al))
		draw_rect(Rect2(0, VH - 6.0 - k * 6.0, VW, 6.0 + k * 6.0), Color(0.05, 0.03, 0.02, al))
		draw_rect(Rect2(0, 0, 8.0 + k * 9.0, VH), Color(0.05, 0.03, 0.02, al))
		draw_rect(Rect2(VW - 8.0 - k * 9.0, 0, 8.0 + k * 9.0, VH), Color(0.05, 0.03, 0.02, al))
	for k in 4:
		var x0 := 60.0 + k * 150.0 + sin(tt * 0.2 + k) * 10.0
		draw_colored_polygon(PackedVector2Array([Vector2(x0, -10), Vector2(x0 + 40, -10), Vector2(x0 - 60, VH), Vector2(x0 - 120, VH)]),
				Color(1.0, 0.95, 0.75, 0.035 * a))
	var cols := [Color(1.0, 0.75, 0.85), Color(0.95, 0.9, 0.5), Color(0.6, 0.85, 0.45), Color(1, 1, 1)]
	for k in 26:
		var ph := fmod(tt * (0.05 + float(k % 5) * 0.012) + float(k) * 0.137, 1.0)
		var px := fmod(float(k) * 97.0 + ph * 160.0, VW + 40.0) - 20.0
		var py := ph * (VH + 20.0) - 10.0
		var sw := sin(tt * 2.0 + k) * 3.0
		var c: Color = cols[k % cols.size()]
		draw_rect(Rect2(px + sw, py, 2, 1 + (k % 2)), Color(c.r, c.g, c.b, 0.75 * a))


## Bucheinband ohne Ecken-Beschläge: blaues Leinen, abgerundet, dunkle Kante und feine Goldlinie
func _cover(r: Rect2, a: float = 1.0) -> void:
	# Ledereinband: dunkles Rotbraun mit Verlauf, Prägerand, Steppnaht und goldenen Eckbeschlägen
	_grad_rr(r, 10.0, Color(0.42, 0.17, 0.12, a), Color(0.24, 0.09, 0.07, a))
	_rim_rr(r, 10.0, Color(0.1, 0.03, 0.02, 0.9 * a), 0.4)
	for k in 3:
		draw_circle(r.position + Vector2(r.size.x * 0.3, 20), 120.0 - k * 30.0, Color(1.0, 0.7, 0.45, 0.015 * a))
	var st := r.grow(-5.0)
	var per := (st.size.x + st.size.y) * 2.0
	var n := int(per / 6.0)
	for i in n:
		var d := float(i) * 6.0
		var p0 := st.position
		if d < st.size.x:
			p0 += Vector2(d, 0)
		elif d < st.size.x + st.size.y:
			p0 += Vector2(st.size.x, d - st.size.x)
		elif d < st.size.x * 2.0 + st.size.y:
			p0 += Vector2(st.size.x - (d - st.size.x - st.size.y), st.size.y)
		else:
			p0 += Vector2(0, st.size.y - (d - st.size.x * 2.0 - st.size.y))
		draw_rect(Rect2(p0 - Vector2(1, 0.5), Vector2(2.5, 1)), Color(0.95, 0.75, 0.45, 0.45 * a))
	_rim_rr(r.grow(-3.0), 8.0, Color(0.85, 0.62, 0.3, 0.55 * a), 0.4)
	draw_line(Vector2(r.position.x + 12, r.position.y + 1.5), Vector2(r.end.x - 12, r.position.y + 1.5), Color(1, 0.85, 0.7, 0.2 * a), 1.0)
	for cp in [[r.position, Vector2(1, 1)], [Vector2(r.end.x, r.position.y), Vector2(-1, 1)], [Vector2(r.position.x, r.end.y), Vector2(1, -1)], [r.end, Vector2(-1, -1)]]:
		var c: Vector2 = cp[0]
		var dv: Vector2 = cp[1]
		var tri := PackedVector2Array([c + Vector2(2, 2) * dv, c + Vector2(16, 2) * dv, c + Vector2(2, 16) * dv])
		draw_colored_polygon(tri, Color(0.85, 0.66, 0.32, a))
		draw_polyline(PackedVector2Array([c + Vector2(16, 2) * dv, c + Vector2(2, 16) * dv]), Color(0.55, 0.38, 0.15, a), 1.0, true)
		draw_circle(c + Vector2(6, 6) * dv, 1.6, Color(1.0, 0.92, 0.65, a))


## Papierkarte im Buch-Stil (Einband + Seite)
func _paper_card(r: Rect2, a: float = 1.0) -> void:
	for k in 5:
		draw_rect(r.grow(float(k) * 2.0 + 1.0), Color(0, 0, 0, 0.07 * a))
	_cover(r, a)
	draw_texture_rect(_bk("page_r"), r.grow(-7.0), false, Color(1, 1, 1, a))


## Knopf auf Papier: helle Plakette, ausgewählt mit blauem Rahmen, Blatt-Symbol und Glanz
func _paper_button(r: Rect2, sel: bool, a: float, label: String) -> void:
	_tb_frame(r, sel, a)
	if sel:
		var ar := _tbtex("IconArrow01a")
		draw_texture_rect(ar, Rect2(r.position.x + 8, r.position.y + r.size.y * 0.5 - 4.5, 11, 9), false, Color(1, 1, 1, a))
		var sw := fmod(_t * 0.8, 1.6)
		if sw < 1.0:
			var sx := r.position.x + sw * r.size.x
			draw_colored_polygon(PackedVector2Array([Vector2(sx, r.position.y + 2), Vector2(sx + 10, r.position.y + 2),
					Vector2(sx + 2, r.end.y - 2), Vector2(sx - 8, r.end.y - 2)]), Color(1, 1, 1, 0.18))
	_text(Vector2(r.position.x, r.position.y + r.size.y * 0.5 + 4.5), label, S_MD, Color(0.36, 0.2, 0.1, a) if sel else Color(BK_INK.r, BK_INK.g, BK_INK.b, a),
			HORIZONTAL_ALIGNMENT_CENTER, r.size.x)

func _glow_button(r: Rect2, sel: bool, a: float, label: String, i: int) -> void:
	_box(r, "btn_a" if sel else "panel")
	if sel:
		var gl := 0.5 + 0.5 * sin(_t * 4.0)
		for k in 3:
			draw_rect(r.grow(1.0 + k), Color(1.0, 0.8, 0.45, (0.18 - k * 0.05) * (0.6 + 0.4 * gl)), false, 1.0)
		draw_rect(Rect2(r.position.x + 4, r.position.y + 5, 2, r.size.y - 10), C_ACC)
		_edge_runner(r, 1.4, Color(1.0, 0.9, 0.62, 0.9))
		# Glanzstreifen läuft über den Knopf
		var sw := fmod(_t * 0.8 + i * 0.3, 1.6)
		if sw < 1.0:
			var sx := r.position.x + sw * r.size.x
			draw_colored_polygon(PackedVector2Array([Vector2(sx, r.position.y + 2), Vector2(sx + 10, r.position.y + 2),
					Vector2(sx + 2, r.end.y - 2), Vector2(sx - 8, r.end.y - 2)]), Color(1, 1, 1, 0.08))
	var tc := C_ACC if sel else C_TXT
	_text(Vector2(r.position.x + 16 + (3.0 if sel else 0.0), r.position.y + r.size.y * 0.5 + 4.5), label, S_MD, Color(tc.r, tc.g, tc.b, a))


## Ein kleiner Lichtpunkt, der den Rand eines Rechtecks entlangläuft
func _edge_runner(r: Rect2, speed: float, col: Color) -> void:
	var per := 2.0 * (r.size.x + r.size.y)
	for k in 6:
		var d := fmod(_t * speed * 120.0 - k * 3.0, per)
		var p: Vector2
		if d < r.size.x:
			p = Vector2(r.position.x + d, r.position.y)
		elif d < r.size.x + r.size.y:
			p = Vector2(r.end.x, r.position.y + d - r.size.x)
		elif d < 2.0 * r.size.x + r.size.y:
			p = Vector2(r.end.x - (d - r.size.x - r.size.y), r.end.y)
		else:
			p = Vector2(r.position.x, r.end.y - (d - 2.0 * r.size.x - r.size.y))
		var al := col.a * (1.0 - k / 6.0)
		draw_rect(Rect2(p - Vector2(1, 1), Vector2(2, 2)), Color(col.r, col.g, col.b, al))
		if k == 0:
			draw_circle(p, 4.0, Color(col.r, col.g, col.b, 0.18))


const SEASON_NAMES := ["Frühling", "Sommer", "Herbst", "Winter"]
const SEASON_COLS := [Color("9be37a"), Color("ffd166"), Color("ff9f5a"), Color("a8d8ff")]
var _slot_tex: Dictionary = {}


func _draw_slots(tt: float) -> void:
	var st: float = game.slot_t
	var hr := Rect2(VW * 0.5 - 110, 44, 220, 30)
	_grad_rr(Rect2(hr.position + Vector2(0, 3), hr.size), 12.0, Color(0, 0, 0, 0.4), Color(0, 0, 0, 0.4))
	_grad_rr(hr, 12.0, Color(0.18, 0.13, 0.27, 0.94), Color(0.09, 0.06, 0.14, 0.94))
	_rim_rr(hr, 12.0, UI_RIM)
	_text(Vector2(0, 65), "Mit welchem Spielstand?" if game.open_coop else "Speicherplatz wählen", S_LG + 2, UI_GOLD, HORIZONTAL_ALIGNMENT_CENTER, VW)
	var cw := 170.0
	var gap := 14.0
	var x0 := (VW - (cw * 3.0 + gap * 2.0)) * 0.5
	for n in game.SLOTS:
		var info: Dictionary = game.slot_info(n + 1)
		var d := _ease(clampf((st - n * 0.1) / 0.45, 0.0, 1.0))
		var sel: bool = game.title_sel == n
		var lift := -4.0 if sel else 0.0
		var r := Rect2(x0 + n * (cw + gap), 84.0 + (1.0 - d) * 40.0 + lift, cw, 196.0)
		_hit(r, "title", n)
		for k in 4:
			var gsh := r.grow(2.0 + k * 2.0)
			gsh.position.y += 4.0
			_dsb(_gbox("slt_sh", Color(0, 0, 0, 0.08), Color(0, 0, 0, 0), 14, 0), gsh)
		_grad_rr(r, 12.0, Color(UI_TOP.r, UI_TOP.g, UI_TOP.b, 0.95), Color(UI_BOT.r, UI_BOT.g, UI_BOT.b, 0.96))
		_rim_rr(r, 12.0, UI_GOLD if sel else Color(1.0, 0.8, 0.45, 0.4), 1.5 if sel else 1.0)
		if sel:
			var gl := 0.5 + 0.5 * sin(_t * 3.0)
			for k in 3:
				_rim_rr(r.grow(1.5 + k * 1.2), 13.0 + k, Color(1.0, 0.8, 0.45, (0.22 - k * 0.06) * (0.6 + 0.4 * gl)))
		_text(Vector2(r.position.x, r.position.y + 22), "Platz %d" % (n + 1), S_SM, C_MUT, HORIZONTAL_ALIGNMENT_CENTER, r.size.x)
		var c := Vector2(r.position.x + r.size.x * 0.5, r.position.y + 66)
		if info.is_empty():
			# leer: pulsierendes Plus
			var pl := 0.8 + 0.2 * sin(_t * 3.0 + n)
			draw_arc(c, 22.0 * pl, 0.0, TAU, 32, Color(1.0, 0.8, 0.45, 0.7), 1.5, true)
			draw_rect(Rect2(c.x - 8, c.y - 1, 16, 2), UI_GOLD)
			draw_rect(Rect2(c.x - 1, c.y - 8, 2, 16), UI_GOLD)
			_text(Vector2(r.position.x, r.position.y + 112), "Neues Spiel", S_MD, C_ACC if sel else C_TXT, HORIZONTAL_ALIGNMENT_CENTER, r.size.x)
			_text(Vector2(r.position.x, r.position.y + 128), "freier Platz", S_XS, C_MUT, HORIZONTAL_ALIGNMENT_CENTER, r.size.x)
			continue
		if info.has("broken"):
			_text(Vector2(r.position.x, r.position.y + 112), "Spielstand defekt", S_SM, C_BAD, HORIZONTAL_ALIGNMENT_CENTER, r.size.x)
			continue
		# Spielfigur im Kreis
		var se: int = info["season"]
		var sc: Color = SEASON_COLS[se]
		draw_circle(c, 26.0, Color(sc.r, sc.g, sc.b, 0.12))
		draw_arc(c, 26.0, 0.0, TAU, 36, Color(sc.r, sc.g, sc.b, 0.7), 1.5, true)
		var hair: String = info["hair"]
		if not _slot_tex.has(hair):
			_slot_tex[hair] = load("res://assets/sunnyside/hd/player_%s_idle.png" % hair)
		var fr := int(_t * 6.0 + n) % 9
		draw_texture_rect_region(_slot_tex[hair], Rect2(c - Vector2(48, 40) * 1.5 + Vector2(0, 8), Vector2(96, 64) * 1.5), Rect2(fr * 192, 0, 192, 128))
		_text(Vector2(r.position.x, r.position.y + 112), "%s %d · Jahr %d" % [SEASON_NAMES[se], int(info["dis"]), int(info["year"])],
				S_SM + 1, sc, HORIZONTAL_ALIGNMENT_CENTER, r.size.x)
		var lines := [["Münzen", str(info["coins"])], ["Tiefste Ebene", str(info["depth"])], ["Haustiere", str(info["pets"])],
			["Erfolge", str(info["ach"])]]
		for li in lines.size():
			var ly := r.position.y + 130 + li * 11
			_text(Vector2(r.position.x + 18, ly), str(lines[li][0]), S_XS, C_MUT)
			_text(Vector2(r.end.x - 78, ly), str(lines[li][1]), S_XS, C_TXT, HORIZONTAL_ALIGNMENT_RIGHT, 60)
		var tm: int = info["time"]
		if tm > 0:
			var dt := Time.get_datetime_dict_from_unix_time(tm + int(Time.get_time_zone_from_system().get("bias", 0)) * 60)
			_text(Vector2(r.position.x, r.end.y - 22), "Gespeichert %02d.%02d. %02d:%02d" % [dt["day"], dt["month"], dt["hour"], dt["minute"]],
					S_XS - 1, Color(C_MUT.r, C_MUT.g, C_MUT.b, 0.7), HORIZONTAL_ALIGNMENT_CENTER, r.size.x)
		# Löschen-Knopf
		var dr := Rect2(r.end.x - 24, r.position.y + 8, 16, 16)
		_hit(dr, "tdel", n)
		var conf: bool = game.slot_del == n
		var dh := _is_hover("tdel", n)
		draw_texture_rect(_u3("ring_h" if dh or conf else "ring"), dr, false, Color(1, 0.5, 0.55, 1.0) if conf else Color(1, 1, 1, 0.8))
		draw_line(dr.get_center() + Vector2(-3, -3), dr.get_center() + Vector2(3, 3), C_TXT, 1.2)
		draw_line(dr.get_center() + Vector2(3, -3), dr.get_center() + Vector2(-3, 3), C_TXT, 1.2)
		if conf:
			_text(Vector2(r.position.x, r.end.y - 8), "Nochmal klicken = löschen", S_XS, C_BAD, HORIZONTAL_ALIGNMENT_CENTER, r.size.x)
		elif sel:
			_text(Vector2(r.position.x, r.end.y - 8), "Klick zum Spielen", S_XS, C_ACC, HORIZONTAL_ALIGNMENT_CENTER, r.size.x)
	var br := Rect2(VW * 0.5 - 60, VH - 58, 120, 22)
	_hit(br, "title", game.SLOTS)
	_title_btn(br, game.title_sel == game.SLOTS or _is_hover("title", game.SLOTS), 1.0, "Zurück", 9)
	_hint_row(VW * 0.5, VH - 12.0, [["A/D", "wählen"], ["E", "spielen"], ["X", "löschen"], ["Esc", "zurück"]])


func _draw_credits() -> void:
	var r := Rect2(120, 40, 400, 280)
	_page(r, "Credits")
	var top := r.position.y + 40.0
	var bot := r.end.y - 24.0
	var lines: Array = []
	for line in game.CREDIT_LINES:
		lines.append(str(line))
	while not lines.is_empty() and lines[0] == "":
		lines.pop_front()
	var total := 0.0
	for s0 in lines:
		total += 13.0 if s0 != "" else 5.0
	var span: float = maxf(0.0, total - (bot - top))
	# Läuft langsam durch, wenn nicht alles auf die Seite passt
	var cyc: float = span / 14.0 + 6.0
	var ph: float = fmod(game.anim_t, cyc)
	var off: float = clampf((ph - 2.0) * 14.0, 0.0, span)
	var y := top - off
	for s1 in lines:
		var head: bool = s1.contains(" - ") or s1.begins_with("Godot") or s1.begins_with("Schrift")
		if y > top - 6.0 and y < bot + 4.0:
			var fa: float = clampf(minf(y - (top - 6.0), bot + 4.0 - y) / 10.0, 0.0, 1.0)
			var c0: Color = C_ACC if head else C_MUT
			_text(Vector2(r.position.x, y), s1, S_XS, Color(c0.r, c0.g, c0.b, fa), HORIZONTAL_ALIGNMENT_CENTER, r.size.x)
		y += 13.0 if s1 != "" else 5.0
	_footer(r, "Esc zurück")



# ---------------------------------------------------------------- Gebiets-Banner

var _banner := {}


## Großer Gebietsname in der Bildmitte (blendet sanft ein und aus)
func area_banner(title: String, sub: String) -> void:
	_banner = {"title": title, "sub": sub, "t": 0.0}


func _draw_area_banner() -> void:
	if _banner.is_empty():
		return
	_banner["t"] = float(_banner["t"]) + get_process_delta_time()
	var t: float = _banner["t"]
	if t > 3.4:
		_banner = {}
		return
	var a := clampf(t / 0.4, 0.0, 1.0) * clampf((3.4 - t) / 0.7, 0.0, 1.0)
	var title: String = _banner["title"]
	var sub: String = _banner["sub"]
	var y := 134.0 - (1.0 - _ease(clampf(t / 0.5, 0.0, 1.0))) * 8.0
	var tw := _tw(title, S_LG + 6) + 60.0
	var r := Rect2((VW - tw) * 0.5, y - 20.0, tw, 34.0)
	draw_rect(r, Color(0.04, 0.04, 0.07, 0.5 * a))
	for e in 8:
		var ea := 0.5 * a * (1.0 - float(e) / 8.0)
		draw_rect(Rect2(r.position.x - 8.0 * (e + 1), r.position.y, 8.0, r.size.y), Color(0.04, 0.04, 0.07, ea * 0.35))
		draw_rect(Rect2(r.end.x + 8.0 * e, r.position.y, 8.0, r.size.y), Color(0.04, 0.04, 0.07, ea * 0.35))
	var gold := Color(1.0, 0.82, 0.45, a)
	draw_rect(Rect2(r.position.x + 10, r.position.y + 2, r.size.x - 20, 1), Color(gold.r, gold.g, gold.b, 0.6 * a))
	draw_rect(Rect2(r.position.x + 10, r.end.y - 3, r.size.x - 20, 1), Color(gold.r, gold.g, gold.b, 0.6 * a))
	_text(Vector2(0, y + 1.0), title, S_LG + 6, Color(0, 0, 0, 0.6 * a), HORIZONTAL_ALIGNMENT_CENTER, VW)
	_text(Vector2(0, y), title, S_LG + 6, Color(1.0, 0.95, 0.82, a), HORIZONTAL_ALIGNMENT_CENTER, VW)
	_text(Vector2(0, y + 11.0), sub, S_XS, gold, HORIZONTAL_ALIGNMENT_CENTER, VW)



# ---------------------------------------------------------------- Feld-Info

var _cc_a := 0.0
var _cc_i := -1
var _cc_hov := -1
var _cc_wait := 0.0


## Kleine Karte über dem Beet unter dem Mauszeiger: Name, Wachstum, ob gegossen
func _draw_crop_card() -> void:
	var show := false
	var i := -1
	if game.area == "farm" and not game.indoor and not game.menu_open and game.dlg.is_empty() and not game.title_open and not game.build_open:
		var mw: Vector2 = game.get_global_mouse_position()
		var tx := floori(mw.x / 16.0)
		var ty := floori(mw.y / 16.0)
		if tx >= 0 and ty >= 0 and tx < game.W and ty < game.H:
			i = ty * game.W + tx
			var st: int = game.tiles[i]
			show = (st == game.S_PLANTED or st == game.S_GROWN) and str(game.crop_type[i]) != ""
	if show and i != _cc_hov:
		_cc_hov = i
		_cc_wait = 0.0
	if not show:
		_cc_hov = -1
	_cc_wait += _dt
	if show and (_cc_wait > 0.35 or _cc_a > 0.5):
		_cc_i = i
	else:
		show = false
	_cc_a = move_toward(_cc_a, 1.0 if show else 0.0, _dt * 8.0)
	if _cc_a <= 0.0 or _cc_i < 0:
		return
	i = _cc_i
	var key: String = str(game.crop_type[i])
	if not game.CROPS.has(key):
		return
	var info: Dictionary = game.CROPS[key]
	var grown: bool = game.tiles[i] == game.S_GROWN
	var prog := 1.0 if grown else clampf(float(game.growth[i]) / float(info["grow"]), 0.0, 1.0)
	var wat: bool = bool(game.watered[i])
	var wc := Vector2((i % game.W) * 16 + 8, int(i / game.W) * 16)
	var sp: Vector2 = game.get_viewport().get_canvas_transform() * wc
	var title := str(info["name"])
	var sub := "Reif - ernten!" if grown else ("wächst · %d %%" % int(prog * 100.0) if wat else "Durstig - bitte gießen")
	if game.fert.has(i) and not grown:
		sub += " · gedüngt"
	var w := maxf(_tw(title, S_SM), _tw(sub, S_XS)) + 16.0
	var r := Rect2(roundf(sp.x - w * 0.5), roundf(sp.y - 40.0 - (1.0 - _cc_a) * 4.0), w, 28.0)
	r.position.x = clampf(r.position.x, 4.0, VW - w - 4.0)
	r.position.y = maxf(r.position.y, 40.0)
	var a := _cc_a
	draw_rect(r.grow(1.0), Color(0, 0, 0, 0.25 * a))
	_dsb(_sbf("hbf_crop", Color(0.05, 0.05, 0.08, 0.78), Color(1.0, 0.8, 0.45, 0.4), 6, Color(0, 0, 0, 0.3), 3), r)
	if a < 1.0:
		draw_rect(r, Color(0, 0, 0, 0.0))
	_text(Vector2(r.position.x, r.position.y + 10.0), title, S_SM, Color(1.0, 0.95, 0.82, a), HORIZONTAL_ALIGNMENT_CENTER, w)
	var bar := Rect2(r.position.x + 8.0, r.position.y + 14.0, w - 16.0, 3.0)
	draw_rect(bar, Color(1, 1, 1, 0.15 * a))
	var bc := Color(1.0, 0.82, 0.3) if grown else (Color(0.45, 0.85, 0.4) if wat else Color(0.95, 0.55, 0.3))
	draw_rect(Rect2(bar.position, Vector2(bar.size.x * prog, bar.size.y)), Color(bc.r, bc.g, bc.b, a))
	_text(Vector2(r.position.x, r.position.y + 25.0), sub, S_XS, Color(bc.r, bc.g, bc.b, 0.95 * a), HORIZONTAL_ALIGNMENT_CENTER, w)
	# kleiner Zeiger zum Beet
	draw_colored_polygon(PackedVector2Array([Vector2(clampf(sp.x, r.position.x + 6, r.end.x - 6) - 3.0, r.end.y), Vector2(clampf(sp.x, r.position.x + 6, r.end.x - 6) + 3.0, r.end.y), Vector2(clampf(sp.x, r.position.x + 6, r.end.x - 6), r.end.y + 4.0)]), Color(0.05, 0.05, 0.08, 0.78 * a))



# ---------------------------------------------------------------- Monsterbuch als Bildertafel

## Rechts alle Monster als runde Bilder nebeneinander, links die Beschreibung des gewählten.
## Ring: gold = gezähmt, hell = besiegt, dunkel = noch unbekannt
const MB_TAMED := Color(1.0, 0.78, 0.2)
const MB_SEEN := Color(0.55, 0.62, 0.9)
const MB_NONE := Color(0.35, 0.37, 0.5, 0.6)


func _draw_mon_book(pl: Rect2, pr: Rect2, list: Array, sel: int) -> void:
	# --- rechte Seite: Tafel
	var mp: Array = game.monster_progress()
	var ntamed := 0
	for e in list:
		if int(e.get("tamed", 0)) > 0:
			ntamed += 1
	var rx := pr.position.x + 18.0
	_text(Vector2(rx, pr.position.y + 26), "Monster  %d/%d" % [int(mp[0]), int(mp[1])], S_LG, BK_TITLE)
	_text(Vector2(rx, pr.position.y + 26), "gezähmt %d" % ntamed, S_XS, Color(0.7, 0.5, 0.1), HORIZONTAL_ALIGNMENT_RIGHT, pr.size.x - 36.0)
	_ornament(Vector2(rx, pr.position.y + 33), pr.size.x - 36.0)
	var cell := 20.0
	var cols := 8
	var gx := pr.position.x + (pr.size.x - cell * cols) * 0.5
	var gy := pr.position.y + 40.0
	var boss_start := list.size()
	for i in list.size():
		if bool(list[i].get("boss", false)):
			boss_start = i
			break
	var row := 0
	var col := 0
	for i in list.size():
		if i == boss_start:
			if col != 0:
				row += 1
				col = 0
			gy += 5.0
			draw_line(Vector2(gx + 2, gy + row * cell - 3.0), Vector2(gx + cell * cols - 2, gy + row * cell - 3.0), Color(0.6, 0.3, 0.3, 0.35), 1.0)
		var c := Vector2(gx + col * cell + cell * 0.5, gy + row * cell + cell * 0.5)
		_mon_cell(list[i], c, i == sel, i)
		col += 1
		if col >= cols:
			col = 0
			row += 1
	# Legende
	var ly := pr.end.y - 13.0
	var lx := pr.position.x + 22.0
	for lg in [[MB_TAMED, "gezähmt"], [MB_SEEN, "besiegt"], [MB_NONE, "unbekannt"]]:
		draw_arc(Vector2(lx + 4, ly - 3), 4.0, 0.0, TAU, 16, lg[0], 2.0)
		_text(Vector2(lx + 11, ly), str(lg[1]), S_XS, BK_MUT)
		lx += _tw(str(lg[1]), S_XS) + 22.0
	# --- linke Seite: Beschreibung
	var d: Dictionary = list[sel]
	var dx := pl.position.x + 18.0
	var maxw := pl.size.x - 36.0
	var ty0 := pl.position.y
	var di: String = str(d["icon"])
	var dlocked: bool = bool(d.get("locked", false))
	var boss: bool = bool(d.get("boss", false))
	var pb := Rect2(dx, ty0 + 14.0, maxw, 78.0)
	var bgc := Color(0.28, 0.14, 0.2, 1.0) if boss else Color(0.15, 0.17, 0.3, 1.0)
	_dsb(_gbox("g_pbox%d" % (1 if boss else 0), bgc, Color(0.78, 0.6, 0.25, 0.9), 4, 0), pb)
	for k2 in 5:
		draw_circle(pb.get_center() + Vector2(0, 8), 42.0 - float(k2) * 8.0, Color(1, 1, 1, 0.03))
	draw_rect(Rect2(pb.position.x + 6, pb.end.y - 14, pb.size.x - 12, 2), Color(0, 0, 0, 0.25))
	if di.begins_with("mon:"):
		_mon_draw(di.substr(4), Rect2(pb.position + Vector2(6, 4), pb.size - Vector2(12, 14)), dlocked)
	else:
		_paw(pb.get_center() + Vector2(0, -4), 14.0, Color(1.0, 0.82, 0.4))
	if boss and not dlocked:
		_text(Vector2(pb.position.x + 6, pb.position.y + 11), "BOSS", S_XS, Color("ffd166"))
	var nt: int = int(d.get("tamed", 0))
	if nt > 0:
		var tl := "gezähmt x%d" % nt
		var tw := _tw(tl, S_XS) + 10.0
		var tr := Rect2(pb.end.x - tw - 4.0, pb.position.y + 4.0, tw, 10.0)
		_dsb(_gbox("mb_tag", Color(0.35, 0.25, 0.05, 0.9), MB_TAMED, 3, 1), tr)
		_text(Vector2(tr.position.x, tr.position.y + 8.0), tl, S_XS, MB_TAMED, HORIZONTAL_ALIGNMENT_CENTER, tw)
	_text(Vector2(dx, ty0 + 110.0), str(d["t"]), _fit_size(str(d["t"]), S_LG, maxw), BK_TITLE if not dlocked else BK_MUT)
	_ornament(Vector2(dx, ty0 + 117.0), maxw)
	_draw_lines(d["lines"], dx, ty0 + 133.0, maxw, pl.end.y - 14.0)


func _mon_cell(e: Dictionary, c: Vector2, selected: bool, i: int) -> void:
	var locked: bool = bool(e.get("locked", false))
	var boss: bool = bool(e.get("boss", false))
	var tamed: bool = int(e.get("tamed", 0)) > 0
	var r := 9.0
	var hit := Rect2(c - Vector2(10.5, 10.5), Vector2(21, 21))
	_hit(hit, "gitem", i)
	var hov := _is_hover("gitem", i)
	var bg := Color(0.3, 0.14, 0.18) if boss else Color(0.16, 0.18, 0.32)
	if locked:
		bg = Color(0.4, 0.32, 0.4) if boss else Color(0.34, 0.31, 0.45)
	if selected or hov:
		draw_circle(c, r + 2.5, Color(0.85, 0.55, 0.2, 0.35 if selected else 0.18))
	draw_circle(c, r, bg)
	draw_circle(c + Vector2(-2, -3), r * 0.55, Color(1, 1, 1, 0.06))
	var ic: String = str(e["icon"])
	if ic.begins_with("mon:"):
		_mon_draw(ic.substr(4), Rect2(c - Vector2(8, 8), Vector2(16, 16)), locked)
	else:
		_paw(c, 6.0, Color(1.0, 0.82, 0.4))
	var ring := MB_TAMED if tamed else (MB_NONE if locked else MB_SEEN)
	if ic == "":
		ring = MB_TAMED if game.tame.tamed.size() > 0 else MB_SEEN
	draw_arc(c, r, 0.0, TAU, 24, ring, 2.0 if tamed else 1.5, true)
	if tamed:
		draw_arc(c, r + 1.6, 0.0, TAU, 24, Color(1.0, 0.9, 0.5, 0.45), 1.0, true)
	if selected:
		draw_arc(c, r + 3.0, -PI * 0.5 + _t * 2.0, PI * 1.0 + _t * 2.0, 16, Color(0.75, 0.42, 0.12, 0.9), 1.0, true)


func _paw(c: Vector2, s: float, col: Color) -> void:
	draw_circle(c + Vector2(0, s * 0.25), s * 0.42, col)
	for q in [Vector2(-0.45, -0.25), Vector2(-0.16, -0.5), Vector2(0.16, -0.5), Vector2(0.45, -0.25)]:
		draw_circle(c + q * s, s * 0.18, col)



## Waffe in der Wildnis: Feld links neben der Werkzeugleiste (Klick oder X wechselt)
func _draw_wild_weapon(t0: Rect2) -> void:
	var wd: Dictionary = game.WEAPONS[game.weapon]
	var danger: bool = game.wildnis.danger_near(180.0)
	var r := Rect2(t0.position.x - 34.0, t0.position.y - 3.0, 26.0, t0.size.y + 6.0)
	_hb_bar(r)
	var sr := Rect2(r.position.x + 3.0, r.position.y + 3.0, 20.0, t0.size.y)
	_hit(r, "wwpn", 0)
	var hv := _is_hover("wwpn", 0)
	var col: Color = wd["col"]
	_hb_slot(sr, danger, hv, Color(col.r, col.g, col.b, 0.5) if danger else Color(0, 0, 0, 0), 0)
	_hb_icon(game.dungeon.wp_tex[int(wd["icon"])], sr, 14.0)
	if danger:
		var pul := 0.5 + 0.5 * sin(_t * 8.0)
		draw_rect(r.grow(1.0), Color(1.0, 0.35, 0.25, 0.35 + 0.4 * pul), false, 1.0)
	_text(Vector2(sr.position.x + 1, sr.position.y + 7), "X", S_XS - 3, Color(1, 0.95, 0.8, 0.7))
	var wpl := int(game.wlv.get(game.weapon, 0))
	if wpl > 0:
		_badge(sr.end + Vector2(2, 2), "+%d" % wpl, game.gear.plus_col(wpl, game.anim_t) if wpl >= 5 else UI_GOLD)
	if hv or danger:
		var lab := "%s%s · Schaden %d%s" % [("+%d " % wpl) if wpl > 0 else "", str(wd["name"]), int(game.weapon_dmg(game.weapon)), "  -  Monster! Angriff: E / Klick" if danger else "  -  X oder Klick: wechseln"]
		var lw := _tw(lab, S_XS + 1) + 16.0
		_hb_label(Rect2(clampf(r.get_center().x - lw * 0.5, 4.0, VW - lw - 4.0), r.position.y - 30.0, lw, 13.0), lab)


# =====================================================================
# Designsystem "Abendgold": Nachtglas-Fenster mit Goldkante, Karten, Reiter mit Symbolen
# =====================================================================
const UI_TOP := Color("2c2244")
const UI_BOT := Color("150f20")
const UI_RIM := Color(1.0, 0.8, 0.45, 0.6)
const UI_CARD := Color(0.06, 0.04, 0.1, 0.5)
const UI_LINE := Color(1, 1, 1, 0.08)
const UI_GOLD := Color("ffd27a")
const UI_GOLD2 := Color("e9962f")
const UI_DIM := Color("8a7ea6")
const TAB_ICONS := {"inventory": "rpg_cargo_bag", "held": "rpg_swords", "klasse": "rpg_shield", "guide": "rpg_feather", "look": "rpg_healing_magic", "kostuem": "rpg_lightning"}
const TAB_NAMES := {"inventory": "Inventar", "held": "Held", "klasse": "Klasse", "guide": "Guide", "look": "Aussehen", "kostuem": "Kostüm"}

var _rr_cache := {}
var _tab_px := -1.0
var _tab_pw := 0.0


## Abgerundetes Rechteck als Punktliste (für Verläufe mit draw_polygon)
func _rr_pts(r: Rect2, rad: float) -> PackedVector2Array:
	var key := "%d,%d,%d,%d,%d" % [int(r.position.x * 2), int(r.position.y * 2), int(r.size.x * 2), int(r.size.y * 2), int(rad * 2)]
	if _rr_cache.has(key):
		return _rr_cache[key]
	var pts := PackedVector2Array()
	# nie ganz die halbe Höhe: sonst fallen Punkte zusammen und das Vieleck lässt sich nicht zeichnen
	rad = maxf(0.0, minf(rad, minf(r.size.x, r.size.y) * 0.5 - 0.15))
	if rad < 0.5:
		pts = PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)])
		_rr_cache[key] = pts
		return pts
	var cs := [[r.position + Vector2(rad, rad), PI], [Vector2(r.end.x - rad, r.position.y + rad), PI * 1.5],
		[r.end - Vector2(rad, rad), 0.0], [Vector2(r.position.x + rad, r.end.y - rad), PI * 0.5]]
	for c in cs:
		for k in 7:
			var a: float = float(c[1]) + PI * 0.5 * float(k) / 6.0
			pts.append((c[0] as Vector2) + Vector2(cos(a), sin(a)) * rad)
	if _rr_cache.size() > 400:
		_rr_cache.clear()
	_rr_cache[key] = pts
	return pts


## Fläche mit senkrechtem Verlauf
func _grad_rr(r: Rect2, rad: float, top: Color, bot: Color) -> void:
	var pts := _rr_pts(r, rad * 0.45)
	var cols := PackedColorArray()
	for p in pts:
		cols.append(top.lerp(bot, clampf((p.y - r.position.y) / maxf(1.0, r.size.y), 0.0, 1.0)))
	draw_polygon(pts, cols)


func _rim_rr(r: Rect2, rad: float, c: Color, w: float = 0.4) -> void:
	var pts := _rr_pts(r, rad * 0.45)
	pts.append(pts[0])
	draw_polyline(pts, c, w, true)


## Hintergrund hinter Menüs: Spiel verschwimmt, wird dunkler, weicher Rand
func _scrim(a: float) -> void:
	blur_rect(Rect2(0, 0, VW, VH), 5.0 * a)
	draw_rect(Rect2(0, 0, VW, VH), Color(0.05, 0.03, 0.09, 0.5 * a))
	for k in 10:
		var e := float(k) / 10.0
		var al := 0.06 * (1.0 - e) * a
		draw_rect(Rect2(0, 0, VW, 6.0 + k * 3.0), Color(0, 0, 0, al))
		draw_rect(Rect2(0, VH - 6.0 - k * 3.0, VW, 6.0 + k * 3.0), Color(0, 0, 0, al * 1.4))
		draw_rect(Rect2(0, 0, 8.0 + k * 4.0, VH), Color(0, 0, 0, al))
		draw_rect(Rect2(VW - 8.0 - k * 4.0, 0, 8.0 + k * 4.0, VH), Color(0, 0, 0, al))


## Großes Fenster: Schatten, Glasverlauf, Goldkante, Kopfzeile mit Symbol, Titel, Münzen und Schließen
func _shell(r: Rect2, title: String, sub: String = "", icon: String = "", coins: bool = true, compact: bool = false) -> void:
	for k in 6:
		var g := r.grow(2.0 + k * 2.5)
		g.position.y += 4.0
		_dsb(_gbox("shl_sh", Color(0, 0, 0, 0.07), Color(0, 0, 0, 0), 16, 0), g)
	blur_rect(r, 6.0)
	_grad_rr(r, 12.0, Color(UI_TOP.r, UI_TOP.g, UI_TOP.b, 0.96), Color(UI_BOT.r, UI_BOT.g, UI_BOT.b, 0.97))
	# warmer Lichtschein oben links
	for k in 6:
		draw_circle(r.position + Vector2(70, 10), 90.0 - k * 14.0, Color(1.0, 0.75, 0.4, 0.012))
	_rim_rr(r, 12.0, Color(0, 0, 0, 0.6), 0.4)
	_rim_rr(r.grow(-1.0), 11.0, UI_RIM, 0.4)
	_rim_rr(r.grow(-2.5), 9.5, Color(1, 0.9, 0.7, 0.07), 0.4)
	# Glanz an der Oberkante
	draw_line(Vector2(r.position.x + 16, r.position.y + 1.5), Vector2(r.end.x - 16, r.position.y + 1.5), Color(1, 0.95, 0.8, 0.35), 1.0)
	# goldener Staub, der langsam aufsteigt
	for k in 10:
		var ph := fmod(_t * 0.05 + k * 0.1, 1.0)
		var px := r.position.x + 20.0 + fmod(k * 131.7, r.size.x - 40.0) + sin(_t * 0.7 + k) * 6.0
		var py := r.end.y - 12.0 - ph * (r.size.y - 24.0)
		draw_circle(Vector2(px, py), 0.9, Color(1.0, 0.85, 0.5, 0.22 * sin(ph * PI)))
	# Eckzier
	for cp in [r.position + Vector2(7, 7), Vector2(r.end.x - 7, r.position.y + 7), Vector2(r.position.x + 7, r.end.y - 7), r.end - Vector2(7, 7)]:
		var c: Vector2 = cp
		draw_colored_polygon(PackedVector2Array([c + Vector2(0, -2.5), c + Vector2(2.5, 0), c + Vector2(0, 2.5), c + Vector2(-2.5, 0)]), Color(UI_GOLD.r, UI_GOLD.g, UI_GOLD.b, 0.7))
	var tx := r.position.x + 18.0
	var hy := 21.0 if compact else 25.0
	if icon != "":
		var mc := r.position + Vector2(28, hy)
		draw_circle(mc + Vector2(0, 1.5), 12.5, Color(0, 0, 0, 0.35))
		var mpts := PackedVector2Array()
		var mcols := PackedColorArray()
		for k in 24:
			var a := TAU * k / 24.0
			mpts.append(mc + Vector2(cos(a), sin(a)) * 12.0)
			mcols.append(UI_GOLD.lerp(UI_GOLD2, 0.5 + 0.5 * sin(a)))
		draw_polygon(mpts, mcols)
		draw_circle(mc, 10.0, Color("3a2a1a"))
		draw_arc(mc, 10.0, PI * 1.1, PI * 1.9, 10, Color(1, 1, 1, 0.25), 1.0, true)
		draw_texture_rect(_u3(icon), Rect2(mc - Vector2(6.5, 6.5), Vector2(13, 13)), false, UI_GOLD)
		tx = r.position.x + 48.0
	_text(Vector2(tx, r.position.y + (24.0 if sub != "" else hy + 4.0)), title, S_LG + 3, C_TXT)
	if sub != "":
		_text(Vector2(tx, r.position.y + 36.0), sub, S_XS, UI_DIM)
	# Trennlinie mit Goldverlauf
	var ly := r.position.y + (37.0 if compact else 46.0)
	var steps := 30
	for k in steps:
		var e := 1.0 - absf((float(k) + 0.5) / float(steps) - 0.5) * 2.0
		draw_rect(Rect2(r.position.x + 14 + (r.size.x - 28) * float(k) / steps, ly, (r.size.x - 28) / steps + 0.5, 1), Color(UI_GOLD.r, UI_GOLD.g, UI_GOLD.b, 0.05 + 0.4 * e))
	var right := r.end.x - 34.0
	if coins:
		right -= _coin_chip(Vector2(right, r.position.y + hy), int(game.coins)) + 6.0
	_close_btn(Vector2(r.end.x - 20.0, r.position.y + hy))


## Münz-Plakette rechtsbündig an p (gibt Breite zurück)
func _coin_chip(p: Vector2, n: int) -> float:
	var s := _fmt_num(n)
	var w := _tw(s, S_SM) + 26.0
	var cr := Rect2(p.x - w, p.y - 8.0, w, 16.0)
	_grad_rr(cr, 8.0, Color(0, 0, 0, 0.45), Color(0, 0, 0, 0.3))
	_rim_rr(cr, 8.0, Color(1.0, 0.8, 0.45, 0.35))
	draw_circle(Vector2(cr.position.x + 9, p.y), 5.5, UI_GOLD2)
	draw_circle(Vector2(cr.position.x + 9, p.y - 0.5), 4.6, UI_GOLD)
	draw_circle(Vector2(cr.position.x + 8, p.y - 2), 1.4, Color(1, 1, 1, 0.7))
	_text(Vector2(cr.position.x + 18, p.y + 3.5), s, S_SM, C_TXT)
	return w


func _fmt_num(n: int) -> String:
	var s := str(absi(n))
	var out := ""
	while s.length() > 3:
		out = "." + s.substr(s.length() - 3) + out
		s = s.substr(0, s.length() - 3)
	return ("-" if n < 0 else "") + s + out


## Karte im Fenster (dunkler, feine Kante), optional mit kleiner Überschrift
func _card(r: Rect2, cap: String = "", hl: bool = false) -> void:
	_grad_rr(r, 8.0, Color(0.02, 0.01, 0.05, 0.42), Color(0.02, 0.01, 0.05, 0.28))
	_rim_rr(r, 8.0, Color(1.0, 0.8, 0.45, 0.35) if hl else UI_LINE)
	draw_line(Vector2(r.position.x + 8, r.end.y - 0.5), Vector2(r.end.x - 8, r.end.y - 0.5), Color(1, 1, 1, 0.05), 1.0)
	if cap != "":
		_text(Vector2(r.position.x + 9, r.position.y + 11), cap.to_upper(), S_XS - 1, UI_DIM)


## Fach für Gegenstände: Mulde mit Innenschatten; Maus = helle Kante, gewählt = Goldrahmen mit Schein
func _slot2(r: Rect2, sel: bool, hv: bool, rar: Color = Color(0, 0, 0, 0)) -> void:
	if sel:
		var pul := 0.5 + 0.5 * sin(_t * 4.0)
		for k in 3:
			_rim_rr(r.grow(1.5 + k), 7.0 + k, Color(1.0, 0.78, 0.35, (0.28 - k * 0.08) * (0.6 + 0.4 * pul)), 0.4)
		_grad_rr(r, 6.0, Color(0.42, 0.29, 0.1, 0.65), Color(0.2, 0.12, 0.05, 0.7))
	else:
		_grad_rr(r, 6.0, Color(0.0, 0.0, 0.02, 0.5) if not hv else Color(0.18, 0.13, 0.22, 0.75), Color(0.08, 0.06, 0.12, 0.45) if not hv else Color(0.12, 0.09, 0.16, 0.7))
	draw_line(Vector2(r.position.x + 5, r.position.y + 1.5), Vector2(r.end.x - 5, r.position.y + 1.5), Color(0, 0, 0, 0.35), 1.0)
	if rar.a > 0.0:
		draw_line(Vector2(r.position.x + 5, r.end.y - 1.5), Vector2(r.end.x - 5, r.end.y - 1.5), Color(rar.r, rar.g, rar.b, 0.9), 2.0)
		_rim_rr(r, 6.0, Color(rar.r, rar.g, rar.b, 0.45))
	_rim_rr(r, 6.0, UI_GOLD if sel else (Color(1.0, 0.88, 0.65, 0.55) if hv else Color(1, 1, 1, 0.09)), 1.2 if sel else 1.0)


## Zahl unten rechts im Fach
func _badge(br: Vector2, s: String, col: Color = C_TXT) -> void:
	var w := _tw(s, S_XS - 1) + 6.0
	var r := Rect2(br.x - w, br.y - 8.0, w, 8.5)
	_grad_rr(r, 4.0, Color(0, 0, 0, 0.75), Color(0, 0, 0, 0.6))
	_text(Vector2(r.position.x, r.position.y + 7.0), s, S_XS - 1, col, HORIZONTAL_ALIGNMENT_CENTER, w)


## Plakette (Kategorie, Seltenheit)
func _tag(p: Vector2, s: String, col: Color) -> float:
	var w := _tw(s, S_XS) + 10.0
	var r := Rect2(p.x, p.y - 8.0, w, 11.0)
	_grad_rr(r, 5.5, Color(col.r, col.g, col.b, 0.28), Color(col.r, col.g, col.b, 0.16))
	_rim_rr(r, 5.5, Color(col.r, col.g, col.b, 0.6))
	_text(Vector2(r.position.x, r.position.y + 8.5), s, S_XS, col.lightened(0.35), HORIZONTAL_ALIGNMENT_CENTER, w)
	return w


## Knopf: gold (Hauptaktion) oder Glas
func _btn2(r: Rect2, label: String, primary: bool, t: String, i: int = 0, on: bool = true) -> void:
	_hit(r, t, i)
	var hv := _is_hover(t, i) and on
	if primary and on:
		_grad_rr(r.grow(0.5), 7.0, Color(0, 0, 0, 0.0), Color(0, 0, 0, 0.0))
		_grad_rr(Rect2(r.position + Vector2(0, 1.5), r.size), 7.0, Color(0, 0, 0, 0.35), Color(0, 0, 0, 0.35))
		_grad_rr(r, 7.0, UI_GOLD.lightened(0.15 if hv else 0.0), UI_GOLD2)
		draw_line(Vector2(r.position.x + 6, r.position.y + 1.5), Vector2(r.end.x - 6, r.position.y + 1.5), Color(1, 1, 1, 0.55), 1.0)
		_text(Vector2(r.position.x, r.position.y + r.size.y * 0.5 + 3.5), label, S_SM + 1, Color("3a2208"), HORIZONTAL_ALIGNMENT_CENTER, r.size.x)
	else:
		_grad_rr(r, 7.0, Color(1, 1, 1, 0.12 if hv else 0.07), Color(1, 1, 1, 0.04))
		_rim_rr(r, 7.0, Color(1.0, 0.85, 0.6, 0.6 if hv else 0.22))
		_text(Vector2(r.position.x, r.position.y + r.size.y * 0.5 + 3.5), label, S_SM + 1, (UI_GOLD if hv else C_TXT) if on else UI_DIM, HORIZONTAL_ALIGNMENT_CENTER, r.size.x)


## Reiterleiste oben in der Mitte: Inventar, Held, Guide, Aussehen (mit Symbolen und Q/R)
func _tabbar(current: String) -> void:
	var ws: Array = []
	var tot := 0.0
	for id in game.TABS:
		var w := _tw(str(TAB_NAMES[id]), S_SM) + 30.0
		ws.append(w)
		tot += w
	var h := 18.0
	var bar := Rect2((VW - tot) * 0.5 - 4.0, 4.0, tot + 8.0, h + 6.0)
	_grad_rr(bar, 12.0, Color(0.08, 0.05, 0.13, 0.9), Color(0.05, 0.03, 0.08, 0.9))
	_rim_rr(bar, 12.0, Color(1.0, 0.8, 0.45, 0.4))
	var x := bar.position.x + 4.0
	# goldene Pille gleitet zum aktiven Reiter
	var ax := bar.position.x + 4.0
	var aw := 0.0
	for i0 in game.TABS.size():
		if str(game.TABS[i0]) == current:
			aw = float(ws[i0])
			break
		ax += float(ws[i0])
	if _tab_px < 0.0:
		_tab_px = ax
		_tab_pw = aw
	_tab_px = lerpf(_tab_px, ax, minf(1.0, _dt * 14.0))
	_tab_pw = lerpf(_tab_pw, aw, minf(1.0, _dt * 14.0))
	var pill := Rect2(_tab_px, bar.position.y + 3.0, _tab_pw, h)
	_grad_rr(pill, 9.0, UI_GOLD, UI_GOLD2)
	draw_line(Vector2(pill.position.x + 6, pill.position.y + 1.5), Vector2(pill.end.x - 6, pill.position.y + 1.5), Color(1, 1, 1, 0.5), 1.0)
	for i in game.TABS.size():
		var id: String = game.TABS[i]
		var rr := Rect2(x, bar.position.y + 3.0, float(ws[i]), h)
		_hit(rr, "tab", i)
		var on: bool = id == current and absf(_tab_px - rr.position.x) < 8.0
		var hv := _is_hover("tab", i)
		if on:
			pass
		elif hv and id != current:
			_grad_rr(rr, 9.0, Color(1, 1, 1, 0.12), Color(1, 1, 1, 0.05))
		var ic := Color("3a2208") if on else (UI_GOLD if hv else UI_DIM)
		draw_texture_rect(_u3(str(TAB_ICONS[id])), Rect2(rr.position.x + 8, rr.position.y + 4, 10, 10), false, ic)
		_text(Vector2(rr.position.x + 21, rr.position.y + 12.5), str(TAB_NAMES[id]), S_SM, ic if on else (C_TXT if hv else Color(C_TXT.r, C_TXT.g, C_TXT.b, 0.8)))
		x += float(ws[i])
	var qk := "LB" if game.pad_mode else "Q"
	var rk := "RB" if game.pad_mode else "R"
	_keycap(Vector2(bar.position.x - 18.0, bar.position.y + 15.5), qk)
	_keycap(Vector2(bar.end.x + 5.0, bar.position.y + 15.5), rk)


## Leiste mit Fortschritt (z. B. Erfahrung)
func _meter(r: Rect2, f: float, col: Color) -> void:
	_grad_rr(r, r.size.y * 0.5, Color(0, 0, 0, 0.55), Color(0, 0, 0, 0.4))
	if f > 0.0:
		var fr := Rect2(r.position, Vector2(maxf(r.size.y, r.size.x * clampf(f, 0.0, 1.0)), r.size.y))
		_grad_rr(fr, r.size.y * 0.5, col.lightened(0.25), col.darkened(0.1))
		draw_line(Vector2(fr.position.x + 3, fr.position.y + 1), Vector2(fr.end.x - 3, fr.position.y + 1), Color(1, 1, 1, 0.4), 1.0)
	_rim_rr(r, r.size.y * 0.5, Color(1, 1, 1, 0.1))



## Kästen im Menü (Abendgold): ersetzt die alten Glas-/Texturkästen
func _box2(r: Rect2, kind: String) -> bool:
	match kind:
		"page":
			for k in 5:
				var g := r.grow(2.0 + k * 2.5)
				g.position.y += 4.0
				_dsb(_gbox("shl_sh", Color(0, 0, 0, 0.07), Color(0, 0, 0, 0), 16, 0), g)
			blur_rect(r, 6.0)
			_grad_rr(r, 12.0, Color(UI_TOP.r, UI_TOP.g, UI_TOP.b, 0.96), Color(UI_BOT.r, UI_BOT.g, UI_BOT.b, 0.97))
			_rim_rr(r, 12.0, Color(0, 0, 0, 0.6))
			_rim_rr(r.grow(-1.0), 11.0, UI_RIM)
			draw_line(Vector2(r.position.x + 16, r.position.y + 1.5), Vector2(r.end.x - 16, r.position.y + 1.5), Color(1, 0.95, 0.8, 0.35), 1.0)
		"panel", "inset":
			_card(r)
		"slot":
			_slot2(r, false, false)
		"sel":
			_slot2(r, true, false)
		"chip":
			_grad_rr(r, minf(7.0, r.size.y * 0.5), Color(1, 1, 1, 0.08), Color(1, 1, 1, 0.03))
			_rim_rr(r, minf(7.0, r.size.y * 0.5), Color(1, 1, 1, 0.14))
		"chip_on", "pill":
			_grad_rr(r, minf(7.0, r.size.y * 0.5), UI_GOLD, UI_GOLD2)
			draw_line(Vector2(r.position.x + 4, r.position.y + 1.2), Vector2(r.end.x - 4, r.position.y + 1.2), Color(1, 1, 1, 0.45), 1.0)
		"btn_a", "row":
			var pts := _rr_pts(r, 5.0)
			var cols := PackedColorArray()
			for p in pts:
				var f := clampf((p.x - r.position.x) / maxf(1.0, r.size.x), 0.0, 1.0)
				cols.append(Color(1.0, 0.75, 0.32, 0.34 - 0.26 * f))
			draw_polygon(pts, cols)
			_rim_rr(r, 5.0, Color(1.0, 0.82, 0.5, 0.55))
		"btn_h":
			_grad_rr(r, 5.0, Color(1, 1, 1, 0.1), Color(1, 1, 1, 0.04))
			_rim_rr(r, 5.0, Color(1.0, 0.85, 0.6, 0.35))
		_:
			return false
	return true



## Knöpfe im Titelbild: gewählt goldener Verlauf mit Glanz, sonst Nachtglas mit Goldkante
func _title_btn(r: Rect2, sel: bool, a: float, label: String, i: int) -> void:
	var lo := _light
	_light = false
	_grad_rr(Rect2(r.position + Vector2(0, 2.5), r.size), 9.0, Color(0, 0, 0, 0.4 * a), Color(0, 0, 0, 0.4 * a))
	if sel:
		var gl := 0.5 + 0.5 * sin(_t * 3.0)
		for k in 3:
			_rim_rr(r.grow(1.5 + k), 10.0 + k, Color(1.0, 0.8, 0.4, (0.25 - k * 0.07) * (0.6 + 0.4 * gl) * a))
		_grad_rr(r, 9.0, Color(UI_GOLD.r, UI_GOLD.g, UI_GOLD.b, a), Color(UI_GOLD2.r, UI_GOLD2.g, UI_GOLD2.b, a))
		draw_line(Vector2(r.position.x + 8, r.position.y + 1.5), Vector2(r.end.x - 8, r.position.y + 1.5), Color(1, 1, 1, 0.6 * a), 1.0)
		var sw := fmod(_t * 0.7 + i * 0.3, 1.8)
		if sw < 1.0:
			var sx := r.position.x + sw * r.size.x
			draw_colored_polygon(PackedVector2Array([Vector2(sx, r.position.y + 2), Vector2(sx + 10, r.position.y + 2),
					Vector2(sx + 2, r.end.y - 2), Vector2(sx - 8, r.end.y - 2)]), Color(1, 1, 1, 0.25 * a))
		_text(Vector2(r.position.x, r.position.y + r.size.y * 0.5 + 4.5), label, S_MD + 1, Color(0.23, 0.13, 0.03, a), HORIZONTAL_ALIGNMENT_CENTER, r.size.x)
	else:
		_grad_rr(r, 9.0, Color(0.18, 0.13, 0.27, 0.9 * a), Color(0.09, 0.06, 0.14, 0.9 * a))
		_rim_rr(r, 9.0, Color(1.0, 0.8, 0.45, 0.55 * a))
		_text(Vector2(r.position.x, r.position.y + r.size.y * 0.5 + 4.5), label, S_MD + 1, Color(C_TXT.r, C_TXT.g, C_TXT.b, a), HORIZONTAL_ALIGNMENT_CENTER, r.size.x)
	_light = lo



# ---------------------------------------------------------------- Online-Koop

var coop_edit := ""      # "" | "name" | "ip"
var coop_ip := ""


func _field(r: Rect2, val: String, ph: String, t: String, focus: bool) -> void:
	_hit(r, t, 0)
	var hv := _is_hover(t, 0)
	_grad_rr(r, 6.0, Color(0, 0, 0, 0.5), Color(0, 0, 0, 0.35))
	_rim_rr(r, 6.0, UI_GOLD if focus else (Color(1.0, 0.85, 0.6, 0.5) if hv else Color(1, 1, 1, 0.15)), 1.2 if focus else 1.0)
	var shown := val if val != "" else ph
	_text(Vector2(r.position.x + 8, r.position.y + r.size.y * 0.5 + 3.5), shown, S_SM + 1, C_TXT if val != "" else UI_DIM)
	if focus and int(_t * 2.0) % 2 == 0:
		var cx := r.position.x + 8 + (_tw(val, S_SM + 1) if val != "" else 0.0) + 1.0
		draw_rect(Rect2(cx, r.position.y + 4, 1, r.size.y - 8), UI_GOLD)


func _draw_coop() -> void:
	var r := Rect2(30, 18, 580, 326)
	var C = Coop
	var sub := "Zusammen spielen - jeder mit eigenem Hof, eigener Figur und eigenem Inventar"
	_shell(r, "Online-Koop", sub, "rpg_feather", false)
	var top := r.position.y + 54.0
	var colw := (r.size.x - 34.0) * 0.5
	var lc := Rect2(r.position.x + 12, top, colw, r.end.y - top - 30.0)
	var rc := Rect2(lc.end.x + 10, top, colw, lc.size.y)
	# --- Name (für alle sichtbar)
	_card(lc, "Dein Name")
	_field(Rect2(lc.position.x + 10, lc.position.y + 18, lc.size.x - 20, 20), str(C.my_name), "Name eingeben", "coop_name", coop_edit == "name")
	var y := lc.position.y + 54.0
	if C.is_guest():
		_text(Vector2(lc.position.x + 10, y + 4), "Du bist zu Gast", S_MD + 1, UI_GOLD)
		_text(Vector2(lc.position.x + 10, y + 18), "Dein Hof, Geld und Inventar bleiben in", S_XS + 1, UI_DIM)
		_text(Vector2(lc.position.x + 10, y + 28), "deinem eigenen Spielstand gespeichert.", S_XS + 1, UI_DIM)
		_btn2(Rect2(lc.position.x + 10, y + 40, lc.size.x - 20, 22), "Hof verlassen und heimgehen", true, "coop_leave")
	elif C.is_host():
		_text(Vector2(lc.position.x + 10, y + 4), "Dein Hof ist offen", S_MD + 1, C_GOOD)
		_text(Vector2(lc.position.x + 10, y + 18), "Im selben WLAN findet man dich von selbst.", S_XS + 1, UI_DIM)
		_text(Vector2(lc.position.x + 10, y + 28), "Deine Adresse:", S_XS + 1, UI_DIM)
		var ips: Array = C.local_ips()
		for k in mini(ips.size(), 2):
			_text(Vector2(lc.position.x + 70, y + 28 + k * 11), str(ips[k]), S_SM, UI_GOLD)
		_btn2(Rect2(lc.position.x + 10, y + 52, lc.size.x - 20, 22), "Hof schließen", false, "coop_stop")
	else:
		_text(Vector2(lc.position.x + 10, y + 4), "Deinen Hof öffnen", S_MD + 1, C_TXT)
		_text(Vector2(lc.position.x + 10, y + 18), "Andere kommen in deine Welt, jeder baut", S_XS + 1, UI_DIM)
		_text(Vector2(lc.position.x + 10, y + 28), "seinen eigenen Hof (bis zu 4 Spieler).", S_XS + 1, UI_DIM)
		_btn2(Rect2(lc.position.x + 10, y + 40, lc.size.x - 20, 22), "Hof öffnen  (H)", true, "coop_host")
	# Spielerliste
	var py := lc.position.y + 140.0
	_text(Vector2(lc.position.x + 10, py), "MITSPIELER", S_XS - 1, UI_DIM)
	var ro: Array = C.roster()
	if ro.is_empty():
		_text(Vector2(lc.position.x + 10, py + 14), "noch niemand verbunden", S_SM, UI_DIM)
	for k in mini(ro.size(), 4):
		var e: Dictionary = ro[k]
		var ry := py + 8.0 + k * 18.0
		var rr := Rect2(lc.position.x + 8, ry, lc.size.x - 16, 16)
		_grad_rr(rr, 5.0, Color(1, 1, 1, 0.05), Color(1, 1, 1, 0.02))
		draw_circle(Vector2(rr.position.x + 9, rr.position.y + 8), 3.0, C_GOOD)
		_text(Vector2(rr.position.x + 18, rr.position.y + 11.5), str(e["name"]), S_SM, C_TXT, HORIZONTAL_ALIGNMENT_LEFT, 96.0)
		var wx := 6.0
		if e.has("id"):
			# Knopf: direkt zum Mitspieler (auch in seine Höhlenebene)
			var gb := Rect2(rr.end.x - 34.0, rr.position.y + 1.5, 32.0, 13.0)
			_hit(gb, "coop_goto", int(e["id"]))
			var ghv := _is_hover("coop_goto", int(e["id"]))
			_grad_rr(gb, 6.0, UI_GOLD.lightened(0.15) if ghv else UI_GOLD, UI_GOLD2)
			_text(Vector2(gb.position.x, gb.position.y + 9.5), "Hin", S_XS, Color("3a2208"), HORIZONTAL_ALIGNMENT_CENTER, gb.size.x)
			wx = 40.0
		_text(Vector2(rr.position.x + 110, rr.position.y + 11.5), str(e.get("where", "")), S_XS, UI_DIM, HORIZONTAL_ALIGNMENT_RIGHT, rr.size.x - 110.0 - wx)
	# --- Beitreten
	_card(rc, "Einem Hof beitreten")
	var fy := rc.position.y + 18.0
	_text(Vector2(rc.position.x + 10, fy + 6), "IM SELBEN WLAN GEFUNDEN", S_XS - 1, UI_DIM)
	var ips2: Array = C.found.keys()
	if ips2.is_empty():
		var dots := ".".repeat(1 + int(_t * 2.0) % 3)
		_text(Vector2(rc.position.x + 10, fy + 22), "Suche nach offenen Höfen" + dots, S_SM, UI_DIM)
	for k in mini(ips2.size(), 3):
		var fe: Dictionary = C.found[ips2[k]]
		var br := Rect2(rc.position.x + 8, fy + 12 + k * 24.0, rc.size.x - 16, 21)
		_hit(br, "coop_found", k)
		var hv := _is_hover("coop_found", k)
		_slot2(br, false, hv)
		_text(Vector2(br.position.x + 10, br.position.y + 14), "Hof von %s" % str(fe["name"]), S_SM + 1, UI_GOLD if hv else C_TXT)
		_text(Vector2(br.position.x, br.position.y + 14), "%d Spieler  ›" % int(fe["n"]), S_XS, UI_DIM, HORIZONTAL_ALIGNMENT_RIGHT, br.size.x - 8.0)
	var iy := rc.position.y + 104.0
	_text(Vector2(rc.position.x + 10, iy), "ÜBER DAS INTERNET / PER ADRESSE", S_XS - 1, UI_DIM)
	_field(Rect2(rc.position.x + 10, iy + 6, rc.size.x - 96, 20), coop_ip, "z. B. 192.168.178.20", "coop_ip", coop_edit == "ip")
	_btn2(Rect2(rc.end.x - 80, iy + 6, 70, 20), "Beitreten", true, "coop_join", 0, coop_ip != "" and not C.active())
	var hl := ["Zu Hause: beide im selben WLAN - der Hof erscheint oben.",
		"Internet: Der Gastgeber gibt Port 24565 (UDP) im Router frei",
		"oder ihr nutzt Tailscale/ZeroTier (kostenlos) und gebt",
		"dessen Adresse ein."]
	for k in hl.size():
		_text(Vector2(rc.position.x + 10, iy + 42 + k * 11.0), str(hl[k]), S_XS, UI_DIM, HORIZONTAL_ALIGNMENT_LEFT, rc.size.x - 20.0)
	if str(C.status) != "":
		var sr := Rect2(rc.position.x + 8, rc.end.y - 26, rc.size.x - 16, 18)
		_grad_rr(sr, 5.0, Color(1.0, 0.8, 0.4, 0.12), Color(1.0, 0.8, 0.4, 0.05))
		_text(Vector2(sr.position.x, sr.position.y + 12.5), str(C.status), S_XS + 1, UI_GOLD, HORIZONTAL_ALIGNMENT_CENTER, sr.size.x)
	_hint_row(r.position.x + r.size.x * 0.5, r.end.y - 11.0, [["Maus", "klicken"], ["H", "Hof öffnen"], ["Enter", "bestätigen"], ["Esc", "zurück"]])



## Koop-Anzeige: kleine Plakette oben und Pfeile am Rand zu Mitspielern außerhalb des Bildes
## Ist der Mitspieler dort, wo ich bin (gleiche Höhlenebene bzw. gleiches Gebiet)?
func _coop_same_place(st: Array) -> bool:
	if game.dun:
		return st.size() > 11 and str(st[11]) == game.dungeon.inst_key()
	return str(st[2]) == str(game.area) and bool(st[3]) == bool(game.indoor)


func _draw_coop_hud() -> void:
	if not Coop.active() or game.menu_open or game.title_open:
		return
	var n: int = Coop.players.size() + 1
	var lab := "Koop · %d Spieler" % n
	var w := _tw(lab, S_XS) + 22.0
	_coop_y = lerpf(_coop_y, maxf(4.0, _toast_bot + 3.0), 0.25)
	var r := Rect2((VW - w) * 0.5, _coop_y, w, 12.0)
	_grad_rr(r, 6.0, Color(0.08, 0.05, 0.13, 0.8), Color(0.05, 0.03, 0.08, 0.8))
	_rim_rr(r, 6.0, Color(1.0, 0.8, 0.45, 0.45))
	draw_circle(Vector2(r.position.x + 8, r.position.y + 6), 2.6, C_GOOD)
	_text(Vector2(r.position.x + 14, r.position.y + 9.5), lab, S_XS, C_TXT)
	var ct: Transform2D = game.get_viewport().get_canvas_transform()
	var scr := Rect2(18, 26, VW - 36, VH - 70)
	# Lebensleisten der Mitspieler, die mit mir kämpfen (gleiche Höhlenebene oder Wildnis)
	var py := r.end.y + 3.0
	for id in Coop.players.keys():
		var st: Array = Coop.players[id]["st"]
		if st.size() < 18 or not _coop_same_place(st):
			continue
		if not (game.dun or game.area == "wild"):
			break
		var hm := maxf(1.0, float(st[17]))
		var hf := clampf(float(st[16]) / hm, 0.0, 1.0)
		var nm0 := str(Coop.players[id]["name"])
		var pr := Rect2((VW - 84.0) * 0.5, py, 84.0, 10.0)
		_grad_rr(pr, 5.0, Color(0.08, 0.05, 0.13, 0.75), Color(0.05, 0.03, 0.08, 0.75))
		_text(Vector2(pr.position.x + 5, pr.position.y + 7.5), nm0, S_XS, C_TXT, HORIZONTAL_ALIGNMENT_LEFT, 38.0)
		var bar := Rect2(pr.position.x + 44.0, pr.position.y + 3.5, 35.0, 3.0)
		draw_rect(bar, Color(0.25, 0.1, 0.12, 0.9))
		draw_rect(Rect2(bar.position, Vector2(bar.size.x * hf, bar.size.y)), Color(1.0, 0.36, 0.34) if hf < 0.35 else Color(0.98, 0.5, 0.42))
		py += 12.0
	for id in Coop.players.keys():
		var st: Array = Coop.players[id]["st"]
		if st.size() < 10 or not _coop_same_place(st):
			continue
		var sp: Vector2 = ct * Vector2(float(st[0]), float(st[1]))
		if scr.has_point(sp):
			continue
		var c := scr.get_center()
		var dv := (sp - c).normalized()
		var hw := scr.size * 0.5
		var t := minf(hw.x / maxf(absf(dv.x), 0.001), hw.y / maxf(absf(dv.y), 0.001))
		var ap := c + dv * t
		draw_colored_polygon(PackedVector2Array([ap + dv * 7.0, ap + dv.orthogonal() * 5.0 - dv * 3.0, ap - dv.orthogonal() * 5.0 - dv * 3.0]), UI_GOLD)
		var nm := str(Coop.players[id]["name"])
		var dist := int(Vector2(float(st[0]), float(st[1])).distance_to(game.player) / 16.0)
		var lb := "%s  %d m" % [nm, dist]
		var lw := _tw(lb, S_XS) + 8.0
		var lp := (ap - dv * 16.0) - Vector2(lw * 0.5, 0)
		lp.x = clampf(lp.x, 4.0, VW - lw - 4.0)
		var lr := Rect2(lp.x, lp.y - 6.0, lw, 11.0)
		_grad_rr(lr, 5.0, Color(0.08, 0.05, 0.13, 0.8), Color(0.05, 0.03, 0.08, 0.8))
		_text(Vector2(lr.position.x, lr.position.y + 8.5), lb, S_XS, UI_GOLD, HORIZONTAL_ALIGNMENT_CENTER, lw)


# =====================================================================
# Schmiede (Bruno): Aufwerten bis +20, Sockel, Edelsteine verschmelzen, Laden
# =====================================================================
var forge_tab := 0
var forge_sel := 0
var forge_schutz := false
var forge_glueck := false
var forge_anim := -1.0        # >= 0: Aufwertung läuft (Aufladen 1.1 s, dann Ergebnis)
var forge_res: Dictionary = {}
var forge_key := ""
const FORGE_TABS := ["Aufwerten", "Sockel", "Edelsteine", "Laden"]


## Alles, was man aufwerten kann: Waffen (Leiste + Ständer), dann Rüstung im Besitz
func forge_keys() -> Array:
	var out: Array = []
	for w in game.weapons:
		out.append("w:" + str(w))
	for w in game.hero.stored:
		out.append("w:" + str(w))
	for aid in game.hero.ARMOR_ORDER:
		if game.hero.owned.has(aid):
			out.append("a:" + str(aid))
	return out


func forge_icon(key: String) -> Texture2D:
	if key.begins_with("w:"):
		return game.dungeon.wp_tex[int(game.WEAPONS[key.substr(2)]["icon"])]
	return _item_tex(key.substr(2))


func forge_name(key: String) -> String:
	return str(game.WEAPONS[key.substr(2)]["name"]) if key.begins_with("w:") else str(game.hero.ARMOR[key.substr(2)][1])


## Gegenstand mit Leuchten nach Plus (für Raster und große Anzeige)
func _forge_item(r: Rect2, key: String, big: bool) -> void:
	var l: int = game.gear.plus_of(key)
	var k: float = game.gear.plus_k(l)
	var col: Color = game.gear.plus_col(l, game.anim_t)
	if k > 0.0:
		var pul := 0.7 + 0.3 * sin(game.anim_t * (3.0 + k * 4.0))
		var c := r.get_center()
		draw_circle(c, r.size.x * (0.45 + 0.25 * k), Color(col.r, col.g, col.b, (0.10 + 0.22 * k) * pul))
		if l >= 15:
			for i in 4:
				var an: float = game.anim_t * 2.0 + TAU * float(i) / 4.0
				draw_circle(c + Vector2(cos(an), sin(an)) * r.size.x * 0.48, 1.2 if not big else 2.0, Color(col.r, col.g, col.b, 0.9))
	var pad := r.size.x * 0.14
	draw_texture_rect(forge_icon(key), Rect2(r.position + Vector2(pad, pad), r.size - Vector2(pad, pad) * 2.0), false)
	if l > 0:
		var lc: Color = col if l >= 5 else C_TXT
		if big:
			_text(Vector2(r.position.x, r.end.y + 10), "+%d" % l, S_LG, lc, HORIZONTAL_ALIGNMENT_CENTER, r.size.x)
		else:
			_badge(r.end + Vector2(1, 1), "+%d" % l, lc)


func _draw_forge() -> void:
	var r := Rect2(18, 32, 604, 314)
	var gr = game.gear
	_shell(r, "Bruno - Schmiede", "Aufwerten bis +20 · Sockel · Edelsteine", "rpg_hammer")
	# Reiter
	var tx := r.position.x + 232.0
	for i in FORGE_TABS.size():
		var w := _tw(FORGE_TABS[i], S_SM) + 18.0
		var tr := Rect2(tx, r.position.y + 12.0, w, 16.0)
		_hit(tr, "ftab", i)
		if i == forge_tab:
			_grad_rr(tr, 8.0, UI_GOLD, UI_GOLD2)
		elif _is_hover("ftab", i):
			_grad_rr(tr, 8.0, Color(1, 1, 1, 0.12), Color(1, 1, 1, 0.05))
		_text(Vector2(tr.position.x, tr.position.y + 11.5), FORGE_TABS[i], S_SM, Color("3a2208") if i == forge_tab else C_TXT, HORIZONTAL_ALIGNMENT_CENTER, w)
		tx += w + 4.0
	var top := r.position.y + 54.0
	var keys := forge_keys()
	forge_sel = clampi(forge_sel, 0, maxi(0, keys.size() - 1))
	if forge_tab == 2:
		_forge_gems(Rect2(r.position.x + 12, top, r.size.x - 24, r.end.y - top - 30.0))
		_footer(r, "Esc schließen")
		return
	# Links: Raster mit allem, was man aufwerten kann
	var ca := Rect2(r.position.x + 12, top, 222, r.end.y - top - 30.0)
	_card(ca, "Waffen und Rüstung")
	for i in keys.size():
		var cr := Rect2(ca.position.x + 8.0 + float(i % 6) * 35.0, ca.position.y + 22.0 + float(i / 6) * 35.0, 31, 31)
		if cr.end.y > ca.end.y - 4.0:
			break
		_hit(cr, "fk", i)
		_slot2(cr, i == forge_sel, _is_hover("fk", i))
		_forge_item(cr, keys[i], false)
	if keys.is_empty():
		return
	var key: String = keys[forge_sel]
	var cb := Rect2(ca.end.x + 10, top, r.end.x - ca.end.x - 22.0, ca.size.y)
	_card(cb)
	if forge_tab == 0:
		_forge_enhance(cb, key)
	else:
		_forge_sockets(cb, key)
	_footer(r, "Esc schließen")


func _forge_enhance(cb: Rect2, key: String) -> void:
	var gr = game.gear
	var l: int = gr.plus_of(key)
	if forge_anim >= 0.0 and forge_key != "":
		key = forge_key
		l = gr.plus_of(key)
	var ir := Rect2(cb.position.x + 16, cb.position.y + 14, 52, 52)
	_slot2(ir, true, false)
	_forge_item(ir, key, false)
	var nm := forge_name(key)
	var col: Color = gr.plus_col(l, game.anim_t) if l >= 5 else UI_GOLD
	_text(Vector2(ir.end.x + 12, ir.position.y + 16), ("+%d  " % l if l > 0 else "") + nm, S_LG, col, HORIZONTAL_ALIGNMENT_LEFT, cb.size.x - 100.0)
	var line := ""
	if key.begins_with("w:"):
		var wid := key.substr(2)
		var base: float = game.weapon_dmg(wid) / gr.plus_mult(l)
		line = "Schaden %d" % int(game.weapon_dmg(wid))
		if l < gr.MAX_PLUS:
			line += "  →  %d" % int(base * gr.plus_mult(l + 1))
	else:
		var aid := key.substr(2)
		if str(game.hero.ARMOR[aid][0]) == "schild":
			line = "Block +%d %%" % l + ("  →  +%d %%" % (l + 1) if l < gr.MAX_PLUS else "")
		else:
			line = "Rüstung +%d" % (l / 2) + ("  →  +%d" % ((l + 1) / 2) if l < gr.MAX_PLUS else "")
	_text(Vector2(ir.end.x + 12, ir.position.y + 32), line, S_SM, C_TXT)
	# 20 Rauten: wie weit ist es schon?
	for i in gr.MAX_PLUS:
		var dp := Vector2(ir.end.x + 16 + float(i) * 11.0, ir.position.y + 46)
		var dc: Color = gr.plus_col(i + 1, game.anim_t) if i + 1 >= 5 else Color(0.85, 0.85, 0.95)
		var on = i < l
		var sz := 3.5 if on else 2.5
		draw_colored_polygon(PackedVector2Array([dp + Vector2(0, -sz), dp + Vector2(sz, 0), dp + Vector2(0, sz), dp + Vector2(-sz, 0)]),
				dc if on else Color(1, 1, 1, 0.12))
	var y := ir.end.y + 20.0
	if l >= gr.MAX_PLUS:
		_text(Vector2(cb.position.x, y + 30), "Höchste Stufe erreicht - eine Legende!", S_MD, UI_GOLD, HORIZONTAL_ALIGNMENT_CENTER, cb.size.x)
	else:
		var st: String = gr.stone_for(l)
		var hs: int = gr.have(st)
		var sr := Rect2(cb.position.x + 16, y, cb.size.x - 32, 26)
		_grad_rr(sr, 6.0, Color(1, 1, 1, 0.05), Color(1, 1, 1, 0.02))
		draw_texture_rect(gr.icon_of(st), Rect2(sr.position + Vector2(5, 3), Vector2(20, 20)), false)
		_text(Vector2(sr.position.x + 30, sr.position.y + 11), gr.name_of(st), S_SM, gr.col_of(st))
		_text(Vector2(sr.position.x + 30, sr.position.y + 21), "du hast %d  ·  1 nötig" % hs, S_XS, C_GOOD if hs > 0 else C_BAD)
		_text(Vector2(sr.position.x, sr.position.y + 17), "%d Münzen" % gr.cost_for(l), S_SM, UI_GOLD if game.coins >= gr.cost_for(l) else C_BAD,
				HORIZONTAL_ALIGNMENT_RIGHT, sr.size.x - 8.0)
		y += 34.0
		# Chance
		var ch: int = gr.chance(l, forge_glueck and gr.have("glueck") > 0)
		_text(Vector2(cb.position.x + 16, y + 12), "Chance", S_SM, C_MUT)
		var chc := Color(1.0, 0.85, 0.4) if ch >= 50 else (Color(1.0, 0.6, 0.3) if ch >= 15 else Color(1.0, 0.4, 0.35))
		_text(Vector2(cb.position.x + 70, y + 14), "%d %%" % ch, S_LG + 4, chc)
		_meter(Rect2(cb.position.x + 140, y + 6, cb.size.x - 160, 6), float(ch) / 100.0, chc)
		y += 24.0
		# Zusätze
		var opts := [["schutz", "Schutzrune: bei Fehlschlag nichts verlieren"], ["glueck", "Glücksstein: +10 % Chance"]]
		for i in 2:
			var oid: String = opts[i][0]
			var on: bool = forge_schutz if i == 0 else forge_glueck
			var hv: int = gr.have(oid)
			var orr := Rect2(cb.position.x + 16, y, cb.size.x - 32, 16)
			_hit(orr, "fopt", i)
			var bx := Rect2(orr.position + Vector2(2, 3), Vector2(10, 10))
			_grad_rr(bx, 3.0, Color(0.1, 0.07, 0.15), Color(0.05, 0.03, 0.08))
			_rim_rr(bx, 3.0, Color(1.0, 0.8, 0.45, 0.6))
			if on and hv > 0:
				draw_line(bx.position + Vector2(2, 5), bx.position + Vector2(4.5, 8), UI_GOLD, 1.5)
				draw_line(bx.position + Vector2(4.5, 8), bx.position + Vector2(8.5, 2), UI_GOLD, 1.5)
			draw_texture_rect(gr.icon_of(oid), Rect2(orr.position + Vector2(16, 1), Vector2(14, 14)), false, Color(1, 1, 1, 1.0 if hv > 0 else 0.4))
			_text(Vector2(orr.position.x + 34, orr.position.y + 11), "%s  (%d)" % [opts[i][1], hv], S_XS + 1, C_TXT if hv > 0 else C_MUT)
			y += 17.0
		y += 2.0
		var warn := "Bis +4 geht nichts verloren außer dem Stein." if not gr.drops_on_fail(l) else "Achtung: Schlägt es fehl, fällt es auf +%d zurück." % (l - 1)
		if forge_schutz and gr.have("schutz") > 0 and gr.drops_on_fail(l):
			warn = "Die Schutzrune bewahrt dich vor dem Zurückfallen."
		_text(Vector2(cb.position.x + 16, y + 8), warn, S_XS + 1, C_MUT if not gr.drops_on_fail(l) else Color(1.0, 0.7, 0.5))
		var br := Rect2(cb.position.x + 16, cb.end.y - 30, cb.size.x - 32, 22)
		var can: bool = hs > 0 and game.coins >= gr.cost_for(l) and forge_anim < 0.0
		_btn2(br, "Aufwerten!  (E)", true, "fgo", 0, can)
	# Aufladen und Ergebnis
	if forge_anim >= 0.0:
		_forge_anim_draw(ir, cb)


func forge_start() -> void:
	var keys := forge_keys()
	if forge_anim >= 0.0 or keys.is_empty():
		return
	var key: String = keys[forge_sel]
	var gr = game.gear
	var l: int = gr.plus_of(key)
	if l >= gr.MAX_PLUS or gr.have(gr.stone_for(l)) <= 0 or game.coins < gr.cost_for(l):
		game._say("Dafür fehlt dir noch etwas (Stein oder Münzen)")
		game._play("nope", -6.0)
		return
	forge_key = key
	forge_anim = 0.0
	forge_res = {}
	game._play("magic", -6.0, 0.8)


func _forge_anim_draw(ir: Rect2, cb: Rect2) -> void:
	forge_anim += _dt
	var c := ir.get_center()
	if forge_anim < 1.1:
		# Stein fliegt in den Gegenstand, Funken wirbeln
		var u := forge_anim / 1.1
		var st: String = game.gear.stone_for(game.gear.plus_of(forge_key))
		var sp := Vector2(cb.position.x + 40, cb.position.y + 120).lerp(c, ease(u, 0.4))
		draw_texture_rect(game.gear.icon_of(st), Rect2(sp - Vector2(8, 8), Vector2(16, 16)), false, Color(1, 1, 1, 1.0 - u * 0.6))
		for i in 10:
			var an := u * TAU * 3.0 + TAU * float(i) / 10.0
			var rr := 34.0 * (1.0 - u) + 6.0
			draw_circle(c + Vector2(cos(an), sin(an)) * rr, 1.5, Color(1.0, 0.85, 0.5, 0.8))
		draw_circle(c, 10.0 + u * 20.0, Color(1.0, 0.9, 0.6, 0.12 * u))
		return
	if forge_res.is_empty():
		forge_res = game.gear.enhance(forge_key, forge_schutz, forge_glueck)
		if bool(forge_res["ok"]):
			game._play("powerup", -2.0, 1.0 + float(forge_res["to"]) * 0.02)
			if int(forge_res["to"]) >= 10:
				game.play_jingle("victory")
		else:
			game._play("stone", 0.0, 0.6)
			game._play("nope", -4.0)
		game._save_game()
	var v := forge_anim - 1.1
	var ok: bool = forge_res.get("ok", false)
	var col := Color(1.0, 0.85, 0.4) if ok else Color(0.6, 0.6, 0.7)
	if ok:
		for i in 12:
			var an := TAU * float(i) / 12.0 + v
			draw_line(c, c + Vector2.from_angle(an) * (20.0 + v * 60.0), Color(1.0, 0.9, 0.6, maxf(0.0, 0.7 - v * 0.4)), 2.0)
		draw_circle(c, 8.0 + v * 50.0, Color(1.0, 0.95, 0.7, maxf(0.0, 0.35 - v * 0.2)))
	else:
		for i in 8:
			var an := TAU * float(i) / 8.0
			draw_circle(c + Vector2.from_angle(an) * v * 30.0, 5.0 - v * 2.0, Color(0.4, 0.4, 0.45, maxf(0.0, 0.6 - v * 0.3)))
	var head := ("ERFOLG!  +%d" % int(forge_res.get("to", 0))) if ok else "Fehlgeschlagen"
	var box := Rect2(cb.position.x + 20, cb.position.y + cb.size.y * 0.42, cb.size.x - 40, 46)
	var al := clampf(minf(v * 4.0, (2.6 - v) * 2.0), 0.0, 1.0)
	_grad_rr(box, 10.0, Color(0.16, 0.1, 0.22, 0.95 * al), Color(0.08, 0.05, 0.12, 0.95 * al))
	_rim_rr(box, 10.0, Color(col.r, col.g, col.b, 0.8 * al))
	_text(Vector2(box.position.x, box.position.y + 20), head, S_LG + 4, Color(col.r, col.g, col.b, al), HORIZONTAL_ALIGNMENT_CENTER, box.size.x)
	_text(Vector2(box.position.x, box.position.y + 36), str(forge_res.get("why", "")), S_SM, Color(C_TXT.r, C_TXT.g, C_TXT.b, al), HORIZONTAL_ALIGNMENT_CENTER, box.size.x)
	if v > 2.6:
		forge_anim = -1.0
		forge_key = ""


func _forge_sockets(cb: Rect2, key: String) -> void:
	var gr = game.gear
	var ir := Rect2(cb.position.x + 16, cb.position.y + 14, 40, 40)
	_slot2(ir, true, false)
	_forge_item(ir, key, false)
	_text(Vector2(ir.end.x + 10, ir.position.y + 16), forge_name(key), S_MD, UI_GOLD)
	_text(Vector2(ir.end.x + 10, ir.position.y + 30), ("Waffe: Rubin, Topas, Smaragd" if key.begins_with("w:") else "Rüstung: Saphir, Seelenkristall"), S_XS + 1, C_MUT)
	var sl: Array = gr.socket_list(key)
	var y := ir.end.y + 14.0
	_cap(Vector2(cb.position.x + 16, y), "Sockel  (klicken = herausnehmen, 50 Münzen)")
	y += 8.0
	for i in sl.size():
		var sr := Rect2(cb.position.x + 16 + float(i) * 118.0, y, 112, 40)
		var gid: String = str(sl[i])
		_hit(sr, "fsock", i)
		_grad_rr(sr, 8.0, Color(1, 1, 1, 0.08 if _is_hover("fsock", i) else 0.04), Color(1, 1, 1, 0.01))
		var cc := sr.position + Vector2(20, 20)
		draw_circle(cc, 15.0, Color(0.03, 0.02, 0.06, 0.9))
		draw_arc(cc, 15.0, 0.0, TAU, 24, Color(1.0, 0.8, 0.45, 0.6), 1.5, true)
		if gid != "":
			var gcol: Color = gr.col_of(gid)
			draw_circle(cc, 13.0, Color(gcol.r, gcol.g, gcol.b, 0.18 + 0.08 * sin(game.anim_t * 3.0)))
			draw_texture_rect(gr.icon_of(gid), Rect2(cc - Vector2(10, 10), Vector2(20, 20)), false)
			var gp: PackedStringArray = gid.split(":")
			var gd: Array = gr.GEMS[gp[0]]
			_text(Vector2(sr.position.x + 40, sr.position.y + 16), gr.name_of(gid), S_XS + 1, gcol)
			_text(Vector2(sr.position.x + 40, sr.position.y + 28), str(gd[2]) % int(gd[1][int(gp[1]) - 1]), S_XS, C_TXT, HORIZONTAL_ALIGNMENT_LEFT, 70.0)
		else:
			_text(Vector2(sr.position.x + 40, sr.position.y + 23), "leer", S_SM, C_MUT)
	y += 54.0
	_cap(Vector2(cb.position.x + 16, y), "Deine Edelsteine  (klicken = einsetzen)")
	y += 8.0
	var want := "w" if key.begins_with("w:") else "a"
	var n := 0
	for gt in gr.GEM_ORDER:
		if str(gr.GEMS[gt][4]) != want:
			continue
		for tier in [1, 2, 3]:
			var gid2 := "%s:%d" % [gt, tier]
			var cnt: int = gr.have(gid2)
			var gr2 := Rect2(cb.position.x + 14 + float(n % 9) * 35.0 + float(n / 3 % 3) * 3.0, y + float(n / 9) * 35.0, 31, 31)
			_hit(gr2, "fgem", n)
			_slot2(gr2, false, _is_hover("fgem", n) and cnt > 0)
			draw_texture_rect(gr.icon_of(gid2), Rect2(gr2.position + Vector2(5, 5), Vector2(21, 21)), false, Color(1, 1, 1, 1.0 if cnt > 0 else 0.25))
			_text(Vector2(gr2.position.x + 3, gr2.position.y + 10), gr.ROMAN[tier], S_XS, gr.col_of(gid2))
			if cnt > 0:
				_badge(gr2.end + Vector2(1, 1), str(cnt), C_GOOD)
			n += 1
	var hov := ""
	for i2 in n:
		if _is_hover("fgem", i2):
			hov = forge_gem_list(key)[i2]
	if hov != "":
		var hp: PackedStringArray = hov.split(":")
		var hd: Array = gr.GEMS[hp[0]]
		_text(Vector2(cb.position.x + 16, cb.end.y - 10), "%s: %s" % [gr.name_of(hov), str(hd[2]) % int(hd[1][int(hp[1]) - 1])], S_SM, gr.col_of(hov))


## Reihenfolge der Edelstein-Felder auf der Sockel-Seite
func forge_gem_list(key: String) -> Array:
	var out: Array = []
	var want := "w" if key.begins_with("w:") else "a"
	for gt in game.gear.GEM_ORDER:
		if str(game.gear.GEMS[gt][4]) == want:
			for tier in [1, 2, 3]:
				out.append("%s:%d" % [gt, tier])
	return out


func _forge_gems(r: Rect2) -> void:
	var gr = game.gear
	_card(r, "Steine und Edelsteine  ·  3 gleiche verschmelzen zu 1 besseren")
	var y := r.position.y + 26.0
	var x := r.position.x + 14.0
	# Aufwertsteine und Besonderes
	for i in gr.ITEM_ORDER.size():
		var id: String = gr.ITEM_ORDER[i]
		var cr := Rect2(x + float(i) * 94.0, y, 88, 34)
		_grad_rr(cr, 6.0, Color(1, 1, 1, 0.05), Color(1, 1, 1, 0.02))
		draw_texture_rect(gr.icon_of(id), Rect2(cr.position + Vector2(4, 5), Vector2(24, 24)), false)
		_text(Vector2(cr.position.x + 32, cr.position.y + 14), gr.name_of(id), S_XS - 1, gr.col_of(id), HORIZONTAL_ALIGNMENT_LEFT, 56.0)
		_text(Vector2(cr.position.x + 32, cr.position.y + 27), "x %d" % gr.have(id), S_SM, C_TXT)
	if gr.have("ei") > 0:
		_btn2(Rect2(x + 5.0 * 94.0, y + 38, 88, 16), "Ausbrüten", true, "fhatch", 0)
	y += 58.0
	# Edelsteine: 5 Arten x 3 Stufen
	for gi in gr.GEM_ORDER.size():
		var gt: String = gr.GEM_ORDER[gi]
		var gd: Array = gr.GEMS[gt]
		var ry := y + float(gi) * 28.0
		_text(Vector2(x, ry + 17), str(gd[0]), S_SM, gd[3])
		_text(Vector2(x, ry + 27), (str(gd[2]) % int(gd[1][0])) + (" (Waffe)" if str(gd[4]) == "w" else " (Rüstung)"), S_XS - 1, C_MUT)
		for tier in [1, 2, 3]:
			var gid := "%s:%d" % [gt, tier]
			var cx := x + 130.0 + float(tier - 1) * 140.0
			var sr := Rect2(cx, ry + 2, 28, 28)
			_slot2(sr, false, false)
			draw_texture_rect(gr.icon_of(gid), Rect2(sr.position + Vector2(4, 4), Vector2(20, 20)), false, Color(1, 1, 1, 1.0 if gr.have(gid) > 0 else 0.3))
			_text(Vector2(sr.position.x + 2, sr.position.y + 9), gr.ROMAN[tier], S_XS, gd[3])
			_text(Vector2(sr.end.x + 4, ry + 18), "x %d" % gr.have(gid), S_SM, C_TXT)
			if tier < 3:
				_btn2(Rect2(sr.end.x + 34, ry + 7, 66, 16), "3 → 1", false, "fcomb", gi * 3 + tier, gr.have(gid) >= 3)


# =====================================================================
# Kostüm: Flügel und Beute-Drachen
# =====================================================================
func _draw_costume() -> void:
	var gr = game.gear
	_tabbar("kostuem")
	var r := Rect2(18, 32, 604, 314)
	_shell(r, "Kostüm", "Flügel und Beute-Drachen · Kampfkraft %d" % gr.power(), "rpg_lightning")
	var top := r.position.y + 54.0
	var ca := Rect2(r.position.x + 12, top, 150, r.end.y - top - 30.0)
	var cb := Rect2(ca.end.x + 10, top, 220, ca.size.y)
	var cc := Rect2(cb.end.x + 10, top, r.end.x - cb.end.x - 22.0, ca.size.y)
	_card(ca, "Vorschau")
	_card(cb, "Flügel")
	_card(cc, "Beute-Drachen")
	# Vorschau: Figur mit Flügeln und Drachen
	var fp := Vector2(ca.get_center().x, ca.position.y + 150.0)
	draw_set_transform(fp, 0.0, Vector2(1.0, 0.35))
	draw_circle(Vector2.ZERO, 26.0, Color(0, 0, 0, 0.3))
	draw_set_transform_matrix(Transform2D.IDENTITY)
	gr.draw_wings(self, fp, false, game.anim_t, false, gr.wing, 3.0)
	var tex: Texture2D = game.player_tex["idle"]
	var f := int(game.anim_t * 6.0) % int(game.ANIM_FRAMES["idle"])
	var hd: float = game.PLAYER_HD
	draw_set_transform(fp, 0.0, Vector2(3.0, 3.0) * game.PLAYER_SCALE)
	draw_texture_rect_region(tex, Rect2(-game.PLAYER_ANCHOR, game.PLAYER_FRAME), Rect2(f * game.PLAYER_FRAME.x * hd, 0, game.PLAYER_FRAME.x * hd, game.PLAYER_FRAME.y * hd))
	draw_set_transform_matrix(Transform2D.IDENTITY)
	if gr.pet != "":
		var pt: Texture2D = gr.tex("drache_" + gr.pet)
		if pt != null:
			var pf := int(game.anim_t * 8.0) % 4
			draw_texture_rect_region(pt, Rect2(fp + Vector2(30, -96 + sin(game.anim_t * 2.0) * 4.0), Vector2(32, 32)), Rect2(pf * 16, 0, 16, 16))
	_text(Vector2(ca.position.x, ca.end.y - 22), gr.WINGS[gr.wing][0] if gr.wing != "" else "keine Flügel", S_SM, UI_GOLD, HORIZONTAL_ALIGNMENT_CENTER, ca.size.x)
	_text(Vector2(ca.position.x, ca.end.y - 10), gr.PETS[gr.pet][0] if gr.pet != "" else "kein Drache", S_XS + 1, C_TXT, HORIZONTAL_ALIGNMENT_CENTER, ca.size.x)
	# Flügel
	var info := ""
	for i in gr.WING_ORDER.size():
		var wid: String = gr.WING_ORDER[i]
		var own: bool = gr.wings_owned.has(wid)
		var wr := Rect2(cb.position.x + 8.0 + float(i % 4) * 52.0, cb.position.y + 22.0 + float(i / 4) * 66.0, 48, 62)
		_hit(wr, "cwing", i)
		var hv := _is_hover("cwing", i)
		_slot2(wr, gr.wing == wid, hv)
		gr.draw_wings(self, wr.position + Vector2(24, 50), false, game.anim_t + float(i), false, wid, 1.0, 1.0 if own else 0.18)
		if not own:
			_text(Vector2(wr.position.x, wr.position.y + 36), "?", S_LG, C_MUT, HORIZONTAL_ALIGNMENT_CENTER, wr.size.x)
		_text(Vector2(wr.position.x, wr.end.y - 4), str(gr.WING_SHORT[wid]), S_XS - 1, C_TXT if own else C_MUT, HORIZONTAL_ALIGNMENT_CENTER, wr.size.x)
		if hv:
			info = "%s: +%d %% Tempo. %s" % [gr.WINGS[wid][0], int(gr.WINGS[wid][5]), "Klicken = anziehen / ausziehen" if own else "Woher: " + str(gr.WINGS[wid][6])]
	# Drachen
	for i in gr.PET_ORDER.size():
		var pid: String = gr.PET_ORDER[i]
		var own2: bool = gr.pets_owned.has(pid)
		var pr := Rect2(cc.position.x + 8.0 + float(i % 4) * 47.0, cc.position.y + 22.0 + float(i / 4) * 66.0, 43, 62)
		_hit(pr, "cpet", i)
		var hv2 := _is_hover("cpet", i)
		var rc: Color = game.ItemsScript.RAR_COL[int(gr.PETS[pid][4])]
		_slot2(pr, gr.pet == pid, hv2, rc if int(gr.PETS[pid][4]) > 0 else Color(0, 0, 0, 0))
		var pt2: Texture2D = gr.tex("drache_" + pid)
		if pt2 != null:
			var pf2 := int(game.anim_t * 8.0 + float(i)) % 4 if own2 else 0
			draw_texture_rect_region(pt2, Rect2(pr.position + Vector2(5.5, 8), Vector2(32, 32)), Rect2(pf2 * 16, 0, 16, 16), Color(1, 1, 1) if own2 else Color(0.1, 0.08, 0.15, 0.8))
		_text(Vector2(pr.position.x, pr.end.y - 4), str(gr.PET_SHORT[pid]), S_XS - 1, C_TXT if own2 else C_MUT, HORIZONTAL_ALIGNMENT_CENTER, pr.size.x)
		if hv2:
			info = "%s: %s. %s" % [gr.PETS[pid][0], gr.PETS[pid][3], "Klicken = mitnehmen / nach Hause schicken" if own2 else "Schlüpft aus einem Drachenei (Bosse, Bruno)"]
	if info == "":
		info = "Beute-Drachen sammeln in Höhlen die Beute für dich ein und geben einen Bonus."
	_text(Vector2(r.position.x + 12, r.end.y - 14), info, S_SM, C_TXT, HORIZONTAL_ALIGNMENT_LEFT, r.size.x - 24.0)
