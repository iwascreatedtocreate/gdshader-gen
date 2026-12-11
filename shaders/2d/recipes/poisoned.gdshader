// poisoned · made with gdshader.iwascreatedtocreate.com · godot 4.x
// use on a Sprite2D, AnimatedSprite2D, TextureRect or any CanvasItem: Material > New ShaderMaterial > Shader > Load
// effects: squash & stretch, tint, soft glow (aura)

shader_type canvas_item;

// assumes the sprite is centered (Sprite2D default).
group_uniforms squash;
uniform float squash_amount : hint_range(0.0, 0.5, 0.01) = 0.04;
uniform float squash_speed : hint_range(0.0, 20.0, 0.1) = 6.0;
group_uniforms;

group_uniforms tint;
uniform vec4 tint_color : source_color = vec4(0.45, 1.0, 0.3, 1.0);
uniform float tint_amount : hint_range(0.0, 1.0, 0.01) = 0.6;
group_uniforms;

group_uniforms aura;
uniform vec4 aura_color : source_color = vec4(0.4, 1.0, 0.3, 1.0);
uniform float aura_radius : hint_range(1.0, 32.0, 0.5) = 5.0;
uniform float aura_intensity : hint_range(0.0, 4.0, 0.05) = 1.3;
uniform float aura_pulse : hint_range(0.0, 10.0, 0.1) = 6.0;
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
	VERTEX += (UV * 2.0 - 1.0) * 6.0;
	UV = (UV - 0.5) * (tex_size + 12.0) / tex_size + 0.5;
	// squash & stretch
	{
		float k = sin(TIME * squash_speed) * squash_amount;
		float pivot = 0.5 / TEXTURE_PIXEL_SIZE.y;
		VERTEX.x *= 1.0 + k;
		VERTEX.y = (VERTEX.y - pivot) * (1.0 - k) + pivot;
	}
	// keep the node's modulate, writing COLOR in fragment() would drop it
	vmodulate = COLOR;
}

void fragment() {
	vec2 uv = UV;
	vec2 px = TEXTURE_PIXEL_SIZE;
	vec4 col = src_sample(TEXTURE, px, TIME, uv);
	// tint
	{
		col.rgb = mix(col.rgb, col.rgb * tint_color.rgb, tint_amount * tint_color.a);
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
