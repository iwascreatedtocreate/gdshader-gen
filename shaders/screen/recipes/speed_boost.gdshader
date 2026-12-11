// speed_boost · made with gdshader.iwascreatedtocreate.com · godot 4.x
// full screen effect: CanvasLayer > ColorRect (anchors Full Rect, mouse filter Ignore) > Material > New ShaderMaterial
// effects: zoom blur, chromatic aberration, speed lines

shader_type canvas_item;
render_mode unshaded;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear;

// drive zoomblur_strength from code to kick it in for a moment.
group_uniforms zoomblur;
uniform vec2 zoomblur_center = vec2(0.5, 0.5);
uniform float zoomblur_strength : hint_range(0.0, 0.5, 0.005) = 0.06;
group_uniforms;

group_uniforms chroma;
uniform float chroma_amount : hint_range(0.0, 20.0, 0.1) = 3.0;
uniform float chroma_jitter : hint_range(0.0, 1.0, 0.01) = 0.0;
group_uniforms;

// drive speedlines_amount from code (0..1) with the player speed.
group_uniforms speedlines;
uniform float speedlines_amount : hint_range(0.0, 1.0, 0.01) = 1.0;
uniform vec4 speedlines_color : source_color = vec4(1.0, 1.0, 1.0, 0.85);
uniform float speedlines_density : hint_range(20.0, 300.0, 1.0) = 120.0;
uniform float speedlines_thickness : hint_range(0.0, 1.0, 0.01) = 0.3;
uniform float speedlines_inner : hint_range(0.0, 1.0, 0.01) = 0.35;
uniform float speedlines_softness : hint_range(0.0, 0.5, 0.01) = 0.2;
uniform float speedlines_speed : hint_range(1.0, 30.0, 0.5) = 14.0;
uniform vec2 speedlines_center = vec2(0.5, 0.5);
group_uniforms;

float hash12(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

vec4 src_sample(vec2 px, float t, vec2 p) {
	return textureLod(screen_texture, p, 0.0);
}

// zoom blur
vec4 fx_zoomblur(vec2 px, float t, vec2 p) {
	vec2 d = p - zoomblur_center;
	vec4 acc = vec4(0.0);
	for (int i = 0; i < 16; i++) {
		acc += src_sample(px, t, p - d * zoomblur_strength * (float(i) / 16.0));
	}
	return acc / 16.0;
}

// chromatic aberration
vec4 fx_chroma(vec2 px, float t, vec2 p) {
	vec2 dir = (p - 0.5) * 2.0;
	float j = 1.0 + (hash12(vec2(floor(t * 12.0), 0.0)) * 2.0 - 1.0) * chroma_jitter;
	vec2 o = dir * chroma_amount * px * j;
	vec4 cr = fx_zoomblur(px, t, p + o);
	vec4 cg = fx_zoomblur(px, t, p);
	vec4 cb = fx_zoomblur(px, t, p - o);
	float a = max(max(cr.a, cg.a), cb.a);
	vec3 c = vec3(cr.r * cr.a, cg.g * cg.a, cb.b * cb.a);
	return vec4(a > 0.0 ? c / a : vec3(0.0), a);
}

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 buv = uv;
	vec2 px = SCREEN_PIXEL_SIZE;
	float aspect = px.y / px.x;
	vec4 col = fx_chroma(px, TIME, uv);
	// speed lines
	{
		vec2 d = buv - speedlines_center;
		d.x *= aspect;
		float seg = floor((atan(d.y, d.x) / TAU + 0.5) * speedlines_density);
		float tt = floor(TIME * speedlines_speed);
		float line = step(1.0 - speedlines_thickness, hash12(vec2(seg, tt)));
		float m = smoothstep(speedlines_inner, speedlines_inner + speedlines_softness + 0.0001, length(d) * (0.8 + 0.4 * hash12(vec2(seg, tt + 7.0))));
		col.rgb = mix(col.rgb, speedlines_color.rgb, line * m * speedlines_amount * speedlines_color.a);
	}
	COLOR = col;
}
