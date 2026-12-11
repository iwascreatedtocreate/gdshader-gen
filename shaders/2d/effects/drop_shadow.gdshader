// drop_shadow · made with gdshader.iwascreatedtocreate.com · godot 4.x
// use on a Sprite2D, AnimatedSprite2D, TextureRect or any CanvasItem: Material > New ShaderMaterial > Shader > Load
// effects: drop shadow

shader_type canvas_item;

group_uniforms shadow;
uniform vec2 shadow_offset = vec2(4.0, 5.0);
uniform vec4 shadow_color : source_color = vec4(0.0, 0.0, 0.0, 0.45);
uniform float shadow_softness : hint_range(0.0, 16.0, 0.25) = 2.0;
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
	VERTEX += (UV * 2.0 - 1.0) * 7.0;
	UV = (UV - 0.5) * (tex_size + 14.0) / tex_size + 0.5;
	// keep the node's modulate, writing COLOR in fragment() would drop it
	vmodulate = COLOR;
}

void fragment() {
	vec2 uv = UV;
	vec2 px = TEXTURE_PIXEL_SIZE;
	vec4 col = src_sample(TEXTURE, px, TIME, uv);
	// drop shadow
	{
		vec2 sp = uv - shadow_offset * px;
		float sa = 0.0;
		for (int x = -1; x <= 1; x++) {
			for (int y = -1; y <= 1; y++) {
				sa += src_sample(TEXTURE, px, TIME, sp + vec2(float(x), float(y)) * shadow_softness * px).a;
			}
		}
		col = alpha_over(col, vec4(shadow_color.rgb, shadow_color.a * sa / 9.0));
	}
	COLOR = col * vmodulate;
}
