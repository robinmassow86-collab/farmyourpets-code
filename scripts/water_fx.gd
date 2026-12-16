extends Node2D
# Wasser-Shader für die Teiche: Tiefenverlauf zum Ufer, Lichtnetz (Kaustiken),
# Himmelsspiegelung und Glitzern. Liegt hinter dem Spielfeld (show_behind_parent),
# das Ufer und alles andere zeichnet main.gd darüber.

const SHADER := """
shader_type canvas_item;
uniform vec3 deep = vec3(0.13, 0.38, 0.72);
uniform vec3 shallow = vec3(0.30, 0.70, 0.88);
uniform float frozen = 0.0;
varying vec2 wp;
float h21(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float vn(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h21(i), h21(i + vec2(1.0, 0.0)), f.x), mix(h21(i + vec2(0.0, 1.0)), h21(i + vec2(1.0, 1.0)), f.x), f.y);
}
float ridge(vec2 p) { return 1.0 - abs(vn(p) * 2.0 - 1.0); }
void vertex() { wp = VERTEX; }
void fragment() {
	vec2 p = floor(wp) + 0.5;
	float t = TIME;
	float d = clamp(COLOR.r, 0.0, 1.0);
	vec3 col = mix(shallow, deep, smoothstep(0.0, 1.0, d));
	// Lichtnetz am Grund
	vec2 q = p / 30.0;
	float c1 = pow(ridge(q + vec2(t * 0.11, t * 0.07)), 10.0);
	float c2 = pow(ridge(q * 1.4 - vec2(t * 0.09, -t * 0.12) + 3.7), 10.0);
	float caus = max(c1, c2) * (0.25 + 0.75 * (1.0 - d * 0.6));
	col += vec3(0.55, 0.85, 1.0) * caus * 0.2;
	// Himmelsspiegelung: breite, langsam ziehende Schlieren
	float sky = vn(vec2(p.x / 60.0 + t * 0.03, p.y / 14.0));
	col = mix(col, vec3(0.75, 0.9, 1.0), smoothstep(0.62, 0.9, sky) * 0.22);
	// Wellenkämme
	float wv = sin(p.y * 0.38 + sin(p.x * 0.06 + t * 1.1) * 2.0 + t * 1.4);
	col += vec3(0.9, 0.97, 1.0) * step(0.93, wv) * step(0.62, vn(p / 11.0 + t * 0.2)) * 0.2;
	// Glitzern
	float sp = h21(floor(p / 2.0));
	float tw = fract(t * 0.35 + sp * 17.0);
	col += vec3(1.0) * step(0.985, sp) * step(tw, 0.12) * 0.75;
	// Eis im Winter
	col = mix(col, vec3(0.82, 0.92, 0.98) + caus * 0.08, frozen * 0.75);
	col = floor(col * 18.0 + 0.5) / 18.0;
	COLOR = vec4(col, 1.0);
}
"""

var g: Node
var _depth: Dictionary = {}
var _mat: ShaderMaterial


func setup(game: Node) -> void:
	g = game
	show_behind_parent = true
	var sh := Shader.new()
	sh.code = SHADER
	_mat = ShaderMaterial.new()
	_mat.shader = sh
	material = _mat


func _process(_d: float) -> void:
	visible = not g.dun and not g.indoor
	if visible:
		_mat.set_shader_parameter("frozen", 1.0 if g.season == 3 else 0.0)
		queue_redraw()


func _is_water(tx: int, ty: int) -> bool:
	if tx < 0 or ty < 0 or tx >= g.W or ty >= g.H:
		return false
	return g.ground[ty * g.W + tx] == g.G_WATER


# Tiefe einer Kachel: Abstand zum nächsten Ufer (0..1)
func _tile_depth(tx: int, ty: int) -> float:
	var key: int = ty * g.W + tx
	if _depth.has(key):
		return _depth[key]
	var best: float = 4.0
	for dy in range(-3, 4):
		for dx in range(-3, 4):
			if not _is_water(tx + dx, ty + dy):
				best = minf(best, sqrt(float(dx * dx + dy * dy)))
	var dv := clampf((best - 0.7) / 3.0, 0.0, 1.0)
	_depth[key] = dv
	return dv


func _wcorner(tx: int, ty: int) -> float:
	var s := 0.0
	for o in [Vector2i(-1, -1), Vector2i(0, -1), Vector2i(-1, 0), Vector2i(0, 0)]:
		if g.wildnis.kind_at(tx + o.x, ty + o.y) == g.wildnis.WA:
			s += g.wildnis.water_depth(tx + o.x, ty + o.y)
	return s * 0.25


func _corner(tx: int, ty: int) -> float:
	# Mittelwert der vier Kacheln an einer Ecke; Land zählt als 0
	var s := 0.0
	for o in [Vector2i(-1, -1), Vector2i(0, -1), Vector2i(-1, 0), Vector2i(0, 0)]:
		var x: int = tx + o.x
		var y: int = ty + o.y
		if _is_water(x, y):
			s += _tile_depth(x, y)
	return s * 0.25


func _draw() -> void:
	var T: float = g.T
	var center: Vector2 = g.cam.get_screen_center_position()
	var view: Rect2 = Rect2(center - Vector2(g.VW, g.VH) * 0.5 - Vector2(24, 24), Vector2(g.VW + 48, g.VH + 48))
	var x0: int = maxi(0, floori(view.position.x / T))
	var x1: int = mini(g.W - 1, floori(view.end.x / T))
	var y0: int = maxi(0, floori(view.position.y / T))
	var y1: int = mini(g.H - 1, floori(view.end.y / T))
	# Wildnis: Seen und Bäche aus der erzeugten Welt
	if g.area == "wild":
		for wt in g.wildnis.water_tiles(view):
			var wp: Vector2 = g.wildnis.ORIGIN + Vector2(wt.x * T, wt.y * T)
			var c00: float = _wcorner(wt.x, wt.y)
			var c10: float = _wcorner(wt.x + 1, wt.y)
			var c11: float = _wcorner(wt.x + 1, wt.y + 1)
			var c01: float = _wcorner(wt.x, wt.y + 1)
			draw_polygon(PackedVector2Array([wp, wp + Vector2(T, 0), wp + Vector2(T, T), wp + Vector2(0, T)]),
					PackedColorArray([Color(c00, 0, 0), Color(c10, 0, 0), Color(c11, 0, 0), Color(c01, 0, 0)]))
		return
	# Teiche: glatte Ellipsen mit Tiefenverlauf zur Mitte
	for ps in g.pond_shapes():
		var pc: Vector2 = ps[0]
		var pr: Vector2 = ps[1]
		if not view.grow(pr.x + 8.0).has_point(pc):
			continue
		var segs := 56
		var rings := [1.0, 0.72, 0.42, 0.0]
		var dep := [0.0, 0.45, 0.8, 1.0]
		for ri in 3:
			for k in segs:
				var a0 := float(k) / float(segs) * TAU
				var a1 := float(k + 1) / float(segs) * TAU
				var r0: float = rings[ri]
				var r1: float = rings[ri + 1]
				var v0 := Vector2(cos(a0) * pr.x, sin(a0) * pr.y)
				var v1 := Vector2(cos(a1) * pr.x, sin(a1) * pr.y)
				var pts := PackedVector2Array([pc + v0 * r0, pc + v1 * r0, pc + v1 * r1, pc + v0 * r1])
				if r1 == 0.0:
					pts = PackedVector2Array([pc + v0 * r0, pc + v1 * r0, pc])
					draw_polygon(pts, PackedColorArray([Color(dep[ri], 0, 0), Color(dep[ri], 0, 0), Color(dep[ri + 1], 0, 0)]))
				else:
					draw_polygon(pts, PackedColorArray([Color(dep[ri], 0, 0), Color(dep[ri], 0, 0), Color(dep[ri + 1], 0, 0), Color(dep[ri + 1], 0, 0)]))
	for ty in range(y0, y1 + 1):
		for tx in range(x0, x1 + 1):
			if not _is_water(tx, ty) or g.pond_at_tile(tx, ty) >= 0:
				continue
			var p := Vector2(tx * T, ty * T)
			var pts := PackedVector2Array([p, p + Vector2(T, 0), p + Vector2(T, T), p + Vector2(0, T)])
			var cols := PackedColorArray([
				Color(_corner(tx, ty), 0, 0), Color(_corner(tx + 1, ty), 0, 0),
				Color(_corner(tx + 1, ty + 1), 0, 0), Color(_corner(tx, ty + 1), 0, 0)])
			draw_polygon(pts, cols)
