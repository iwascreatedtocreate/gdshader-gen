// frozen · made with gdshader.iwascreatedtocreate.com · godot 4.x
// use on a Sprite2D, AnimatedSprite2D, TextureRect or any CanvasItem: Material > New ShaderMaterial > Shader > Load
// effects: brightness / contrast / saturation, tint, outline, shine sweep

shader_type canvas_item;

group_uniforms adjust;
uniform float adjust_brightness : hint_range(-1.0, 1.0, 0.01) = 0.12;
uniform float adjust_contrast : hint_range(0.0, 3.0, 0.01) = 1.15;
uniform float adjust_saturation : hint_range(0.0, 3.0, 0.01) = 1.0;
uniform float adjust_exposure : hint_range(-3.0, 3.0, 0.05) = 0.0;
uniform float adjust_gamma : hint_range(0.2, 3.0, 0.01) = 1.0;
group_uniforms;

group_uniforms tint;
uniform vec4 tint_color : source_color = vec4(0.55, 0.85, 1.0, 1.0);
uniform float tint_amount : hint_range(0.0, 1.0, 0.01) = 0.85;
group_uniforms;

// needs padding (settings) at least as big as the width, or the line gets cut at the sprite edge.
group_uniforms outline;
uniform vec4 outline_color : source_color = vec4(0.8, 0.95, 1.0, 1.0);
uniform float outline_width : hint_range(0.0, 16.0, 0.5) = 1.0;
/** Fades the line in and out, 0 = steady */
uniform float outline_pulse : hint_range(0.0, 10.0, 0.1) = 0.0;
group_uniforms;

group_uniforms shine;
uniform vec4 shine_color : source_color = vec4(1.0, 1.0, 1.0, 0.85);
uniform float shine_width : hint_range(0.01, 0.5, 0.005) = 0.1;
uniform float shine_softness : hint_range(0.0, 1.0, 0.01) = 0.5;
uniform float shine_angle : hint_range(-90.0, 90.0, 1.0) = 25.0;
uniform float shine_speed : hint_range(0.1, 5.0, 0.05) = 1.2;
uniform float shine_pause : hint_range(0.0, 6.0, 0.1) = 0.8;
group_uniforms;

varying vec4 vmodulate;

float luma(vec3 c) {
	return dot(c, vec3(0.299, 0.587, 0.114));
}

vec2 rotate2d(vec2 p, float a) {
	float s = sin(a);
	float c = cos(a);
	return vec2(c * p.x - s * p.y, s * p.x + c * p.y);
}

vec4 alpha_over(vec4 a, vec4 b) {
	float o = a.a + b.a * (1.0 - a.a);
	vec3 c = a.rgb * a.a + b.rgb * b.a * (1.0 - a.a);
	return vec4(o > 0.0 ? c / o : vec3(0.0), o);
}

vec4 src_sample(sampler2D tex, vec2 px, float t, vec2 p) {
	vec4 c = texture(tex, p);
	// outside the real texture is empty (the quad got bigger in vertex)
	c *= step(0.0, p.x) * step(p.x, 1.0) * step(0.0, p.y) * step(p.y, 1.0);
	return c;
}

void vertex() {
	// grow the quad so effects can draw outside the sprite
	vec2 tex_size = 1.0 / TEXTURE_PIXEL_SIZE;
	VERTEX += (UV * 2.0 - 1.0) * 2.0;
	UV = (UV - 0.5) * (tex_size + 4.0) / tex_size + 0.5;
	// keep the node's modulate, writing COLOR in fragment() would drop it
	vmodulate = COLOR;
}

void fragment() {
	vec2 uv = UV;
	vec2 px = TEXTURE_PIXEL_SIZE;
	vec4 col = src_sample(TEXTURE, px, TIME, uv);
	// brightness / contrast / saturation
	{
		col.rgb *= exp2(adjust_exposure);
		col.rgb += adjust_brightness;
		col.rgb = (col.rgb - 0.5) * adjust_contrast + 0.5;
		col.rgb = mix(vec3(luma(col.rgb)), col.rgb, adjust_saturation);
		col.rgb = pow(max(col.rgb, vec3(0.0)), vec3(1.0 / adjust_gamma));
	}
	// tint
	{
		col.rgb = mix(col.rgb, clamp(tint_color.rgb * (luma(col.rgb) / max(luma(tint_color.rgb), 0.001)), 0.0, 1.0), tint_amount * tint_color.a);
	}
	// outline
	{
		float outer = 0.0;
		float inner = 1.0;
		for (int i = 0; i < 8; i++) {
			float a = TAU * float(i) / 8.0;
			vec2 o = round(vec2(cos(a), sin(a))) * outline_width * px;
			float a1 = src_sample(TEXTURE, px, TIME, uv + o).a;
			float a2 = src_sample(TEXTURE, px, TIME, uv + o * 0.5).a;
			outer = max(outer, max(a1, a2));
			inner = min(inner, min(a1, a2));
		}
		float pulse = outline_pulse > 0.0 ? 0.6 + 0.4 * sin(TIME * outline_pulse) : 1.0;
		col = alpha_over(col, vec4(outline_color.rgb, outline_color.a * outer * pulse));
	}
	// shine sweep
	{
		float period = 1.0 / shine_speed + shine_pause;
		float ph = mod(TIME, period) * shine_speed;
		vec2 d = rotate2d(uv - 0.5, radians(shine_angle));
		float pos = mix(-0.8 - shine_width, 0.8 + shine_width, ph);
		float band = 1.0 - smoothstep(shine_width * (1.0 - shine_softness), shine_width, abs(d.x - pos));
		col.rgb += shine_color.rgb * band * shine_color.a;
	}
	COLOR = col * vmodulate;
}
