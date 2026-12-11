// terminal · made with gdshader.iwascreatedtocreate.com · godot 4.x
// full screen effect: CanvasLayer > ColorRect (anchors Full Rect, mouse filter Ignore) > Material > New ShaderMaterial
// effects: glow / bloom, ascii, scanlines

shader_type canvas_item;
render_mode unshaded;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear;

group_uniforms glow;
uniform float glow_threshold : hint_range(0.0, 1.0, 0.01) = 0.4;
uniform float glow_radius : hint_range(1.0, 48.0, 0.5) = 5.0;
uniform float glow_intensity : hint_range(0.0, 4.0, 0.05) = 0.7;
uniform vec4 glow_tint : source_color = vec4(1.0, 1.0, 1.0, 1.0);
group_uniforms;

group_uniforms ascii;
uniform float ascii_cell : hint_range(6.0, 32.0, 1.0) = 10.0;
uniform vec4 ascii_ink : source_color = vec4(0.35, 1.0, 0.55, 1.0);
uniform vec4 ascii_bg : source_color = vec4(0.02, 0.04, 0.03, 1.0);
uniform float ascii_gain : hint_range(0.2, 3.0, 0.05) = 1.2;
group_uniforms;

group_uniforms scanlines;
uniform float scanlines_spacing : hint_range(1.0, 16.0, 0.5) = 2.0;
uniform float scanlines_intensity : hint_range(0.0, 1.0, 0.01) = 0.3;
uniform float scanlines_thickness : hint_range(0.05, 1.0, 0.01) = 0.5;
uniform float scanlines_speed : hint_range(-60.0, 60.0, 0.5) = 0.0;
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

// ascii
vec4 fx_ascii(vec2 px, float t, vec2 p) {
	vec2 q = p / px / ascii_cell;
	vec2 cc = (floor(q) + 0.5) * ascii_cell * px;
	vec4 c = fx_glow(px, t, cc);
	float l = clamp(luma(c.rgb) * ascii_gain, 0.0, 0.999);
	int glyph = l < 0.100 ? 0 : l < 0.200 ? 4194304 : l < 0.300 ? 131200 : l < 0.400 ? 14336 : l < 0.500 ? 459200 : l < 0.600 ? 145536 : l < 0.700 ? 22511061 : l < 0.800 ? 27070835 : l < 0.900 ? 11512810 : 31520430;
	vec2 f = fract(q) * 6.0;
	ivec2 b = ivec2(floor(f));
	int bit = 0;
	if (b.x < 5 && b.y < 5) {
		bit = (glyph >> (b.x + b.y * 5)) & 1;
	}
	return vec4(mix(ascii_bg.rgb, ascii_ink.rgb, float(bit)), 1.0);
}

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 px = SCREEN_PIXEL_SIZE;
	vec4 col = fx_ascii(px, TIME, uv);
	// scanlines
	{
		float pos = uv.y / px.y + TIME * scanlines_speed;
		float w = 0.5 + 0.5 * cos(fract(pos / scanlines_spacing) * TAU);
		col.rgb *= 1.0 - smoothstep(1.0 - scanlines_thickness, 1.0, w) * scanlines_intensity;
	}
	COLOR = col;
}
