extends Node2D
## Hologramme (angelehnt an das Godot Hologram FX Paket, als 2D-Shader):
## Scanlines, Flackern, Farbversatz und weicher Glow, Bild dreht sich langsam.

const SHADER := """
shader_type canvas_item;
render_mode blend_add;
uniform vec3 tint = vec3(0.35, 0.95, 1.0);
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float a = c.a;
	float l = dot(c.rgb, vec3(0.3, 0.59, 0.11));
	float scan = 0.55 + 0.45 * step(0.5, fract(UV.y * 40.0 - TIME * 3.0));
	float band = smoothstep(0.0, 0.05, abs(fract(UV.y - TIME * 0.35) - 0.5)) * 0.4 + 0.6;
	float flick = 0.85 + 0.15 * sin(TIME * 37.0) * sin(TIME * 13.0);
	vec3 col = tint * (0.5 + l * 1.2);
	float edge = a * (1.0 - texture(TEXTURE, UV + vec2(0.02, 0.0)).a) + a * (1.0 - texture(TEXTURE, UV - vec2(0.0, 0.02)).a);
	col += tint * edge * 0.8;
	COLOR = vec4(col * scan * band * flick, a * 0.75);
}
"""

var g


func setup(game) -> void:
	g = game
	var sh := Shader.new()
	sh.code = SHADER
	var m := ShaderMaterial.new()
	m.shader = sh
	material = m


func _process(_d: float) -> void:
	visible = g.dun and g.dungeon.mode == "space"
	if visible:
		queue_redraw()


func _draw() -> void:
	var items: Array = []
	g.dungeon.holo_items(items)
	var t: float = g.anim_t
	for it in items:
		var p: Vector2 = it[0]
		var tx: Texture2D = it[1]
		var k: int = it[2]
		var sx := cos(t * 1.2 + k)
		var bob := sin(t * 2.0 + k) * 1.5
		draw_set_transform(p + Vector2(0, bob), 0.0, Vector2(0.42 * sx, 0.42))
		draw_texture_rect_region(tx, Rect2(-32, -32, 64, 64), Rect2(0, 0, 64, 64))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
