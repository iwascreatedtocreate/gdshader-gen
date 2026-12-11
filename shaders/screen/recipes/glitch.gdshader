// glitch · made with gdshader.iwascreatedtocreate.com · godot 4.x
// full screen effect: CanvasLayer > ColorRect (anchors Full Rect, mouse filter Ignore) > Material > New ShaderMaterial
// effects: glitch slices, chromatic aberration, scanlines

shader_type canvas_item;
render_mode unshaded;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear;

// drive glitch_intensity from code (0 = calm) to glitch only when something happens.
group_uniforms glitch;
uniform float glitch_intensity : hint_range(0.0, 1.0, 0.01) = 1.0;
uniform float glitch_strength : hint_range(0.0, 64.0, 0.5) = 12.0;
uniform float glitch_slices : hint_range(2.0, 120.0, 1.0) = 28.0;
uniform float glitch_speed : hint_range(1.0, 30.0, 0.5) = 8.0;
uniform float glitch_chance : hint_range(0.0, 1.0, 0.01) = 0.25;
group_uniforms;

group_uniforms chroma;
uniform float chroma_amount : hint_range(0.0, 20.0, 0.1) = 4.0;
uniform float chroma_jitter : hint_range(0.0, 1.0, 0.01) = 0.8;
group_uniforms;

group_uniforms scanlines;
uniform float scanlines_spacing : hint_range(1.0, 16.0, 0.5) = 2.0;
uniform float scanlines_intensity : hint_range(0.0, 1.0, 0.01) = 0.2;
uniform float scanlines_thickness : hint_range(0.05, 1.0, 0.01) = 0.5;
uniform float scanlines_speed : hint_range(-60.0, 60.0, 0.5) = 20.0;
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
	// glitch slices
	{
		float tt = floor(TIME * glitch_speed);
		float row = floor(uv.y * glitch_slices);
		float on = step(1.0 - glitch_chance, hash12(vec2(row, tt)));
		uv.x += (hash12(vec2(row * 1.7, tt + 3.1)) * 2.0 - 1.0) * on * glitch_strength * px.x * glitch_intensity;
	}
	vec4 col = fx_chroma(px, TIME, uv);
	// scanlines
	{
		float pos = uv.y / px.y + TIME * scanlines_speed;
		float w = 0.5 + 0.5 * cos(fract(pos / scanlines_spacing) * TAU);
		col.rgb *= 1.0 - smoothstep(1.0 - scanlines_thickness, 1.0, w) * scanlines_intensity;
	}
	COLOR = col;
}
