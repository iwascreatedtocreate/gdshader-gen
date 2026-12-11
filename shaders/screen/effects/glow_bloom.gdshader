// glow_bloom · made with gdshader.iwascreatedtocreate.com · godot 4.x
// full screen effect: CanvasLayer > ColorRect (anchors Full Rect, mouse filter Ignore) > Material > New ShaderMaterial
// effects: glow / bloom

shader_type canvas_item;
render_mode unshaded;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear;

group_uniforms glow;
uniform float glow_threshold : hint_range(0.0, 1.0, 0.01) = 0.55;
uniform float glow_radius : hint_range(1.0, 48.0, 0.5) = 12.0;
uniform float glow_intensity : hint_range(0.0, 4.0, 0.05) = 1.2;
uniform vec4 glow_tint : source_color = vec4(1.0, 1.0, 1.0, 1.0);
group_uniforms;

float luma(vec3 c) {
	return dot(c, vec3(0.299, 0.587, 0.114));
}

vec4 src_sample(vec2 px, float t, vec2 p) {
	return textureLod(screen_texture, p, 0.0);
}

// glow / bloom
vec4 fx_glow(vec2 px, float t, vec2 p) {
	vec4 c = src_sample(px, t, p);
	vec3 acc = vec3(0.0);
	float wsum = 0.0;
	for (int i = 0; i < 24; i++) {
		float fi = float(i) + 0.5;
		float r = sqrt(fi / 24.0);
		float a = fi * 2.3999632;
		vec4 s = src_sample(px, t, p + vec2(cos(a), sin(a)) * r * glow_radius * px);
		float b = max(luma(s.rgb) - glow_threshold, 0.0) / max(1.0 - glow_threshold, 0.001);
		float w = 1.0 - r * 0.5;
		acc += s.rgb * b * s.a * w;
		wsum += w;
	}
	vec3 g = acc / wsum * glow_intensity * glow_tint.rgb;
	float oa = clamp(max(c.a, luma(g)), 0.0, 1.0);
	vec3 oc = c.rgb * c.a + g;
	return vec4(oa > 0.0 ? oc / oa : vec3(0.0), oa);
}

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 px = SCREEN_PIXEL_SIZE;
	vec4 col = fx_glow(px, TIME, uv);
	COLOR = col;
}
