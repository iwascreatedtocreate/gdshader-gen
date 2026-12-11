// edge_detect_ink · made with gdshader.iwascreatedtocreate.com · godot 4.x
// full screen effect: CanvasLayer > ColorRect (anchors Full Rect, mouse filter Ignore) > Material > New ShaderMaterial
// effects: edge detect / ink

shader_type canvas_item;
render_mode unshaded;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear;

group_uniforms edges;
uniform float edges_thickness : hint_range(0.5, 4.0, 0.1) = 1.0;
uniform float edges_threshold : hint_range(0.0, 2.0, 0.01) = 0.3;
uniform float edges_softness : hint_range(0.0, 0.5, 0.01) = 0.08;
uniform vec4 edges_line : source_color = vec4(0.04, 0.05, 0.08, 1.0);
group_uniforms;

float luma(vec3 c) {
	return dot(c, vec3(0.299, 0.587, 0.114));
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

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 px = SCREEN_PIXEL_SIZE;
	vec4 col = fx_edges(px, TIME, uv);
	COLOR = col;
}
