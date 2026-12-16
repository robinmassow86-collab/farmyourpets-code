extends ColorRect
## Glas-Effekt: zeichnet das Bild hinter Fenstern und Leisten weich (Backdrop-Blur)
## und tönt es leicht kühl. Die Flächen meldet hud.gd in jedem Frame (hud.blur_rects).

const SHADER := """
shader_type canvas_item;
uniform sampler2D screen_tex : hint_screen_texture, filter_linear;
uniform vec4 rects[24];
uniform float radii[24];
uniform int count = 0;
uniform float strength = 2.0;
uniform vec2 rect_size = vec2(640.0, 360.0);
float sd_box(vec2 p, vec2 c, vec2 hs, float r) {
	vec2 q = abs(p - c) - hs + vec2(r);
	return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}
void fragment() {
	// Maske in Spielkoordinaten (640x360) - unabhängig von Fenstergröße, DPI und Grafiktreiber
	vec2 px = UV * rect_size;
	float m = 0.0;
	for (int i = 0; i < 24; i++) {
		if (i >= count) { break; }
		vec4 r = rects[i];
		float d = sd_box(px, r.xy + r.zw * 0.5, r.zw * 0.5, radii[i]);
		m = max(m, 1.0 - smoothstep(-0.75, 0.75, d));
	}
	if (m <= 0.001) { discard; }
	vec2 st = SCREEN_PIXEL_SIZE * strength;
	vec3 acc = vec3(0.0);
	for (int i = 0; i < 20; i++) {
		float a = float(i) * 2.39996;
		float rr = sqrt(float(i) + 0.5) * 1.5;
		acc += texture(screen_tex, SCREEN_UV + vec2(cos(a), sin(a)) * rr * st).rgb;
	}
	vec3 c = acc / 20.0;
	float l = dot(c, vec3(0.3, 0.59, 0.11));
	c = mix(c, vec3(l), 0.3) * vec3(0.72, 0.78, 0.92);
	COLOR = vec4(c, m);
}
"""

var hud


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	size = Vector2(640, 360)
	var sh := Shader.new()
	sh.code = SHADER
	var m := ShaderMaterial.new()
	m.shader = sh
	material = m
	color = Color.WHITE


func _process(_d: float) -> void:
	if hud == null:
		return
	var sc: float = get_viewport().get_final_transform().get_scale().x
	var rs := PackedVector4Array()
	var rad := PackedFloat32Array()
	for e in hud.blur_rects:
		var r: Rect2 = e[0]
		rs.append(Vector4(r.position.x, r.position.y, r.size.x, r.size.y))
		rad.append(float(e[1]))
	var n := rs.size()
	while rs.size() < 24:
		rs.append(Vector4(-10, -10, 0, 0))
		rad.append(0.0)
	var mat := material as ShaderMaterial
	mat.set_shader_parameter("rects", rs)
	mat.set_shader_parameter("radii", rad)
	mat.set_shader_parameter("count", n)
	mat.set_shader_parameter("rect_size", size)
	mat.set_shader_parameter("strength", clampf(1.4 * sc, 1.0, 6.0))
	visible = n > 0
