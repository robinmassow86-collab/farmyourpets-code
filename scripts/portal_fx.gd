extends Node2D
# Wirbelnde Portale (2D-Shader, inspiriert vom BinbunVFX Portal-Pack).
# main.gd füllt jedes Frame `items` mit [pos, radius, farbe, stauchung_y].

const SHADER := """
shader_type canvas_item;
uniform float px = 36.0;
float h21(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float vn(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h21(i), h21(i + vec2(1.0, 0.0)), f.x), mix(h21(i + vec2(0.0, 1.0)), h21(i + vec2(1.0, 1.0)), f.x), f.y);
}
void fragment() {
	vec2 uv = (floor(UV * px) + 0.5) / px * 2.0 - 1.0;
	float r = length(uv);
	float a = atan(uv.y, uv.x);
	float tm = TIME;
	float sw = a * 1.5 + r * 5.0 - tm * 2.2;
	float n = vn(vec2(sw * 1.3, r * 4.0 - tm * 1.4));
	float n2 = vn(vec2(a * 2.5 - tm * 1.1 + r * 3.0, r * 9.0 + tm * 2.6));
	float edge = 1.0 - smoothstep(0.80, 0.98, r + (n - 0.5) * 0.22);
	if (edge <= 0.02) discard;
	float rim = smoothstep(0.35, 0.95, r + (n - 0.5) * 0.3);
	float bands = smoothstep(0.42, 0.78, n * 0.55 + n2 * 0.55);
	vec3 prim = COLOR.rgb;
	vec3 col = mix(prim * 0.3, prim * 1.15, bands * (0.35 + 0.65 * rim));
	col = mix(col, vec3(1.0), pow(rim * bands, 3.0) * 0.85);
	float core = 1.0 - smoothstep(0.0, 0.4, r);
	col += mix(prim, vec3(1.0), 0.5) * core * (0.45 + 0.25 * sin(tm * 3.0));
	col = floor(col * 7.0 + 0.5) / 7.0;
	COLOR = vec4(col, edge * COLOR.a);
}
"""

var items: Array = []
var _tex: Texture2D
var g: Node


func setup(game: Node) -> void:
	g = game
	var sh := Shader.new()
	sh.code = SHADER
	var m := ShaderMaterial.new()
	m.shader = sh
	material = m
	var img := Image.create(1, 1, false, Image.FORMAT_RGBA8)
	img.fill(Color.WHITE)
	_tex = ImageTexture.create_from_image(img)


func _process(_d: float) -> void:
	items.clear()
	if g != null:
		g.collect_portals(items)
	queue_redraw()


func _draw() -> void:
	for it in items:
		var p: Vector2 = it[0]
		var rad: float = it[1]
		var col: Color = it[2]
		var sq: float = it[3]
		# Spieler soll nicht vom Portal verdeckt werden
		var pd: float = (g.player as Vector2).distance_to(p)
		col.a *= clampf((pd - rad * 0.4) / (rad * 1.2), 0.3, 1.0)
		draw_set_transform(p, 0.0, Vector2(1.0, sq))
		draw_texture_rect(_tex, Rect2(-rad, -rad, rad * 2.0, rad * 2.0), false, col)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
