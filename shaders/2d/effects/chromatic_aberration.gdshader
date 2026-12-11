// chromatic_aberration · made with gdshader.iwascreatedtocreate.com · godot 4.x
// use on a Sprite2D, AnimatedSprite2D, TextureRect or any CanvasItem: Material > New ShaderMaterial > Shader > Load
// effects: chromatic aberration

shader_type canvas_item;

group_uniforms chroma;
uniform float chroma_amount : hint_range(0.0, 20.0, 0.1) = 3.0;
uniform float chroma_jitter : hint_range(0.0, 1.0, 0.01) = 0.0;
group_uniforms;

varying vec4 vmodulate;

float hash12(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

vec4 src_sample(sampler2D tex, vec2 px, float t, vec2 p) {
	vec4 c = texture(tex, p);
	// outside the real texture is empty (the quad got bigger in vertex)
	c *= step(0.0, p.x) * step(p.x, 1.0) * step(0.0, p.y) * step(p.y, 1.0);
	return c;
}

// chromatic aberration
vec4 fx_chroma(sampler2D tex, vec2 px, float t, vec2 p) {
	vec2 dir = (p - 0.5) * 2.0;
	float j = 1.0 + (hash12(vec2(floor(t * 12.0), 0.0)) * 2.0 - 1.0) * chroma_jitter;
	vec2 o = dir * chroma_amount * px * j;
	vec4 cr = src_sample(tex, px, t, p + o);
	vec4 cg = src_sample(tex, px, t, p);
	vec4 cb = src_sample(tex, px, t, p - o);
	float a = max(max(cr.a, cg.a), cb.a);
	vec3 c = vec3(cr.r * cr.a, cg.g * cg.a, cb.b * cb.a);
	return vec4(a > 0.0 ? c / a : vec3(0.0), a);
}

void vertex() {
	// grow the quad so effects can draw outside the sprite
	vec2 tex_size = 1.0 / TEXTURE_PIXEL_SIZE;
	VERTEX += (UV * 2.0 - 1.0) * 3.0;
	UV = (UV - 0.5) * (tex_size + 6.0) / tex_size + 0.5;
	// keep the node's modulate, writing COLOR in fragment() would drop it
	vmodulate = COLOR;
}

void fragment() {
	vec2 uv = UV;
	vec2 px = TEXTURE_PIXEL_SIZE;
	vec4 col = fx_chroma(TEXTURE, px, TIME, uv);
	COLOR = col * vmodulate;
}
