// chromatic_aberration · made with gdshader.iwascreatedtocreate.com · godot 4.x
// full screen effect: CanvasLayer > ColorRect (anchors Full Rect, mouse filter Ignore) > Material > New ShaderMaterial
// effects: chromatic aberration

shader_type canvas_item;
render_mode unshaded;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear;

group_uniforms chroma;
uniform float chroma_amount : hint_range(0.0, 20.0, 0.1) = 3.0;
uniform float chroma_jitter : hint_range(0.0, 1.0, 0.01) = 0.0;
group_uniforms;

float hash12(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

vec4 src_sample(vec2 px, float t, vec2 p) {
	return textureLod(screen_texture, p, 0.0);
}

// chromatic aberration
vec4 fx_chroma(vec2 px, float t, vec2 p) {
	vec2 dir = (p - 0.5) * 2.0;
	float j = 1.0 + (hash12(vec2(floor(t * 12.0), 0.0)) * 2.0 - 1.0) * chroma_jitter;
	vec2 o = dir * chroma_amount * px * j;
	vec4 cr = src_sample(px, t, p + o);
	vec4 cg = src_sample(px, t, p);
	vec4 cb = src_sample(px, t, p - o);
	float a = max(max(cr.a, cg.a), cb.a);
	vec3 c = vec3(cr.r * cr.a, cg.g * cg.a, cb.b * cb.a);
	return vec4(a > 0.0 ? c / a : vec3(0.0), a);
}

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 px = SCREEN_PIXEL_SIZE;
	vec4 col = fx_chroma(px, TIME, uv);
	COLOR = col;
}
