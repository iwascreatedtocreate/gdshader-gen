// selected · made with gdshader.iwascreatedtocreate.com · godot 4.x
// use on a Sprite2D, AnimatedSprite2D, TextureRect or any CanvasItem: Material > New ShaderMaterial > Shader > Load
// effects: outline, soft glow (aura)

shader_type canvas_item;

// needs padding (settings) at least as big as the width, or the line gets cut at the sprite edge.
group_uniforms outline;
uniform vec4 outline_color : source_color = vec4(1.0, 0.95, 0.5, 1.0);
uniform float outline_width : hint_range(0.0, 16.0, 0.5) = 1.0;
/** Fades the line in and out, 0 = steady */
uniform float outline_pulse : hint_range(0.0, 10.0, 0.1) = 5.0;
group_uniforms;

group_uniforms aura;
uniform vec4 aura_color : source_color = vec4(1.0, 0.85, 0.3, 1.0);
uniform float aura_radius : hint_range(1.0, 32.0, 0.5) = 6.0;
uniform float aura_intensity : hint_range(0.0, 4.0, 0.05) = 1.2;
uniform float aura_pulse : hint_range(0.0, 10.0, 0.1) = 4.0;
group_uniforms;

varying vec4 vmodulate;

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
	VERTEX += (UV * 2.0 - 1.0) * 8.0;
	UV = (UV - 0.5) * (tex_size + 16.0) / tex_size + 0.5;
	// keep the node's modulate, writing COLOR in fragment() would drop it
	vmodulate = COLOR;
}

void fragment() {
	vec2 uv = UV;
	vec2 px = TEXTURE_PIXEL_SIZE;
	vec4 col = src_sample(TEXTURE, px, TIME, uv);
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
	// soft glow (aura)
	{
		float acc = 0.0;
		float wsum = 0.0;
		for (int i = 0; i < 24; i++) {
			float fi = float(i) + 0.5;
			float r = sqrt(fi / 24.0);
			float a = fi * 2.3999632;
			float w = 1.0 - r;
			acc += src_sample(TEXTURE, px, TIME, uv + vec2(cos(a), sin(a)) * r * aura_radius * px).a * w;
			wsum += w;
		}
		float g = acc / wsum;
		float pulse = aura_pulse > 0.0 ? 0.75 + 0.25 * sin(TIME * aura_pulse) : 1.0;
		col = alpha_over(col, vec4(aura_color.rgb, clamp(g * aura_intensity * pulse, 0.0, 1.0) * aura_color.a));
	}
	COLOR = col * vmodulate;
}
