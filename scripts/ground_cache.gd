extends Node2D
## Boden-Zwischenspeicher: der Boden wird in Stücken von 16 x 16 Kacheln nur EINMAL gezeichnet
## (je ein eigenes CanvasItem), statt jedes Bild neu. Das spart viel Rechenzeit pro Bild,
## damit Laufen und mitlaufende Karte flüssig bleiben. Neue Stücke entstehen vor dem Sichtfeld,
## höchstens zwei pro Bild; sichtbare fehlende Stücke werden sofort gebaut.
## Lieferanten: wildnis.gd (Wildnis) und main.gd (Hof und Stadt, mit Grashalmen im Wind).

const CH := 16
const T := 16

const BLADE_SHADER := """
shader_type canvas_item;
uniform float t = 0.0;
uniform float amp = 1.0;
uniform vec2 ppos = vec2(0.0);
void vertex() {
	float w = UV.x;
	if (w > 0.0) {
		vec2 wp = VERTEX;
		float wave = sin(t * 1.7 - wp.x / 16.0 * 0.22 + wp.y / 16.0 * 0.07);
		float sw = (wave * amp + sin(t * 2.6 + UV.y) * 0.35) * 0.5;
		vec2 d = wp - ppos;
		float d2 = dot(d, d);
		if (d2 < 196.0) {
			sw += sign(d.x) * (14.0 - sqrt(d2)) * 0.35;
		}
		VERTEX.x += sw * w;
	}
}
"""

var g: Node
var src = null
var tag := ""
var chunks := {}         # Vector2i -> Chunk
var _ver := -1
var _season := -1
var blade_mat: ShaderMaterial
var groot: Node2D        # Boden-Stücke
var oroot: Node2D        # Licht-/Schattenflecken über dem Boden
var broot: Node2D        # Grashalme darüber (damit Halme nicht vom Nachbarstück verdeckt werden)


class Chunk extends Node2D:
	var cache
	var c := Vector2i.ZERO
	var sig := 0
	var blades: Node2D
	var over: Node2D

	func _draw() -> void:
		var x0 := c.x * 16
		var y0 := c.y * 16
		cache.src.draw_ground_chunk(self, x0, y0, x0 + 15, y0 + 15)


class Over extends Node2D:
	var ch

	func _draw() -> void:
		var x0: int = ch.c.x * 16
		var y0: int = ch.c.y * 16
		ch.cache.src.draw_chunk_over(self, x0, y0, x0 + 15, y0 + 15)


class Blades extends Node2D:
	var mesh: ArrayMesh

	func _draw() -> void:
		if mesh != null:
			draw_mesh(mesh, null)


func setup(game: Node) -> void:
	g = game
	show_behind_parent = true
	var sh := Shader.new()
	sh.code = BLADE_SHADER
	blade_mat = ShaderMaterial.new()
	blade_mat.shader = sh
	groot = Node2D.new()
	add_child(groot)
	oroot = Node2D.new()
	add_child(oroot)
	broot = Node2D.new()
	add_child(broot)


func clear() -> void:
	for k in chunks.keys():
		_free(chunks[k])
	chunks.clear()


func _free(ch: Chunk) -> void:
	if ch.blades != null:
		ch.blades.queue_free()
	if ch.over != null:
		ch.over.queue_free()
	ch.queue_free()


func _origin() -> Vector2:
	return src.ORIGIN if tag == "wild" else Vector2.ZERO


func _process(_delta: float) -> void:
	if g == null or g.cam == null:
		return
	var want = null
	var wtag := ""
	if g.dun:
		pass
	elif g.area == "wild" and not g.indoor:
		want = g.wildnis
		wtag = "wild"
	elif g.gc_cached_area():
		want = g
		wtag = "map"
	if want != src or wtag != tag:
		clear()
		src = want
		tag = wtag
	visible = src != null
	if src == null:
		return
	if tag == "wild" and (int(src.ground_ver) != _ver or int(g.season) != _season):
		_ver = int(src.ground_ver)
		_season = int(g.season)
		clear()
	if tag == "map":
		blade_mat.set_shader_parameter("t", float(g.anim_t))
		blade_mat.set_shader_parameter("amp", 0.9 + float(g.wild.gust) * 2.4)
		blade_mat.set_shader_parameter("ppos", g.player)
	var center: Vector2 = g.cam.get_screen_center_position()
	var org := _origin()
	var half := Vector2(g.VW, g.VH) * 0.5 + Vector2(8, 8)
	var cs := float(CH * T)
	var v0 := ((center - half - org) / cs).floor()
	var v1 := ((center + half - org) / cs).floor()
	var built := 0
	for cy in range(int(v0.y) - 1, int(v1.y) + 2):
		for cx in range(int(v0.x) - 1, int(v1.x) + 2):
			var k := Vector2i(cx, cy)
			var vis := cx >= int(v0.x) and cx <= int(v1.x) and cy >= int(v0.y) and cy <= int(v1.y)
			if chunks.has(k):
				# Hof/Stadt: hat sich im sichtbaren Stück etwas geändert? -> neu malen
				if vis and tag == "map":
					var ch0: Chunk = chunks[k]
					var sg: int = src.gc_sig(cx, cy)
					if sg != ch0.sig:
						ch0.sig = sg
						ch0.queue_redraw()
						ch0.over.queue_redraw()
						_build_blades(ch0)
				continue
			if not vis and built >= 2:
				continue
			var ch := Chunk.new()
			ch.cache = self
			ch.c = k
			groot.add_child(ch)
			chunks[k] = ch
			ch.over = Over.new()
			ch.over.ch = ch
			oroot.add_child(ch.over)
			if tag == "map":
				ch.sig = src.gc_sig(cx, cy)
				_build_blades(ch)
			built += 1
	for k in chunks.keys():
		var kk: Vector2i = k
		if kk.x < int(v0.x) - 3 or kk.x > int(v1.x) + 3 or kk.y < int(v0.y) - 3 or kk.y > int(v1.y) + 3:
			_free(chunks[k])
			chunks.erase(k)


func _build_blades(ch: Chunk) -> void:
	if ch.blades == null:
		ch.blades = Blades.new()
		ch.blades.material = blade_mat
		broot.add_child(ch.blades)
	var x0 := ch.c.x * 16
	var y0 := ch.c.y * 16
	ch.blades.mesh = src.grass_blade_mesh(x0, y0, x0 + 15, y0 + 15)
	ch.blades.queue_redraw()
