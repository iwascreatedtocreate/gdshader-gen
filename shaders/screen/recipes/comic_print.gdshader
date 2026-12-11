// comic_print · made with gdshader.iwascreatedtocreate.com · godot 4.x
// full screen effect: CanvasLayer > ColorRect (anchors Full Rect, mouse filter Ignore) > Material > New ShaderMaterial
// effects: edge detect / ink, halftone, posterize

shader_type canvas_item;
render_mode unshaded;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear;

group_uniforms edges;
uniform float edges_thickness : hint_range(0.5, 4.0, 0.1) = 1.2;
uniform float edges_threshold : hint_range(0.0, 2.0, 0.01) = 0.35;
uniform float edges_softness : hint_range(0.0, 0.5, 0.01) = 0.08;
uniform vec4 edges_line : source_color = vec4(0.04, 0.05, 0.08, 1.0);
group_uniforms;

group_uniforms halftone;
uniform float halftone_cell : hint_range(3.0, 40.0, 0.5) = 6.0;
uniform float halftone_angle : hint_range(0.0, 90.0, 1.0) = 45.0;
uniform vec4 halftone_paper : source_color = vec4(0.98, 0.95, 0.86, 1.0);
group_uniforms;

group_uniforms posterize;
uniform float posterize_levels : hint_range(2.0, 32.0, 1.0) = 5.0;
group_uniforms;

float luma(vec3 c) {
	return dot(c, vec3(0.299, 0.587, 0.114));
}

vec2 rotate2d(vec2 p, float a) {
	float s = sin(a);
	float c = cos(a);
	return vec2(c * p.x - s * p.y, s * p.x + c * p.y);
}

vec4 src_sample(vec2 px, float t, vec2 p) {
	return textureLod(screen_texture, p, 0.0);
}

// edge detect / ink
vec4 fx_edges(vec2 px, float t, vec2 p) {
	vec2 o = px * edges_thickness;
	float tl = luma(src_sample(px, t, p + vec2(-o.x, -o.y)).rgb);
	float tc = luma(src_sample(px, t, p + vec2(0.0, -o.y)).rgb);
	float tr = luma(src_sample(px, t, p + vec2(o.x, -o.y)).rgb);
	float ml = luma(src_sample(px, t, p + vec2(-o.x, 0.0)).rgb);
	float mr = luma(src_sample(px, t, p + vec2(o.x, 0.0)).rgb);
	float bl = luma(src_sample(px, t, p + vec2(-o.x, o.y)).rgb);
	float bc = luma(src_sample(px, t, p + vec2(0.0, o.y)).rgb);
	float br = luma(src_sample(px, t, p + vec2(o.x, o.y)).rgb);
	float gx = -tl - 2.0 * ml - bl + tr + 2.0 * mr + br;
	float gy = -tl - 2.0 * tc - tr + bl + 2.0 * bc + br;
	float e = smoothstep(edges_threshold - edges_softness, edges_threshold + edges_softness + 0.0001, length(vec2(gx, gy)));
	vec4 c = src_sample(px, t, p);
	return vec4(mix(c.rgb, edges_line.rgb, e * edges_line.a), c.a);
}

// halftone
vec4 fx_halftone(vec2 px, float t, vec2 p) {
	float ang = radians(halftone_angle);
	vec2 q = rotate2d(p / px, ang) / halftone_cell;
	vec2 cc = floor(q) + 0.5;
	vec4 c = fx_edges(px, t, rotate2d(cc * halftone_cell, -ang) * px);
	float l = luma(c.rgb);
	float r = sqrt(clamp(1.0 - l, 0.0, 1.0)) * 0.72;
	float aa = 1.0 / halftone_cell;
	float d = 1.0 - smoothstep(r - aa, r + aa, length(q - cc));
	return vec4(mix(halftone_paper.rgb, c.rgb * 0.85, d), fx_edges(px, t, p).a);
}

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 px = SCREEN_PIXEL_SIZE;
	vec4 col = fx_halftone(px, TIME, uv);
	// posterize
	{
		float lv = max(posterize_levels - 1.0, 1.0);
		col.rgb = floor(col.rgb * lv + 0.5) / lv;
	}
	COLOR = col;
}
