// crt_tv · made with gdshader.iwascreatedtocreate.com · godot 4.x
// full screen effect: CanvasLayer > ColorRect (anchors Full Rect, mouse filter Ignore) > Material > New ShaderMaterial
// effects: crt curve, chromatic aberration, glow / bloom, scanlines, lcd / pixel grid, vignette

shader_type canvas_item;
render_mode unshaded;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear;

group_uniforms crt;
uniform float crt_curvature : hint_range(0.0, 1.0, 0.01) = 0.3;
uniform float crt_corner : hint_range(0.0, 0.2, 0.005) = 0.04;
uniform vec4 crt_border : source_color = vec4(0.0, 0.0, 0.0, 1.0);
group_uniforms;

group_uniforms chroma;
uniform float chroma_amount : hint_range(0.0, 20.0, 0.1) = 1.5;
uniform float chroma_jitter : hint_range(0.0, 1.0, 0.01) = 0.0;
group_uniforms;

group_uniforms glow;
uniform float glow_threshold : hint_range(0.0, 1.0, 0.01) = 0.6;
uniform float glow_radius : hint_range(1.0, 48.0, 0.5) = 6.0;
uniform float glow_intensity : hint_range(0.0, 4.0, 0.05) = 0.6;
uniform vec4 glow_tint : source_color = vec4(1.0, 1.0, 1.0, 1.0);
group_uniforms;

group_uniforms scanlines;
uniform float scanlines_spacing : hint_range(1.0, 16.0, 0.5) = 3.0;
uniform float scanlines_intensity : hint_range(0.0, 1.0, 0.01) = 0.4;
uniform float scanlines_thickness : hint_range(0.05, 1.0, 0.01) = 0.5;
uniform float scanlines_speed : hint_range(-60.0, 60.0, 0.5) = 0.0;
group_uniforms;

group_uniforms lcd;
uniform float lcd_cell : hint_range(2.0, 16.0, 0.5) = 3.0;
uniform float lcd_intensity : hint_range(0.0, 1.0, 0.01) = 0.25;
group_uniforms;

// for a low health warning: red color, pulse on, drive vignette_intensity from the hp.
group_uniforms vignette;
uniform vec4 vignette_color : source_color = vec4(0.0, 0.0, 0.0, 1.0);
uniform float vignette_intensity : hint_range(0.0, 1.0, 0.01) = 0.45;
uniform float vignette_radius : hint_range(0.0, 1.5, 0.01) = 0.95;
uniform float vignette_softness : hint_range(0.01, 1.5, 0.01) = 0.6;
uniform float vignette_pulse : hint_range(0.0, 10.0, 0.1) = 0.0;
group_uniforms;

float hash12(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

float luma(vec3 c) {
	return dot(c, vec3(0.299, 0.587, 0.114));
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

// glow / bloom
vec4 fx_glow(vec2 px, float t, vec2 p) {
	vec4 c = fx_chroma(px, t, p);
	vec3 acc = vec3(0.0);
	float wsum = 0.0;
	for (int i = 0; i < 24; i++) {
		float fi = float(i) + 0.5;
		float r = sqrt(fi / 24.0);
		float a = fi * 2.3999632;
		vec4 s = fx_chroma(px, t, p + vec2(cos(a), sin(a)) * r * glow_radius * px);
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
	vec2 buv = uv;
	vec2 px = SCREEN_PIXEL_SIZE;
	// crt curve
	{
		vec2 d = uv * 2.0 - 1.0;
		d *= 1.0 + crt_curvature * 0.25 * (d.yx * d.yx);
		uv = d * 0.5 + 0.5;
	}
	vec4 col = fx_glow(px, TIME, uv);
	// crt curve
	{
		vec2 e = abs(uv - 0.5) - (0.5 - crt_corner);
		float dist = length(max(e, 0.0)) + min(max(e.x, e.y), 0.0) - crt_corner;
		float inside = 1.0 - smoothstep(-max(px.x, px.y) * 1.5, 0.0, dist);
		col.rgb = mix(crt_border.rgb, col.rgb, inside);
	}
	// scanlines
	{
		float pos = uv.y / px.y + TIME * scanlines_speed;
		float w = 0.5 + 0.5 * cos(fract(pos / scanlines_spacing) * TAU);
		col.rgb *= 1.0 - smoothstep(1.0 - scanlines_thickness, 1.0, w) * scanlines_intensity;
	}
	// lcd / pixel grid
	{
		float cx = fract(uv.x / px.x / lcd_cell);
		vec3 m = vec3(step(cx, 1.0 / 3.0), step(1.0 / 3.0, cx) * step(cx, 2.0 / 3.0), step(2.0 / 3.0, cx));
		col.rgb = mix(col.rgb, col.rgb * (m * 2.2 + 0.2), lcd_intensity);
	}
	// vignette
	{
		vec2 d = buv - 0.5;
		float v = smoothstep(vignette_radius - vignette_softness, vignette_radius, length(d) * 1.4142);
		float k = vignette_intensity * (vignette_pulse > 0.0 ? 0.7 + 0.3 * sin(TIME * vignette_pulse) : 1.0);
		col.rgb = mix(col.rgb, vignette_color.rgb, clamp(v * k, 0.0, 1.0) * vignette_color.a);
	}
	COLOR = col;
}
