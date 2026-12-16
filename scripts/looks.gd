extends RefCounted
## Aussehen: Farbtausch (Paletten) für Held und Stadtbewohner. Die Sunnyside-Figuren nutzen wenige feste
## Farben (Haut, Haar, Kleidung, Akzent); wir ersetzen sie pixelgenau und merken uns das Ergebnis.

const HAIR_NAMES := ["Feuerrot", "Kastanie", "Schwarz", "Blond", "Silber", "Himmelblau", "Waldgrün", "Rosa", "Orange", "Violett", "Weiß", "Dunkelbraun"]
const HAIR_MID := [Color8(228, 59, 68), Color8(140, 85, 55), Color8(52, 48, 60), Color8(235, 200, 95), Color8(175, 180, 195), Color8(70, 140, 225),
		Color8(70, 160, 90), Color8(240, 130, 180), Color8(235, 135, 40), Color8(140, 85, 200), Color8(240, 240, 245), Color8(90, 58, 42)]
const SKIN_NAMES := ["Hell", "Sehr hell", "Gebräunt", "Karamell", "Braun", "Dunkel"]
const SKIN_MID := [Color8(232, 173, 125), Color8(247, 208, 178), Color8(205, 145, 100), Color8(170, 112, 76), Color8(128, 82, 56), Color8(92, 58, 42)]
const CLOTH_NAMES := ["Marine", "Waldgrün", "Burgund", "Senf", "Türkis", "Grau", "Flieder", "Ziegelrot", "Himmelblau", "Schwarz", "Rosé", "Oliv"]
const CLOTH_MID := [Color8(55, 68, 100), Color8(48, 100, 72), Color8(128, 40, 72), Color8(200, 150, 40), Color8(40, 140, 150), Color8(100, 104, 116),
		Color8(130, 105, 170), Color8(170, 70, 50), Color8(80, 130, 200), Color8(44, 44, 52), Color8(210, 120, 150), Color8(110, 120, 55)]
const ACC_NAMES := ["Rot", "Gold", "Grün", "Blau", "Weiß", "Orange", "Violett", "Schwarz"]
const ACC_MID := [Color8(233, 50, 69), Color8(240, 190, 50), Color8(80, 190, 90), Color8(70, 130, 235), Color8(235, 235, 240), Color8(240, 130, 40), Color8(160, 90, 220), Color8(60, 58, 70)]

static var _cache: Dictionary = {}
static var _maps: Dictionary = {}


static func _k(c: Color) -> Array:
	return [int(roundf(c.r * 255.0)), int(roundf(c.g * 255.0)), int(roundf(c.b * 255.0))]


static func _put(m: Dictionary, src: Color, dst: Color) -> void:
	var s: Array = _k(src)
	var dv: Array = _k(dst)
	var dcode: int = (int(dv[0]) << 16) | (int(dv[1]) << 8) | int(dv[2])
	for dr in range(-1, 2):
		for dg in range(-1, 2):
			for db in range(-1, 2):
				var key: int = ((int(s[0]) + dr) << 16) | ((int(s[1]) + dg) << 8) | (int(s[2]) + db)
				m[key] = dcode


static func _light(c: Color, a: float) -> Color:
	return c.lerp(Color(1, 1, 1), a)


static func _dark(c: Color, a: float) -> Color:
	return c.lerp(Color(0, 0, 0), a)


static func _map(skin: int, hc: int, cl: int, ac: int) -> Dictionary:
	var mk: String = "%d|%d|%d|%d" % [skin, hc, cl, ac]
	if _maps.has(mk):
		return _maps[mk]
	var m: Dictionary = {}
	if skin != 0:
		var sm: Color = SKIN_MID[skin]
		_put(m, Color8(232, 173, 125), sm)
		_put(m, Color8(229, 174, 120), sm)
		_put(m, Color8(200, 127, 91), _dark(sm, 0.2))
		_put(m, Color8(187, 109, 83), _dark(sm, 0.28))
	if hc != 0:
		var hm: Color = HAIR_MID[hc]
		_put(m, Color8(228, 59, 68), hm)
		_put(m, Color8(237, 82, 89), _light(hm, 0.18))
		_put(m, Color8(162, 38, 51), _dark(hm, 0.36))
	if cl != 0:
		var cm: Color = CLOTH_MID[cl]
		_put(m, Color8(55, 68, 100), cm)
		_put(m, Color8(58, 68, 102), cm)
		_put(m, Color8(37, 44, 67), _dark(cm, 0.33))
	if ac != 0:
		var am: Color = ACC_MID[ac]
		_put(m, Color8(233, 50, 69), am)
		_put(m, Color8(250, 113, 122), _light(am, 0.4))
		_put(m, Color8(165, 31, 51), _dark(am, 0.3))
	_maps[mk] = m
	return m


## Rüstung sichtbar am Helden: Haar wird zum Helm, Hemd/Latzhose zum Panzer, Schuhe zu Stiefeln.
## Farben pro Frisur (aus den Sunnyside-Spielerbildern ermittelt), hell -> dunkel.
const HAIR_COLS := {
	"spikeyhair": [[237, 82, 89], [228, 59, 68], [162, 38, 51]],
	"bowlhair": [[117, 60, 57], [117, 60, 58], [63, 39, 49], [62, 38, 48]],
	"curlyhair": [[148, 85, 66], [98, 53, 48], [98, 52, 48], [99, 53, 49], [99, 53, 48], [62, 41, 51], [62, 40, 50], [62, 39, 49]],
	"longhair": [[246, 147, 69], [225, 116, 24], [225, 116, 23], [224, 115, 23], [186, 78, 42], [148, 70, 38], [148, 69, 38]],
	"mophair": [[211, 99, 73], [197, 129, 88], [190, 74, 47], [145, 64, 45]],
	"shorthair": [[93, 59, 74], [62, 39, 49]],
}
const CHEST_COLS := [[[233, 50, 69], 0.0], [[232, 49, 69], 0.0], [[165, 31, 51], 0.4], [[166, 31, 52], 0.4],
	[[55, 68, 100], 0.18], [[56, 69, 101], 0.18], [[37, 44, 67], 0.5], [[36, 43, 66], 0.5]]
const BOOT_COLS := [[[117, 61, 58], 0.0], [[117, 60, 57], 0.0], [[117, 60, 58], 0.0], [[62, 38, 48], 0.45], [[63, 39, 49], 0.45]]


static func _code(c: Color) -> int:
	var k: Array = _k(c)
	return (int(k[0]) << 16) | (int(k[1]) << 8) | int(k[2])


static func _pk(v: Array) -> int:
	return (int(v[0]) << 16) | (int(v[1]) << 8) | int(v[2])


## cols = [Helm, Brust, Stiefel] (Color oder null). Metall bekommt Glanz: helle Töne heller, dunkle dunkler.
static func armor(tex: Texture2D, style: String, cols: Array, key: String) -> Texture2D:
	if cols[0] == null and cols[1] == null and cols[2] == null:
		return tex
	var ck: String = "arm|" + key
	if _cache.has(ck):
		return _cache[ck]
	var m: Dictionary = {}
	var hair: Array = HAIR_COLS.get(style, [])
	var hairset := {}
	for hcv in hair:
		hairset[_pk(hcv)] = true
	if cols[0] != null:
		var hm: Color = cols[0]
		var n: int = hair.size()
		for k in n:
			var t: float = float(k) / maxf(1.0, float(n - 1))
			var c: Color = _light(hm, 0.35 * (1.0 - t * 2.0)) if t < 0.5 else _dark(hm, (t - 0.5) * 0.9)
			m[_pk(hair[k])] = _code(c)
	if cols[1] != null:
		var bm: Color = cols[1]
		for cc in CHEST_COLS:
			var pk: int = _pk(cc[0])
			if not hairset.has(pk):
				m[pk] = _code(_dark(bm, float(cc[1])) if float(cc[1]) > 0.0 else _light(bm, 0.1))
	if cols[2] != null:
		var sm: Color = cols[2]
		for bc in BOOT_COLS:
			var pk2: int = _pk(bc[0])
			if not hairset.has(pk2):
				m[pk2] = _code(_dark(sm, float(bc[1])))
	var img: Image = tex.get_image()
	img.convert(Image.FORMAT_RGBA8)
	var d: PackedByteArray = img.get_data()
	var nn: int = d.size()
	var i: int = 0
	while i < nn:
		if d[i + 3] != 0:
			var kk: int = (d[i] << 16) | (d[i + 1] << 8) | d[i + 2]
			if m.has(kk):
				var c2: int = m[kk]
				d[i] = (c2 >> 16) & 255
				d[i + 1] = (c2 >> 8) & 255
				d[i + 2] = c2 & 255
		i += 4
	var out: Image = Image.create_from_data(img.get_width(), img.get_height(), false, Image.FORMAT_RGBA8, d)
	var res: ImageTexture = ImageTexture.create_from_image(out)
	_cache[ck] = res
	return res


## Liefert die Textur mit getauschten Farben (look = [Haut, Haar, Kleidung, Akzent], je Index in den Paletten).
static func recolor(tex: Texture2D, look: Array, key: String = "") -> Texture2D:
	var skin: int = int(look[0])
	var hc: int = int(look[1])
	var cl: int = int(look[2])
	var ac: int = int(look[3])
	if skin == 0 and hc == 0 and cl == 0 and ac == 0:
		return tex
	var ck: String = "%s|%d|%d|%d|%d" % [tex.resource_path if key == "" else key, skin, hc, cl, ac]
	if _cache.has(ck):
		return _cache[ck]
	var img: Image = tex.get_image()
	img.convert(Image.FORMAT_RGBA8)
	var d: PackedByteArray = img.get_data()
	var m: Dictionary = _map(skin, hc, cl, ac)
	var n: int = d.size()
	var i: int = 0
	while i < n:
		if d[i + 3] != 0:
			var pkey: int = (d[i] << 16) | (d[i + 1] << 8) | d[i + 2]
			if m.has(pkey):
				var c: int = m[pkey]
				d[i] = (c >> 16) & 255
				d[i + 1] = (c >> 8) & 255
				d[i + 2] = c & 255
		i += 4
	var out: Image = Image.create_from_data(img.get_width(), img.get_height(), false, Image.FORMAT_RGBA8, d)
	var res: ImageTexture = ImageTexture.create_from_image(out)
	_cache[ck] = res
	return res
