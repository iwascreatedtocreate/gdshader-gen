// hologram · made with gdshader.iwascreatedtocreate.com · godot 4.x
// use on a Sprite2D, AnimatedSprite2D, TextureRect or any CanvasItem: Material > New ShaderMaterial > Shader > Load
// effects: hologram

shader_type canvas_item;

group_uniforms holo;
uniform vec4 holo_color : source_color = vec4(0.3, 0.9, 1.0, 1.0);
uniform float holo_alpha : hint_range(0.0, 1.0, 0.01) = 0.75;
uniform float holo_spacing : hint_range(2.0, 16.0, 0.5) = 4.0;
uniform float holo_line_speed : hint_range(-40.0, 40.0, 0.5) = 10.0;
uniform float holo_flicker : hint_range(0.0, 1.0, 0.01) = 0.2;
uniform float holo_glitch : hint_range(0.0, 1.0, 0.01) = 0.4;
group_uniforms;

varying vec4 vmodulate;

float hash12(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

float luma(vec3 c) {
	return dot(c, vec3(0.299, 0.587, 0.114));
}

vec4 src_sample(sampler2D tex, vec2 px, float t, vec2 p) {
	vec4 c = texture(tex, p);
	return c;
}

void vertex() {
	// keep the node's modulate, writing COLOR in fragment() would drop it
	vmodulate = COLOR;
}

void fragment() {
	vec2 uv = UV;
	vec2 px = TEXTURE_PIXEL_SIZE;
	vec4 col = src_sample(TEXTURE, px, TIME, uv);
	// hologram
	{
		float gl = step(0.9, hash12(vec2(floor(TIME * 10.0), 3.0))) * holo_glitch;
		float shift = (hash12(vec2(floor(uv.y / px.y / 3.0), floor(TIME * 20.0))) - 0.5) * gl * 0.08;
		vec4 s = shift != 0.0 ? src_sample(TEXTURE, px, TIME, uv + vec2(shift, 0.0)) : col;
		vec3 h = holo_color.rgb * (0.35 + luma(s.rgb) * 1.1);
		float lines = 0.65 + 0.35 * sin((uv.y / px.y + TIME * holo_line_speed) * TAU / holo_spacing);
		float fl = 1.0 - holo_flicker * hash12(vec2(floor(TIME * 24.0), 1.0));
		col = vec4(h * lines * fl, s.a * holo_alpha * fl);
	}
	COLOR = col * vmodulate;
}
